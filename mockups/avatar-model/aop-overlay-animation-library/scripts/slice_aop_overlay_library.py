#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any

from PIL import Image


def repo_root() -> Path:
    return Path(__file__).resolve().parents[4]


def pascal_case(value: str) -> str:
    parts = value.replace("-", "_").split("_")
    return "".join(part[:1].upper() + part[1:] for part in parts if part)


def asset_name(animation_id: str, index: int) -> str:
    return f"AopOverlay{pascal_case(animation_id)}{index:02d}"


def portable_path(path: Path, root: Path) -> str:
    try:
        return str(path.relative_to(root))
    except ValueError:
        return str(path)


def validate_crop_box(box: Any, image: Image.Image, animation_id: str, frame_index: int) -> list[int]:
    if not isinstance(box, list) or len(box) != 4 or not all(isinstance(value, int) for value in box):
        raise ValueError(f"{animation_id} frame {frame_index} has invalid crop box {box!r}; expected four integers")

    left, top, right, bottom = box
    if right <= left or bottom <= top:
        raise ValueError(f"{animation_id} frame {frame_index} has non-positive crop box {box!r}")

    if left < 0 or top < 0 or right > image.width or bottom > image.height:
        raise ValueError(
            f"{animation_id} frame {frame_index} crop box {box!r} is outside source bounds "
            f"{image.width}x{image.height}"
        )

    return box


def validate_anchor(anchor: Any, animation_id: str, frame_index: int | None = None) -> dict[str, Any]:
    label = f"{animation_id} frame {frame_index}" if frame_index is not None else animation_id
    if not isinstance(anchor, dict):
        raise ValueError(f"{label} has invalid anchor {anchor!r}; expected object")

    x = anchor.get("x")
    y = anchor.get("y")
    if not isinstance(x, int | float) or not isinstance(y, int | float):
        raise ValueError(f"{label} anchor must include numeric x and y values")

    if not 0 <= float(x) <= 1 or not 0 <= float(y) <= 1:
        raise ValueError(f"{label} anchor must be normalized between 0 and 1, got x={x!r} y={y!r}")

    return anchor


def transparent_clean_crop(image: Image.Image, box: list[int], threshold: int) -> Image.Image:
    crop = image.crop(tuple(box)).convert("RGBA")
    pixels = crop.load()
    width, height = crop.size
    visited: set[tuple[int, int]] = set()
    stack: list[tuple[int, int]] = []

    for x in range(width):
        stack.append((x, 0))
        stack.append((x, height - 1))
    for y in range(height):
        stack.append((0, y))
        stack.append((width - 1, y))

    while stack:
        x, y = stack.pop()
        if (x, y) in visited or x < 0 or y < 0 or x >= width or y >= height:
            continue

        visited.add((x, y))
        r, g, b, _ = pixels[x, y]
        channel_spread = max(r, g, b) - min(r, g, b)
        average = (r + g + b) / 3
        is_near_white = r >= threshold and g >= threshold and b >= threshold
        is_sheet_gray = channel_spread <= 18 and average >= 120
        if not is_near_white and not is_sheet_gray:
            continue

        pixels[x, y] = (255, 255, 255, 0)
        stack.extend(((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))

    return crop


def keep_largest_alpha_components(image: Image.Image, count: int) -> Image.Image:
    if count <= 0:
        return image

    pixels = image.load()
    width, height = image.size
    visited: set[tuple[int, int]] = set()
    components: list[list[tuple[int, int]]] = []

    for y in range(height):
        for x in range(width):
            if (x, y) in visited or pixels[x, y][3] == 0:
                continue

            component: list[tuple[int, int]] = []
            stack = [(x, y)]
            while stack:
                current_x, current_y = stack.pop()
                if (
                    (current_x, current_y) in visited
                    or current_x < 0
                    or current_y < 0
                    or current_x >= width
                    or current_y >= height
                    or pixels[current_x, current_y][3] == 0
                ):
                    continue

                visited.add((current_x, current_y))
                component.append((current_x, current_y))
                stack.extend((
                    (current_x + 1, current_y),
                    (current_x - 1, current_y),
                    (current_x, current_y + 1),
                    (current_x, current_y - 1)
                ))

            components.append(component)

    keep = {
        pixel
        for component in sorted(components, key=len, reverse=True)[:count]
        for pixel in component
    }
    cleaned = image.copy()
    cleaned_pixels = cleaned.load()
    for y in range(height):
        for x in range(width):
            if (x, y) not in keep:
                cleaned_pixels[x, y] = (255, 255, 255, 0)

    return cleaned


def alpha_bbox(image: Image.Image) -> tuple[int, int, int, int] | None:
    return image.getchannel("A").getbbox()


def normalize_to_canvas(image: Image.Image, canvas: tuple[int, int], anchor: dict[str, Any]) -> Image.Image:
    bbox = alpha_bbox(image)
    if bbox is None:
        return Image.new("RGBA", canvas, (255, 255, 255, 0))

    trimmed = image.crop(bbox)
    output = Image.new("RGBA", canvas, (255, 255, 255, 0))
    anchor_x = float(anchor.get("x", 0.5))
    anchor_y = float(anchor.get("y", 0.92))
    x = round((canvas[0] * anchor_x) - (trimmed.size[0] * anchor_x))
    y = round((canvas[1] * anchor_y) - (trimmed.size[1] * anchor_y))
    output.alpha_composite(trimmed, (x, y))
    return output


def anchor_for_frame(animation: dict[str, Any], frame: dict[str, Any]) -> dict[str, Any]:
    return frame.get("anchor", animation["anchor"])


def frame_quality(image: Image.Image) -> dict[str, Any]:
    alpha = image.getchannel("A")
    corners = [
        alpha.getpixel((0, 0)),
        alpha.getpixel((image.width - 1, 0)),
        alpha.getpixel((0, image.height - 1)),
        alpha.getpixel((image.width - 1, image.height - 1))
    ]
    bbox = alpha.getbbox()
    return {
        "size": [image.width, image.height],
        "hasAlpha": image.mode == "RGBA",
        "transparentCorners": all(value == 0 for value in corners),
        "nonEmpty": bbox is not None,
        "alphaBounds": list(bbox) if bbox else None
    }


def render(manifest_path: Path, threshold: int, only_tier: int | None) -> dict[str, Any]:
    root = repo_root()
    manifest = json.loads(manifest_path.read_text())
    sources = {
        key: Image.open(root / path).convert("RGB")
        for key, path in manifest["sources"].items()
    }
    output_root = root / manifest["outputRoot"]
    qa: dict[str, Any] = {"animations": []}

    for animation in manifest["animations"]:
        if only_tier is not None and int(animation["tier"]) != only_tier:
            continue

        frames = animation.get("frames", [])
        if not frames:
            qa["animations"].append({
                "id": animation["id"],
                "status": "skipped",
                "reason": "no frames declared"
            })
            continue

        source = sources[animation["source"]]
        validate_anchor(animation["anchor"], animation["id"])
        boxes = [
            validate_crop_box(frame.get("box"), source, animation["id"], index)
            for index, frame in enumerate(frames, start=1)
        ]
        anchors = [
            validate_anchor(anchor_for_frame(animation, frame), animation["id"], index)
            for index, frame in enumerate(frames, start=1)
        ]
        raw_frames = [
            transparent_clean_crop(source, box, threshold)
            for box in boxes
        ]
        raw_frames = [
            keep_largest_alpha_components(frame, int(manifest_frame.get("keepLargestComponents", animation.get("keepLargestComponents", 0))))
            for frame, manifest_frame in zip(raw_frames, frames)
        ]
        bboxes = [alpha_bbox(frame) for frame in raw_frames if alpha_bbox(frame) is not None]
        if not bboxes:
            qa["animations"].append({
                "id": animation["id"],
                "status": "failed",
                "reason": "all declared crops are empty"
            })
            continue

        canvas = (
            max((box[2] - box[0]) for box in bboxes),
            max((box[3] - box[1]) for box in bboxes)
        )
        strip_dir = output_root / animation["id"]
        strip_dir.mkdir(parents=True, exist_ok=True)

        qa_frames = []
        for index, frame in enumerate(raw_frames, start=1):
            manifest_frame = frames[index - 1]
            normalized = normalize_to_canvas(frame, canvas, anchors[index - 1])
            name = frames[index - 1].get("assetName", asset_name(animation["id"], index))
            out_path = strip_dir / f"{name}.png"
            normalized.save(out_path)
            quality = frame_quality(normalized)
            quality.update({
                "key": manifest_frame["key"],
                "assetName": name,
                "path": portable_path(out_path, root),
                "source": manifest["sources"][animation["source"]],
                "sourceBox": boxes[index - 1],
                "anchor": anchors[index - 1],
                "duration": manifest_frame.get("duration", animation["defaultFrameDuration"])
            })
            qa_frames.append(quality)

        qa["animations"].append({
            "id": animation["id"],
            "label": animation["label"],
            "tier": animation["tier"],
            "playbackMode": animation["playbackMode"],
            "canvas": list(canvas),
            "status": "rendered",
            "frames": qa_frames
        })

    qa_path = root / manifest["qaReport"]
    qa_path.parent.mkdir(parents=True, exist_ok=True)
    qa_path.write_text(json.dumps(qa, indent=2))
    return qa


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--manifest", default="mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json")
    parser.add_argument("--threshold", type=int, default=244)
    parser.add_argument("--only-tier", type=int)
    args = parser.parse_args()

    qa = render(repo_root() / args.manifest, args.threshold, args.only_tier)
    rendered = sum(1 for item in qa["animations"] if item["status"] == "rendered")
    skipped = sum(1 for item in qa["animations"] if item["status"] == "skipped")
    failed = sum(1 for item in qa["animations"] if item["status"] == "failed")
    print(f"Rendered {rendered} animations, skipped {skipped}, failed {failed}.")


if __name__ == "__main__":
    main()
