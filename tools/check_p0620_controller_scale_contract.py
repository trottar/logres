#!/usr/bin/env python3
"""Owned controller scale and reversible chart lease, native radial unchanged."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
l=(R/'Logres/Integration/Layout.lua').read_text();n=(R/'Logres/Immersion/NativeAccess.lua').read_text();o=(R/'Logres/Navigation/MinimapPreview.lua').read_text()
for t in ('CONTROLLER_UI_SCALE = 1.25','function Layout.ReconcileControllerScale','scaleRead(InCombatLockdown)~=false','scaleRead(frame.IsForbidden,frame)~=false','scaleTokens','player.interaction','offerActionRoot','worldEnemySecondaryPool','SetControllerScaleSuspended'):
 assert t in l,t
for t in ('lease.presentationScale=presentation','scale=scale*presentation','ControllerChartFactor','controller-scale-rebase','SetControllerPresentationScale(1)'):
 assert t in n,t
assert 'presentationScalePending' in o
assert 'Native radial — BLOCKED, not implemented' in (R/'docs/memory/evidence/P0620_CONTROLLER_SCALE.md').read_text()
for name in ('Logres/Integration/Layout.lua','Logres/Actions/Context.lua','Logres/Immersion/NativeAccess.lua'):
 s=(R/name).read_text();assert 'UIParent:SetScale' not in s and 'segmentOptions' not in s and 'GamepadRadial:' not in s
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
for f in ('test_p0620_controller_scale.lua','test_p0525_live_minimap.lua'):
 subprocess.run([lua,str(R/'tools'/f),str(R)],cwd=R,check=True)
print('P0620 controller owned scale contract PASS; native radial blocked; runtime UNVERIFIED')
