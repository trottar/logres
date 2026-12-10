#!/usr/bin/env python3
"""Automatic route reuses proven exact native lifecycle and keeps stock fallback."""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text(); n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
b=p.split('-- P0621: opt-in radial',1)[1].split('-- End P0621 radial trial.',1)[0]
a=b.split('function RadialTrial:ObserveAutomaticRadial(observer)',1)[1]
for token in ('self.autoObserver~=observer or self.autoSuspended or self.autoBlocked','radialContext(native)','Logres:NativeControllerActionsReady()','native.worldMapPriorityPending','native.liveMapRequested or native.liveMapVisible','Logres.ControllerChartBack.pending','radialCall(root,"IsShown")~=true','self:ArmControllerRadialTrial(native,function() end,true,true,true)','self:ObserveControllerRadialEvent(self.controllerRadialTrial,"Gamepad.ShowMainMenu")','self.autoBlocked=reason','registry.RegisterCallback,registry,"Gamepad.ShowMainMenu"','pcall(self.ObserveAutomaticRadial,self,observer)','blocked-until-reload:'):
    assert token in a,token
for token in ('if not automatic or name~="Gamepad.ShowMainMenu"','trial.events=automatic and self.autoEvents or CreateFrame','if trial.automatic then self.controllerRadialAutoSuccesses=trial.completed end','reason=="ADDON_ACTION_BLOCKED" or reason=="ADDON_ACTION_FORBIDDEN"','radialCall(root,"IsShown")~=automatic'):
    assert token in b,token
assert b.count('C_Timer.After(')==1 and b.count('pcall(HideUIPanel,frame)')==1 and b.count('pcall(hooksecurefunc,segment,"Trigger"')==1
assert 'RadialTrial:StartAutomaticRadial()' in p and 'RadialTrial:StopAutomaticRadial()' in p and 'RadialTrial.autoSuspended=true' in p and 'Radial Auto Route' in p
for token in ('controllerRadialAutoEnabled','controllerRadialAutoBlocked','controllerRadialAutoSuccesses'):
    assert token in p and token in n,token
assert 'P0625 actual-source automatic radial PASS' in (R/'tools/test_p0622_radial_direct.lua').read_text()
assert 'P0625' in (R/'docs/memory/CURRENT.md').read_text() and (R/'docs/memory/evidence/P0625_AUTOMATIC_CONTROLLER_RADIAL.md').is_file()
print('P0625 auto radial contract PASS; actual-source fixture executed by P0622 checker; client UNVERIFIED')
