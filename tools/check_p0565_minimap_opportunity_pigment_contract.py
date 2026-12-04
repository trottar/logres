#!/usr/bin/env python3
"""P0565 hatch-family pigment derivative and preserved field contracts."""
from pathlib import Path
import runpy,hashlib,struct
R=Path(__file__).resolve().parents[1]
gen=runpy.run_path(str(R/'tools/generate_minimap_quest_field.py'))
old=(R/'Logres/Media/Compass/minimap_quest_field.tga').read_bytes()
new=(R/'Logres/Media/Compass/minimap_quest_field_pigment.tga').read_bytes()
assert old==gen['build_asset']()
assert hashlib.sha256(old).hexdigest()=='9c8d44349986e41ac356c3af817cc3be368b4188ee1ce875be01a8e9b4dc9ff2'
assert new==gen['build_asset'](gen['pigment_palette']) and new!=old
assert new[:18]==old[:18] and len(new)==len(old)
a=[gen['palette'](i) for i in range(16)]
b=[gen['pigment_palette'](i) for i in range(16)]
assert b[0][3]==0
assert all(0<c[3]<d[3] for c,d in zip(b[1:],a[1:]))
assert b[-1][:3]==bytes(round(255*x) for x in (.48,.73,.86))
assert max(c[3] for c in b)*.65/255<.26
assert all(r>=g>=bl for bl,g,r,alpha in b)
for code in range(65536):
    i,j,k,l=((code>>shift)&15 for shift in (0,4,8,12))
    x,y=4*(code%256),4*(code//256)
    top,bot=b[i]*2+b[j]*2,b[k]*2+b[l]*2
    for n,row in enumerate((top,top,bot,bot)):
        off=18+4*((y+n)*1024+x)
        assert new[off:off+16]==row
s=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
assert 'local REGION_SIGMA = 28' in s and 'local FIELD_OPACITY = 0.65' in s
assert 'math.floor(15*(1-math.exp(-math.max(0,value-.10)))+0.5)' in s
assert 'line:SetColorTexture(0.86,0.73,0.48,s.focus and 0.72 or 0.42)' in s
# P0565 pigment is a preserved historical asset; P0566 supersedes its selection.
assert 'minimap_quest_field_droplet.tga' in (R/'Logres/Media/Theme.lua').read_text()
assert 'P0565' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0565_MINIMAP_OPPORTUNITY_PIGMENT.md').is_file()
print('P0565 deterministic pigment derivative, lower opacity, original atlas and geometry STATIC PASS; client UNVERIFIED')
