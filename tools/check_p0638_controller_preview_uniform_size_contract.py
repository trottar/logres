#!/usr/bin/env python3
"""P0638: match every preview tile to the existing P0637 utility strip."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();b=p.split('-- P0634: inert controller action layout preview.',1)[1].split('-- End P0634 controller action layout preview.',1)[0]
for token in ('local reference=byKey.bar5.size*CONTROLLER_PREVIEW_GROWTH','local factor=reference/g.size','g.size=reference','uniform-size-no-local-fit:','tile:SetSize(item.size,item.size)','guide:SetPoint("CENTER",item.anchor,"CENTER",0,0)','group:SetPoint("CENTER",item.anchor,"CENTER",item.dx,-item.dy)'):
    assert token in b,token
assert 'growth[i]' not in b
f=(R/'tools/test_p0634_controller_hud_preview.lua').read_text()
assert 'every tile must match P0637 utility strip' in f and 'rendered tile parity' in f
assert (R/'docs/memory/evidence/P0638_HUD_UNIFORM_SIZE.md').is_file()
assert 'P0638' in (R/'docs/memory/CURRENT.md').read_text()
print('P0638 uniform preview tile size contract PASS; client visual UNVERIFIED')
