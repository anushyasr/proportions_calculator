#!/usr/bin/env python3
"""Renders the PNGs from the SVG masters in assets/brand with headless Chrome.

Run from the repository root: python3 tool/render_brand.py
Set CHROME to use another Chrome or Chromium binary.
"""
import base64
import os
import pathlib
import re
import subprocess
import tempfile

CHROME = os.environ.get(
    "CHROME", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
)
ROOT = pathlib.Path(__file__).resolve().parent.parent
BRAND = ROOT / "assets/brand"
RES = ROOT / "android/app/src/main/res"


def chrome(*args):
    return subprocess.run(
        [CHROME, "--headless", "--disable-gpu", "--hide-scrollbars", *args],
        check=True, capture_output=True, text=True,
    ).stdout


def icon(out, size, shape):
    """icon.svg cropped to the visible 72 of 108, masked to [shape]."""
    svg = (BRAND / "icon.svg").read_text().replace(
        'viewBox="0 0 108 108"',
        f'viewBox="18 18 72 72" width="{size}" height="{size}"',
    )
    data = base64.b64encode(svg.encode()).decode()
    clip = {
        "square": "",
        "rounded": f"c.roundRect(0,0,{size},{size},{size}/6);c.clip();",
        "circle": f"c.arc({size}/2,{size}/2,{size}/2,0,2*Math.PI);c.clip();",
    }[shape]
    page = f"""<body><script>
const i = new Image();
i.onload = () => {{
  const e = document.createElement('canvas');
  e.width = e.height = {size};
  const c = e.getContext('2d');
  c.beginPath(); {clip}
  c.drawImage(i, 0, 0, {size}, {size});
  document.body.textContent = e.toDataURL();
}};
i.src = 'data:image/svg+xml;base64,{data}';
</script></body>"""
    with tempfile.TemporaryDirectory() as tmp:
        html = pathlib.Path(tmp) / "render.html"
        html.write_text(page)
        dom = chrome("--virtual-time-budget=5000", "--dump-dom", html.as_uri())
    png = re.search(r"data:image/png;base64,([A-Za-z0-9+/=]+)", dom)
    out.write_bytes(base64.b64decode(png.group(1)))


for density, size in (
    ("mdpi", 48), ("hdpi", 72), ("xhdpi", 96),
    ("xxhdpi", 144), ("xxxhdpi", 192),
):
    icon(RES / f"mipmap-{density}/ic_launcher.png", size, "rounded")
    icon(RES / f"mipmap-{density}/ic_launcher_round.png", size, "circle")
icon(BRAND / "play_icon_512.png", 512, "square")

# Opened as a document, so the SVG can load the bundled font.
chrome(
    "--window-size=1024,500", "--force-device-scale-factor=1",
    "--allow-file-access-from-files", "--virtual-time-budget=5000",
    f"--screenshot={BRAND / 'feature_graphic.png'}",
    (BRAND / "feature_graphic.svg").as_uri(),
)
