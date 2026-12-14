#!/usr/bin/env python3
"""Frames the raw captures in assets/store/raw for the Play listing.

Captions come from the tables in docs/store/listing.md.
Run from the repository root: python3 tool/render_store.py
Set CHROME to use another Chrome or Chromium binary.
"""
import html
import os
import pathlib
import re
import subprocess
import tempfile

CHROME = os.environ.get(
    "CHROME", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
)
ROOT = pathlib.Path(__file__).resolve().parent.parent
STORE = ROOT / "assets/store"
FONT = ROOT / "assets/fonts/PlusJakartaSans-Variable.ttf"
LIGHT, DARK = "#A0185E", "#141218"
SIDE, BOTTOM = 64, 64


def png_size(path):
    header = path.read_bytes()[16:24]
    return int.from_bytes(header[:4], "big"), int.from_bytes(header[4:], "big")


def frame(raw, out, caption):
    w, h = png_size(raw)
    dark = "_dark" in raw.stem
    portrait = h > w
    width, height = (1080, 1920) if portrait else (1920, 1080)
    top, size = (300, 60) if portrait else (200, 58)
    scale = min((width - 2 * SIDE) / w, (height - top - BOTTOM) / h)
    iw, ih = round(w * scale), round(h * scale)
    # The tablet's clock sits in the very corner: a 40 px radius would clip it.
    radius = 20 if raw.stem.startswith("tablet") else 40
    # A dark capture on the dark background needs an edge to be seen.
    edge = "box-shadow: 0 0 0 2px #4a4550;" if dark else ""
    page = f"""<!DOCTYPE html><meta charset="utf-8"><style>
@font-face {{ font-family: Jakarta; src: url('{FONT.as_uri()}');
  font-weight: 200 800; }}
body {{ margin: 0; width: {width}px; height: {height}px; overflow: hidden;
  background: {DARK if dark else LIGHT}; position: relative; }}
h1 {{ position: absolute; top: 0; left: {SIDE}px; right: {SIDE}px;
  height: {top}px; margin: 0; display: flex; align-items: center;
  justify-content: center; text-align: center; color: #fff;
  font: 800 {size}px/1.25 Jakarta; text-wrap: balance; }}
h1 span {{ text-wrap: balance; }}
img {{ position: absolute; top: {top}px; left: {(width - iw) // 2}px;
  width: {iw}px; height: {ih}px; border-radius: {radius}px; {edge} }}
</style><h1><span>{html.escape(caption)}</span></h1><img src="{raw.as_uri()}">"""
    with tempfile.TemporaryDirectory() as tmp:
        source = pathlib.Path(tmp) / "frame.html"
        source.write_text(page)
        subprocess.run(
            [CHROME, "--headless", "--disable-gpu", "--hide-scrollbars",
             f"--window-size={width},{height}",
             "--force-device-scale-factor=1", "--allow-file-access-from-files",
             "--virtual-time-budget=5000", f"--screenshot={out}",
             source.as_uri()],
            check=True, capture_output=True,
        )


listing = (ROOT / "docs/store/listing.md").read_text()
captions = dict(re.findall(r"^\| `((?:phone|tablet)_\w+)` \| (.+?) \|$",
                           listing, re.M))
for raw in sorted((STORE / "raw").glob("*.png")):
    folder = STORE / raw.stem.split("_")[0]
    folder.mkdir(exist_ok=True)
    name = raw.stem.split("_", 1)[1]
    frame(raw, folder / f"{name}.png", captions[raw.stem])
    print(f"{folder.name}/{name}.png")
