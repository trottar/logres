local root=arg[1] or "."
local f=assert(io.open(root.."/Logres/Actions/Context.lua"));local src=f:read("*a");f:close()
local guard=assert(src:match("(local function controllerOrdinary.-)function Logres:NativeControllerActionsReady"))
local body=assert(src:match("%-%- Begin P0648 independent blocked%-action observer%.(.-)%-%- End P0648 independent blocked%-action observer%."))
local secret=setmetatable({}, {__tostring=function() error("secret tostring") end,__len=function() error("secret length") end,__index=function() error("secret field") end})
local locked=false
local function setup(refuse)
    local handlers,trace={},{}
    local context={controllerPaletteLeased=84,controllerLegendToken={},secureRootDriverCount=6,combatEnteredEvents=0,combatLeftEvents=0}
    local hud={armed=false,shown=false,refreshes=0}
    local logres={NAME="Logres",ControllerHUDLive=hud,controllerKeyboardYielded=true}
    function logres:RegisterEvent(event,fn) if event==refuse then error("registration refused") end;handlers[event]=fn end
    function logres:TraceEvent(domain,event,row) assert(domain=="protected-action");trace[#trace+1]={event=event,row=row} end
    local env=setmetatable({Logres=logres,Context=context,issecretvalue=function(v) return rawequal(v,secret) end,
      InCombatLockdown=function() return locked end},{__index=_G})
    assert(load(guard..body,"P0648 actual source","t",env))()
    return logres.ControllerCombatAudit,handlers,trace,context,hud,logres
end
local a,h,t,c,hud,logres=setup()
assert(a:GetAudit().scope=="no-event" and a:GetAudit().events==0)
assert(a.blockedRegistered and a.forbiddenRegistered)
h.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED","Logres","UseAction")
local x=a:GetAudit();assert(x.events==1 and x.logresEvents==1 and x.operation=="UseAction" and x.operationKind=="string" and x.lockdown=="unlocked" and x.hudRefreshes==0 and x.scope=="last-logres")
assert(x.paletteLeased==84 and x.legendLeased and x.rootDrivers==6 and x.keyboardYielded)
-- Comparison stopped in combat: observer remains on the independent event bus.
locked=true;c.combatEnteredEvents=1;hud.reason="combat-comparison-withdrawn";hud.refreshes=612
h.ADDON_ACTION_FORBIDDEN("ADDON_ACTION_FORBIDDEN","Logres",secret)
x=a:GetAudit();assert(x.events==2 and x.logresEvents==2 and x.lockdown=="combat" and x.operation=="unavailable" and x.operationKind=="unclassified" and x.hudReason=="combat-comparison-withdrawn" and not x.hudArmed and x.stage=="outside-observed-path")
c.policyAuditStage="pet-opacity";h.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED","Logres",nil)
x=a:GetAudit();assert(x.operationKind=="nil" and x.stage=="policy-pet-opacity")
hud.stopAuditStage="callback-unregister";h.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED","Logres",function() end)
x=a:GetAudit();assert(x.operationKind=="function" and x.stage=="hud-stop-callback-unregister")
hud.stopAuditStage=nil;hud.refreshStage="paint";h.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED","Logres",string.rep("a",73))
x=a:GetAudit();assert(x.operationKind=="string-refused" and x.stage=="hud-refresh-paint")
h.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED","OtherAddon","OtherOperation")
h.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED",secret,secret)
x=a:GetAudit();assert(x.events==7 and x.logresEvents==5 and x.otherEvents==1 and x.unknownEvents==1 and x.scope=="last-logres" and x.operationKind=="string-refused" and #t==7)
assert(t[7].row.source=="unavailable")
-- snapshot is copied, not a mutable reference to the event row
x.operation="changed";assert(a:GetAudit().operation=="unavailable")
local b,bh=setup("ADDON_ACTION_FORBIDDEN");assert(b.blockedRegistered and not b.forbiddenRegistered and not bh.ADDON_ACTION_FORBIDDEN)
locked=secret;bh.ADDON_ACTION_BLOCKED("ADDON_ACTION_BLOCKED","OtherAddon","x");x=b:GetAudit();assert(x.lockdown=="unknown" and x.scope=="last-any" and x.logresEvents==0)
print("P0648 actual-source independent recorder PASS: registration, lifetime, ordinary/secret payloads, event delivery stages, attribution, copy")
