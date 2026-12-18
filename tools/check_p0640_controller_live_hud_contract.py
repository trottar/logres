#!/usr/bin/env python3
"""Approved shared controller geometry + live comparison; stock execution untouched."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
c=r('Logres/Actions/Context.lua');p=r('Logres/Dev/Panel.lua')
s=c.split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
for token in ('(build=="71427" or build=="71542") and interface==16001','Logres.controllerKeyboardYielded~=true', '"GamepadModeInGameCore"', '"GetCurrentPage"', '"GetActiveBar"', '"ACTIVE_ACTION_BAR_UPDATED_EVENT"', 'first=1,count=4','first=9,count=8','first=17,count=8','first=25,count=8', 'GetGamepadStorageSlotIndexFromPageAndPageUnitSlotID','IsValidGamepadActionStorageSlotIndex','slot-presence-unverified','slot-texture-unverified','slot-usability-unverified','controllerOrdinary(name)','PET_MODE_DEFENSIVEASSIST=5','PET_MODE_ASSIST=6','GetActionCooldownDuration','GetActionDisplayCount','native-targeting-or-override-layer','expectedBindings()','"native-binding-layout-unverified"','self:Stop(event)','self.modalOpen=true;self:Hide','Logres.MinimapLiveActive==true','Logres.ControllerHUDVisual.Paint','Logres.ControllerHUDVisual.ApplyPlan','self.armed=false;self:Hide','view:EnableMouse(false)','source.unit:RegisterCallback','UnregisterCallback','if not self.armed then return true end'):
    assert token in s,token
for token in ('SetBinding(', 'SetOverrideBinding','ClearOverrideBindings','SaveBindings','SetAttribute(', 'GetAttribute(', 'ActivateBindingGroup','DeactivateBindingGroup','SetCVar(', 'SetParent(', 'SetScale(', 'GamepadRadial:', 'EnableGamePadStick','RegisterActionUIButton','EnableActionRangeCheck','GetAlpha(', 'GetPoint(', 'SetScript("OnUpdate"','NewTicker','CastPetAction(', 'PickupAction(', 'PlaceAction(', 'PressActionButton(', 'HideUIPanel(', 'GetActionInfo('):
    assert token not in s,token
assert 'C_Timer' not in s and 'RunNextFrame' not in s
for token in ('local function controllerBuildGroups','local function controllerApplyPlan','local function controllerPaintModel','controllerBuildGroups(view,style)','controllerApplyPlan(view,plan,style)','controllerPaintModel(view,controllerFixture())','Logres.ControllerHUDVisual={Build=controllerBuildGroups,ApplyPlan=controllerApplyPlan,Paint=controllerPaintModel','tile.cooldown:SetCooldownFromDurationObject(row.duration,true)','Controller HUD Live','Controller HUD Fade','incident.snapshot.controllerHUDLive'):
    assert token in p,token
assert 'Logres.ControllerHUDLive:Stop("action-context-disabled")' in c
assert 'P0640' in r('docs/memory/CURRENT.md') and (R/'docs/memory/evidence/P0640_CONTROLLER_LIVE_HUD.md').is_file()
lua=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0640_controller_live_hud.lua'),str(R)],cwd=R,check=True)
print('P0640 live HUD comparison PASS; native controls retained; WoW runtime UNVERIFIED')
