#!/usr/bin/env python3
"""P0637: require full growth; move preview only, never shrink or move keyboard anchors."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();b=p.split('-- P0634: inert controller action layout preview.',1)[1].split('-- End P0634 controller action layout preview.',1)[0]
for token in ('CONTROLLER_PREVIEW_GROWTH=1.15','local factor=CONTROLLER_PREVIEW_GROWTH','full-growth-no-space:','full-growth-no-local-fit:','math.abs(x-ox)<=width*.08','math.abs(y-oy)<=height*.08','g.dx,g.dy=bestX-ox,bestY-oy','local cost=(x-ox)^2+(y-oy)^2','group:SetPoint("CENTER",item.anchor,"CENTER",item.dx,-item.dy)','guide:SetPoint("CENTER",item.anchor,"CENTER",0,0)'):
    assert token in b,token
assert 'growth[i]' not in b and 'local function fraction(' not in b
assert 'every group must grow exactly 15%' in (R/'tools/test_p0634_controller_hud_preview.lua').read_text()
assert (R/'docs/memory/evidence/P0637_HUD_FULL_GROWTH.md').is_file()
assert 'P0637' in (R/'docs/memory/CURRENT.md').read_text()
print('P0637 full preview growth and local offsets contract PASS; client visual UNVERIFIED')
