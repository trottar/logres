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
# P0672: actual full Context event -> late native core -> keyboard handoff ->
# StartAutomatic, including source-modal refusal/return and generation cancel.
subprocess.run([engine,str(r/'tools/test_p0616_controller_action_handoff.lua'),str(r)],cwd=r,check=True)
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
