#!/usr/bin/env python3
"""Shared controller panel focus; live GossipFrame adapter, source revalidation and fail-open."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
r=lambda p:(R/p).read_text()
c=r('Logres/Actions/Context.lua').split('-- Begin P0628 shared panel focus owner.',1)[1].split('-- End P0628 shared panel focus owner.',1)[0]
l=r('Logres/Quest/NPCGossipPresentation.lua');v=r('Logres/UI/OptionList.lua');s=r('Logres/Quest/OptionSession.lua');p=r('Logres/Dev/Panel.lua')
for token in ('Logres.ControllerPanelFocus=Focus','active==token.spec.nativeRoot','field(manager,"isUIFocused")==true','call(manager,"GetShownFrameCount")==1','read(IsAnyBagOpen)~=false','call(GamepadRadial,"IsShown")==false','back.lease or back.pending','read(token.spec.buildReady)~=true','read(spec.buildReady)~=true','read(GetBindingAction,d[2],true)','if not bindingsOwned(self) then error("effective-binding") end','effective-binding-lost','UPDATE_BINDINGS','[combat] combat; rest','self:ClearBindings()','SetOverrideBindingClick,self.owner,true,d[2],d[3],"LeftButton"','ClearOverrideBindings,self.owner','button:EnableMouse(false)','self.token=nil','token.cancelled','self.token~=token','read(token.spec.ready)~=true','pcall(token.spec.fallback,reason)','stale-selection-refused','t.current.button~=button','pcall(fn)','Gamepad.ShowMainMenu','ContainerFrame.OpenBag','MenuProxy.OnShow','PLAYER_INTERACTION_MANAGER_FRAME_SHOW','PLAYER_REGEN_DISABLED','ADDON_ACTION_BLOCKED','focus-owner-already-active','Logres:DeferControllerEvent(function() self:Acquire(token) end)','return write(field(C_Timer,"After"),0,callback)'):
    assert token in c,token
assert c.count('SetOverrideBindingClick')==1 and c.count('ClearOverrideBindings')==1 and c.count('C_Timer')==1
for token in ('SetBinding(','SaveBindings(','ActivateBindingGroup','DeactivateBindingGroup','SetOverrideBinding(UIParent','ClearOverrideBindings(UIParent','EnableGamePadButton','EnableGamePadStick','SetScript("OnUpdate"','NewTicker','SmartNavigation:','GamepadRadial:','C_GossipInfo','AcceptQuest(','GetQuestReward('):
    assert token not in c,token
for token in ('ordinary(b) and (b=="71346" or b=="71427" or b=="71542")','buildReady=buildReady','session.model==model','session:Gate()','Logres.NPCGossipStockParking.IsParked()','state.interactionType==3','focus:Begin({kind="npc-gossip"','d.optionView:ControllerTargets()','d:SetPage(d.currentPage+1)','d:Goodbye()','endFocus("native-choice-handoff")','gossip-controller-focus-refused','gossip-input-interface-transition'):
    assert token in l,token
assert l.index('Logres.NPCGossipStockParking.RequestExit(reason or "gossip-closed")')<l.index('endFocus(reason or "gossip-closed")')
assert 'function Visual:ControllerTargets()' in v and 'slot.optionEnabled==true and slot.optionVisible==true and slot:IsShown()' in v and 'slot.optionIndex==index and self.onChoose' in v
assert 'return self:Choose(index)' in s and 'ControllerPanelFocus:RefreshFor(d.root)' in s
assert 'incident.snapshot.controllerPanelFocus' in p
assert 'P0628' in r('docs/memory/CURRENT.md') and 'L-096' in r('docs/memory/investigations/ISSUE_LEDGER.md')
assert (R/'docs/memory/evidence/P0628_NPC_CONTROLLER_FOCUS.md').is_file()
lua=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0628_panel_focus.lua'),str(R)],cwd=R,check=True)
print('P0628 shared owned panel focus contract PASS; exact native owner gate, gameplay/hardware/taint UNVERIFIED')
