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
assert sha256(raw).hexdigest() == '4c53b8e03d5e366f61708e56e65e0d852b2d6b8819599953d6eea23ae0a4af39'
ident, cmap, kind, _, _, _, x0, y0, w, h, depth, desc = struct.unpack('<BBBHHBHHHHBB', raw[:18])
assert (ident,cmap,kind,x0,y0,w,h,depth) == (0,0,2,0,0,1024,512,32)
assert desc & 15 == 8 and not desc & 16
# Parse top-positive pixels independent of TGA storage origin; no Pillow needed.
def alpha(x,y):
    stored = y if desc & 32 else h-1-y
    return raw[18+(stored*w+x)*4+3]
theme = read('Logres/Media/Theme.lua')
assert 'theme.minimapServiceArt = {' in theme and 'chart_service_markers.tga' in theme
# P0578: moved original UV cells, exact P0577 RGBA cell bytes retained.
original_cell_hashes = {'A': '6c87a1d537afb8226b6b66efc43e6ca180d458af0e3b5011f502da55ef9748d8', 'B': '57278c89e5b993c3ed5ba1c7bdb00652fe4f7c4b4ed911d5b7c04abb22a51c79', 'Pv': '80cebdcfe5f70fb2b81d4f18732b7e447298b358b8bf04f29db7c1cbf38cf96b', 'I': 'b78c1c10178bdb63e3ff4db672388463c6d38ae97a0999ed158e5dbd56e5cc88', 'M': '7ad5b2a8cb2cd190bcf38ed090200f888163000426262c8273be18f394fff6a7', 'Ct': '05e742b5ebc16f12615343534192f05c157e8c56ee466da80dbc69cf23b37a30', 'Pt': '37a6f8bbedb3ae0f3c1552f7a4e8eb9882e2173d3fb85542b7583cd599033651', 'R': 'dcb769944b4f564dfa017a073872fb3fb7b17e08303f67b894b143c0801f9239', 'St': 'b7f0300cb85073fe06418d0761175222c55c5bbe06f2fe0d5b118d379303890a', 'F': 'f3575779acdcd52099a30f5c9a8fe23fae34fa482b91ca536b27004960420dba', 'G': '83738c5156b296a8ce9a104f1f434746060aab5030f9cf5b2a0cea237e4b597c'}
for i,label in enumerate(labels):
    x,y = i%8*128+14,i//8*128+24
    assert f'{label} = {{ {x}/1024, {x+100}/1024, {y}/512, {y+80}/512 }}' in theme
    assert all(alpha(a,y)==alpha(a,y+79)==0 for a in range(x,x+100))
    assert all(alpha(x,b)==alpha(x+99,b)==0 for b in range(y,y+80))
    cell = bytearray()
    for yy in range(y,y+80):
        stored = yy if desc & 32 else h-1-yy
        for xx in range(x,x+100):
            b,g,r,a = raw[18+(stored*w+xx)*4:22+(stored*w+xx)*4]
            cell.extend((r,g,b,a))
    assert sha256(cell).hexdigest() == original_cell_hashes[label], label
    assert sum(alpha(a,b)>128 for a in range(x,x+100) for b in range(y,y+80)) > 500
for y in range(h):
    for x in range(w):
        if alpha(x,y):
            assert (y//128)*8+x//128 < 19 and 14 < x%128 < 113 and 24 < y%128 < 103
v = read('Logres/Navigation/MinimapPreview.lua')
a = v.split('-- P0573: independent detail layer',1)[1]
for token in ('pin:SetSize(20,16)', 'pin:EnableMouse(false);pin:EnableMouseWheel(false)',
              'pin.art:SetTexture(policy.texture)', 'assert(ordinary(loaded) and loaded~=false)',
              'row.kind=="service" and policy and policy.coords[row.label]',
              'pin.bg:Hide();pin.label:Hide()', 'pin.bg:Show();pin.label:Show()',
              'if pin.art then pin.art:Hide() end', 'pin.artAvailable=false',
              'pin.leader:SetStartPoint("CENTER",self.root,row.ax,row.ay)',
              'if reservation.kind~="service" and overlaps(reservation,ax,ay) then return false end',
              'DETAIL_CAP, SERVICE_CAP, DETAIL_SAMPLE_TICKS=24,18,6'):
    assert token in a,token
for token in ('SetIconScale','SetTracking','SetUserWaypoint','C_Timer','OnUpdate','SetScript(','SetParent('):
    assert token not in a,token
assert 'detailArtCount' in read('Logres/Dev/Panel.lua') and 'detailArtFallbackCount' in read('Logres/Dev/Panel.lua')
assert 'P0578 all 19 service UVs' in read('tools/test_p0544_live_minimap_quests.lua')
assert 'P0577_SERVICE_MARKER_ART.md' in read('docs/memory/CURRENT.md')
print('P0577 approved atlas pixels, UVs, transparency and fallback STATIC PASS; WoW UNVERIFIED')
