#!/usr/bin/env python3
"""Render expanded engraved-ink SVGs into a transparent chart atlas.
Authoring only: CairoSVG and Pillow. The shipped TGA needs no generator at runtime.
"""
from io import BytesIO
from pathlib import Path
import json
import cairosvg
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'docs/design/navigation/P0578_SERVICE_MARKER_SOURCE.json'
OUTPUT = ROOT / 'Logres/Media/Compass/chart_service_markers.tga'


def render():
    spec = json.loads(SOURCE.read_text())
    aw, ah = spec['atlas_size']
    cell = spec['cell_size']
    rect_w, rect_h = spec['rect_size']
    max_w, max_h = spec['glyph_max_size']
    cols = aw // cell
    atlas = Image.new('RGBA', (aw, ah))
    for i, entry in enumerate(spec['entries']):
        raw = Image.open(BytesIO(cairosvg.svg2png(bytestring=entry['svg'].encode(), output_width=440, output_height=400))).convert('RGBA')
        glyph = raw.crop(raw.getbbox())
        glyph.thumbnail((max_w, max_h), Image.Resampling.LANCZOS)
        x = (i % cols) * cell + 14
        y = (i // cols) * cell + 24
        atlas.paste(glyph, (x + (rect_w - glyph.width) // 2, y + (rect_h - glyph.height) // 2))
    atlas.save(OUTPUT)


if __name__ == '__main__':
    render()
