#!/usr/bin/env python3
"""P0639: retain P0638 uniform packing, reduce every tile by exactly five percent."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text()
b=p.split('-- P0639: keep the accepted P0638 centres',1)[1].split('-- P0652: the sketch supersedes',1)[0]
for token in ('CONTROLLER_PREVIEW_REFINEMENT=.95','controllerLayoutUniformPlan(width,height,style,positions)',
              'g.w,g.h,g.size,g.gap,g.art=g.w*factor,g.h*factor,g.size*factor,g.gap*factor,g.art*factor',
              'tile.x,tile.y=tile.x*factor,tile.y*factor','centre.x,centre.y=centre.x*factor,centre.y*factor'):
    assert token in b,token
for token in ('g.x=', 'g.y=', 'g.dx=', 'g.dy=', 'g.keyboardW=', 'g.keyboardH=', 'SetScale(', 'SetPoint('):
    assert token not in b,token
f=(R/'tools/test_p0634_controller_hud_preview.lua').read_text()
for token in ('P0638 centres changed','P0639 exact 5% reduction','P0639 tile offset','P0639 label offset','rendered tile parity'):
    assert token in f,token
assert (R/'docs/memory/evidence/P0639_HUD_SIZE.md').is_file()
assert 'P0639' in (R/'docs/memory/CURRENT.md').read_text()
print('P0639 exact uniform size refinement contract PASS; client visual UNVERIFIED')
