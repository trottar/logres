#!/usr/bin/env python3
"""Qualified automatic toggle must preserve manual and native priority contracts."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
b=p.split('-- P0621: opt-in radial',1)[1].split('-- End P0621 radial trial.',1)[0]
request=b.split('function RadialTrial:RequestControllerRadialDirectClose(trial)',1)[1].split('function RadialTrial:CompleteAutomaticRadialCancel(trial)',1)[0]
complete=b.split('function RadialTrial:CompleteControllerRadialTrial(trial)',1)[1].split('function RadialTrial:RequestControllerRadialDirectClose',1)[0]
for t in ('native.liveMapRequested==true and native.liveMapVisible==true','not native.liveMapClosePending and not native.liveMapCombatStock','trial.closeIntent=trial.automatic and automaticOpenChart(native) or false','trial.automatic and automaticOpenChart(native)','automatic and automaticOpenChart(native)','radial-cancel-chart-retained','trial.stage="radial-cancel-deferred"','self:CompleteAutomaticRadialCancel(trial)'):
    assert t in b,t
for t in ('trial.closeIntent and native.worldMapResume~=true','not trial.closeIntent and native.worldMapResume','local frame=directMapOwner(trial)','trial.automatic and trial.closeIntent','pcall(native.RequestLiveMinimap,native,false,"command")','native.worldMapResume~=false','trial.closeQueued=true','directMapOwner(trial)~=frame','pcall(HideUIPanel,frame)'):
    assert t in request,t
assert request.index('local frame=directMapOwner(trial)')<request.index('pcall(native.RequestLiveMinimap,native,false,"command")')<request.index('pcall(HideUIPanel,frame)')
assert complete.index('if trial.automatic and trial.closeIntent then')<complete.index('direct-chart-toggle-closed')<complete.index('pcall(native.RequestLiveMinimap,native,true,"command")')
assert 'controllerRadialAutoCloses' in p and 'controllerRadialAutoCloses' in n
assert 'native.worldMapResume=' not in b and 'native.liveMapRequested=' not in b.replace('native.liveMapRequested==','') and b.count('C_Timer.After(')==1
assert 'P0626 actual-source automatic toggle PASS' in (R/'tools/test_p0622_radial_direct.lua').read_text()
assert 'P0626' in (R/'docs/memory/CURRENT.md').read_text() and (R/'docs/memory/evidence/P0626_RADIAL_TOGGLE.md').is_file()
print('P0626 automatic toggle contract PASS; actual-source fixture executed by P0622 checker; client UNVERIFIED')
