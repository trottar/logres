-- Exercise actual panel-owned P0621/P0622 implementation with native lifecycle stand-ins.
local root=arg[1] or "."
local L={};local N,T
local combat,mode,immersion,core=true,true,true,true
local secret={};function issecretvalue(v) return rawequal(v,secret) end
function GetBuildInfo() return "1.60.1",(arg[2] or "71346"),"",16001 end
function InCombatLockdown() return combat end
InputUtil={IsGamepadUIEnabled=function() return mode end}
function L:GetPreference() return immersion end
function L:NativeControllerActionsReady() return core end
local pref
function L:SubscribePreferences(f) pref=f;return function() pref=nil end end
local events
function CreateFrame()
    events={registered={},scripts={}}
    function events:SetScript(k,v) self.scripts[k]=v end
    function events:RegisterEvent(k) self.registered[k]=true end
    function events:UnregisterAllEvents() self.registered={} end
    return events
end
local callbacks={};EventRegistry={}
function EventRegistry:RegisterCallback(k,f,o) callbacks[k]={f,o} end
function EventRegistry:UnregisterCallback(k,o) if callbacks[k] and callbacks[k][2]==o then callbacks[k]=nil end end
local function event(k) local v=callbacks[k];if v then v[1]() end end
local function frame(parent)
    local f={shown=false,protected=false,forbidden=false}
    function f:IsShown() return self.shown end
    function f:GetParent() return parent end
    function f:IsProtected() return self.protected end
    function f:IsForbidden() return self.forbidden end
    return f
end
UIParent={};QuestLogMicroButton={};local page={buttons={[5]="map"}}
local R=frame(UIParent);GamepadRadial=R;R.currentMainMenuPageIndex=2;R.currentPage=page;R.mainMenuPages={[2]=page}
local S=frame(R);R.Segment5=S;S.handler={button=QuestLogMicroButton};function S:GetID() return 5 end
local W=frame(UIParent);WorldMapFrame=W
local hook,count
function hooksecurefunc(object,method,f) assert(object==S and method=="Trigger");hook=f;count=(count or 0)+1 end
function S:Trigger()
    W.shown=true;N.worldMapPriorityOpen=true;event("WorldMapOnShow")
    if hook then hook(self) end
    return true
end
local queue={};local timerFail=false
C_Timer={After=function(delay,f) assert(delay==0);if timerFail then return false end;queue[#queue+1]=f end}
local source=assert(io.open(root.."/Logres/Dev/Panel.lua")):read("*a")
local a=assert(source:find("-- P0621: opt-in radial",1,true));local b=assert(source:find("-- End P0621 radial trial.",a,true))
assert(load("local Logres=...\n"..source:sub(a,b-1),"P0622 actual source"))(L)
T=L.ControllerRadialTrial;N={}
local eligible,managed,teardown,closing,closeBehavior,chartFail,closeCount,chartCount
function N:IsEnabled() return true end
function N:CanUsePreparedMap() return eligible end
function N:RequestLiveMinimap(want,source)
    assert(want and source=="command" and not closing and teardown and W.shown==false and not N.worldMapPriorityOpen)
    chartCount=chartCount+1
    if chartFail then return false end
    self.liveMapVisible=true;return true
end
local function getPanel(area) if area=="left" and W.shown==true then return managed end end
local function hidePanel(f)
    assert(f==W and R.shown==false and not combat and mode and immersion and core and managed==W)
    closeCount=closeCount+1;closing=true
    if closeBehavior=="error" then closing=false;error("native failure") end
    if closeBehavior=="false" then closing=false;return false end
    if closeBehavior=="no-close" then closing=false;return end
    if closeBehavior=="blocked" or closeBehavior=="forbidden" then
        events.scripts.OnEvent(events,closeBehavior=="blocked" and "ADDON_ACTION_BLOCKED" or "ADDON_ACTION_FORBIDDEN",secret,secret)
        closing=false;return
    end
    W.shown=false;N.worldMapPriorityOpen=false
    if closeBehavior~="no-event" then event("WorldMapOnHide") end
    assert(chartCount==0) -- native OnHide is before ClearBindings; no chart request here.
    if closeBehavior=="post-close-error" then closing=false;error("native teardown failed") end
    if closeBehavior=="blocked-after-hide" then events.scripts.OnEvent(events,"ADDON_ACTION_BLOCKED",secret) end
    if closeBehavior=="priority" then N.worldMapPriorityPending=true end
    teardown=true;closing=false
end
local lines={};local function emit(s) lines[#lines+1]=s end
local function reset()
    T:StopControllerRadialTrial("reset")
    combat,mode,immersion,core=false,true,true,true;eligible=true;managed=W;teardown=false;closing=false;closeBehavior="normal";chartFail=false;closeCount=0;chartCount=0
    HideUIPanel=hidePanel;GetUIPanel=getPanel;WorldMapFrame=W
    R.shown=false;W.shown=false;W.protected=false;W.forbidden=false;W.editModeManuallyShown=nil;R.currentMainMenuPageIndex=2;R.currentPage=page;S.handler={button=QuestLogMicroButton}
    N.worldMapPriorityRegistered=true;N.worldMapPriorityOpen=false;N.worldMapPriorityPending=false;N.worldMapResume=false;N.liveMapVisible=false;N.liveMapRequested=false;N.liveMapPrepared=true;N.liveMapPreparedInvalid=false
    queue={};timerFail=false;lines={}
end
local function arm() local ok,why=T:ArmControllerRadialTrial(N,emit,true);assert(ok,why);assert(T.controllerRadialTrial.stage=="armed");assert(events.registered.ADDON_ACTION_BLOCKED and events.registered.ADDON_ACTION_FORBIDDEN) end
local function finished(reason,closes,charts)
    assert(not T.controllerRadialTrial and T.controllerRadialTrialReason==reason,T.controllerRadialTrialReason)
    assert(closeCount==closes and chartCount==charts and next(callbacks)==nil and pref==nil and next(events.registered)==nil)
end
local function dispatch()
    R.shown=true;event("Gamepad.ShowMainMenu");assert(S:Trigger());R.shown=false;event("Gamepad.HideMainMenu")
end
local function deferred() assert(#queue==1);assert(closeCount==0 and chartCount==0);queue[1]() end
reset();dispatch();assert(closeCount==0 and chartCount==0 and #queue==0)
reset();arm();dispatch();assert(T.controllerRadialTrial.stage=="direct-close-deferred" and W.shown);deferred();finished("direct-chart-open-requested",1,1);assert(N.liveMapVisible);queue[1]();assert(chartCount==1)
for _,case in ipairs({{"error","direct-panel-close-failed"},{"false","direct-panel-close-failed"},{"no-close","direct-panel-close-unconfirmed"},{"no-event","direct-panel-close-unconfirmed"},{"post-close-error","direct-panel-close-failed"},{"blocked","ADDON_ACTION_BLOCKED"},{"forbidden","ADDON_ACTION_FORBIDDEN"},{"blocked-after-hide","ADDON_ACTION_BLOCKED"},{"priority","native-close-context-unverified"}}) do
    reset();arm();dispatch();closeBehavior=case[1];deferred();finished(case[2],1,0)
end
for _,case in ipairs({function() managed=nil end,function() managed=secret end,function() W.protected=true end,function() W.forbidden=true end,function() W.shown=secret end,function() W.editModeManuallyShown=true end,function() W.editModeManuallyShown=secret end,function() R.shown=true end,function() WorldMapFrame=secret end,function() HideUIPanel=nil end}) do
    reset();arm();dispatch();case();deferred();finished("direct-panel-owner-refused",0,0)
end
for _,case in ipairs({function() combat=true end,function() mode=false end,function() immersion=false end,function() core=false end,function() eligible=false end,function() N.worldMapResume=true end,function() N.worldMapPriorityPending=true end,function() N.liveMapRequested=true end}) do
    reset();arm();dispatch();case();deferred();finished("direct-close-context-unverified",0,0)
end
reset();arm();dispatch();chartFail=true;deferred();finished("chart-open-refused",1,1)
reset();arm();R.currentMainMenuPageIndex=1;dispatch();finished("non-map-segment",0,0)
reset();arm();R.shown=true;event("Gamepad.ShowMainMenu");R.shown=false;event("Gamepad.HideMainMenu");finished("sequence-refused",0,0)
reset();arm();event("WorldMapOnShow");finished("sequence-refused",0,0)
reset();arm();dispatch();W.shown=false;event("WorldMapOnHide");finished("sequence-refused",0,0);queue[1]();assert(closeCount==0 and chartCount==0)
reset();arm();dispatch();events.scripts.OnEvent(events,"PLAYER_REGEN_DISABLED");finished("PLAYER_REGEN_DISABLED",0,0);queue[1]();assert(closeCount==0)
reset();arm();dispatch();local stale=queue[1];reset();arm();stale();assert(T.controllerRadialTrial.stage=="armed" and closeCount==0)
reset();arm();timerFail=true;dispatch();finished("deferred-dispatch-unavailable",0,0)
reset();HideUIPanel=nil;assert(not T:ArmControllerRadialTrial(N,emit,true));assert(T.controllerRadialTrialReason=="direct-panel-api-unavailable")
reset();GetUIPanel=nil;assert(not T:ArmControllerRadialTrial(N,emit,true));assert(T.controllerRadialTrialReason=="direct-panel-api-unavailable")
assert(count==1)
print("P0622 actual-source direct radial trial PASS: one native close, synchronous teardown, one chart request, exact provenance, owner/secret/context refusal, blocked/forbidden/error cancellation, stale callback")

-- P0623: retain the explicit session trial, not the previous selection.
local trace={}
function L:TraceEvent(domain,action,fields)
    assert(domain=="controller-radial")
    trace[#trace+1]={action=action,count=fields.result,reason=fields.reason}
end
local function armRepeat()
    local ok,why=T:ArmControllerRadialTrial(N,emit,true,true);assert(ok,why)
    assert(T.controllerRadialTrial.repeatDirect and T.controllerRadialRepeatSuccesses==0)
end
local function closeChart()
    N.liveMapVisible=false;N.liveMapRequested=false
    closeCount=0;chartCount=0;teardown=false;queue={}
end
reset();armRepeat();local owned=T.controllerRadialTrial;dispatch();local old=queue[1];deferred()
assert(T.controllerRadialTrial==owned and owned.stage=="armed" and owned.map==nil and T.controllerRadialRepeatSuccesses==1 and N.liveMapVisible)
assert(trace[#trace].action=="handoff" and trace[#trace].count==1)
closeChart();dispatch();old();assert(closeCount==0 and chartCount==0);deferred()
assert(T.controllerRadialTrial==owned and T.controllerRadialRepeatSuccesses==2 and N.liveMapVisible)
closeChart();dispatch();deferred();assert(T.controllerRadialRepeatSuccesses==3 and N.liveMapVisible)
closeChart();T:StopControllerRadialTrial("repeat-user-stopped");assert(trace[#trace].action=="disarmed" and trace[#trace].count==3)
assert(T.controllerRadialRepeatSuccesses==3);finished("repeat-user-stopped",0,0);dispatch();assert(W.shown and #queue==0 and chartCount==0)
reset();armRepeat();dispatch();deferred();R.shown=true;event("Gamepad.ShowMainMenu");finished("repeat-closed-prepared-chart-required",1,1)
reset();armRepeat();dispatch();deferred();closeChart();dispatch();closeBehavior="blocked";deferred();finished("ADDON_ACTION_BLOCKED",1,0);assert(T.controllerRadialRepeatSuccesses==1)
reset();armRepeat();dispatch();deferred();closeChart();R.shown=true;event("Gamepad.ShowMainMenu");R.shown=false;event("Gamepad.HideMainMenu");finished("sequence-refused",0,0)
reset();armRepeat();dispatch();deferred();closeChart();events.scripts.OnEvent(events,"PLAYER_REGEN_DISABLED");finished("PLAYER_REGEN_DISABLED",0,0)
reset();armRepeat();dispatch();deferred();closeChart();event("WorldMapOnShow");finished("sequence-refused",0,0)
reset();armRepeat();dispatch();local pending=queue[1];T:StopControllerRadialTrial("repeat-user-stopped");pending();finished("repeat-user-stopped",0,0)
reset();armRepeat();dispatch();local nativeRequest=N.RequestLiveMinimap;N.RequestLiveMinimap=function(self,...)
    local result=nativeRequest(self,...);events.scripts.OnEvent(events,"ADDON_ACTION_FORBIDDEN",secret);return result
end;deferred();finished("ADDON_ACTION_FORBIDDEN",1,1);assert(T.controllerRadialRepeatSuccesses==0);N.RequestLiveMinimap=nativeRequest
reset();arm();dispatch();deferred();finished("direct-chart-open-requested",1,1)
assert(count==1)
print("P0623 actual-source repeat radial trial PASS: three handoffs, stale callback, explicit stop, native fallback, unrelated sequence, combat/blocked cancellation, one-shot regression")

-- P0625: one persistent ShowMainMenu observer, no manual arm, same handoff.
function L:GetModule(name) assert(name=="NativeAccess");return N end
local function autoReset()
    T:StopAutomaticRadial();reset();T.autoBlocked=nil;T.autoSuspended=nil
    T.controllerRadialAutoSuccesses=0
    assert(T:StartAutomaticRadial())
end
local function autoOpen()
    dispatch();assert(T.controllerRadialTrial and T.controllerRadialTrial.automatic)
    deferred();assert(N.liveMapVisible and T.controllerRadialTrial.stage=="armed")
end
autoReset();local observer=T.autoObserver;assert(T:StartAutomaticRadial() and observer==T.autoObserver)
autoOpen();assert(T.controllerRadialAutoSuccesses==1);local frameOwner=T.autoEvents
closeChart();autoOpen();assert(T.controllerRadialAutoSuccesses==2)
closeChart();events.scripts.OnEvent(events,"PLAYER_REGEN_DISABLED");combat=true
assert(not T.controllerRadialTrial and not T.autoBlocked)
dispatch();assert(W.shown and #queue==0);W.shown=false;N.worldMapPriorityOpen=false;combat=false
autoOpen();assert(T.controllerRadialAutoSuccesses==3 and T.autoEvents==frameOwner)
closeChart();R.shown=true;event("Gamepad.ShowMainMenu");R.shown=false;event("Gamepad.HideMainMenu")
assert(not T.controllerRadialTrial and not T.autoBlocked and #queue==0)
autoOpen();assert(T.controllerRadialAutoSuccesses==4)
closeChart();assert(T:ToggleAutomaticRadial());assert(T.autoSuspended and not T.controllerRadialTrial)
dispatch();assert(W.shown and #queue==0);W.shown=false;N.worldMapPriorityOpen=false
assert(T:ToggleAutomaticRadial());autoOpen();assert(T.controllerRadialAutoSuccesses==5)
closeChart();dispatch();closeBehavior="blocked";deferred();assert(T.autoBlocked=="ADDON_ACTION_BLOCKED" and not T.controllerRadialTrial)
assert(not T:ToggleAutomaticRadial());W.shown=false;N.worldMapPriorityOpen=false;closeChart();dispatch();assert(#queue==0 and not T.controllerRadialTrial)
for _,deny in ipairs({function() combat=true end,function() mode=false end,function() immersion=false end,function() core=false end,function() eligible=false end,function() N.worldMapPriorityPending=true end,function() N.liveMapRequested=true end,function() N.liveMapVisible=true end}) do
    autoReset();deny();R.shown=true;event("Gamepad.ShowMainMenu");assert(not T.controllerRadialTrial and #queue==0 and not T.autoBlocked);R.shown=false
end
autoReset();R.shown=true;event("Gamepad.ShowMainMenu");assert(T.controllerRadialTrial and T.controllerRadialTrial.automatic)
R.currentMainMenuPageIndex=1;S:Trigger();assert(not T.controllerRadialTrial and not T.autoBlocked and #queue==0);R.shown=false;W.shown=false;N.worldMapPriorityOpen=false
R.currentMainMenuPageIndex=2;autoOpen();assert(T.controllerRadialAutoSuccesses==1)
closeChart();T:StopControllerRadialTrial("superseded");T.autoSuspended=true
armRepeat();dispatch();deferred();assert(T.controllerRadialRepeatSuccesses==1 and T.controllerRadialAutoSuccesses==1)
T:StopControllerRadialTrial("repeat-user-stopped");T:StopAutomaticRadial();assert(next(callbacks)==nil and count==1)
print("P0625 actual-source automatic radial PASS: first opening, repeat, combat recovery, unrelated wedge/cancel, explicit stock fallback, failure circuit breaker, manual trial")

-- P0626: exercise the actual native priority/request functions with ordinary
-- prepared visibility stand-ins. Keep all historical one-shot and manual
-- repeat expectations above; only qualified automatic intent may toggle.
local nativeSource=assert(io.open(root.."/Logres/Immersion/NativeAccess.lua")):read("*a")
local function sourceBetween(first,last)
    local i=assert(nativeSource:find(first,1,true));local j=assert(nativeSource:find(last,i+1,true))
    return nativeSource:sub(i,j-1)
end
assert(load("local NativeAccess,Logres,mapUnlocked=...\n"..
    sourceBetween("function NativeAccess:RequestLiveMinimap(wanted, source)","function NativeAccess:ToggleLiveMinimap(source)")..
    sourceBetween("function NativeAccess:SuspendChartForWorldMap()","function NativeAccess:InstallWorldMapPriority()"),"P0626 actual native request/priority"))(N,L,function() return not combat end)
local back={requests=0,closes=0};L.ControllerChartBack=back
local modal=false;local opened=0;local suspended=0;local explicitCloses=0;local hideCalls=0;local reverseOrder=false
function back:ReleaseFor(native,reason) assert(native==N);self.lease=nil;return true end
function back:Arm(native,trial)
    assert(native==N and trial==T.controllerRadialTrial and trial.stage=="armed")
    if modal or not core or combat or self.pending or self.lease or not N.liveMapVisible or not N.liveMapRequested or N.worldMapPriorityOpen then return false end
    self.lease={native=native,trial=trial};self.requests=self.requests+1;return true
end
function N:ControllerChartFactor() return 1 end
function N:RequestPreparedMap(want,source)
    assert(self.liveMapPrepared and not self.liveMapPreparedInvalid)
    if want then
        if source=="command" then assert(not closing and teardown and not W.shown);opened=opened+1 end
    elseif source=="world-map-priority" then suspended=suspended+1 end
    self.liveMapRequested=want;self.liveMapVisible=want;self.liveMapClosePending=false
    return true,want and "prepared-visible" or "prepared-hidden"
end
local actualRequest=N.RequestLiveMinimap
function N:RequestLiveMinimap(want,source)
    if not want and source=="command" then
        assert(W.shown and not R.shown and self.worldMapPriorityOpen and self.worldMapResume and not self.liveMapVisible)
        explicitCloses=explicitCloses+1
    end
    return actualRequest(self,want,source)
end
function L:TraceEvent(domain,action,fields)
    trace[#trace+1]={domain=domain,action=action,count=fields.result,reason=fields.reason}
end
function S:Trigger()
    W.shown=true
    if reverseOrder then event("WorldMapOnShow");N:OnWorldMapPriority(true)
    else N:OnWorldMapPriority(true);event("WorldMapOnShow") end
    if hook then hook(self) end
    return true
end
local function actualHide(f)
    assert(f==W and not R.shown and not combat and mode and immersion and core and managed==W)
    hideCalls=hideCalls+1;closing=true
    if closeBehavior=="blocked" then T.autoEvents.scripts.OnEvent(T.autoEvents,"ADDON_ACTION_BLOCKED");closing=false;return end
    if closeBehavior=="no-close" then closing=false;return end
    W.shown=false
    if reverseOrder then event("WorldMapOnHide");N:OnWorldMapPriority(false)
    else N:OnWorldMapPriority(false);event("WorldMapOnHide") end
    teardown=true;closing=false
end
local function toggleReset()
    autoReset();back.lease=nil;back.pending=false;back.requests=0;modal=false;reverseOrder=false
    opened,suspended,explicitCloses,hideCalls=0,0,0,0;T.controllerRadialAutoCloses=0
    N.liveMapClosePending=false;N.liveMapCombatStock=false
    HideUIPanel=actualHide
end
local function showRadial(backFirst)
    R.shown=true
    if backFirst then back:ReleaseFor(N,"Gamepad.ShowMainMenu") end
    event("Gamepad.ShowMainMenu")
    if not backFirst then back:ReleaseFor(N,"Gamepad.ShowMainMenu") end
end
local function chooseMap(backFirst)
    showRadial(backFirst);assert(S:Trigger());R.shown=false;event("Gamepad.HideMainMenu")
end
local function runQueued()
    assert(#queue==1);local f=queue[1];queue={};f();f()
end
for _,reverse in ipairs({false,true}) do
    toggleReset();reverseOrder=reverse
    chooseMap(reverse);runQueued();assert(N.liveMapRequested and N.liveMapVisible and back.lease and opened==1)
    chooseMap(not reverse);assert(T.controllerRadialTrial.closeIntent and N.worldMapResume and not N.liveMapVisible and not back.lease)
    runQueued();assert(not N.liveMapVisible and not N.liveMapRequested and not N.worldMapResume and not W.shown and not back.lease)
    assert(opened==1 and suspended==1 and explicitCloses==1 and hideCalls==2 and T.controllerRadialAutoCloses==1 and T.controllerRadialAutoSuccesses==1)
    assert(T.controllerRadialTrialReason=="direct-chart-toggle-closed" and not T.autoBlocked)
    chooseMap(reverse);runQueued();assert(opened==2 and back.lease and N.liveMapVisible and T.controllerRadialAutoSuccesses==2)
    showRadial(reverse);assert(N.liveMapVisible and not back.lease);R.shown=false;event("Gamepad.HideMainMenu");runQueued()
    assert(N.liveMapVisible and back.lease and back.requests==3 and T.controllerRadialTrialReason=="radial-cancel-chart-retained" and hideCalls==3)
    -- unrelated native modal: no Back reacquisition; keep chart visible.
    showRadial(not reverse);modal=true;R.shown=false;event("Gamepad.HideMainMenu");runQueued()
    assert(N.liveMapVisible and not back.lease and not T.controllerRadialTrial and not T.autoBlocked)
    modal=false;chooseMap(reverse);runQueued();assert(not N.liveMapVisible and T.controllerRadialAutoCloses==2 and opened==2)
end
-- Invalid owner cannot consume the queued resume; stock remains usable.
toggleReset();chooseMap(true);runQueued();chooseMap(false);managed=nil;runQueued()
assert(W.shown and N.worldMapResume and explicitCloses==0 and T.autoBlocked=="direct-panel-owner-refused")
-- Combat or blocked action before the deferred close cancels without mutation.
toggleReset();chooseMap(true);runQueued();chooseMap(false);combat=true;T.autoEvents.scripts.OnEvent(T.autoEvents,"PLAYER_REGEN_DISABLED");runQueued()
assert(W.shown and N.worldMapResume and explicitCloses==0 and not T.autoBlocked)
toggleReset();chooseMap(true);runQueued();chooseMap(false);closeBehavior="blocked";runQueued()
assert(W.shown and not N.worldMapResume and not N.liveMapVisible and T.autoBlocked=="ADDON_ACTION_BLOCKED" and T.controllerRadialAutoCloses==0)
-- Explicit stock access never consumes a previously visible chart's resume.
toggleReset();chooseMap(true);runQueued();assert(T:ToggleAutomaticRadial());chooseMap(false)
assert(W.shown and N.worldMapResume and #queue==0 and explicitCloses==0);W.shown=false;N:OnWorldMapPriority(false);assert(N.liveMapVisible)
-- Incoherent requested/visible state still refuses eligibility without latching.
toggleReset();N.liveMapRequested=true;showRadial(true);assert(not T.controllerRadialTrial and not T.autoBlocked and #queue==0)
T:StopAutomaticRadial()
print("P0626 actual-source automatic toggle PASS: native priority resume consumed only after provenance, callback orders, close/reopen, cancel Back, modal refusal, owner/combat/blocked fallback, explicit stock access")

-- P0633: native EndSelection follows radial Hide, including synchronous
-- OnHide focus restoration. Only an already qualified automatic close ticket
-- is consumed early. The queued callback cannot cross a later selection.
local endHook, endHookCount, inRadialHide, nativeRadialRestored, failEndHook
local oldHook=hooksecurefunc
function R:EndSelection()
    assert(not inRadialHide and nativeRadialRestored)
    if endHook then endHook(self) end
end
function hooksecurefunc(object,method,f)
    if object==R and method=="EndSelection" then
        endHookCount=(endHookCount or 0)+1
        if failEndHook then return false end
        endHook=f;return
    end
    return oldHook(object,method,f)
end
local oldBuild=GetBuildInfo
function GetBuildInfo() return "1.60.1",(arg[2] or "71427"),"",16001 end
local function endReset()
    toggleReset();nativeRadialRestored=false;inRadialHide=false
end
local function sameDispatch(reverse, finish)
    showRadial(reverse);assert(S:Trigger())
    R.shown=false;inRadialHide=true;nativeRadialRestored=false
    event("Gamepad.HideMainMenu")
    assert(W.shown and T.controllerRadialTrial.stage=="direct-close-deferred")
    -- Native focus restoration is after the HideMainMenu callback.
    inRadialHide=false;nativeRadialRestored=true
    if finish~=false then R:EndSelection() end
end
endReset();local prior=T.sameDispatchSuccesses or 0
sameDispatch(false);assert(not W.shown and N.liveMapVisible and back.lease and opened==1 and hideCalls==1)
assert(T.sameDispatchSuccesses==prior+1 and endHookCount==1 and #queue==1)
local stale=table.remove(queue,1)
-- Complete a second selection before invoking the first fallback: it may
-- not consume the second generation or repeat the first mutation.
sameDispatch(true,false);assert(W.shown and T.controllerRadialTrial.closeIntent)
stale();assert(W.shown and hideCalls==1)
R:EndSelection();assert(not W.shown and not N.liveMapVisible and hideCalls==2 and T.sameDispatchSuccesses==prior+2)
runQueued();assert(hideCalls==2 and T.controllerRadialAutoCloses==1 and endHookCount==1)
sameDispatch(false);runQueued();assert(N.liveMapVisible and back.lease and opened==2 and hideCalls==3)
-- Unknown/incomplete post-teardown context leaves the existing fallback.
endReset();sameDispatch(true,false);core=false;R:EndSelection();assert(W.shown and hideCalls==0)
core=true;runQueued();assert(not W.shown and N.liveMapVisible and back.lease and hideCalls==1)
-- No posthook edge: old route remains functional.
endReset();sameDispatch(false,false);runQueued();assert(N.liveMapVisible and hideCalls==1)
-- Failed native close is not retried, even by the queued callback.
endReset();sameDispatch(false,false);closeBehavior="blocked";R:EndSelection();runQueued()
assert(W.shown and T.autoBlocked=="ADDON_ACTION_BLOCKED" and hideCalls==1 and not N.liveMapVisible)
-- Combat cancels the ticket, and an unrelated radial selection has no effect.
endReset();sameDispatch(false,false);combat=true;T.autoEvents.scripts.OnEvent(T.autoEvents,"PLAYER_REGEN_DISABLED")
R:EndSelection();runQueued();assert(W.shown and hideCalls==0 and not T.controllerRadialTrial)
endReset();showRadial(false);R.shown=false;event("Gamepad.HideMainMenu");nativeRadialRestored=true;R:EndSelection()
assert(not W.shown and hideCalls==0 and not N.liveMapVisible)
-- Restore stock policy on user toggle; the installed hook becomes inert.
endReset();assert(T:ToggleAutomaticRadial());chooseMap(false);nativeRadialRestored=true;R:EndSelection()
assert(W.shown and hideCalls==0 and not T.controllerRadialTrial)
T:StopAutomaticRadial()
-- Hook refusal on a fresh exact-build session does not block the deferred route.
T.radialEndHookOwner=nil;T.radialEndHookAttempted=nil;endHook=nil;failEndHook=true
endReset();sameDispatch(false,false);R:EndSelection();assert(W.shown and hideCalls==0)
runQueued();assert(N.liveMapVisible and hideCalls==1 and not T.autoBlocked)
T:StopAutomaticRadial();GetBuildInfo=oldBuild;hooksecurefunc=oldHook
print("P0633 actual-source same-dispatch radial PASS: post-Hide completion, exact automatic ticket, toggle/reopen, stale callback, deferred fallback, hook refusal, combat/blocked and stock")
