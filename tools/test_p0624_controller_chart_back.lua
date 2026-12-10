-- Actual-source fixture: mocks only WoW APIs and the established prepared chart.
local root=assert(arg[1]);local file=root.."/Logres/Actions/Context.lua"
local secret={};local locked=false;local onlyCore=true;local enabled=true;local pref=true;local version="71346";local mode=true
local override=nil;local failBind=false;local failClear=false;local cancelBind=false;local closeRefused=false
local creates=0;local binds=0;local clears=0;local callbacks={};local eventFrame;local ownerFrame;local buttonFrame
function issecretvalue(v) return v==secret end
function InCombatLockdown() return locked end
function GetBuildInfo() return "1.60.1",version,nil,16001 end
GAMEPAD_FACE_RIGHT="PAD2";UIParent={}
GamepadSharedUtility={InputBindingManager={IsOnlyCoreBindingSetActive=function() return onlyCore end}}
EventRegistry={}
function EventRegistry:RegisterCallback(event,fn,token) callbacks[event]={fn=fn,token=token} end
function EventRegistry:UnregisterCallback(event,token) if callbacks[event] and callbacks[event].token==token then callbacks[event]=nil end end
function CreateFrame(kind,name,parent,template)
    assert(parent==nil or parent==UIParent);creates=creates+1
    local f={attributes={},scripts={},registered={}}
    function f:SetAttribute(k,v) self.attributes[k]=v end
    function f:EnableMouse(v) assert(v==false);self.mouse=v end
    function f:RegisterForClicks(v) assert(v=="LeftButtonDown") end
    function f:SetScript(k,v) self.scripts[k]=v end
    function f:RegisterEvent(e) self.registered[e]=true end
    function f:UnregisterAllEvents() self.registered={} end
    if template then assert(template=="SecureHandlerStateTemplate");ownerFrame=f
    elseif kind=="Button" then assert(name=="LogresControllerChartBackButton");_G[name]=f;buttonFrame=f
    else eventFrame=f end
    return f
end
function RegisterStateDriver(f,state,condition)
    assert(f==ownerFrame and state=="logreschartback" and condition=="[combat] combat; rest")
end
function SetOverrideBindingClick(f,priority,key,target,click)
    assert(not locked and f==ownerFrame and priority and key=="PAD2" and target=="LogresControllerChartBackButton" and click=="LeftButton")
    binds=binds+1;override=f
    if cancelBind then eventFrame.scripts.OnEvent(eventFrame,"ADDON_ACTION_BLOCKED") end
    if failBind then error("blocked") end
end
function ClearOverrideBindings(f)
    assert(not locked and f==ownerFrame);clears=clears+1
    if failClear then error("clear failed") end
    override=nil
end
local shell={root={}};function shell.root:HookScript(event,fn) assert(event=="OnHide" and not self.onHide);self.onHide=fn end;local native={liveMapPrepared=true,liveMapVisible=true,liveMapRequested=true,liveMapShell=shell}
function native:IsEnabled() return enabled end
function native:CanUsePreparedMap() return true end
function native:RequestLiveMinimap(wanted,source)
    assert(wanted==false and source=="close-button" and not override and not locked)
    if closeRefused then return false end
    self.liveMapVisible=false;self.liveMapRequested=false;return true
end
local trial={repeatDirect=true,native=native,stage="armed"}
local L={ControllerRadialTrial={controllerRadialTrial=trial}}
function L:GetPreference() return pref end
function L:NativeControllerActionsReady() return mode end
function L.ControllerRadialTrial:IsChartBackContext(current) return current==trial and version=="71346" and not locked and mode end
local f=assert(io.open(file));local source=f:read("*a");f:close()
local block=assert(source:match("%-%- Begin P0624 chart Back owner%.(.-)%-%- End P0624 chart Back owner%."))
assert(load("local _, Logres = ...\n"..block))("Logres",L)
local b=L.ControllerChartBack
local function reopen() native.liveMapVisible=true;native.liveMapRequested=true end
local function press() buttonFrame.scripts.OnClick(buttonFrame,"LeftButton",true) end
local function event(name) eventFrame.scripts.OnEvent(eventFrame,name) end
-- Wrong context is rejected before constructing any frames or binding.
for _,f in ipairs({function() version="old" end,function() mode=false end,function() onlyCore=false end,function() pref=false end,function() locked=true end}) do
    f();assert(not b:Arm(native,trial) and creates==0 and not override)
    version="71346";mode=true;onlyCore=true;pref=true;locked=false
end
for i=1,3 do
    reopen();assert(b:Arm(native,trial) and override and b.requests==i and b.lease)
    press();assert(not override and not b.lease and not native.liveMapVisible and b.closes==i)
end
assert(creates==3 and binds==3 and clears==3)
-- Mouse close, independent shell hide and unrelated native UI cancel.
reopen();assert(b:Arm(native,trial));assert(b:ReleaseFor(native,"mouse-close") and not override)
reopen();assert(b:Arm(native,trial));shell.root.onHide();assert(not override and not b.lease)
for _,name in ipairs({"Gamepad.ShowMainMenu","WorldMapOnShow","UIParentPanelManager.ShowUIPanel","ContainerFrame.OpenBag","MenuProxy.OnShow"}) do
    reopen();assert(b:Arm(native,trial));local stale=callbacks[name].fn;stale();assert(not b.lease and not override)
    assert(b:Arm(native,trial));stale();assert(b.lease and override);assert(b:Release("test"))
end
for _,name in ipairs({"INPUT_DEVICE_INTERFACE_TRANSITION","GAME_PAD_DISCONNECTED","PLAYER_LOGOUT","PLAYER_ENTERING_WORLD","PLAYER_INTERACTION_MANAGER_FRAME_SHOW","ADDON_ACTION_FORBIDDEN"}) do
    reopen();assert(b:Arm(native,trial));event(name);assert(not b.lease and not override)
end
-- A refused close leaves existing mouse access and drops Back ownership.
reopen();assert(b:Arm(native,trial));closeRefused=true;press();assert(not override and native.liveMapVisible and b.reason=="back-close-refused");closeRefused=false
-- Core changes and stale button cannot dispatch.
reopen();assert(b:Arm(native,trial));onlyCore=false;press();assert(not override and native.liveMapVisible);onlyCore=true;press();assert(native.liveMapVisible)
-- Secure snippet executes in the restricted owner model, no insecure clear during combat.
reopen();assert(b:Arm(native,trial));locked=true
local secure={ClearBindings=function() override=nil end};local code=ownerFrame.attributes["_onstate-logreschartback"]
assert(load(code,"state","t",{self=secure,newstate="combat"}))();event("PLAYER_REGEN_DISABLED")
assert(not override and not b.lease and b.pending and not b:Arm(native,trial));press();assert(native.liveMapVisible)
locked=false;event("PLAYER_REGEN_ENABLED");assert(not b.pending and not override and not b.lease)
-- Binding attempt failure, synchronous cancellation and deferred cleanup.
failBind=true;assert(not b:Arm(native,trial) and not override and not b.lease);failBind=false
cancelBind=true;assert(not b:Arm(native,trial) and not override and not b.lease);cancelBind=false
assert(b:Arm(native,trial));failClear=true;assert(not b:Release("test") and b.pending and not b.lease);assert(not b:Arm(native,trial));failClear=false;event("PLAYER_REGEN_ENABLED");assert(not override and not b.pending)
print("P0624 actual-source chart Back PASS: repeat, mouse/shell/native release, stale, combat model, refusal, rollback")
