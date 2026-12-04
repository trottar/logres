#!/usr/bin/env python3
"""Render the approved engraved-ink SVGs into a transparent chart atlas.
Authoring only: CairoSVG and Pillow. The shipped TGA needs no generator at runtime.
"""
from pathlib import Path
from io import BytesIO
import json
import cairosvg
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "docs/design/navigation/P0577_SERVICE_MARKER_SOURCE.json"
OUTPUT = ROOT / "Logres/Media/Compass/chart_service_markers.tga"

def render():
    spec = json.loads(SOURCE.read_text())
    atlas = Image.new("RGBA", (512, 512))
    for i, entry in enumerate(spec["entries"]):
        raw = Image.open(BytesIO(cairosvg.svg2png(bytestring=entry["svg"].encode(),
                         output_width=440, output_height=400))).convert("RGBA")
        glyph = raw.crop(raw.getbbox())
        glyph.thumbnail((98, 78), Image.Resampling.LANCZOS)
        x, y = (i % 4) * 128 + 14, (i // 4) * 128 + 24
        atlas.paste(glyph, (x + (100 - glyph.width) // 2, y + (80 - glyph.height) // 2))
    atlas.save(OUTPUT)

if __name__ == "__main__":
    render()
