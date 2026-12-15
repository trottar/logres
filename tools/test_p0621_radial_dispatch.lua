-- Actual NativeAccess code with inert native event/dispatch stand-ins.
local root=arg[1] or "."
local L={}; local N
function L:RegisterModule(_,obj) N=obj;return obj end
function L:RegisterEvent() end
local immersion,combat,mode,core,build=true,false,true,true,(arg[2] or "71346")
local secret={}; function issecretvalue(v) return rawequal(v,secret) end
function GetBuildInfo() return "1.60.1",build,"",16001 end
function InCombatLockdown() return combat end
InputUtil={IsGamepadUIEnabled=function() return mode end}
function L:GetPreference() return immersion end
function L:NativeControllerActionsReady() return core end
local pref
function L:SubscribePreferences(f) pref=f;return function() pref=nil end end
local frame,failEvent
function CreateFrame()
    frame={events={},scripts={}}
    function frame:SetScript(k,v) self.scripts[k]=v end
    function frame:RegisterEvent(k) if failEvent==k then return false end;self.events[k]=true end
    function frame:UnregisterAllEvents() self.events={} end
    return frame
end
UIParent={};QuestLogMicroButton={}
local page={buttons={[5]="map"}}
GamepadRadial={mainMenuPages={[2]=page},currentPage=page,currentMainMenuPageIndex=2}
local R=GamepadRadial;local S={handler={button=QuestLogMicroButton}};R.Segment5=S
function R:GetParent() return UIParent end
function S:GetParent() return R end
function S:GetID() return 5 end
function R:IsProtected() return self.protected or false end
function S:IsProtected() return self.protected or false end
function R:IsForbidden() return false end
function S:IsForbidden() return false end
local callbacks={}; local failRegistry
EventRegistry={}
function EventRegistry:RegisterCallback(k,f,o) if failRegistry==k then return false end;callbacks[k]={f,o} end
function EventRegistry:UnregisterCallback(k,o) if callbacks[k] and callbacks[k][2]==o then callbacks[k]=nil end end
local function event(k) local v=callbacks[k];if v then v[1]() end end
local posthook,count=nil,0
function hooksecurefunc(object,method,fn) assert(object==S and method=="Trigger");count=count+1;posthook=fn end
local teardown=false
function S:Trigger() N.worldMapPriorityOpen=true;event("WorldMapOnShow");if posthook then posthook(self) end;return true end
local queued={};local failTimer
C_Timer={After=function(delay,f) assert(delay==0);if failTimer then return false end;queued[#queued+1]=f end}
local source=assert(io.open(root.."/Logres/Dev/Panel.lua")):read("*a")
local a=assert(source:find("-- P0621: opt-in radial",1,true))
local b=assert(source:find("-- End P0621 radial trial.",a,true))
assert(load("local Logres=...\n"..source:sub(a,b-1),"P0621 actual source"))(L)
N={};local T=L.ControllerRadialTrial
function N:IsEnabled() return true end
function N:CanUsePreparedMap() return true end
local requests,refuse=0,false
function N:RequestLiveMinimap(want,source) assert(want and source=="command" and teardown and not self.worldMapPriorityOpen);requests=requests+1;if refuse then return false end;self.liveMapVisible=true;return true end
local function reset()
    T:StopControllerRadialTrial("reset")
    N.worldMapPriorityRegistered=true;N.worldMapPriorityOpen=false;N.worldMapResume=false
    N.liveMapRequested=false;N.liveMapVisible=false;N.liveMapPrepared=true;N.liveMapPreparedInvalid=false
    immersion,combat,mode,core,build=true,false,true,true,(arg[2] or "71346");R.currentMainMenuPageIndex=2;R.currentPage=page;S.handler={button=QuestLogMicroButton};R.protected=false;S.protected=false;failRegistry=nil;failEvent=nil;failTimer=nil;teardown=false;queued={};refuse=false
end
local lines={};local function emit(s) lines[#lines+1]=s end
local function arm() local ok,why=T:ArmControllerRadialTrial(N,emit);assert(ok,why);assert(T.controllerRadialTrial.stage=="armed") end
local function cancelled(reason) assert(not T.controllerRadialTrial and T.controllerRadialTrialReason==reason,T.controllerRadialTrialReason);assert(next(callbacks)==nil and not pref);assert(not frame or next(frame.events)==nil) end
local function dispatch() event("Gamepad.ShowMainMenu");assert(S:Trigger());event("Gamepad.HideMainMenu") end
local function close() N.worldMapPriorityOpen=false;event("WorldMapOnHide");teardown=true end
local function complete() dispatch();assert(T.controllerRadialTrial.stage=="awaiting-native-map-close");close();assert(T.controllerRadialTrial.stage=="native-close-deferred");assert(#queued==1);queued[1]() end
reset();S:Trigger();assert(requests==0 and count==0)
reset();arm();dispatch();assert(requests==0);close();assert(requests==0);queued[1]();assert(requests==1);cancelled("chart-open-requested");queued[1]();assert(requests==1)
reset();arm();event("Gamepad.ShowMainMenu");event("Gamepad.HideMainMenu");cancelled("sequence-refused")
reset();arm();R.currentMainMenuPageIndex=1;dispatch();cancelled("non-map-segment")
reset();arm();S.handler={button={}};dispatch();cancelled("non-map-segment")
reset();arm();event("WorldMapOnShow");cancelled("sequence-refused")
reset();arm();dispatch();event("Gamepad.ShowMainMenu");cancelled("sequence-refused")
reset();arm();dispatch();close();local stale=queued[1];reset();arm();stale();assert(T.controllerRadialTrial.stage=="armed" and requests==1)
for _,e in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_LOGOUT","PLAYER_ENTERING_WORLD","INPUT_DEVICE_INTERFACE_TRANSITION","GAME_PAD_DISCONNECTED"}) do reset();arm();frame.scripts.OnEvent(frame,e);cancelled(e) end
reset();arm();pref({immersionEnabled=false});cancelled("immersion-off")
reset();arm();combat=true;event("Gamepad.ShowMainMenu");cancelled("context-lost")
reset();arm();dispatch();close();core=false;queued[1]();cancelled("native-close-context-unverified")
reset();arm();dispatch();failTimer=true;close();cancelled("deferred-dispatch-unavailable")
reset();arm();refuse=true;complete();cancelled("chart-open-refused");assert(requests==2)
reset();failRegistry="WorldMapOnShow";assert(not T:ArmControllerRadialTrial(N,emit));cancelled("setup-failed")
reset();failEvent="PLAYER_LOGOUT";assert(not T:ArmControllerRadialTrial(N,emit));cancelled("setup-failed")
for _,case in ipairs({function() build="other" end,function() core=false end,function() mode=false end,function() combat=true end,function() immersion=false end,function() N.liveMapPrepared=false end,function() N.worldMapPriorityOpen=true end,function() R.protected=true end,function() S.protected=secret end}) do reset();case();assert(not T:ArmControllerRadialTrial(N,emit));assert(not T.controllerRadialTrial and next(callbacks)==nil) end
assert(count==1 and requests==2)
print("P0621 actual-source radial trial PASS: one hook, native close first, exact sequence, no unarmed dispatch, cancellation, stale callback, setup/context refusal")
