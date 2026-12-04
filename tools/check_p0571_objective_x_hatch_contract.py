#!/usr/bin/env python3
"""P0571 preserves admitted historical geography and bounds physical lines."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
s=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
part=s.split('    -- P0571: separate, world-phased',1)[1].split('    function Overlay:GroupMarkers',1)[0]
for t in ('HATCH_CAP = 24,10,384','if count>=HATCH_CAP/2','origin.x%spacing','origin.y%spacing','spacing=spacing*1.5','p.focus and not prev.focus','q*math.min(rx,ry)/math.sqrt(2)','hw-math.abs(x),hh-math.abs(y)','for _,d in ipairs({1,-1})','line:SetStartPoint("CENTER",self.root,s.x1,s.y1)','line:SetEndPoint("CENTER",self.root,s.x2,s.y2)','self.territoryStrokes=#strokes','line:SetHitRectThickness(0)'):
    assert t in part,t
assert 'SetIconScale' not in part and 'SetTracking' not in part
assert 'P0571' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0571_OBJECTIVE_X_HATCH.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua') or shutil.which('texlua')
assert engine
subprocess.run([engine,str(R/'tools/test_p0544_live_minimap_quests.lua'),str(R)],cwd=R,check=True)
print('P0571 bounded cross-hatch STATIC PASS; client UNVERIFIED')
