#!/usr/bin/env python3
"""Author the original Logres radial 3-sigma texture (no external artwork)."""
from math import exp, hypot
from pathlib import Path
from struct import pack

SIZE = 128
SIGMA = 45
CUTOFF = 3 * SIGMA


def build_asset():
    """Straight-alpha white BGRA TGA; runtime theme supplies the ink tint."""
    edge = exp(-4.5)
    pixels = bytearray()
    for y in range(SIZE):
        for x in range(SIZE):
            radius = hypot((2*(x+0.5)/SIZE-1)*CUTOFF,
                           (2*(y+0.5)/SIZE-1)*CUTOFF)
            value = max(0.0, (exp(-radius**2/(2*SIGMA**2))-edge)/(1-edge))
            alpha = round(255*value)
            pixels.extend((255, 255, 255, alpha))
    return pack('<BBBHHBHHHHBB', 0, 0, 2, 0, 0, 0, 0, 0,
                SIZE, SIZE, 32, 0x28) + pixels


if __name__ == '__main__':
    path = Path(__file__).resolve().parents[1] / 'Logres/Media/Compass/minimap_quest_region.tga'
    path.write_bytes(build_asset())
