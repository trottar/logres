#!/usr/bin/env python3
"""Repeat dispatch is an explicit session-only extension of the proven one-shot path."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text(); n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
b=p.split('-- P0621: opt-in radial',1)[1].split('-- End P0621 radial trial.',1)[0]
for t in ('repeatDirect=direct==true and repeatDirect==true','trial.completed=trial.completed+1','self.controllerRadialRepeatSuccesses=trial.completed','trial.map=nil','trial.stage="armed"','repeatTrace(trial,"handoff","direct-chart-open-requested")','local consumed=false','if consumed or self.controllerRadialTrial~=trial then return end','consumed=true','repeat-closed-prepared-chart-required','root~=trial.root or segment~=trial.segment','repeatTrace(trial,"disarmed",reason)'):
    assert t in b,t
assert b.count('C_Timer.After(')==1 and b.count('pcall(HideUIPanel,frame)')==1 and b.count('pcall(hooksecurefunc,segment,"Trigger"')==1
assert b.index('consumed=true')<b.index('if trial.stage=="direct-close-deferred" then self:RequestControllerRadialDirectClose(trial)')
for t in ('controllerradialrepeat','Radial Repeat Trial','repeat-user-stopped','controllerRadialRepeatActive','controllerRadialRepeatSuccesses'):
    assert t in p,t
for t in ('controllerRadialRepeatActive','controllerRadialRepeatSuccesses'):
    assert t in n,t
assert 'P0623' in (R/'docs/memory/CURRENT.md').read_text()
assert (R/'docs/memory/evidence/P0623_RADIAL_REPEAT.md').is_file()
assert 'P0623 actual-source repeat radial trial PASS' in (R/'tools/test_p0622_radial_direct.lua').read_text()
# The unchanged P0622 checker executes the expanded actual-source fixture.
print('P0623 repeat radial contract PASS; client repeat, flash and permanent route UNVERIFIED')
