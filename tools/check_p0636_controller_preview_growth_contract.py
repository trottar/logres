#!/usr/bin/env python3
"""P0636: bounded growth above the accepted controller preview, same anchors."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();b=p.split('-- P0634: inert controller action layout preview.',1)[1].split('-- End P0634 controller action layout preview.',1)[0]
# P0637 supersedes the optional growth clamp, not the P0635 reference plan,
# proportional geometry, guide preservation, or no-native-mutation boundary.
for token in ('CONTROLLER_PREVIEW_GROWTH=1.15','controllerLayoutBasePlan(width,height,style,positions)', 'local factor=CONTROLLER_PREVIEW_GROWTH','tile.x,tile.y=tile.x*factor,tile.y*factor','group:SetPoint("CENTER",item.anchor,"CENTER",item.dx,-item.dy)','guide:SetSize(item.keyboardW,item.keyboardH)','guide:SetPoint("CENTER",item.anchor,"CENTER",0,0)'):
    assert token in b,token
assert (R/'docs/memory/evidence/P0636_HUD_GROWTH.md').is_file()
assert 'P0636' in (R/'docs/memory/CURRENT.md').read_text()
print('P0636 proportional controller preview growth contract (P0637 local offsets) PASS; client visual UNVERIFIED')
