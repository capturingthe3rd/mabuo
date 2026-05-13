#!/usr/bin/env python3
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT.parents[2]
SOURCE = PROJECT / "mockups/avatar-model/aop-body-base-generated/aop-base-body-360-master-v1.png"
MANIFEST = ROOT / "manifests/base-model-animation-manifest.json"
FRAME_SIZE = (256, 256)
BASELINE_Y = 224
TARGET_HEIGHT = 200

VIEWS = {
    "front": 0,
    "frontThreeQuarterRight": 1,
    "rightSide": 2,
    "backThreeQuarterRight": 3,
    "back": 4,
    "backThreeQuarterLeft": 5,
    "leftSide": 6,
    "frontThreeQuarterLeft": 7
}

MOTION = {
    "idleBreathing": [
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 0, "dy": 0},
        {"view": "front", "sx": 0.995, "sy": 1.015, "rot": 0, "dx": 0, "dy": -2},
        {"view": "front", "sx": 0.992, "sy": 1.025, "rot": 0, "dx": 0, "dy": -3},
        {"view": "front", "sx": 0.995, "sy": 1.015, "rot": 0, "dx": 0, "dy": -2},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 0, "dy": 0},
        {"view": "front", "sx": 1.003, "sy": 0.992, "rot": 0, "dx": 0, "dy": 1}
    ],
    "walkCycle": [
        {"view": "rightSide", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": -6, "dy": 0},
        {"view": "rightSide", "sx": 1.01, "sy": 0.99, "rot": -2, "dx": -4, "dy": 2},
        {"view": "rightSide", "sx": 0.99, "sy": 1.015, "rot": 1, "dx": -2, "dy": -2},
        {"view": "rightSide", "sx": 1.00, "sy": 1.00, "rot": 2, "dx": 0, "dy": 0},
        {"view": "rightSide", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 2, "dy": 0},
        {"view": "rightSide", "sx": 1.01, "sy": 0.99, "rot": 2, "dx": 4, "dy": 2},
        {"view": "rightSide", "sx": 0.99, "sy": 1.015, "rot": -1, "dx": 2, "dy": -2},
        {"view": "rightSide", "sx": 1.00, "sy": 1.00, "rot": -2, "dx": 0, "dy": 0}
    ],
    "runDash": [
        {"view": "rightSide", "sx": 1.02, "sy": 0.98, "rot": -7, "dx": -10, "dy": 2},
        {"view": "rightSide", "sx": 1.03, "sy": 0.97, "rot": -10, "dx": -7, "dy": 4},
        {"view": "rightSide", "sx": 0.99, "sy": 1.02, "rot": -4, "dx": -3, "dy": -4},
        {"view": "rightSide", "sx": 1.02, "sy": 0.98, "rot": -8, "dx": 1, "dy": 1},
        {"view": "rightSide", "sx": 1.03, "sy": 0.97, "rot": -11, "dx": 8, "dy": 4},
        {"view": "rightSide", "sx": 0.99, "sy": 1.02, "rot": -5, "dx": 4, "dy": -4},
        {"view": "rightSide", "sx": 1.02, "sy": 0.98, "rot": -9, "dx": 0, "dy": 1},
        {"view": "rightSide", "sx": 1.01, "sy": 0.99, "rot": -6, "dx": -4, "dy": 0}
    ],
    "pointGuide": [
        {"view": "frontThreeQuarterRight", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 0, "dy": 0},
        {"view": "frontThreeQuarterRight", "sx": 1.00, "sy": 1.00, "rot": -2, "dx": 0, "dy": -1},
        {"view": "frontThreeQuarterRight", "sx": 1.00, "sy": 1.00, "rot": -4, "dx": 2, "dy": -2},
        {"view": "frontThreeQuarterRight", "sx": 1.00, "sy": 1.00, "rot": -5, "dx": 3, "dy": -2},
        {"view": "frontThreeQuarterRight", "sx": 1.00, "sy": 1.00, "rot": -5, "dx": 4, "dy": -2},
        {"view": "frontThreeQuarterRight", "sx": 1.00, "sy": 1.00, "rot": -5, "dx": 4, "dy": -2}
    ],
    "thinkScan": [
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 0, "dy": 0},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 2, "dx": 1, "dy": 0},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": -2, "dx": -1, "dy": 0},
        {"view": "front", "sx": 0.995, "sy": 1.01, "rot": 0, "dx": 0, "dy": -1},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": -1, "dx": 0, "dy": 0},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 1, "dx": 0, "dy": 0}
    ],
    "celebratePower": [
        {"view": "front", "sx": 1.05, "sy": 0.92, "rot": 0, "dx": 0, "dy": 12},
        {"view": "front", "sx": 1.02, "sy": 0.98, "rot": 0, "dx": 0, "dy": 5},
        {"view": "front", "sx": 0.97, "sy": 1.08, "rot": -2, "dx": -2, "dy": -8},
        {"view": "front", "sx": 0.96, "sy": 1.10, "rot": 3, "dx": 2, "dy": -18},
        {"view": "front", "sx": 0.98, "sy": 1.05, "rot": 0, "dx": 0, "dy": -10},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": -2, "dx": -1, "dy": -2},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 2, "dx": 1, "dy": 0},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 0, "dy": 0}
    ],
    "tiredRecovery": [
        {"view": "frontThreeQuarterRight", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 0, "dy": 0},
        {"view": "frontThreeQuarterRight", "sx": 1.03, "sy": 0.96, "rot": 4, "dx": 0, "dy": 8},
        {"view": "frontThreeQuarterRight", "sx": 1.08, "sy": 0.88, "rot": 7, "dx": 2, "dy": 22},
        {"view": "frontThreeQuarterRight", "sx": 1.13, "sy": 0.78, "rot": 8, "dx": 4, "dy": 40},
        {"view": "frontThreeQuarterRight", "sx": 1.16, "sy": 0.70, "rot": 9, "dx": 5, "dy": 54},
        {"view": "frontThreeQuarterRight", "sx": 1.16, "sy": 0.70, "rot": 9, "dx": 5, "dy": 54}
    ],
    "arriveExit": [
        {"view": "front", "sx": 0.28, "sy": 1.45, "rot": 0, "dx": 0, "dy": -20, "alpha": 80},
        {"view": "front", "sx": 0.48, "sy": 1.25, "rot": 0, "dx": 0, "dy": -12, "alpha": 130},
        {"view": "front", "sx": 0.72, "sy": 1.10, "rot": 0, "dx": 0, "dy": -5, "alpha": 190},
        {"view": "front", "sx": 1.06, "sy": 0.94, "rot": 0, "dx": 0, "dy": 5, "alpha": 255},
        {"view": "front", "sx": 1.00, "sy": 1.00, "rot": 0, "dx": 0, "dy": 0, "alpha": 255},
        {"view": "front", "sx": 1.08, "sy": 0.92, "rot": 0, "dx": 0, "dy": 8, "alpha": 220},
        {"view": "front", "sx": 0.62, "sy": 1.18, "rot": 0, "dx": 0, "dy": -8, "alpha": 150},
        {"view": "front", "sx": 0.24, "sy": 1.50, "rot": 0, "dx": 0, "dy": -22, "alpha": 60}
    ]
}


def remove_background(image):
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    for y in range(rgba.height):
        for x in range(rgba.width):
            r, g, b, a = pixels[x, y]
            if r > 232 and g > 232 and b > 232 and max(r, g, b) - min(r, g, b) < 18:
                pixels[x, y] = (255, 255, 255, 0)
    return rgba


def content_bbox(image):
    alpha = image.getchannel("A")
    return alpha.getbbox()


def source_views():
    source = Image.open(SOURCE)
    width, height = source.size
    cell = width / 8
    views = {}
    for name, index in VIEWS.items():
        left = round(index * cell)
        right = round((index + 1) * cell)
        crop = remove_background(source.crop((left, 0, right, height)))
        bbox = content_bbox(crop)
        if bbox:
            crop = crop.crop(bbox)
        views[name] = crop
    return views


def normalize(view_image):
    scale = TARGET_HEIGHT / view_image.height
    size = (round(view_image.width * scale), TARGET_HEIGHT)
    resized = view_image.resize(size, Image.Resampling.LANCZOS)
    frame = Image.new("RGBA", FRAME_SIZE, (0, 0, 0, 0))
    x = (FRAME_SIZE[0] - resized.width) // 2
    y = BASELINE_Y - resized.height
    frame.alpha_composite(resized, (x, y))
    return frame


def transform(frame, motion):
    bbox = content_bbox(frame)
    if not bbox:
        return frame
    body = frame.crop(bbox)
    sx = motion.get("sx", 1)
    sy = motion.get("sy", 1)
    size = (max(1, round(body.width * sx)), max(1, round(body.height * sy)))
    body = body.resize(size, Image.Resampling.BICUBIC)
    if motion.get("rot", 0):
        body = body.rotate(motion["rot"], resample=Image.Resampling.BICUBIC, expand=True)
    if motion.get("alpha", 255) < 255:
        alpha = body.getchannel("A").point(lambda value: round(value * motion["alpha"] / 255))
        body.putalpha(alpha)
    out = Image.new("RGBA", FRAME_SIZE, (0, 0, 0, 0))
    x = (FRAME_SIZE[0] - body.width) // 2 + motion.get("dx", 0)
    y = BASELINE_Y - body.height + motion.get("dy", 0)
    out.alpha_composite(body, (x, y))
    return out


def draw_annotations(sheet, animation_id, frames):
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("Arial.ttf", 14)
        small = ImageFont.truetype("Arial.ttf", 11)
    except OSError:
        font = ImageFont.load_default()
        small = ImageFont.load_default()

    draw.text((14, 10), animation_id, fill=(20, 28, 38, 255), font=font)
    for index, _ in enumerate(frames):
        x0 = index * FRAME_SIZE[0]
        draw.line((x0 + 14, BASELINE_Y, x0 + FRAME_SIZE[0] - 14, BASELINE_Y), fill=(255, 64, 64, 180), width=2)
        draw.line((x0 + 128, 34, x0 + 128, BASELINE_Y), fill=(54, 132, 255, 110), width=1)
        draw.text((x0 + 10, 232), f"{index + 1:02d}", fill=(20, 28, 38, 230), font=small)
        draw.ellipse((x0 + 124, BASELINE_Y - 4, x0 + 132, BASELINE_Y + 4), fill=(255, 64, 64, 200))
    return sheet


def save_sheet(frames, path, annotated=False, animation_id=""):
    sheet = Image.new("RGBA", (FRAME_SIZE[0] * len(frames), FRAME_SIZE[1]), (255, 255, 255, 0))
    for index, frame in enumerate(frames):
        sheet.alpha_composite(frame, (index * FRAME_SIZE[0], 0))
    if annotated:
        sheet = draw_annotations(sheet, animation_id, frames)
    sheet.save(path)


def write_preview(manifest):
    rows = []
    for animation in manifest["animations"]:
        animation_id = animation["id"]
        frame_paths = [
            f"../generated/clean/{animation_id}/BASEMODEL_{animation_id}_{index + 1:02d}.png"
            for index in range(animation["frameCount"])
        ]
        imgs = "\n".join(f'<img src="{path}" alt="{animation_id} frame">' for path in frame_paths)
        rows.append(
            f"""
            <section>
              <h2>{animation["label"]}</h2>
              <p>{animation["purpose"]} Duration: {animation["frameDuration"]}s. Playback: {animation["playbackMode"]}.</p>
              <h3>Animated preview</h3>
              <img class="gif" src="../generated/gifs/{animation_id}.gif" alt="{animation_id} animated preview">
              <div class="frames">{imgs}</div>
              <h3>Annotated sheet</h3>
              <img class="sheet" src="../generated/annotated/{animation_id}-annotated.png" alt="{animation_id} annotated">
            </section>
            """
        )
    html = f"""<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>Aop BASE MODEL Animation Reference</title>
  <style>
    body {{ margin: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; background: #101217; color: #f3f5f7; }}
    main {{ max-width: 1180px; margin: 0 auto; padding: 32px; }}
    h1 {{ margin: 0 0 8px; }}
    p {{ color: #bac3ce; }}
    section {{ margin: 28px 0; padding: 20px; border: 1px solid #2d3440; border-radius: 10px; background: #171b22; }}
    .frames {{ display: flex; gap: 8px; flex-wrap: wrap; align-items: end; background: #0c0f14; padding: 12px; border-radius: 8px; }}
    .frames img {{ width: 96px; height: 96px; object-fit: contain; image-rendering: auto; background: linear-gradient(45deg, #202632 25%, transparent 25%), linear-gradient(-45deg, #202632 25%, transparent 25%), linear-gradient(45deg, transparent 75%, #202632 75%), linear-gradient(-45deg, transparent 75%, #202632 75%); background-size: 20px 20px; background-position: 0 0, 0 10px, 10px -10px, -10px 0; }}
    .gif {{ width: 160px; height: 160px; object-fit: contain; image-rendering: auto; background: #0c0f14; border-radius: 8px; margin-bottom: 12px; }}
    .sheet {{ width: 100%; max-height: 180px; object-fit: contain; background: white; border-radius: 8px; }}
  </style>
</head>
<body>
  <main>
    <h1>Aop BASE MODEL Animation Reference Library</h1>
    <p>Clean body-only frames plus annotated sheets for regenerating future Aop body animation libraries.</p>
    {''.join(rows)}
  </main>
</body>
</html>
"""
    preview = ROOT / "previews/base-model-animation-reference-preview.html"
    preview.write_text(html)


def main():
    manifest = json.loads(MANIFEST.read_text())
    views = source_views()
    normalized = {name: normalize(image) for name, image in views.items()}

    clean_root = ROOT / "generated/clean"
    sheet_root = ROOT / "generated/sheets"
    annotated_root = ROOT / "generated/annotated"
    gif_root = ROOT / "generated/gifs"
    for path in [clean_root, sheet_root, annotated_root, gif_root]:
        path.mkdir(parents=True, exist_ok=True)

    for animation in manifest["animations"]:
        animation_id = animation["id"]
        out_dir = clean_root / animation_id
        out_dir.mkdir(parents=True, exist_ok=True)
        frames = []
        for index, motion in enumerate(MOTION[animation_id]):
            base = normalized[motion["view"]]
            frame = transform(base, motion)
            frames.append(frame)
            frame.save(out_dir / f"BASEMODEL_{animation_id}_{index + 1:02d}.png")
        save_sheet(frames, sheet_root / f"{animation_id}-clean-sheet.png")
        save_sheet(frames, annotated_root / f"{animation_id}-annotated.png", annotated=True, animation_id=animation_id)
        duration_ms = round(animation["frameDuration"] * 1000)
        frames[0].save(
            gif_root / f"{animation_id}.gif",
            save_all=True,
            append_images=frames[1:],
            duration=duration_ms,
            loop=0,
            disposal=2
        )

    write_preview(manifest)


if __name__ == "__main__":
    main()
