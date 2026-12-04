#!/usr/bin/env python3
"""Original straight-alpha RGBA palette interpolation atlas, no foreign artwork."""
import math
import struct
from pathlib import Path

SIZE = 1024
LEVELS = 16


def smooth(lo, hi, x):
    t = max(0.0, min(1.0, (x - lo) / (hi - lo)))
    return t * t * (3 - 2*t)


def palette(index, gold_rgb=(1., .91, .63), bronze_rgb=(.36, .25, .13), opacity=1.):
    # Index represents the summed weighted Gaussian density, not each giver.
    s = .12 + index / 32
    bronze = .50 * smooth(.12, .28, s) * (1 - smooth(.31, .54, s))
    gold = .52 * smooth(.28, .57, s)
    a = gold + bronze * (1 - gold)
    g, b = gold_rgb, bronze_rgb
    rgb = tuple((x * gold + y * bronze * (1 - gold)) / a for x, y in zip(g, b)) if a else b
    return bytes(round(255 * v) for v in (*rgb[::-1], a * opacity))


def pigment_palette(index):
    # P0565: same scalar distribution, subdued hatch-family gold and
    # a translucent bronze falloff. Preserve the original palette for audit.
    return palette(index, gold_rgb=(.86, .73, .48),
                   bronze_rgb=(.30, .21, .12), opacity=.72)


def build_asset(palette_fn=palette):
    # Four adjacent quantized scalar samples select an entire RGBA bilinear
    # patch. 2x2 inner texels and duplicate one-texel gutters. At UVs through
    # the inner texel centers adjacent patches have identical edge values.
    colors = [palette_fn(i) for i in range(LEVELS)]
    data = bytearray(SIZE * SIZE * 4)
    for code in range(LEVELS ** 4):
        a, b, c, d = ((code >> shift) & 15 for shift in (0, 4, 8, 12))
        x, y = (code % 256) * 4, (code // 256) * 4
        top = colors[a] * 2 + colors[b] * 2
        bot = colors[c] * 2 + colors[d] * 2
        for dy, row in enumerate((top, top, bot, bot)):
            offset = ((y + dy) * SIZE + x) * 4
            data[offset:offset+16] = row
    return struct.pack('<BBBHHBHHHHBB', 0, 0, 2, 0, 0, 0, 0, 0, SIZE, SIZE, 32, 0x28) + data


if __name__ == '__main__':
    target = Path(__file__).resolve().parents[1] / 'Logres/Media/Compass/minimap_quest_field.tga'
    target.write_bytes(build_asset())
    target.with_name("minimap_quest_field_pigment.tga").write_bytes(build_asset(pigment_palette))
