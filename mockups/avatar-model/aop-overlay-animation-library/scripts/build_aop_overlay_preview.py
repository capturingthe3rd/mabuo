#!/usr/bin/env python3
from __future__ import annotations

import base64
import io
import json
from pathlib import Path

from PIL import Image


def repo_root() -> Path:
    return Path(__file__).resolve().parents[4]


def data_uri(path: Path) -> str:
    raw = path.read_bytes()
    return "data:image/png;base64," + base64.b64encode(raw).decode("ascii")


def image_data_uri(image: Image.Image) -> str:
    buffer = io.BytesIO()
    image.save(buffer, format="PNG")
    return "data:image/png;base64," + base64.b64encode(buffer.getvalue()).decode("ascii")


def source_crop_uri(root: Path, frame: dict) -> str:
    source = Image.open(root / frame["source"]).convert("RGB")
    crop = source.crop(tuple(frame["sourceBox"]))
    return image_data_uri(crop)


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
        frame_items = []
        loop_items = []
        app_loop_items = []
        tiny_loop_items = []

        for frame in qa_item.get("frames", []):
            frame_path = root / frame["path"]
            warning = "" if frame["transparentCorners"] and frame["nonEmpty"] else "<strong>QA warning</strong>"
            uri = data_uri(frame_path)
            crop_uri = source_crop_uri(root, frame)
            frame_items.append(f"""
              <figure>
                <div class="source-crop">
                  <img src="{crop_uri}" alt="{frame['assetName']} source crop">
                </div>
                <div class="transparent-frame">
                  <img src="{uri}" alt="{frame['assetName']} transparent frame">
                </div>
                <figcaption>{frame['assetName']}<br>{frame['size'][0]}x{frame['size'][1]} {warning}</figcaption>
              </figure>
            """)
            loop_items.append(f'<img src="{uri}" alt="{frame["assetName"]}">')
            app_loop_items.append(f'<img src="{uri}" alt="{frame["assetName"]} app scale">')
            tiny_loop_items.append(f'<img src="{uri}" alt="{frame["assetName"]} tiny scale">')

        frame_count = max(1, len(loop_items))
        durations = [frame.get("duration", animation["defaultFrameDuration"]) for frame in qa_item.get("frames", [])]
        duration_payload = json.dumps(durations or [animation["defaultFrameDuration"]])
        playback_mode = animation["playbackMode"]

        sections.append(f"""
          <section class="strip tier-{animation['tier']}">
            <header>
              <div>
                <p>Tier {animation['tier']} / {animation['playbackMode']}</p>
                <h2>{animation['label']}</h2>
              </div>
              <span>{qa_item.get('status', 'missing')}</span>
            </header>
            <div class="scale-row">
              <div>
                <p>Large loop</p>
                <div class="loop animation-player large" data-frame-count="{frame_count}" data-durations='{duration_payload}' data-playback-mode="{playback_mode}">{''.join(loop_items) or '<p class="empty">No loop frames yet.</p>'}</div>
              </div>
              <div>
                <p>App overlay size</p>
                <div class="loop animation-player app-scale" data-frame-count="{frame_count}" data-durations='{duration_payload}' data-playback-mode="{playback_mode}">{''.join(app_loop_items) or '<p class="empty">No loop frames yet.</p>'}</div>
              </div>
              <div>
                <p>Tiny dashboard size</p>
                <div class="loop animation-player tiny-scale" data-frame-count="{frame_count}" data-durations='{duration_payload}' data-playback-mode="{playback_mode}">{''.join(tiny_loop_items) or '<p class="empty">No loop frames yet.</p>'}</div>
              </div>
            </div>
            <div class="frames">{''.join(frame_items) or '<p class="empty">No frames declared yet.</p>'}</div>
          </section>
        """)

    html = f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Aop Overlay Animation Library</title>
  <style>
    body {{
      margin: 0;
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
      background: #08090d;
      color: #f6f7fb;
    }}

    main {{
      width: min(1180px, calc(100vw - 32px));
      margin: 0 auto;
      padding: 32px 0 64px;
    }}

    h1 {{
      margin: 0 0 8px;
      font-size: 30px;
    }}

    .subtitle {{
      color: rgba(246, 247, 251, .7);
      margin: 0 0 28px;
    }}

    .strip {{
      border: 1px solid rgba(255, 255, 255, .12);
      border-radius: 8px;
      padding: 18px;
      margin: 18px 0;
      background: rgba(255, 255, 255, .055);
    }}

    header {{
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 16px;
      margin-bottom: 16px;
    }}

    header p {{
      margin: 0 0 4px;
      color: rgba(246, 247, 251, .62);
      font-size: 12px;
      text-transform: uppercase;
      letter-spacing: .08em;
    }}

    header h2 {{
      margin: 0;
      font-size: 22px;
    }}

    header span {{
      padding: 6px 10px;
      border-radius: 999px;
      background: rgba(70, 220, 160, .14);
      color: #a8ffd8;
      font-size: 13px;
    }}

    .frames {{
      display: grid;
      grid-template-columns: repeat(auto-fill, minmax(132px, 1fr));
      gap: 12px;
    }}

    figure {{
      margin: 0;
      padding: 10px;
      border-radius: 8px;
      background: rgba(0, 0, 0, .28);
    }}

    figure img {{
      width: 100%;
      height: 100%;
      object-fit: contain;
      image-rendering: auto;
    }}

    .source-crop,
    .transparent-frame {{
      height: 104px;
      background: repeating-conic-gradient(rgba(255, 255, 255, .08) 0% 25%, transparent 0% 50%) 50% / 18px 18px;
      border-radius: 6px;
    }}

    .source-crop {{
      margin-bottom: 8px;
      background: rgba(255, 255, 255, .92);
    }}

    figcaption {{
      margin-top: 8px;
      color: rgba(246, 247, 251, .7);
      font-size: 12px;
      line-height: 1.35;
      overflow-wrap: anywhere;
    }}

    .scale-row {{
      display: grid;
      grid-template-columns: repeat(3, minmax(0, 1fr));
      gap: 12px;
      margin-bottom: 14px;
    }}

    .scale-row p {{
      margin: 0 0 6px;
      color: rgba(246, 247, 251, .66);
      font-size: 12px;
      text-transform: uppercase;
      letter-spacing: .06em;
    }}

    .loop {{
      min-height: 104px;
      display: flex;
      align-items: center;
      justify-content: center;
      border-radius: 8px;
      background: radial-gradient(circle at center, rgba(83, 219, 255, .14), rgba(255, 255, 255, .04));
      overflow: hidden;
    }}

    .loop img {{
      display: none;
      object-fit: contain;
    }}

    .loop img.is-active {{
      display: block;
    }}

    .large img {{
      max-height: 132px;
      max-width: 168px;
    }}

    .app-scale img {{
      width: 72px;
      height: 72px;
    }}

    .tiny-scale img {{
      width: 40px;
      height: 40px;
    }}

    .empty {{
      color: rgba(246, 247, 251, .6);
    }}

    @media (max-width: 760px) {{
      .scale-row {{
        grid-template-columns: 1fr;
      }}
    }}
  </style>
</head>
<body>
  <main>
    <h1>Aop Overlay Animation Library</h1>
    <p class="subtitle">Review every strip at source and app scale before promotion into the app asset catalog.</p>
    {''.join(sections)}
  </main>
  <script>
    document.querySelectorAll('.animation-player').forEach((player) => {{
      const frames = Array.from(player.querySelectorAll('img'));
      if (frames.length === 0) return;

      let index = 0;
      let direction = 1;
      const mode = player.dataset.playbackMode || 'loop';
      const durations = JSON.parse(player.dataset.durations || '[0.18]').map((duration) => Math.max(80, Number(duration || 0.18) * 1000));

      const render = () => {{
        frames.forEach((frame, frameIndex) => {{
          frame.classList.toggle('is-active', frameIndex === index);
        }});
      }};

      const advance = () => {{
        if (frames.length <= 1) return;

        if (mode === 'pingPong') {{
          if (index === frames.length - 1) direction = -1;
          if (index === 0) direction = 1;
          index += direction;
          return;
        }}

        if (mode === 'oneShot' || mode === 'holdLast') {{
          index = Math.min(index + 1, frames.length - 1);
          return;
        }}

        index = (index + 1) % frames.length;
      }};

      const schedule = () => {{
        const delay = durations[Math.min(index, durations.length - 1)] || durations[0];
        window.setTimeout(() => {{
          advance();
          render();
          if (!(mode === 'oneShot' && index === frames.length - 1)) {{
            schedule();
          }}
        }}, delay);
      }};

      render();
      if (frames.length > 1) {{
        schedule();
      }}
    }});
  </script>
</body>
</html>
"""
    out_path = root / manifest["preview"]
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(html)
    return out_path


if __name__ == "__main__":
    print(build())
