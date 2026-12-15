-- Actual-source automatic radial + Back + native chart request/priority.
-- Stand-ins model the exact-build native bag callbacks, focus and binding stack;
-- no assertion about in-client callback order or taint safety is implied.
local root=assert(arg[1])
local L,N,T,B={},{},nil,nil
local secret={};function issecretvalue(v) return rawequal(v,secret) end
local combat,mode,immersion,core,bags,focus,secretBag=false,true,true,true,0,0,false
local override,binds,clears=nil,0,0
local ownedDriver,button,backEvents
function InCombatLockdown() return combat end
function GetBuildInfo() return "1.60.1",(arg[2] or "71346"),nil,16001 end
function IsAnyBagOpen() if secretBag then return secret end;return bags>0 end
InputUtil={IsGamepadUIEnabled=function() return mode end}
GamepadSharedUtility={InputBindingManager={IsOnlyCoreBindingSetActive=function() return core end}}
GamepadMode={FrameControlsManager={GetShownFrameCount=function() return focus end}}
function L:GetPreference() return immersion end
function L:NativeControllerActionsReady() return mode end
function L:GetModule(name) assert(name=="NativeAccess");return N end
local pref
function L:SubscribePreferences(fn) pref=fn;return function() pref=nil end end
function L:TraceEvent() end
local function frame(parent)
    local f={shown=false,scripts={},registered={},attributes={}}
    function f:IsShown() return self.shown end
    function f:GetParent() return parent end
    function f:IsProtected() return false end
    function f:IsForbidden() return false end
    function f:SetAttribute(k,v) self.attributes[k]=v end
    function f:SetScript(k,v) self.scripts[k]=v end
    function f:RegisterEvent(k) self.registered[k]=true end
    function f:UnregisterAllEvents() self.registered={} end
    function f:EnableMouse(v) assert(v==false) end
    function f:RegisterForClicks(v) assert(v=="LeftButtonDown") end
    function f:HookScript(k,v) assert(k=="OnHide" and not self.onHide);self.onHide=v end
    return f
end
UIParent={};GAMEPAD_FACE_RIGHT="PAD2"
function CreateFrame(kind,name,parent,template)
    local f=frame(parent)
    if template then assert(template=="SecureHandlerStateTemplate");ownedDriver=f
    elseif kind=="Button" then assert(name=="LogresControllerChartBackButton");button=f;_G[name]=f
    elseif B and B.owner and not B.events then backEvents=f end
    return f
end
function RegisterStateDriver(f,state,condition) assert(f==ownedDriver and state=="logreschartback" and condition=="[combat] combat; rest") end
function SetOverrideBindingClick(f,priority,key,target,click)
    assert(f==ownedDriver and not combat and core and bags==0 and not secretBag and priority and key=="PAD2" and target=="LogresControllerChartBackButton" and click=="LeftButton")
    assert(not override);override=f;binds=binds+1
end
function ClearOverrideBindings(f) assert(f==ownedDriver and not combat);override=nil;clears=clears+1 end
local callbacks={};EventRegistry={}
function EventRegistry:RegisterCallback(event,fn,owner)
    local bucket=callbacks[event] or {};callbacks[event]=bucket;bucket[#bucket+1]={fn=fn,owner=owner}
end
function EventRegistry:UnregisterCallback(event,owner)
    local bucket=callbacks[event] or {};for i=#bucket,1,-1 do if bucket[i].owner==owner then table.remove(bucket,i) end end
    if #bucket==0 then callbacks[event]=nil end
end
local reverse=false
local function fire(event)
    local snapshot={};for _,entry in ipairs(callbacks[event] or {}) do snapshot[#snapshot+1]=entry end
    local start,finish,step=1,#snapshot,1;if reverse then start,finish,step=#snapshot,1,-1 end
    for i=start,finish,step do
        local entry=snapshot[i]
        for _,active in ipairs(callbacks[event] or {}) do if active==entry then entry.fn(entry.owner);break end end
    end
end
local queue={}
C_Timer={After=function(delay,f) assert(delay==0);queue[#queue+1]=f end}
local function flush()
    local q=queue;queue={};for _,fn in ipairs(q) do fn();fn() end -- stale replay must be inert
end
local function read(path) local f=assert(io.open(root.."/"..path));local s=f:read("*a");f:close();return s end
local function between(s,a,b) local i=assert(s:find(a,1,true));local j=assert(s:find(b,i+1,true));return s:sub(i,j-1) end
QuestLogMicroButton={};local page={buttons={[5]="map"}}
local R=frame(UIParent);GamepadRadial=R;R.currentMainMenuPageIndex=2;R.currentPage=page;R.mainMenuPages={[2]=page}
local S=frame(R);R.Segment5=S;S.handler={button=QuestLogMicroButton};function S:GetID() return 5 end
local W=frame(UIParent);WorldMapFrame=W
local hook
function hooksecurefunc(obj,method,fn) assert(obj==S and method=="Trigger" and not hook);hook=fn end
local panel=read("Logres/Dev/Panel.lua")
assert(load("local Logres=...\n"..between(panel,"-- P0621: opt-in radial","-- End P0621 radial trial.")))(L)
T=L.ControllerRadialTrial
local context=read("Logres/Actions/Context.lua")
assert(load("local _,Logres=...\n"..between(context,"-- Begin P0624 chart Back owner.","-- End P0624 chart Back owner.")))("Logres",L)
B=L.ControllerChartBack
local native=read("Logres/Immersion/NativeAccess.lua")
assert(load("local NativeAccess,Logres,mapUnlocked=...\n"..
    between(native,"function NativeAccess:RequestLiveMinimap(wanted, source)","function NativeAccess:ToggleLiveMinimap(source)")..
    between(native,"function NativeAccess:SuspendChartForWorldMap()","function NativeAccess:InstallWorldMapPriority()")))(N,L,function() return not combat end)
local shell=frame(UIParent);N.liveMapShell={root=shell};N.liveMapPrepared=true;N.worldMapPriorityRegistered=true
function N:IsEnabled() return true end
function N:CanUsePreparedMap() return self.liveMapPrepared and not self.liveMapPreparedInvalid end
function N:ControllerChartFactor() return 1 end
function N:RequestPreparedMap(want,source)
    assert(not combat and self:CanUsePreparedMap())
    self.liveMapRequested=want;self.liveMapVisible=want;self.liveMapClosePending=false;shell.shown=want
    if not want and shell.onHide then shell.onHide() end
    return true,want and "prepared-visible" or "prepared-hidden"
end
function S:Trigger()
    W.shown=true;N:OnWorldMapPriority(true);fire("WorldMapOnShow");hook(self);return true
end
function GetUIPanel(area) if W.shown and area=="left" then return W end end
function HideUIPanel(f) assert(f==W and W.shown and not R.shown and not combat);W.shown=false;N:OnWorldMapPriority(false);fire("WorldMapOnHide") end
local function showRadial() R.shown=true;fire("Gamepad.ShowMainMenu") end
local function hideRadial() R.shown=false;fire("Gamepad.HideMainMenu") end
local function map() showRadial();S:Trigger();hideRadial();flush() end
local function bagOpen()
    bags=bags+1;focus=focus+1;core=false;fire("ContainerFrame.OpenBag")
end
local function bagClose(otherFocus)
    assert(bags>0);bags=bags-1
    -- Callback can fire before the native focus manager removes the bag.
    fire("ContainerFrame.CloseBag");assert(not override)
    focus=otherFocus or bags;core=focus==0
end
local function pressBack()
    assert(button and override);button.scripts.OnClick(button,"LeftButton",true)
end
local function reset()
    T:StopControllerRadialTrial("superseded");T:StopAutomaticRadial();B:Release("reset")
    combat,mode,immersion,core,bags,focus,secretBag=false,true,true,true,0,0,false
    W.shown=false;R.shown=false;N.liveMapVisible=false;N.liveMapRequested=false;N.liveMapPrepared=true;N.liveMapPreparedInvalid=false
    N.worldMapPriorityOpen=false;N.worldMapPriorityPending=false;N.worldMapResume=false;N.liveMapClosePending=false;N.liveMapCombatStock=false
    T.autoBlocked=nil;T.autoSuspended=nil;T.controllerRadialAutoSuccesses=0;T.controllerRadialAutoCloses=0;T.bagBackRestores=0;T.bagBackReason=nil
    queue={};assert(T:StartAutomaticRadial());assert(not override)
end
for _,order in ipairs({false,true}) do
    reset();reverse=order;map();assert(override and B.lease and N.liveMapVisible)
    local initial=binds
    showRadial();assert(not override);bagOpen();hideRadial();flush()
    assert(not override and N.liveMapVisible and T.controllerRadialTrial.stage=="armed" and T.controllerRadialTrial.bagBackWait)
    assert(T.bagBackReason=="radial-yielded-to-bag" and not T.autoBlocked and binds==initial)
    bagClose();assert(#queue==1 and not override);fire("ContainerFrame.CloseBag");assert(#queue==1);flush()
    assert(override and B.lease and T.bagBackRestores==1 and T.bagBackReason=="bag-back-restored" and binds==initial+1)
    pressBack();assert(not override and not N.liveMapVisible and not T.controllerRadialTrial.chartBackRoot)
    -- Chart opened with a bag already open; Back must not steal native input.
    bagOpen();map();assert(N.liveMapVisible and not override and T.controllerRadialTrial.bagBackWait)
    bagClose();flush();assert(override and T.bagBackRestores==2);pressBack();assert(not N.liveMapVisible)
    -- Keyboard/native bag opening without radial show also yields the lease.
    map();bagOpen();assert(not override and T.controllerRadialTrial.bagBackWait);bagClose();flush();assert(override and T.bagBackRestores==3)
    map();assert(not N.liveMapVisible and not override and T.controllerRadialAutoCloses==1)
end
-- A partial close cannot steal Back; a later genuine final close can restore.
reset();map();bagOpen();bagOpen();bagClose();flush();assert(not override and T.bagBackReason=="bag-still-open" and T.controllerRadialTrial.bagBackWait)
bagClose();flush();assert(override and T.bagBackRestores==1)
-- Reopened bag invalidates an already queued close; new close is independent.
bagOpen();bagClose();bagOpen();flush();assert(not override and T.bagBackRestores==1);bagClose();flush();assert(override and T.bagBackRestores==2)
-- Explicit chart close with no active Back invalidates the recovery token.
bagOpen();bagClose();assert(N:RequestLiveMinimap(false,"close-button"));flush();assert(not override and not T.controllerRadialTrial.bagBackWait and not T.controllerRadialTrial.chartBackRoot)
-- No rebind when another native panel remains, even if native core is usable.
reset();map();bagOpen();bagClose(1);core=true;flush();assert(not override and T.bagBackReason=="bag-recovery-native-focus" and T.bagBackRestores==0 and #queue==0)
-- Bag closed while another modal is active and native core is usable:
-- even a radial cancellation cannot reacquire the Back binding.
reset();map();showRadial();bagOpen();hideRadial();flush();showRadial();bagClose(1);core=true;hideRadial();flush();assert(not override and T.bagBackRestores==0)
-- Unknown bag state and false core guard refuse; no retry or polling.
reset();map();bagOpen();bagClose();secretBag=true;flush();assert(not override and T.bagBackReason=="bag-state-unavailable" and #queue==0)
reset();map();bagOpen();bagClose();core=false;flush();assert(not override and T.bagBackReason=="bag-recovery-arm-refused" and #queue==0)
-- Cancellation or refusal invalidates pending work before the one-shot runs.
for _,cancel in ipairs({
    function() assert(T:ToggleAutomaticRadial()) end,
    function() combat=true;T.autoEvents.scripts.OnEvent(T.autoEvents,"PLAYER_REGEN_DISABLED") end,
    function() T.autoEvents.scripts.OnEvent(T.autoEvents,"ADDON_ACTION_BLOCKED") end,
    function() immersion=false;pref({immersionEnabled=false}) end,
    function() N:OnWorldMapPriority(true) end,
    function() shell.onHide() end,
}) do
    reset();map();bagOpen();bagClose();cancel();flush();assert(not override and T.bagBackRestores==0 and #queue==0)
end
reset();map();assert(override);assert(T:ToggleAutomaticRadial());assert(not override and not callbacks["ContainerFrame.CloseBag"])
print("P0627 actual-source bag Back PASS: native modal yield/return, both callback orders, chart opened with bag, native open, partial/reopen, stale closure, focus/core/secret refusal, close/OFF/combat/blocked/priority cancellation, toggle regression")
