#!/usr/bin/env python3
"""P0578 expanded atlas pixels, supplemental role UVs and source contract."""
from pathlib import Path
from hashlib import sha256
import json
import struct

R = Path(__file__).resolve().parents[1]
source = (R / 'docs/design/navigation/P0578_SERVICE_MARKER_SOURCE.json').read_bytes()
assert sha256(source).hexdigest() == '1d088e263df552ab6c6395a560cee5b124e9feca122c16c56c832b5278b7c22c'
spec = json.loads(source)
labels = ['A','B','Pv','I','M','Ct','Pt','R','St','F','G','V','T','H','Tb','Pe','Ba','Rf','Tm']
assert [entry['label'] for entry in spec['entries']] == labels
assert spec['entries'][:11] == json.loads((R / 'docs/design/navigation/P0577_SERVICE_MARKER_SOURCE.json').read_text())['entries']
assert spec['atlas_size'] == [1024,512] and spec['cell_size'] == 128 and spec['rect_size'] == [100,80] and spec['glyph_max_size'] == [98,78]
raw = (R / 'Logres/Media/Compass/chart_service_markers.tga').read_bytes()
assert sha256(raw).hexdigest() == '4c53b8e03d5e366f61708e56e65e0d852b2d6b8819599953d6eea23ae0a4af39'
ident, cmap, kind, _, _, _, x0, y0, w, h, depth, desc = struct.unpack('<BBBHHBHHHHBB', raw[:18])
assert (ident,cmap,kind,x0,y0,w,h,depth) == (0,0,2,0,0,1024,512,32)
assert desc & 15 == 8 and not desc & 16

def alpha(x,y):
    stored = y if desc & 32 else h-1-y
    return raw[18+(stored*w+x)*4+3]

def rect(i):
    cols = 8
    x = (i % cols) * 128 + 14
    y = (i // cols) * 128 + 24
    return x, y

theme = (R / 'Logres/Media/Theme.lua').read_text()
for i, label in enumerate(labels):
    x, y = rect(i)
    assert f'{label} = {{ {x}/1024, {x+100}/1024, {y}/512, {y+80}/512 }}' in theme
    assert all(alpha(a,y)==alpha(a,y+79)==0 for a in range(x,x+100))
    assert all(alpha(x,b)==alpha(x+99,b)==0 for b in range(y,y+80))
    filled = sum(alpha(a,b)>128 for a in range(x,x+100) for b in range(y,y+80))
    assert filled > 350, (label, filled)
# Any non-transparent pixel must live inside one of the populated 19 UV rectangles.
boxes = []
for i in range(len(labels)):
    x, y = rect(i)
    boxes.append((x, x+100, y, y+80))
for y in range(h):
    for x in range(w):
        if alpha(x,y):
            assert any(x0 < x < x1-1 and y0 < y < y1-1 for x0,x1,y0,y1 in boxes)
readme = (R / 'Logres/Media/README.md').read_text()
assert 'P0578 expands that same family' in readme
assert 'P0578_SERVICE_MARKER_EXPANSION.md' in (R / 'docs/memory/CURRENT.md').read_text()
assert 'Compass\\\\chart_service_markers.tga' in theme
print('P0578 expanded service-marker atlas, UVs and transparency STATIC PASS; WoW UNVERIFIED')
