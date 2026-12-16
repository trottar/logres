#!/usr/bin/env python3
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1];c=(R/'Logres/Actions/Context.lua').read_text();p=(R/'Logres/HUD/PetActionExecutionProbe.lua').read_text()
b=c.split('-- P0658: six source-identified decorative shoulder regions.',1)[1].split('function Crossbar:Begin()',1)[0]
for t in ('LeftShoulderBackground','LeftShoulderIcon','LeftShoulderHighlight','RightShoulderBackground','RightShoulderIcon','RightShoulderHighlight','GetObjectType','GetParent','GetAlpha','SetAlpha','unlocked()'):
    assert t in b,t
for t in ('EnableMouse','SetBinding','SetAttribute','Click(','Hide(','Show(','C_Timer','hooksecurefunc'):
    assert t not in b,t
assert 'preferNativePet=true' in c and 'if not nativePetPreferred then self:ReconcilePetRadial(model,petCovered,locked,petReflow) end' in c
assert 'self:PetYield(true)' in c and p.index('pcall(trial.ReleaseControllerActionBar,trial)')<p.index('if self:HideProbe()~=true')
assert 'P0658' in (R/'docs/memory/CURRENT.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for f in ('test_p0657_crossbar.lua','test_p0640_controller_live_hud.lua'):
    subprocess.run([lua,str(R/'tools'/f),str(R)],cwd=R,check=True)
print('P0658 native pet preference stock-first and decorative shoulder suppression PASS; client UNVERIFIED')
