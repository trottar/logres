#!/usr/bin/env python3
"""Exact automatic chart bag interruption; only real close events can recover Back."""
from pathlib import Path
import os, shutil, subprocess
R=Path(__file__).resolve().parents[1]
p=(R/'Logres/Dev/Panel.lua').read_text();c=(R/'Logres/Actions/Context.lua').read_text();n=(R/'Logres/Immersion/NativeAccess.lua').read_text()
b=p.split('-- P0621: opt-in radial',1)[1].split('-- End P0621 radial trial.',1)[0]
back=c.split('-- Begin P0624 chart Back owner.',1)[1].split('-- End P0624 chart Back owner.',1)[0]
recovery=b.split('-- P0627: recovery',1)[1].split('function RadialTrial:CompleteControllerRadialTrial',1)[0]
for t in ('self.controllerRadialTrial==trial and trial.automatic==true','not self.autoSuspended and not self.autoBlocked','native.liveMapShell.root==trial.chartBackRoot','radialContext(native)','native.worldMapPriorityRegistered','not native.worldMapPriorityPending and not native.worldMapResume','automaticOpenChart(native) and native:CanUsePreparedMap()','trial.bagBackWait={root=trial.chartBackRoot}','event=="ContainerFrame.OpenBag"','event~="ContainerFrame.CloseBag" or not token or token.queued','self:QueueControllerRadialTrial(trial,token)','trial.bagBackWait~=token','radialRead(IsAnyBagOpen)','open~=false','token.root~=trial.chartBackRoot','trial.stage~="armed"','radialCall(root,"IsShown")~=false','radialCall(manager,"GetShownFrameCount")~=0','back.pending','if back.lease then','pcall(back.Arm,back,trial.native,trial)','bag-back-restored'):
    assert t in recovery,t
assert recovery.index('trial.bagBackWait=nil\n    if open~=false')<recovery.index('pcall(back.Arm,back,trial.native,trial)')
for t in ('BAG_BACK_EVENTS={"ContainerFrame.OpenBag","ContainerFrame.CloseBag"}','trial.bagBackWait=nil;trial.chartBackRoot=nil','trial.chartBackRoot=native.liveMapShell and native.liveMapShell.root','self:RememberAutomaticBagBack(trial,"chart-open-with-bag")','self:RememberAutomaticBagBack(trial,"radial-yielded-to-bag")','radial-cancel-chart-retained-bag','if bagToken then self:CompleteAutomaticBagBack(trial,bagToken);return end','registry:RegisterCallback(name,function() self:ObserveAutomaticBagEvent(trial,name) end,trial)','pcall(trial.registry.UnregisterCallback,trial.registry,event,trial)'):
    assert t in b,t
for t in ('if read(IsAnyBagOpen)~=false then return false end','GamepadMode.FrameControlsManager','read(method,manager)==0','trial.automatic and not automaticNativeClear()','radial:CancelAutomaticBagBack(native)','radial:CancelAutomaticBagBack(nil,root)'):
    assert t in back,t
assert b.count('C_Timer.After(')==1 and b.count('pcall(HideUIPanel,frame)')==1 and b.count('pcall(hooksecurefunc,segment,"Trigger"')==1
assert back.count('SetOverrideBindingClick')==1 and back.count('ClearOverrideBindings')==1
for t in ('BindToCoreBindingActive','AssumeCoreBindingsAreUsable','SetHandler(','SetScript("OnClick"','CloseAllBags(','CloseBag(','ToggleBackpack','OnUpdate','NewTicker','SetOverrideBinding'):
    assert t not in b,t
for t in ('controllerChartBackBagWaiting','controllerChartBackBagReason','controllerChartBackBagRestores'):
    assert t in p and t in n,t
assert 'P0627' in (R/'docs/memory/CURRENT.md').read_text() and (R/'docs/memory/evidence/P0627_BAG_BACK_RECOVERY.md').is_file()
lua=os.environ.get('LOGRES_LUA') or shutil.which('lua5.4') or shutil.which('lua');assert lua
subprocess.run([lua,str(R/'tools/test_p0627_bag_back.lua'),str(R)],cwd=R,check=True)
print('P0627 scoped automatic bag recovery contract PASS; actual-source lifecycle, client UNVERIFIED; native map flash OPEN/BLOCKED')
