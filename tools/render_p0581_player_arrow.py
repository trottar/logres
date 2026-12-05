#!/usr/bin/env python3
"""Authoring-only renderer for the original engraved chart arrow."""
from pathlib import Path
import io
import cairosvg
from PIL import Image
R=Path(__file__).resolve().parents[1]
svg=R/'docs/design/navigation/P0581_PLAYER_ARROW.svg'
image=Image.open(io.BytesIO(cairosvg.svg2png(bytestring=svg.read_bytes(),output_width=256,output_height=256))).convert('RGBA')
image=image.resize((64,64),Image.Resampling.LANCZOS)
# Guarantee all visible alpha stays within the 24-unit radial reservation.
for y in range(64):
    for x in range(64):
        if (x+.5-32)**2+(y+.5-32)**2>31**2:
            image.putpixel((x,y),(0,0,0,0))
image.save(R/'Logres/Media/Compass/chart_player_arrow.tga',compression=None)
