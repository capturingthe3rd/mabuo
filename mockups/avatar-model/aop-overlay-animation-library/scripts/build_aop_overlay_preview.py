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
        frame_items = []
        loop_items = []

        for frame in qa_item.get("frames", []):
            frame_path = root / frame["path"]
            warning = "" if frame["transparentCorners"] and frame["nonEmpty"] else "<strong>QA warning</strong>"
            uri = data_uri(frame_path)
            frame_items.append(f"""
              <figure>
                <img src="{uri}" alt="{frame['assetName']}">
                <figcaption>{frame['assetName']}<br>{frame['size'][0]}x{frame['size'][1]} {warning}</figcaption>
              </figure>
            """)
            loop_items.append(f'<img src="{uri}" alt="{frame["assetName"]}">')

        sections.append(f"""
          <section class="strip tier-{animation['tier']}">
            <header>
              <div>
                <p>Tier {animation['tier']} / {animation['playbackMode']}</p>
                <h2>{animation['label']}</h2>
              </div>
              <span>{qa_item.get('status', 'missing')}</span>
            </header>
            <div class="loop" style="--count:{max(1, len(loop_items))}">{''.join(loop_items) or '<p class="empty">No loop frames yet.</p>'}</div>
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
      height: 96px;
      object-fit: contain;
      image-rendering: auto;
      background: repeating-conic-gradient(rgba(255, 255, 255, .08) 0% 25%, transparent 0% 50%) 50% / 18px 18px;
      border-radius: 6px;
    }}

    figcaption {{
      margin-top: 8px;
      color: rgba(246, 247, 251, .7);
      font-size: 12px;
      line-height: 1.35;
      overflow-wrap: anywhere;
    }}

    .loop {{
      min-height: 104px;
      display: flex;
      align-items: center;
      justify-content: center;
      margin-bottom: 14px;
      border-radius: 8px;
      background: radial-gradient(circle at center, rgba(83, 219, 255, .14), rgba(255, 255, 255, .04));
      overflow: hidden;
    }}

    .loop img {{
      display: none;
      max-height: 92px;
      max-width: 120px;
      object-fit: contain;
    }}

    .loop img:first-child {{
      display: block;
    }}

    .empty {{
      color: rgba(246, 247, 251, .6);
    }}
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
