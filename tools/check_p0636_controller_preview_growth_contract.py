#!/usr/bin/env python3
"""P0636: bounded growth above the accepted controller preview, same anchors."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();b=p.split('-- P0634: inert controller action layout preview.',1)[1].split('-- End P0634 controller action layout preview.',1)[0]
for token in ('CONTROLLER_PREVIEW_GROWTH=1.15','controllerLayoutBasePlan(width,height,style,positions)', '2*(math.min(g.x,width-g.x)-3)/g.w-1','2*(math.min(g.y,height-g.y)-3)/g.h-1','distance-2-(a+b)/2','growth[i]=growth[i]*allowed;growth[j]=growth[j]*allowed','local factor=1+growth[i]','tile.x,tile.y=tile.x*factor,tile.y*factor','group:SetPoint("CENTER",item.anchor,"CENTER",0,0)','guide:SetSize(item.keyboardW,item.keyboardH)'):
    assert token in b,token
assert (R/'docs/memory/evidence/P0636_HUD_GROWTH.md').is_file()
assert 'P0636' in (R/'docs/memory/CURRENT.md').read_text()
print('P0636 bounded controller preview growth contract PASS; client visual UNVERIFIED')
