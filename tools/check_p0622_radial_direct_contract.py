#!/usr/bin/env python3
"""One-shot registered native panel close; native radial and bindings remain owned."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text()
b=p.split('-- P0621: opt-in radial',1)[1].split('-- End P0621 radial trial.',1)[0]
owner=b.split('local function directMapOwner(trial)',1)[1].split('function RadialTrial:CompleteControllerRadialTrial',1)[0]
close=b.split('function RadialTrial:RequestControllerRadialDirectClose(trial)',1)[1].split('function RadialTrial:QueueControllerRadialTrial',1)[0]
for t in ('mapFrameSafe(frame)','mapOrdinary(WorldMapFrame)','frame~=WorldMapFrame','radialCall(frame,"IsShown")~=true','radialCall(trial.root,"IsShown")~=false','mapOrdinary(manual)','radialRead(GetUIPanel,area)==frame'):
    assert t in owner,t
for t in ('self.controllerRadialTrial~=trial','trial.stage~="direct-close-deferred"','radialContext(native)','Logres:NativeControllerActionsReady()','native.worldMapPriorityOpen~=true','native.worldMapPriorityPending','native.worldMapResume','native.liveMapVisible','native.liveMapRequested','native:CanUsePreparedMap()','local frame=directMapOwner(trial)','trial.stage="direct-close-in-flight"','pcall(HideUIPanel,frame)','trial.stage~="direct-close-observed"','radialCall(frame,"IsShown")~=false','self:CompleteControllerRadialTrial(trial)'):
    assert t in close,t
assert close.index('pcall(HideUIPanel,frame)')<close.index('trial.stage~="direct-close-observed"')<close.index('self:CompleteControllerRadialTrial(trial)')
assert b.count('pcall(HideUIPanel,frame)')==1 and b.count('C_Timer.After(')==1
for t in ('WorldMapOnHide" and trial.stage=="direct-close-in-flight" and trial.direct','trial.stage="direct-close-observed"','trial.stage="direct-close-deferred"','ADDON_ACTION_BLOCKED','ADDON_ACTION_FORBIDDEN','trial.direct and "direct-chart-open-requested"','direct=direct==true'):
    assert t in b,t
for t in ('segmentOptions','SetHandler(','SetScript("OnClick"','ToggleQuestLog','ToggleWorldMap','SetOverrideBinding','SetBinding','EnableGamePad','WorldMapFrame:','GamepadRadial:','SetText(','SetAtlas(','OnUpdate','NewTicker',':Hide(','HideUIPanel(','ClearBindings(','SetAttribute('):
    assert t not in b,t
assert 'Radial Direct Trial' in p and 'controllerradialdirect' in p
assert 'P0622' in (R/'docs/memory/CURRENT.md').read_text()
assert 'L-095' in (R/'docs/memory/investigations/ISSUE_LEDGER.md').read_text()
assert (R/'docs/memory/evidence/P0622_RADIAL_DIRECT.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0622_radial_direct.lua'),str(R)],cwd=R,check=True)
print('P0622 direct radial trial contract PASS; native closure runtime UNVERIFIED; permanent label/route pending')
