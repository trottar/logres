#!/usr/bin/env python3
"""Actual item tooltip parity, native fade qualification, automatic HUD lifecycle."""
from pathlib import Path
import os,shutil,subprocess,tempfile
r=Path(__file__).resolve().parents[1]
d=(r/'Logres/Quest/Dialogue.lua').read_text();o=(r/'Logres/Quest/OfferStockSuppression.lua').read_text()
v=(r/'Logres/Quest/RewardVisual.lua').read_text();c=(r/'Logres/Actions/Context.lua').read_text()
assert 'stock:CheckSupportedOffer()==true' in d and 'stock.appliedEnabled==true' in d
gate=o.split('if not acceptShown or not declineShown then',1)[1].split('local acceptProtected',1)[0]
assert 'dialogue:QuestControllerMode()' in gate and 'acceptShown~=false or declineShown~=false' in gate
assert 'IsEnabled' not in gate and 'QuestGetAutoAccept' in o and 'QuestFlagsPVP' in o
assert 'nativeProgressFlag(nativeProgressFrame("QuestFrameCompleteButton"), "IsEnabled")' in d
assert 'view:InspectControllerTarget(slot)' in d and 'node.id=="complete" and self.completionControl.selectedChoiceIndex' in d
assert 'reward-info:' in d and 'inspect-only' in d
assert v.count('local function showRewardTooltip(button)')==1 and v.count('showRewardTooltip(button)')==3
for t in ('function Visual:ClearControllerInspection()','old.button==button and old.id==button.itemID and old.link==button.itemLink','Logres:HideOwnedTooltip(button)','self:ClearControllerInspection()'):
    assert t in v,t
assert 'function Logres:HideOwnedTooltip(button)' in c and 'call(GameTooltip,"IsOwned",button)==true' in c
assert 'pcall(token.spec.onFocus,chosen)' in c and 'pcall(token.spec.clearInspection)' in c
assert 'self:ScheduleControllerHUDStart(reason)' in c and 'hud:StartAutomatic()' in c and 'function HUD:Start(startReason)' in c
assert 'self:Stop("user-stopped")' in c and 'self.autoAttempted=true' in c
live=c.split('-- Begin P0640 live controller HUD adapter.',1)[1].split('-- End P0640 live controller HUD adapter.',1)[0]
assert 'C_Timer' not in live and 'NewTicker' not in live
engine=os.getenv('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert engine
# Directly exercise the production one-shot Context scheduler, incl. duplicate
# events, stale ticket, failed readiness, device reentry, explicit OFF.
fn=c.split('function Context:ScheduleControllerHUDStart(reason)',1)[1].split('\nfunction Context:ResolvePolicyName',1)[0]
fixture=r"""
local Context={controllerActionReason="native-controller-owned"}
local ready,enabled,immersion=true,true,true
local calls=0
local hud={StartAutomatic=function(self) calls=calls+1;self.armed=true end}
local Logres={ControllerHUDLive=hud,controllerKeyboardYielded=true}
function Logres:GetPreference(k)assert(k=="immersionEnabled");return immersion end
function Logres:NativeControllerActionsReady()return ready end
function Context:IsEnabled()return enabled end
local function controllerOrdinary(v)return true end
local timers={}
C_Timer={After=function(delay,fn)assert(delay==0);timers[#timers+1]=fn end}
local function field(owner,key)return owner[key] end
local function write(fn,...)return pcall(fn,...) end
"""
fixture+='function Logres:DeferControllerEvent(callback)'+c.split('function Logres:DeferControllerEvent(callback)',1)[1].split('\n-- A passive visual',1)[0]+'\n'
fixture+='function Context:ScheduleControllerHUDStart(reason)'+fn+r"""
Context:ScheduleControllerHUDStart("module-enable");Context:ScheduleControllerHUDStart("UPDATE_BINDINGS")
assert(#timers==1 and calls==0);timers[1]();assert(calls==1 and hud.armed)
timers[1]();assert(calls==1)
Context:ScheduleControllerHUDStart("UPDATE_BINDINGS");assert(#timers==1)
Context:ScheduleControllerHUDStart("PLAYER_ENTERING_WORLD");assert(#timers==2)
hud.armed=false;timers[2]();assert(calls==2)
hud.armed=false;hud.autoSuppressed=true;Context:ScheduleControllerHUDStart("PLAYER_ENTERING_WORLD");assert(#timers==2)
hud.autoSuppressed=false;Context:ScheduleControllerHUDStart("INPUT_DEVICE_INTERFACE_TRANSITION")
ready=false;timers[3]();assert(calls==2)
ready=true;Context:ScheduleControllerHUDStart("UPDATE_BINDINGS")
Logres.controllerKeyboardYielded=false;timers[4]();assert(calls==2)
Logres.controllerKeyboardYielded=true;Context:ScheduleControllerHUDStart("UPDATE_BINDINGS");timers[5]();assert(calls==3)
print("P0671 actual Context one-shot production HUD scheduler PASS")
"""
with tempfile.NamedTemporaryFile(mode='w',suffix='.lua') as f:
    f.write(fixture);f.flush();subprocess.run([engine,f.name],cwd=r,check=True)
assert 'GetFirstGamepadActionBarStorageSlotIndexForActiveStance' in live
assert 'HasBonusActionBar' in live and 'GamepadStanceBarOverride' in live
assert 'stanceID or api(GamepadActionBarBindingUtil' in live
assert 'stance and active==stance.bar' in live and 'slots==expectedSlots' in live
assert 'IsBarActivelyOverridingActionBar' in c and 'stock-stance-owner-unadmitted' in c
assert 'stanceCovered=stock.stanceCovered==true' in c
assert 'mainActionReplacement = pickTraceStatus' in (r/'Logres/Dev/Panel.lua').read_text()
for t in ('test_p0628_panel_focus.lua','test_p0513_incomplete_progress.lua','test_p0640_controller_live_hud.lua','test_p0657_crossbar.lua'):
    subprocess.run([engine,str(r/'tools'/t),str(r)],cwd=r,check=True)
print("P0671 shared controller tooltip/offer/HUD startup contract PASS; client UNVERIFIED")
