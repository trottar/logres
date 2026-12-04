#!/usr/bin/env python3
"""P0577 exact approved art, transparent UV rectangles, passive fallback contract."""
from pathlib import Path
from hashlib import sha256
import json
import struct

R = Path(__file__).resolve().parents[1]
read = lambda p: (R / p).read_text()
source = (R / 'docs/design/navigation/P0577_SERVICE_MARKER_SOURCE.json').read_bytes()
assert sha256(source).hexdigest() == '0270227638ad75fcd8ea224cb899c81509b7aee8fdefa31c192157efa1d17c64'
spec = json.loads(source)
labels = ['A','B','Pv','I','M','Ct','Pt','R','St','F','G']
assert [entry['label'] for entry in spec['entries']] == labels
assert spec['atlas_size'] == 512 and spec['cell_size'] == 128 and spec['rect_size'] == [100,80]
raw = (R / 'Logres/Media/Compass/chart_service_markers.tga').read_bytes()
assert sha256(raw).hexdigest() == 'cf89e8587e5799cb7dfef8cc5d125a0452b72710cd3bc082fbfcbdd13a927c53'
ident, cmap, kind, _, _, _, x0, y0, w, h, depth, desc = struct.unpack('<BBBHHBHHHHBB', raw[:18])
assert (ident,cmap,kind,x0,y0,w,h,depth) == (0,0,2,0,0,512,512,32)
assert desc & 15 == 8 and not desc & 16
# Parse top-positive pixels independent of TGA storage origin; no Pillow needed.
def alpha(x,y):
    stored = y if desc & 32 else h-1-y
    return raw[18+(stored*w+x)*4+3]
theme = read('Logres/Media/Theme.lua')
assert 'theme.minimapServiceArt = {' in theme and 'chart_service_markers.tga' in theme
for i,label in enumerate(labels):
    x,y = i%4*128+14,i//4*128+24
    assert f'{label} = {{ {x}/512, {x+100}/512, {y}/512, {y+80}/512 }}' in theme
    assert all(alpha(a,y)==alpha(a,y+79)==0 for a in range(x,x+100))
    assert all(alpha(x,b)==alpha(x+99,b)==0 for b in range(y,y+80))
    assert sum(alpha(a,b)>128 for a in range(x,x+100) for b in range(y,y+80)) > 500
for y in range(h):
    for x in range(w):
        if alpha(x,y):
            assert (y//128)*4+x//128 < 11 and 14 < x%128 < 113 and 24 < y%128 < 103
v = read('Logres/Navigation/MinimapPreview.lua')
a = v.split('-- P0573: independent detail layer',1)[1]
for token in ('pin:SetSize(20,16)', 'pin:EnableMouse(false);pin:EnableMouseWheel(false)',
              'pin.art:SetTexture(policy.texture)', 'assert(ordinary(loaded) and loaded~=false)',
              'row.kind=="service" and policy and policy.coords[row.label]',
              'pin.bg:Hide();pin.label:Hide()', 'pin.bg:Show();pin.label:Show()',
              'if pin.art then pin.art:Hide() end', 'pin.artAvailable=false',
              'pin.leader:SetStartPoint("CENTER",self.root,row.ax,row.ay)',
              'if kind=="service" and not overlaps(used[1],ax,ay) then return end',
              'DETAIL_CAP, SERVICE_CAP, DETAIL_SAMPLE_TICKS=24,18,6'):
    assert token in a,token
for token in ('SetIconScale','SetTracking','SetUserWaypoint','C_Timer','OnUpdate','SetScript(','SetParent('):
    assert token not in a,token
assert 'detailArtCount' in read('Logres/Dev/Panel.lua') and 'detailArtFallbackCount' in read('Logres/Dev/Panel.lua')
assert 'P0577 all 11 approved UVs' in read('tools/test_p0544_live_minimap_quests.lua')
assert 'P0577_SERVICE_MARKER_ART.md' in read('docs/memory/CURRENT.md')
print('P0577 approved atlas pixels, UVs, transparency and fallback STATIC PASS; WoW UNVERIFIED')
