#!/usr/bin/env python3
"""P0566 sparse merged-field material and preserved safety boundaries."""
from pathlib import Path
import runpy,struct
R=Path(__file__).resolve().parents[1]
gen=runpy.run_path(str(R/'tools/generate_minimap_quest_field.py'))
for name,expected in [('minimap_quest_field.tga',gen['build_asset']()),('minimap_quest_field_pigment.tga',gen['build_asset'](gen['pigment_palette'])),('minimap_quest_field_droplet.tga',gen['build_droplet_asset']())]:
    assert (R/'Logres/Media/Compass'/name).read_bytes()==expected,name
asset=gen['build_droplet_asset']();assert struct.unpack('<HHBB',asset[12:18])==(64,64,32,0x28)
a=asset[21::4];assert max(a)==255 and min(a)==0 and 500<sum(x>0 for x in a)<3200
s=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
# P0567 supersedes only the live material. P0566 original droplet and
# scalar/mesh/clipping/pooling provenance remain tested.
for token in ('function Regions:Diamonds(mesh)','tile.span-1','mesh.diamonds,mesh.perimeter=Regions:Diamonds(mesh)','pairs(mesh.diamonds)','Regions:ClipTile(tile,l,r,b,t)','renderPolicy="merged-gaussian-diamond-perimeter"','art:SetTexture(Logres.Theme.minimapQuestField.texture)'):
    assert token in s,token
assert 'minimap_quest_field_diamond.tga' in (R/'Logres/Media/Theme.lua').read_text()
assert 'diamond phase changed after recenter' in (R/'tools/test_p0544_live_minimap_quests.lua').read_text()
assert 'P0566 R0 REFUSED' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0566_MINIMAP_OPPORTUNITY_DROPLETS.md').is_file()
print('P0566 R1 deterministic gold seed material, merged field and geographic phase STATIC PASS; Forever UNVERIFIED')
