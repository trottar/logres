#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1];c=(R/'Logres/Actions/Context.lua').read_text()
b=c.split("-- P0661: PageUnit's three normal modifier prompts",1)[1].split('function Crossbar:Begin()',1)[0]
assert 'MODIFIER_PROMPTS={"LeftIcon","RightIcon","CenteredIcons"}' in b
for t in ('IsMouseEnabled','IsMouseClickEnabled','IsMouseMotionEnabled','GetParent','SetAlpha','modifierWrite','unlocked()'):
    assert t in b,t
for t in ('SetBinding(',':EnableMouse(',':Hide(',':Show(','C_Timer','hooksecurefunc','LeftInputPrompt','RightInputPrompt'):assert t not in b,t
assert 'not wanted and self.armed and probe.controllerPetYielded==true' in c and 'native-pet-lease-retained' in c
assert 'P0661' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for f in ('test_p0657_crossbar.lua','test_p0640_controller_live_hud.lua'):
    subprocess.run([lua,str(R/'tools'/f),str(R)],cwd=R,check=True)
print('P0661 native pet session lease and standalone modifier prompts PASS; client UNVERIFIED')
