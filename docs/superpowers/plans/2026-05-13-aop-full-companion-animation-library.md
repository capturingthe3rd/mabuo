# Aop Full Companion Animation Library Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a full Aop companion animation library from the two existing source sheets, with clean transparent sprite strips, smooth previews, stable app asset names, and a Swift runtime model for Aop as Mabuo's companion/AI.

**Architecture:** Keep asset production and app promotion separate. First create a deterministic mockup library with manifests, slicing scripts, generated transparent frames, and browser previews; then promote only accepted Tier 1 frames into `Assets.xcassets`; finally add a focused `AopOverlayAnimation` runtime model beside the existing `AvatarPose` fallback model.

**Tech Stack:** SwiftUI, XCTest, Xcode asset catalogs, Python 3 with Pillow for sprite slicing/cleanup, existing RebuildMode iOS project.

---

## Agent Deployment Summary

Do not run all tasks in parallel. Asset tasks build on generated files and need visual review.

1. **Wave 1: Production Library Foundation**
   - Task 1: create manifest schema and production folders.
   - Task 2: create the sprite slicing/cleanup script.
   - Task 3: create preview generation and QA metadata.
2. **Wave 2: Tier 1 Asset Production**
   - Task 4: mark Tier 1 crop boxes from both source sheets.
   - Task 5: slice, clean, normalize, and preview Tier 1.
   - Human review checkpoint: inspect the preview before promoting frames.
3. **Wave 3: App Runtime**
   - Task 6: promote accepted Tier 1 frames into `Assets.xcassets`.
   - Task 7: add `AopOverlayAnimation` definitions and tests.
   - Task 8: wire overlay rendering to animation definitions with pose fallback.
4. **Wave 4: Expansion And Verification**
   - Task 9: produce Tier 2 and Tier 3 as mockup-library assets.
   - Task 10: run final tests, simulator smoke check, and docs update.

## File Structure

Create:

- `mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json`
  - Source of truth for animation strips, crop boxes, durations, anchors, output file names, app asset names, and quality status.
- `mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py`
  - Reads the manifest, crops source frames, removes near-white sheet backgrounds, trims/normalizes frames, writes transparent PNGs, and writes QA metadata.
- `mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py`
  - Creates an HTML preview with source crops, transparent frames, looping strips, app-scale views, and QA warnings.
- `mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html`
  - Visual review page for every produced strip.
- `mockups/avatar-model/aop-overlay-animation-library/strips/<animation-name>/*.png`
  - Cleaned production PNGs before app promotion.
- `mockups/avatar-model/aop-overlay-animation-library/qa/aop-overlay-animation-library-qa.json`
  - Generated quality metadata for transparency, dimensions, and edge/corner checks.
- `RebuildMode/Features/AopOverlay/AopOverlayAnimation.swift`
  - Runtime animation definitions for overlay-specific companion behavior.
- `RebuildModeTests/AopOverlayAnimationTests.swift`
  - Tests for definitions, frame lists, durations, fallback mapping, and reduced-motion behavior.

Modify:

- `RebuildMode/Features/AopOverlay/AopOverlayState.swift`
  - Add optional overlay animation selection while preserving existing `pose` fallback behavior.
- `RebuildMode/Features/AopOverlay/AopOverlayView.swift`
  - Render overlay animation frames when available; otherwise render existing `AvatarPose` frames.
- `RebuildMode.xcodeproj/project.pbxproj`
  - Add new Swift and test files if this project still requires manual file references.
- `RebuildMode/Assets.xcassets/`
  - Add accepted Tier 1 frame image sets only after visual QA passes.
- `docs/aop-overlay-sprite-slicing-next-plan-2026-05-07.md`
  - Add a short note pointing to the new full-library plan after implementation.

## Task 1: Create Production Library Manifest

**Files:**
- Create: `mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json`

- [ ] **Step 1: Create the production directory**

Run:

```bash
mkdir -p mockups/avatar-model/aop-overlay-animation-library/{scripts,strips,previews,qa}
```

Expected: directories exist and contain no generated frames yet.

- [ ] **Step 2: Create the initial manifest**

Create `mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json`:

```json
{
  "version": 1,
  "sources": {
    "edgeCompanionOperator": "mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png",
    "screenMovementTransport": "mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png"
  },
  "outputRoot": "mockups/avatar-model/aop-overlay-animation-library/strips",
  "preview": "mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html",
  "qaReport": "mockups/avatar-model/aop-overlay-animation-library/qa/aop-overlay-animation-library-qa.json",
  "animations": [
    {
      "id": "peekInspect",
      "label": "Peek Inspect",
      "tier": 1,
      "source": "edgeCompanionOperator",
      "playbackMode": "pingPong",
      "defaultFrameDuration": 0.18,
      "anchor": { "x": 0.5, "y": 0.92, "meaning": "bottom-center contact point" },
      "promoteToApp": true,
      "frames": []
    },
    {
      "id": "pointDirect",
      "label": "Point Direct",
      "tier": 1,
      "source": "edgeCompanionOperator",
      "playbackMode": "holdLast",
      "defaultFrameDuration": 0.2,
      "anchor": { "x": 0.5, "y": 0.92, "meaning": "bottom-center contact point" },
      "promoteToApp": true,
      "frames": []
    },
    {
      "id": "edgeWalk",
      "label": "Edge Walk",
      "tier": 1,
      "source": "edgeCompanionOperator",
      "playbackMode": "loop",
      "defaultFrameDuration": 0.14,
      "anchor": { "x": 0.5, "y": 0.94, "meaning": "foot contact point" },
      "promoteToApp": true,
      "frames": []
    },
    {
      "id": "idleEdge",
      "label": "Idle Edge",
      "tier": 1,
      "source": "edgeCompanionOperator",
      "playbackMode": "pingPong",
      "defaultFrameDuration": 0.8,
      "anchor": { "x": 0.5, "y": 0.92, "meaning": "bottom-center contact point" },
      "promoteToApp": true,
      "frames": []
    },
    {
      "id": "arrive",
      "label": "Arrive",
      "tier": 1,
      "source": "screenMovementTransport",
      "playbackMode": "holdLast",
      "defaultFrameDuration": 0.12,
      "anchor": { "x": 0.5, "y": 0.92, "meaning": "landing contact point" },
      "promoteToApp": true,
      "frames": []
    },
    {
      "id": "exit",
      "label": "Exit",
      "tier": 1,
      "source": "screenMovementTransport",
      "playbackMode": "oneShot",
      "defaultFrameDuration": 0.12,
      "anchor": { "x": 0.5, "y": 0.92, "meaning": "exit contact point" },
      "promoteToApp": true,
      "frames": []
    },
    {
      "id": "jumpDrop",
      "label": "Jump Drop",
      "tier": 2,
      "source": "screenMovementTransport",
      "playbackMode": "oneShot",
      "defaultFrameDuration": 0.11,
      "anchor": { "x": 0.5, "y": 0.94, "meaning": "landing contact point" },
      "promoteToApp": false,
      "frames": []
    },
    {
      "id": "climb",
      "label": "Climb",
      "tier": 2,
      "source": "screenMovementTransport",
      "playbackMode": "loop",
      "defaultFrameDuration": 0.16,
      "anchor": { "x": 0.5, "y": 0.88, "meaning": "body center along vertical surface" },
      "promoteToApp": false,
      "frames": []
    },
    {
      "id": "teleportPhase",
      "label": "Teleport Phase",
      "tier": 2,
      "source": "screenMovementTransport",
      "playbackMode": "oneShot",
      "defaultFrameDuration": 0.1,
      "anchor": { "x": 0.5, "y": 0.92, "meaning": "arrival contact point" },
      "promoteToApp": false,
      "frames": []
    },
    {
      "id": "screenTraverse",
      "label": "Screen Traverse",
      "tier": 2,
      "source": "screenMovementTransport",
      "playbackMode": "loop",
      "defaultFrameDuration": 0.13,
      "anchor": { "x": 0.5, "y": 0.92, "meaning": "movement contact point" },
      "promoteToApp": false,
      "frames": []
    }
  ]
}
```

- [ ] **Step 3: Validate JSON**

Run:

```bash
python3 -m json.tool mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json >/tmp/aop-manifest.json
```

Expected: exits with code 0.

- [ ] **Step 4: Commit**

Run:

```bash
git add mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json
git commit -m "Add Aop overlay animation manifest"
```

Expected: commit includes only the manifest.

## Task 2: Build Sprite Slicing And Cleanup Script

**Files:**
- Create: `mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py`

- [ ] **Step 1: Create the slicer script**

Create `mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py`:

```python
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


def transparent_clean_crop(image: Image.Image, box: list[int], threshold: int) -> Image.Image:
    crop = image.crop(tuple(box)).convert("RGBA")
    pixels = crop.load()
    width, height = crop.size
    for y in range(height):
        for x in range(width):
            r, g, b, a = pixels[x, y]
            if r >= threshold and g >= threshold and b >= threshold:
                pixels[x, y] = (255, 255, 255, 0)
    return crop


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


def frame_quality(image: Image.Image) -> dict[str, Any]:
    alpha = image.getchannel("A")
    corners = [alpha.getpixel((0, 0)), alpha.getpixel((image.width - 1, 0)), alpha.getpixel((0, image.height - 1)), alpha.getpixel((image.width - 1, image.height - 1))]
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
        raw_frames = [
            transparent_clean_crop(source, frame["box"], threshold)
            for frame in frames
        ]
        bboxes = [alpha_bbox(frame) for frame in raw_frames if alpha_bbox(frame) is not None]
        canvas = (
            max((box[2] - box[0]) for box in bboxes),
            max((box[3] - box[1]) for box in bboxes)
        )
        strip_dir = output_root / animation["id"]
        strip_dir.mkdir(parents=True, exist_ok=True)

        qa_frames = []
        for index, frame in enumerate(raw_frames, start=1):
            normalized = normalize_to_canvas(frame, canvas, animation["anchor"])
            name = frames[index - 1].get("assetName", asset_name(animation["id"], index))
            out_path = strip_dir / f"{name}.png"
            normalized.save(out_path)
            quality = frame_quality(normalized)
            quality.update({
                "key": frames[index - 1]["key"],
                "assetName": name,
                "path": str(out_path.relative_to(root)),
                "duration": frames[index - 1].get("duration", animation["defaultFrameDuration"])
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
    print(f"Rendered {rendered} animations, skipped {skipped}.")


if __name__ == "__main__":
    main()
```

- [ ] **Step 2: Run the script against the empty manifest**

Run:

```bash
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py
```

Expected: prints `Rendered 0 animations, skipped 10.` and creates `qa/aop-overlay-animation-library-qa.json`.

- [ ] **Step 3: Confirm generated QA is valid JSON**

Run:

```bash
python3 -m json.tool mockups/avatar-model/aop-overlay-animation-library/qa/aop-overlay-animation-library-qa.json >/tmp/aop-qa.json
```

Expected: exits with code 0.

- [ ] **Step 4: Commit**

Run:

```bash
git add mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py mockups/avatar-model/aop-overlay-animation-library/qa/aop-overlay-animation-library-qa.json
git commit -m "Add Aop overlay sprite slicing script"
```

Expected: commit includes the slicer and initial QA report.

## Task 3: Build Preview Generator

**Files:**
- Create: `mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py`
- Create: `mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html`

- [ ] **Step 1: Create the preview script**

Create `mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py`:

```python
#!/usr/bin/env python3
from __future__ import annotations

import base64
import json
from pathlib import Path


def repo_root() -> Path:
    return Path(__file__).resolve().parents[4]


def data_uri(path: Path) -> str:
    raw = path.read_bytes()
    return "data:image/png;base64," + base64.b64encode(raw).decode("ascii")


def build() -> Path:
    root = repo_root()
    manifest_path = root / "mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json"
    manifest = json.loads(manifest_path.read_text())
    qa_path = root / manifest["qaReport"]
    qa = json.loads(qa_path.read_text()) if qa_path.exists() else {"animations": []}
    qa_by_id = {item["id"]: item for item in qa["animations"]}

    sections = []
    for animation in manifest["animations"]:
        qa_item = qa_by_id.get(animation["id"], {"status": "missing", "frames": []})
        frames_html = []
        for frame in qa_item.get("frames", []):
            frame_path = root / frame["path"]
            warning = "" if frame["transparentCorners"] and frame["nonEmpty"] else "<strong>QA warning</strong>"
            frames_html.append(f"""
              <figure>
                <img src="{data_uri(frame_path)}" alt="{frame['assetName']}">
                <figcaption>{frame['assetName']}<br>{frame['size'][0]}x{frame['size'][1]} {warning}</figcaption>
              </figure>
            """)

        loop_frames = "".join(
            f"<img src=\"{data_uri(root / frame['path'])}\" alt=\"{frame['assetName']}\">"
            for frame in qa_item.get("frames", [])
        )
        sections.append(f"""
          <section class="strip tier-{animation['tier']}">
            <header>
              <div>
                <p>Tier {animation['tier']} / {animation['playbackMode']}</p>
                <h2>{animation['label']}</h2>
              </div>
              <span>{qa_item.get('status', 'missing')}</span>
            </header>
            <div class="loop" style="--count:{max(1, len(qa_item.get('frames', [])))}">{loop_frames}</div>
            <div class="frames">{''.join(frames_html) or '<p class="empty">No frames declared yet.</p>'}</div>
          </section>
        """)

    html = f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Aop Overlay Animation Library</title>
  <style>
    body {{ margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: #08090d; color: #f6f7fb; }}
    main {{ width: min(1180px, calc(100vw - 32px)); margin: 0 auto; padding: 32px 0 64px; }}
    h1 {{ margin: 0 0 8px; font-size: 30px; }}
    .subtitle {{ color: rgba(246,247,251,.7); margin: 0 0 28px; }}
    .strip {{ border: 1px solid rgba(255,255,255,.12); border-radius: 8px; padding: 18px; margin: 18px 0; background: rgba(255,255,255,.055); }}
    header {{ display: flex; align-items: center; justify-content: space-between; gap: 16px; margin-bottom: 16px; }}
    header p {{ margin: 0 0 4px; color: rgba(246,247,251,.62); font-size: 12px; text-transform: uppercase; letter-spacing: .08em; }}
    header h2 {{ margin: 0; font-size: 22px; }}
    header span {{ padding: 6px 10px; border-radius: 999px; background: rgba(70, 220, 160, .14); color: #a8ffd8; font-size: 13px; }}
    .frames {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(132px, 1fr)); gap: 12px; }}
    figure {{ margin: 0; padding: 10px; border-radius: 8px; background: rgba(0,0,0,.28); }}
    figure img {{ width: 100%; height: 96px; object-fit: contain; image-rendering: auto; background: repeating-conic-gradient(rgba(255,255,255,.08) 0% 25%, transparent 0% 50%) 50% / 18px 18px; border-radius: 6px; }}
    figcaption {{ margin-top: 8px; color: rgba(246,247,251,.7); font-size: 12px; line-height: 1.35; overflow-wrap: anywhere; }}
    .loop {{ height: 104px; display: flex; align-items: center; justify-content: center; margin-bottom: 14px; border-radius: 8px; background: radial-gradient(circle at center, rgba(83,219,255,.14), rgba(255,255,255,.04)); overflow: hidden; }}
    .loop img {{ display: none; max-height: 92px; max-width: 120px; object-fit: contain; animation: frameCycle calc(var(--count) * .18s) steps(var(--count)) infinite; }}
    .loop img:first-child {{ display: block; }}
    .empty {{ color: rgba(246,247,251,.6); }}
    @keyframes frameCycle {{ to {{ visibility: visible; }} }}
  </style>
</head>
<body>
  <main>
    <h1>Aop Overlay Animation Library</h1>
    <p class="subtitle">Review every strip at source and app scale before promotion into the app asset catalog.</p>
    {''.join(sections)}
  </main>
</body>
</html>
"""
    out_path = root / manifest["preview"]
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(html)
    return out_path


if __name__ == "__main__":
    print(build())
```

- [ ] **Step 2: Generate the initial preview**

Run:

```bash
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py
```

Expected: prints the preview path and creates `previews/aop-overlay-animation-library-preview.html`.

- [ ] **Step 3: Open the preview**

Run:

```bash
open mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html
```

Expected: browser shows all animation sections with “No frames declared yet.”

- [ ] **Step 4: Commit**

Run:

```bash
git add mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html
git commit -m "Add Aop overlay animation preview"
```

Expected: commit includes preview generator and initial preview.

## Task 4: Add Tier 1 Crop Boxes

**Files:**
- Modify: `mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json`

- [ ] **Step 1: Create a source-sheet coordinate helper**

Open both source sheets in Preview or another image viewer that reports pixel coordinates:

```bash
open mockups/avatar-model/aop-future-animation/aop-edge-companion-operator-v1.png
open mockups/avatar-model/aop-future-animation/aop-screen-movement-transport-v1.png
```

Expected: both 1536x1024 sheets are visible for coordinate picking.

- [ ] **Step 2: Fill Tier 1 frame entries**

For each Tier 1 animation, replace the empty `frames: []` with 3-6 frame objects using this shape:

```json
"frames": [
  {
    "key": "aop_overlay_peek_inspect_01",
    "assetName": "AopOverlayPeekInspect01",
    "label": "Aop Overlay - Peek Inspect 01",
    "box": [0, 0, 0, 0],
    "duration": 0.18
  }
]
```

Use these frame count targets:

- `peekInspect`: 4 frames
- `pointDirect`: 3 frames
- `edgeWalk`: 6 frames
- `idleEdge`: 3 frames
- `arrive`: 4 frames
- `exit`: 4 frames

Replace every `[0, 0, 0, 0]` with exact `[left, top, right, bottom]` source-pixel coordinates from the sheets. Keep crops tight enough to avoid neighboring-frame carryover, with a 4-8px visual margin around Aop.

- [ ] **Step 3: Validate JSON**

Run:

```bash
python3 -m json.tool mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json >/tmp/aop-manifest.json
```

Expected: exits with code 0.

- [ ] **Step 4: Commit**

Run:

```bash
git add mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json
git commit -m "Add Tier 1 Aop overlay crop manifest"
```

Expected: commit includes only manifest crop data.

## Task 5: Slice, Clean, Normalize, And Review Tier 1

**Files:**
- Generated: `mockups/avatar-model/aop-overlay-animation-library/strips/*/*.png`
- Modify: `mockups/avatar-model/aop-overlay-animation-library/qa/aop-overlay-animation-library-qa.json`
- Modify: `mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html`
- Modify if crops need correction: `mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json`

- [ ] **Step 1: Generate Tier 1 frames**

Run:

```bash
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py --only-tier 1 --threshold 244
```

Expected: prints `Rendered 6 animations` and writes PNGs under `strips/peekInspect`, `strips/pointDirect`, `strips/edgeWalk`, `strips/idleEdge`, `strips/arrive`, and `strips/exit`.

- [ ] **Step 2: Rebuild preview**

Run:

```bash
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py
```

Expected: preview HTML contains all generated Tier 1 frames.

- [ ] **Step 3: Inspect visual quality**

Open:

```bash
open mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html
```

Expected:

- transparent checkerboard shows clean cutouts
- no rough white/gray halo around hair, hoodie, hands, or feet
- no neighboring-frame fragments
- app-scale loop remains readable
- frame-to-frame canvas size stays constant within each strip

- [ ] **Step 4: Fix any failed frames**

If a frame includes neighboring art, adjust its `box` in the manifest and rerun:

```bash
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py --only-tier 1 --threshold 244
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py
```

If a frame has a halo, try a stricter threshold:

```bash
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py --only-tier 1 --threshold 238
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py
```

Expected: QA preview has no visible rough edges or contamination before continuing.

- [ ] **Step 5: Commit accepted Tier 1 mockup library**

Run:

```bash
git add mockups/avatar-model/aop-overlay-animation-library
git commit -m "Produce Tier 1 Aop overlay animation strips"
```

Expected: commit includes manifest updates, Tier 1 PNGs, QA JSON, and preview HTML.

## Task 6: Promote Accepted Tier 1 Frames Into App Assets

**Files:**
- Create: `RebuildMode/Assets.xcassets/AopOverlayPeekInspect01.imageset/Contents.json`
- Create: `RebuildMode/Assets.xcassets/AopOverlayPointDirect01.imageset/Contents.json`
- Create: `RebuildMode/Assets.xcassets/AopOverlayEdgeWalk01.imageset/Contents.json`
- Create the remaining Tier 1 frame image sets matching manifest `assetName` values.

- [ ] **Step 1: Create image sets for every promoted Tier 1 frame**

For each Tier 1 frame in the manifest with `promoteToApp: true`, create an image set:

```bash
mkdir -p RebuildMode/Assets.xcassets/AopOverlayPeekInspect01.imageset
cp mockups/avatar-model/aop-overlay-animation-library/strips/peekInspect/AopOverlayPeekInspect01.png RebuildMode/Assets.xcassets/AopOverlayPeekInspect01.imageset/AopOverlayPeekInspect01.png
```

Repeat for each generated Tier 1 frame.

- [ ] **Step 2: Add `Contents.json` to each image set**

Each image set must contain:

```json
{
  "images": [
    {
      "filename": "AopOverlayPeekInspect01.png",
      "idiom": "universal",
      "scale": "1x"
    },
    {
      "idiom": "universal",
      "scale": "2x"
    },
    {
      "idiom": "universal",
      "scale": "3x"
    }
  ],
  "info": {
    "author": "xcode",
    "version": 1
  }
}
```

Change the filename for each asset set to match the PNG inside that set.

- [ ] **Step 3: Verify asset files exist**

Run:

```bash
find RebuildMode/Assets.xcassets -path '*AopOverlay*.imageset/Contents.json' -print | sort
find RebuildMode/Assets.xcassets -path '*AopOverlay*.imageset/*.png' -print | sort
```

Expected: each Tier 1 frame has one `.imageset`, one `Contents.json`, and one PNG.

- [ ] **Step 4: Commit**

Run:

```bash
git add RebuildMode/Assets.xcassets/AopOverlay*.imageset
git commit -m "Promote Tier 1 Aop overlay frames"
```

Expected: commit includes only accepted app asset frames.

## Task 7: Add Aop Overlay Animation Runtime Model

**Files:**
- Create: `RebuildMode/Features/AopOverlay/AopOverlayAnimation.swift`
- Create: `RebuildModeTests/AopOverlayAnimationTests.swift`
- Modify: `RebuildMode.xcodeproj/project.pbxproj` if needed

- [ ] **Step 1: Add failing tests**

Create `RebuildModeTests/AopOverlayAnimationTests.swift`:

```swift
import XCTest
@testable import RebuildMode

final class AopOverlayAnimationTests: XCTestCase {
    func testTierOneAnimationsHaveFramesAndDurations() {
        for animation in AopOverlayAnimation.tierOne {
            let definition = AopOverlayAnimationDefinition.definition(for: animation)

            XCTAssertFalse(definition.frameNames.isEmpty, "\(animation) has no frames")
            XCTAssertGreaterThan(definition.defaultFrameDuration, 0, "\(animation) has invalid timing")
            XCTAssertLessThanOrEqual(definition.defaultFrameDuration, 1.0, "\(animation) is too slow for overlay use")
        }
    }

    func testFallbackPoseMappingIsAlwaysAvailable() {
        for animation in AopOverlayAnimation.allCases {
            let definition = AopOverlayAnimationDefinition.definition(for: animation)

            XCTAssertFalse(definition.fallbackPose.animationFrameNames.isEmpty, "\(animation) fallback pose has no frames")
        }
    }

    func testReducedMotionUsesFirstFrame() {
        let definition = AopOverlayAnimationDefinition.definition(for: .peekInspect)

        XCTAssertEqual(definition.frameName(at: Date(timeIntervalSinceReferenceDate: 20), reduceMotion: true), definition.frameNames[0])
    }
}
```

- [ ] **Step 2: Run targeted tests and confirm failure**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: fails because `AopOverlayAnimation` does not exist.

- [ ] **Step 3: Add runtime model**

Create `RebuildMode/Features/AopOverlay/AopOverlayAnimation.swift`:

```swift
import Foundation
import CoreGraphics

enum AopOverlayAnimation: String, CaseIterable, Codable, Equatable, Identifiable {
    case peekInspect
    case pointDirect
    case edgeWalk
    case idleEdge
    case arrive
    case exit
    case jumpDrop
    case climb
    case teleportPhase
    case screenTraverse
    case thinking
    case alert
    case celebrateAssist
    case guideUser
    case scanUI

    var id: String { rawValue }

    static var tierOne: [AopOverlayAnimation] {
        [.peekInspect, .pointDirect, .edgeWalk, .idleEdge, .arrive, .exit]
    }
}

enum AopOverlayPlaybackMode: String, Codable, Equatable {
    case loop
    case oneShot
    case pingPong
    case holdLast
}

struct AopOverlayAnchor: Codable, Equatable {
    let x: CGFloat
    let y: CGFloat
    let meaning: String
}

struct AopOverlayAnimationDefinition: Codable, Equatable {
    let animation: AopOverlayAnimation
    let label: String
    let frameNames: [String]
    let defaultFrameDuration: TimeInterval
    let playbackMode: AopOverlayPlaybackMode
    let anchor: AopOverlayAnchor
    let fallbackPose: AvatarPose

    static func definition(for animation: AopOverlayAnimation) -> AopOverlayAnimationDefinition {
        switch animation {
        case .peekInspect:
            return .init(animation: animation, label: "Peek Inspect", frameNames: promotedFrames(prefix: "AopOverlayPeekInspect", count: 4), defaultFrameDuration: 0.18, playbackMode: .pingPong, anchor: .bottomCenter, fallbackPose: .coach)
        case .pointDirect:
            return .init(animation: animation, label: "Point Direct", frameNames: promotedFrames(prefix: "AopOverlayPointDirect", count: 3), defaultFrameDuration: 0.2, playbackMode: .holdLast, anchor: .bottomCenter, fallbackPose: .coach)
        case .edgeWalk:
            return .init(animation: animation, label: "Edge Walk", frameNames: promotedFrames(prefix: "AopOverlayEdgeWalk", count: 6), defaultFrameDuration: 0.14, playbackMode: .loop, anchor: .footContact, fallbackPose: .run)
        case .idleEdge:
            return .init(animation: animation, label: "Idle Edge", frameNames: promotedFrames(prefix: "AopOverlayIdleEdge", count: 3), defaultFrameDuration: 0.8, playbackMode: .pingPong, anchor: .bottomCenter, fallbackPose: .idle)
        case .arrive:
            return .init(animation: animation, label: "Arrive", frameNames: promotedFrames(prefix: "AopOverlayArrive", count: 4), defaultFrameDuration: 0.12, playbackMode: .holdLast, anchor: .bottomCenter, fallbackPose: .idle)
        case .exit:
            return .init(animation: animation, label: "Exit", frameNames: promotedFrames(prefix: "AopOverlayExit", count: 4), defaultFrameDuration: 0.12, playbackMode: .oneShot, anchor: .bottomCenter, fallbackPose: .idle)
        case .jumpDrop:
            return fallback(animation, label: "Jump Drop", fallbackPose: .run)
        case .climb:
            return fallback(animation, label: "Climb", fallbackPose: .run)
        case .teleportPhase:
            return fallback(animation, label: "Teleport Phase", fallbackPose: .powerUp)
        case .screenTraverse:
            return fallback(animation, label: "Screen Traverse", fallbackPose: .run)
        case .thinking:
            return fallback(animation, label: "Thinking", fallbackPose: .coach)
        case .alert:
            return fallback(animation, label: "Alert", fallbackPose: .focused)
        case .celebrateAssist:
            return fallback(animation, label: "Celebrate Assist", fallbackPose: .celebrate)
        case .guideUser:
            return fallback(animation, label: "Guide User", fallbackPose: .coach)
        case .scanUI:
            return fallback(animation, label: "Scan UI", fallbackPose: .mealCheckin)
        }
    }

    func frameName(at date: Date, reduceMotion: Bool) -> String {
        guard reduceMotion == false, frameNames.count > 1 else {
            return frameNames.first ?? fallbackPose.assetName
        }

        let duration = max(defaultFrameDuration, 0.1)
        let rawIndex = Int(date.timeIntervalSinceReferenceDate / duration)

        switch playbackMode {
        case .loop:
            return frameNames[rawIndex % frameNames.count]
        case .pingPong:
            let cycle = max(1, (frameNames.count * 2) - 2)
            let cycleIndex = rawIndex % cycle
            let index = cycleIndex < frameNames.count ? cycleIndex : cycle - cycleIndex
            return frameNames[index]
        case .oneShot, .holdLast:
            return frameNames[min(rawIndex, frameNames.count - 1)]
        }
    }

    private static func promotedFrames(prefix: String, count: Int) -> [String] {
        (1...count).map { "\(prefix)\(String(format: "%02d", $0))" }
    }

    private static func fallback(_ animation: AopOverlayAnimation, label: String, fallbackPose: AvatarPose) -> AopOverlayAnimationDefinition {
        .init(animation: animation, label: label, frameNames: fallbackPose.animationFrameNames, defaultFrameDuration: fallbackPose.frameDuration, playbackMode: .loop, anchor: .bottomCenter, fallbackPose: fallbackPose)
    }
}

private extension AopOverlayAnchor {
    static let bottomCenter = AopOverlayAnchor(x: 0.5, y: 0.92, meaning: "bottom-center contact point")
    static let footContact = AopOverlayAnchor(x: 0.5, y: 0.94, meaning: "foot contact point")
}
```

- [ ] **Step 4: Add files to Xcode project if required**

If the project does not automatically include filesystem Swift files, add:

- `RebuildMode/Features/AopOverlay/AopOverlayAnimation.swift` to the app target
- `RebuildModeTests/AopOverlayAnimationTests.swift` to the test target

- [ ] **Step 5: Run tests**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: new tests pass.

- [ ] **Step 6: Commit**

Run:

```bash
git add RebuildMode/Features/AopOverlay/AopOverlayAnimation.swift RebuildModeTests/AopOverlayAnimationTests.swift RebuildMode.xcodeproj/project.pbxproj
git commit -m "Add Aop overlay animation runtime"
```

Expected: commit includes runtime model and tests.

## Task 8: Wire Overlay State And View To Animation Definitions

**Files:**
- Modify: `RebuildMode/Features/AopOverlay/AopOverlayState.swift`
- Modify: `RebuildMode/Features/AopOverlay/AopOverlayView.swift`
- Modify: `RebuildModeTests/AopOverlayStateTests.swift`

- [ ] **Step 1: Add failing state tests**

Append to `RebuildModeTests/AopOverlayStateTests.swift`:

```swift
func testOverlayEventsSelectCompanionAnimationsWhenAvailable() {
    var state = AopOverlayState()

    state.react(to: .coachCommandOpened, now: start)
    XCTAssertEqual(state.animation, .peekInspect)

    state.react(to: .nextWorkout, now: start.addingTimeInterval(AopOverlayState.defaultEventTTL + 1))
    XCTAssertEqual(state.animation, .pointDirect)

    state.react(to: .workoutStarted(title: "Leg Day"), now: start.addingTimeInterval((AopOverlayState.defaultEventTTL + 1) * 2))
    XCTAssertEqual(state.animation, .edgeWalk)
}

func testAnimationClearsWithQuietIdle() {
    var state = AopOverlayState()

    state.react(to: .coachCommandOpened, now: start)
    XCTAssertEqual(state.animation, .peekInspect)

    state.tick(now: start.addingTimeInterval(AopOverlayState.defaultEventTTL))
    XCTAssertNil(state.animation)
    XCTAssertEqual(state.pose, .idle)
}
```

- [ ] **Step 2: Run tests and confirm failure**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: fails because `AopOverlayState.animation` does not exist.

- [ ] **Step 3: Add animation state**

Modify `AopOverlayState` by adding:

```swift
var animation: AopOverlayAnimation?
```

Update `clearToQuietIdle()`:

```swift
private mutating func clearToQuietIdle() {
    pose = .idle
    animation = nil
    edge = .topTrailing
    bubble = nil
    priority = .quiet
    expiresAt = nil
    lastEvent = .idle
    blocksPrimaryControls = false
}
```

Add an overload:

```swift
private mutating func apply(
    event: AopOverlayEvent,
    pose: AvatarPose,
    animation: AopOverlayAnimation?,
    edge: AopOverlayEdge,
    bubble: String?,
    priority: AopOverlayEventPriority,
    now: Date
) {
    self.pose = pose
    self.animation = animation
    self.edge = edge
    self.bubble = bubble
    self.priority = priority
    self.expiresAt = now.addingTimeInterval(Self.defaultEventTTL)
    self.lastEvent = event
    blocksPrimaryControls = false
}
```

Change the existing `apply(event:pose:edge:bubble:priority:now:)` to call the overload:

```swift
private mutating func apply(
    event: AopOverlayEvent,
    pose: AvatarPose,
    edge: AopOverlayEdge,
    bubble: String?,
    priority: AopOverlayEventPriority,
    now: Date
) {
    apply(
        event: event,
        pose: pose,
        animation: animation(for: event),
        edge: edge,
        bubble: bubble,
        priority: priority,
        now: now
    )
}
```

Add:

```swift
private func animation(for event: AopOverlayEvent) -> AopOverlayAnimation? {
    switch event {
    case .pageChanged(.today):
        return .idleEdge
    case .coachCommandOpened, .coachBriefReady:
        return .peekInspect
    case .nextWorkout, .mealReminder, .habitQueued:
        return .pointDirect
    case .workoutStarted:
        return .edgeWalk
    case .mealPhotoSelected, .mealPhotoAnalyzing:
        return .scanUI
    case .questCompleted, .mealAwarded, .workoutCompleted, .streakChanged, .unlockEarned, .formAdvanced:
        return .celebrateAssist
    case .idle, .pageChanged, .recoveryWarning, .recoveryQueued:
        return nil
    }
}
```

- [ ] **Step 4: Update overlay view rendering**

Replace `AnimatedAopOverlayFrame` call in `AopOverlayView` with:

```swift
let definition = state.animation.map(AopOverlayAnimationDefinition.definition)

AnimatedAopOverlayFrame(
    frameNames: definition?.frameNames ?? state.pose.animationFrameNames,
    frameDuration: definition?.defaultFrameDuration ?? state.pose.frameDuration,
    playbackMode: definition?.playbackMode ?? .loop,
    fallbackFrameName: state.pose.assetName,
    isAnimationEnabled: !reduceMotion
)
```

Update `AnimatedAopOverlayFrame`:

```swift
private struct AnimatedAopOverlayFrame: View {
    let frameNames: [String]
    let frameDuration: TimeInterval
    let playbackMode: AopOverlayPlaybackMode
    let fallbackFrameName: String
    let isAnimationEnabled: Bool

    var body: some View {
        TimelineView(.animation) { context in
            Image(frameName(at: context.date))
                .resizable()
                .scaledToFit()
                .shadow(color: .black.opacity(0.28), radius: 10, y: 7)
        }
    }

    private func frameName(at date: Date) -> String {
        guard isAnimationEnabled, frameNames.count > 1 else {
            return frameNames.first ?? fallbackFrameName
        }

        let duration = max(frameDuration, 0.1)
        let rawIndex = Int(date.timeIntervalSinceReferenceDate / duration)

        switch playbackMode {
        case .loop:
            return frameNames[rawIndex % frameNames.count]
        case .pingPong:
            let cycle = max(1, (frameNames.count * 2) - 2)
            let cycleIndex = rawIndex % cycle
            let index = cycleIndex < frameNames.count ? cycleIndex : cycle - cycleIndex
            return frameNames[index]
        case .oneShot, .holdLast:
            return frameNames[min(rawIndex, frameNames.count - 1)]
        }
    }
}
```

- [ ] **Step 5: Run tests**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: Aop overlay tests pass.

- [ ] **Step 6: Commit**

Run:

```bash
git add RebuildMode/Features/AopOverlay/AopOverlayState.swift RebuildMode/Features/AopOverlay/AopOverlayView.swift RebuildModeTests/AopOverlayStateTests.swift
git commit -m "Wire Aop overlay animations"
```

Expected: commit includes state/view/test wiring only.

## Task 9: Produce Tier 2 And Tier 3 Mockup Library Assets

**Files:**
- Modify: `mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json`
- Generated: `mockups/avatar-model/aop-overlay-animation-library/strips/*/*.png`
- Modify: `mockups/avatar-model/aop-overlay-animation-library/qa/aop-overlay-animation-library-qa.json`
- Modify: `mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html`

- [ ] **Step 1: Add Tier 2 crop boxes**

Fill frames in the manifest using these targets:

- `jumpDrop`: 5 frames
- `climb`: 5 frames
- `teleportPhase`: 6 frames
- `screenTraverse`: 6 frames

Use exact source-pixel crop boxes from `aop-screen-movement-transport-v1.png`.

- [ ] **Step 2: Add Tier 3 animations to the manifest**

Append these animations:

```json
{
  "id": "thinking",
  "label": "Thinking",
  "tier": 3,
  "source": "edgeCompanionOperator",
  "playbackMode": "pingPong",
  "defaultFrameDuration": 0.32,
  "anchor": { "x": 0.5, "y": 0.92, "meaning": "bottom-center contact point" },
  "promoteToApp": false,
  "frames": []
}
```

Repeat the same shape for:

- `alert`
- `celebrateAssist`
- `guideUser`
- `scanUI`

Use the closest available source frames from either sheet. If a Tier 3 animation cannot be represented cleanly from the sheets, leave its `frames` empty so it uses runtime fallback until new art exists.

- [ ] **Step 3: Slice all declared frames**

Run:

```bash
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/slice_aop_overlay_library.py --threshold 244
python3 mockups/avatar-model/aop-overlay-animation-library/scripts/build_aop_overlay_preview.py
```

Expected: declared Tier 2 and Tier 3 strips render; undeclared Tier 3 strips show as skipped/missing and continue using runtime fallbacks.

- [ ] **Step 4: Visual QA**

Open:

```bash
open mockups/avatar-model/aop-overlay-animation-library/previews/aop-overlay-animation-library-preview.html
```

Expected: Tier 2 and declared Tier 3 frames pass the same clean-edge, transparent-corner, no-jitter checks as Tier 1. Do not promote Tier 2/3 to app assets in this task.

- [ ] **Step 5: Commit**

Run:

```bash
git add mockups/avatar-model/aop-overlay-animation-library
git commit -m "Produce expanded Aop overlay animation library"
```

Expected: commit includes mockup-library Tier 2/3 outputs only.

## Task 10: Final Verification And Docs Update

**Files:**
- Modify: `docs/aop-overlay-sprite-slicing-next-plan-2026-05-07.md`
- Optional generated artifacts: `docs/superpowers/artifacts/mabuo-v2-screens/*.png`

- [ ] **Step 1: Update old slicing note**

Append to `docs/aop-overlay-sprite-slicing-next-plan-2026-05-07.md`:

```markdown
## 2026-05-13 Update

This lightweight slicing note has been superseded by the full companion animation library plan:

- `docs/superpowers/specs/2026-05-13-aop-full-companion-animation-library-design.md`
- `docs/superpowers/plans/2026-05-13-aop-full-companion-animation-library.md`

The current production direction is to maintain a full manifest-driven Aop overlay animation library, promote only visual-QA-passing Tier 1 strips into the app first, and keep Tier 2/Tier 3 strips in the mockup library until their anchors and cutout quality are accepted.
```

- [ ] **Step 2: Run asset QA**

Run:

```bash
python3 -m json.tool mockups/avatar-model/aop-overlay-animation-library/aop-overlay-animation-library-manifest.json >/tmp/aop-manifest.json
python3 -m json.tool mockups/avatar-model/aop-overlay-animation-library/qa/aop-overlay-animation-library-qa.json >/tmp/aop-qa.json
```

Expected: both commands exit 0.

- [ ] **Step 3: Run tests**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData test CODE_SIGNING_ALLOWED=NO
```

Expected: tests pass.

- [ ] **Step 4: Run app smoke check**

Run:

```bash
xcodebuild -project RebuildMode.xcodeproj -scheme RebuildMode -configuration Debug -destination 'generic/platform=iOS Simulator' -derivedDataPath .build/DerivedData build CODE_SIGNING_ALLOWED=NO
```

Expected: build succeeds.

- [ ] **Step 5: Visual check**

Launch the app in an iPhone simulator and trigger:

- Today idle
- Coach command opened
- next workout
- workout started
- quest/reward completion

Expected:

- Aop appears at the expected edge.
- Tier 1 animations are smooth.
- Reduced Motion renders a stable first frame.
- No rough white/gray edges are visible at overlay size.
- Aop does not block primary controls.

- [ ] **Step 6: Commit final docs and verification artifacts**

Run:

```bash
git add docs/aop-overlay-sprite-slicing-next-plan-2026-05-07.md docs/superpowers/artifacts/mabuo-v2-screens
git commit -m "Document Aop companion animation rollout"
```

Expected: commit includes docs update and any intentionally captured screenshots.

## Review Checkpoints

Stop for human visual review after:

1. Task 5, before app asset promotion.
2. Task 8, before expanding Tier 2/3.
3. Task 9, before any future Tier 2/3 app promotion.

The review question is always the same: are the sprites clean, smooth, readable at app size, and still recognizably Aop?

## Self-Review Notes

Spec coverage:

- Both requested source sheets are used in the manifest.
- The manifest-driven pipeline covers crop boxes, durations, anchors, app asset names, and QA.
- Tier 1 is promoted first; Tier 2 and Tier 3 stay mockup-library-first.
- Runtime fallback behavior is covered by `AopOverlayAnimationDefinition`.
- Reduced-motion handling is covered in tests and view wiring.
- Visual QA explicitly checks rough edges, halos, scale popping, and anchor jitter.

Known execution risk:

- Exact crop boxes must be chosen visually from the source sheets during Task 4 and Task 9. The plan defines the schema and quality gate, but the coordinates themselves must come from inspecting the actual sheet pixels.
