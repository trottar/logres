#!/usr/bin/env python3
"""P0635: scale-independent preview, exact owned anchors and pet radial."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();b=p.split('-- P0634: inert controller action layout preview.',1)[1].split('-- End P0634 controller action layout preview.',1)[0]
for token in ('CreateFrame("Frame",nil,UIParent)','self.frame:HookScript("OnHide",function() self:CloseControllerLayoutPreview() end)',
              'Logres.Layout.GetAnchor(CONTROLLER_LAYOUT_ANCHORS[recipe.key])','pet="classPet"','{key="pet",caption="Pet",shape="radial",alpha=.85}',
              'x=x*a/scale-left,y=top-y*a/scale','mapOrdinary(v) and type(v)=="number"','group:SetPoint("CENTER",item.anchor,"CENTER",item.dx,-item.dy)',
              'guide:SetPoint("CENTER",item.anchor,"CENTER",0,0)','{columns=5,rows=2}', 'local ring={{1,0},{2,0},{2,1},{1,2},{0,2},{0,1}}'):
    assert token in b,token
assert 'CreateFrame("Frame",nil,self.frame)' not in b
assert 'SetScale(' not in b and 'SetParent(' not in b
assert (R/'docs/memory/evidence/P0635_HUD_ANCHORS.md').is_file()
assert 'P0635' in (R/'docs/memory/CURRENT.md').read_text()
print('P0635 exact anchor and pet preview contract PASS; visual client UNVERIFIED')
