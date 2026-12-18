#!/usr/bin/env python3
"""Use only a post-teardown native notification and the existing one-use close."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
b=p.split('-- P0621: opt-in radial',1)[1].split('-- End P0621 radial trial.',1)[0]
q=b.split('function RadialTrial:QueueControllerRadialTrial',1)[1].split('-- P0633:',1)[0]
for token in ('if trial.dispatchTicket~=deferred then return end','trial.dispatchTicket=nil','if not bagToken then trial.dispatchTicket=deferred end','consumed=true'):
    assert token in q,token
s=b.split('function RadialTrial:ObserveRadialEndSelection',1)[1].split('function RadialTrial:InstallRadialEndObservation',1)[0]
for token in ('not trial.automatic','not trial.direct','trial.stage~="direct-close-deferred"','current~=self.radialEndHookOwner','current~=trial.root','radialCall(root,"IsShown")~=false','radialContext(native)','Logres:NativeControllerActionsReady()','native.worldMapPriorityOpen~=true','native:CanUsePreparedMap()','directMapOwner(trial)','trial.dispatchTicket()','same-dispatch-complete'):
    assert token in s,token
h=b.split('function RadialTrial:InstallRadialEndObservation',1)[1].split('function RadialTrial:ObserveControllerRadialEvent',1)[0]
for token in ('self.radialEndHookAttempted','(b~="71427" and b~="71542")','i~=16001','pcall(hooksecurefunc,root,"EndSelection"','pcall(self.ObserveRadialEndSelection,self,current)','self.radialEndHookOwner=root'):
    assert token in h,token
assert b.count('pcall(hooksecurefunc,root,"EndSelection"')==1
assert b.count('pcall(HideUIPanel,frame)')==1 and b.count('C_Timer.After(')==1
for prohibited in ('SetHandler(','SetAlpha(','SetScale(','SetParent(','EnableGamePad','SetScript("OnClick"','ToggleQuestLog','ToggleWorldMap',':Hide(','OnUpdate','NewTicker','ActivateBindingGroup','DeactivateBindingGroup'):
    assert prohibited not in b,prohibited
assert 'if automatic then self:InstallRadialEndObservation(root) end' in b
assert 'controllerRadialSameDispatchSuccesses' in p and 'controllerRadialSameDispatchSuccesses' in n
assert 'P0633 actual-source same-dispatch radial PASS' in (R/'tools/test_p0622_radial_direct.lua').read_text()
assert (R/'docs/memory/evidence/P0633_RADIAL.md').is_file()
print('P0633 same-dispatch radial contract PASS; native paint and compiled-client safety UNVERIFIED')
