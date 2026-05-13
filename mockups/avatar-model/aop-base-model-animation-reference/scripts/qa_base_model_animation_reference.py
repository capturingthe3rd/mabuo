#!/usr/bin/env python3
import json
from pathlib import Path
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "manifests/base-model-animation-manifest.json"
QA_OUT = ROOT / "qa/base-model-animation-qa.json"


def image_summary(path):
    image = Image.open(path).convert("RGBA")
    alpha = image.getchannel("A")
    bbox = alpha.getbbox()
    histogram = alpha.histogram()
    opaque_pixels = sum(histogram[1:])
    transparent_corners = [
        image.getpixel((0, 0))[3] == 0,
        image.getpixel((image.width - 1, 0))[3] == 0,
        image.getpixel((0, image.height - 1))[3] == 0,
        image.getpixel((image.width - 1, image.height - 1))[3] == 0
    ]
    return {
        "path": str(path.relative_to(ROOT)),
        "size": [image.width, image.height],
        "mode": "RGBA",
        "hasArtwork": bbox is not None and opaque_pixels > 100,
        "transparentCorners": all(transparent_corners),
        "bbox": list(bbox) if bbox else None,
        "opaquePixels": opaque_pixels
    }


def main():
    manifest = json.loads(MANIFEST.read_text())
    expected_size = [manifest["frameSize"]["width"], manifest["frameSize"]["height"]]
    results = {
        "libraryId": manifest["libraryId"],
        "status": "passed",
        "animations": []
    }

    for animation in manifest["animations"]:
        animation_id = animation["id"]
        frame_dir = ROOT / "generated/clean" / animation_id
        frame_paths = sorted(frame_dir.glob("*.png"))
        animation_result = {
            "id": animation_id,
            "expectedFrameCount": animation["frameCount"],
            "actualFrameCount": len(frame_paths),
            "status": "passed",
            "frames": []
        }

        if len(frame_paths) != animation["frameCount"]:
            animation_result["status"] = "failed"

        for path in frame_paths:
            summary = image_summary(path)
            if summary["size"] != expected_size or not summary["hasArtwork"] or not summary["transparentCorners"]:
                animation_result["status"] = "failed"
            animation_result["frames"].append(summary)

        sheet = ROOT / "generated/sheets" / f"{animation_id}-clean-sheet.png"
        annotated = ROOT / "generated/annotated" / f"{animation_id}-annotated.png"
        gif = ROOT / "generated/gifs" / f"{animation_id}.gif"
        animation_result["cleanSheetExists"] = sheet.exists()
        animation_result["annotatedSheetExists"] = annotated.exists()
        animation_result["gifExists"] = gif.exists()
        if not sheet.exists() or not annotated.exists() or not gif.exists():
            animation_result["status"] = "failed"

        if animation_result["status"] != "passed":
            results["status"] = "failed"
        results["animations"].append(animation_result)

    QA_OUT.parent.mkdir(parents=True, exist_ok=True)
    QA_OUT.write_text(json.dumps(results, indent=2))
    print(json.dumps({"status": results["status"], "animations": len(results["animations"])}, indent=2))
    raise SystemExit(0 if results["status"] == "passed" else 1)


if __name__ == "__main__":
    main()
