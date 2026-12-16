#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1];l=(R/'Logres/Integration/Layout.lua').read_text();c=(R/'Logres/Actions/Context.lua').read_text()
b=l.split('-- Begin P0656 controller ally row alignment.',1)[1].split('-- End P0656 controller ally row alignment.',1)[0]
assert 'scaleRead(InCombatLockdown)~=false' in b and 'wanted=request.top+height/2' in b
assert 'H2_APPROVED_ANCHORS.allies.x/100' in b and 'anchor=anchors.allies' in b
for t in ('SetAttribute(', 'SetScale(', 'RegisterStateDriver(', 'SetParent(', 'C_Timer', 'hooksecurefunc'):
    assert t not in b,t
assert c.count('self:AlignAllies(plan)')==3 and 'self:AlignAllies(nil)' in c
assert 'P0656' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0656_ally_alignment.lua'),str(R)],cwd=R,check=True)
print('P0656 controller ally alignment contract PASS; client UNVERIFIED')
