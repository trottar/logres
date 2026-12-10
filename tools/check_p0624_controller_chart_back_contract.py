#!/usr/bin/env python3
"""Owned Back lease; no native binding stack/handler or permanent binding mutation."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
s=r('Logres/Actions/Context.lua').split('-- Begin P0624 chart Back owner.',1)[1].split('-- End P0624 chart Back owner.',1)[0];p=r('Logres/Dev/Panel.lua');n=r('Logres/Immersion/NativeAccess.lua')
for t in ('trial.repeatDirect~=true','controllerRadialTrial~=trial','coreOnly()','native.liveMapPrepared~=true','native.liveMapVisible~=true','[combat] combat; rest','if newstate=="combat" then self:ClearBindings() end','write(SetOverrideBindingClick,self.owner,true,GAMEPAD_FACE_RIGHT,BUTTON,"LeftButton")','write(ClearOverrideBindings,self.owner)','button:EnableMouse(false)','lease.inFlight','lease.cancelled','self:Release("back-pressed")','native.RequestLiveMinimap,native,false,"close-button"','PLAYER_REGEN_ENABLED','ADDON_ACTION_BLOCKED','MenuProxy.OnShow','UIParentPanelManager.ShowUIPanel','INPUT_DEVICE_INTERFACE_TRANSITION'):
    assert t in s,t
assert s.count('SetOverrideBindingClick')==1 and s.count('ClearOverrideBindings')==1
for t in ('SetBinding(', 'SaveBindings(', 'ActivateBindingGroup','DeactivateBindingGroup','SetOverrideBinding(UIParent','ClearOverrideBindings(UIParent','EnableGamePad','GamepadRadial:','WorldMapFrame:', 'C_Timer', 'OnUpdate', 'SetCVar('):
    assert t not in s,t
assert s.index('self:Release("back-pressed")')<s.index('native.RequestLiveMinimap,native,false,"close-button"')
assert 'ControllerChartBack.Arm,Logres.ControllerChartBack,native,trial' in p and 'ControllerChartBack.ReleaseFor,Logres.ControllerChartBack,trial.native' in p
assert 'ControllerChartBack:ReleaseFor(self,"chart-close-requested")' in n and 'ControllerChartBack:ReleaseFor(self,"chart-lease-release")' in n
assert 'write(root.HookScript,root,"OnHide",function() self:ReleaseShell(root) end)' in s and 'self.hookedRoot=root' in s
assert 'Actions\\Context.lua' in r('Logres/Logres.toc') and len([x for x in r('Logres/Logres.toc').splitlines() if x.endswith('.lua')])==99
assert 'return self.controllerRadialTrial==trial and radialContext(trial.native)' in p and 'IsChartBackContext(trial)' in s
for t in ('controllerChartBackActive','controllerChartBackPending','controllerChartBackReason','controllerChartBackRequests','controllerChartBackCloses','controllerChartBackFailures'):
    assert t in p and t in n,t
assert 'P0624' in r('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0624_CONTROLLER_CHART_BACK.md').is_file()
engine=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
subprocess.run([engine,str(R/'tools/test_p0624_controller_chart_back.lua'),str(R)],cwd=R,check=True)
print('P0624 chart Back contract PASS; hardware dispatch, native priority and combat/taint UNVERIFIED')
