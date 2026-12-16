#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1];c=(R/'Logres/Actions/Context.lua').read_text()
p=c.split('-- Begin P0657 normal crossbar presentation owner.',1)[1].split('-- End P0657 normal crossbar presentation owner.',1)[0]
for t in ('BAR_KEYS','IsMouseClickEnabled','IsMouseMotionEnabled','IsProtected','COMBAT_RESTORE','[combat] combat; rest','f:EnableMouse(true)','stock-mouse-or-geometry-unadmitted','SetAlpha', 'EnableMouse'):
    assert t in p,t
for t in ('SetBinding(', 'SetOverrideBinding(', 'SetParent(', ':Click(', ':Hide(', ':Show(', 'hooksecurefunc','C_Timer','SetCVar('):assert t not in p,t
assert 'Logres.ControllerCrossbar:Release()' in c and 'and self.compare==true and slots==28 and self.glyphRequests>=32,nativeBuild' in c and 'read(sourceGate)~=true' in p
assert len([line for line in (R/'Logres/Logres.toc').read_text().splitlines() if line.endswith('.lua')])==99
assert 'P0657' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0657_crossbar.lua'),str(R)],cwd=R,check=True)
print('P0657 normal crossbar OOC concealment / combat stock fallback contract PASS; client UNVERIFIED')
