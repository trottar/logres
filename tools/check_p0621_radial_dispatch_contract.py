#!/usr/bin/env python3
"""Exact opt-in western radial observation, never native handler replacement."""
from pathlib import Path
import os,shutil,subprocess
R=Path(__file__).resolve().parents[1]
n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
p=(R/'Logres/Dev/Panel.lua').read_text()
b=p.split('-- P0621: opt-in radial',1)[1].split('-- End P0621 radial trial.',1)[0]
for t in ('(b=="71346" or b=="71427" or b=="71542")','mapFrameSafe(root)','mapFrameSafe(segment)','radialCall(segment,"GetID")~=5','currentMainMenuPageIndex','radialField(handler,"button")==button','"west-dispatched"','"awaiting-native-map-close"','"native-close-deferred"','pcall(hooksecurefunc,segment,"Trigger"','self.controllerRadialTrial~=trial','C_Timer.After(0,deferred)','pcall(native.RequestLiveMinimap,native,true,"command")','native.worldMapPriorityOpen','Logres:NativeControllerActionsReady()','UnregisterAllEvents','UnregisterCallback','trial.unsubscribe'):
 assert t in b,t
for t in ('SetScript("OnClick"','SetHandler(','segmentOptions','GamepadRadial:','ToggleQuestLog','ToggleWorldMap','SetOverrideBinding','EnableGamePad','SetBinding','WorldMapFrame:','SetText(','SetAtlas(','OnUpdate','NewTicker'):
 assert t not in b,t
# P0622 adds an opt-in public registered-panel closure after radial dismissal;
# all native handler writes, direct native Hide and input calls remain prohibited.
close=b.split('function RadialTrial:RequestControllerRadialDirectClose(trial)',1)[1].split('function RadialTrial:QueueControllerRadialTrial(trial)',1)[0]
assert close.count('pcall(HideUIPanel,frame)')==1 and b.count('pcall(HideUIPanel,frame)')==1
assert 'HideUIPanel(' not in b and ':Hide(' not in b
assert b.count('C_Timer.After(')==1 and p.count('C_Timer')==2 and 'C_Timer' not in n and n.count('hooksecurefunc')==2
assert 'Radial Map Trial' in p and 'controllerradialtrial' in p and 'panel-module-disabled' in p
assert 'L-095' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0621_radial_dispatch.lua'),str(R)],cwd=R,check=True)
print('P0621 opt-in radial dispatch contract PASS; one-step native replacement BLOCKED; client UNVERIFIED')
