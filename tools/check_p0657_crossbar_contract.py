#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1];c=(R/'Logres/Actions/Context.lua').read_text()
p=c.split('-- Begin P0657 normal crossbar presentation owner.',1)[1].split('-- End P0657 normal crossbar presentation owner.',1)[0]
for t in ('BAR_KEYS','IsMouseClickEnabled','IsMouseMotionEnabled','IsProtected','setupCleanup','PLAYER_REGEN_ENABLED','restoreVisual','restoreMouse','EnableMouse', 'concealVisual','stock-mouse-or-geometry-unadmitted','SetAlpha', 'EnableMouse'):
    assert t in p,t
for t in ('SetBinding(', 'SetOverrideBinding(', 'SetParent(', ':Click(', ':Hide(', ':Show(', 'hooksecurefunc','C_Timer','SetCVar('):assert t not in p,t
assert 'function Crossbar:Release()' in p and 'and self.compare==true and slots==expectedSlots and self.glyphRequests>=32,nativeBuild,source.stance' in c and 'read(sourceGate)~=true' in p
assert 'COMBAT_RESTORE' not in p and 'RegisterStateDriver' not in p and 'if not unlocked() then return false end' in p
assert len([line for line in (R/'Logres/Logres.toc').read_text().splitlines() if line.endswith('.lua')])==99
assert 'P0657' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0657_crossbar.lua'),str(R)],cwd=R,check=True)
print('P0657/P0668 normal crossbar bounded OOC mouse ownership, retained combat alpha, actual-refusal restoration PASS; client UNVERIFIED')
