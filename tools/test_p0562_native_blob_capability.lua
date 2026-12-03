-- Actual NativeAccess capability probe, no native frame calls or mutation.
local root=assert(arg[1]);local module;local L={}
function L:RegisterModule(name,def)assert(name=="NativeAccess");module=def;return def end
function L:RegisterEvent() end
local secret=setmetatable({},{__index=function()error("secret indexed")end,__tostring=function()error("secret formatted")end})
local env={issecretvalue=function(v)return rawequal(v,secret)end};env._G=env;setmetatable(env,{__index=_G})
assert(loadfile(root.."/Logres/Immersion/NativeAccess.lua","t",env))(nil,L)
local function read()return module:ProbeQuestBlobCapability()end
assert(read().status=="api-unavailable")
local value,locked,secure,readonly="1",false,false,false
local called=0
env.C_CVar={GetCVarInfo=function(key)assert(key=="minimapShowQuestBlobs");return value,"1",false,false,locked,secure,readonly end,
 SetCVar=function()called=called+1;error("must not mutate")end}
local s=read();assert(s.status=="ordinary-candidate" and s.enabled and s.setterPresent)
value="0";s=read();assert(s.status=="ordinary-candidate" and s.enabled==false)
locked=true;assert(read().status=="not-writable");locked=false
secure=true;assert(read().status=="not-writable");secure=false
readonly=true;assert(read().status=="not-writable");readonly=false
secure=secret;assert(read().status=="flags-unverified");secure=false
value=secret;assert(read().status=="restricted")
value=nil;assert(read().status=="cvar-unavailable")
value="other";assert(read().status=="value-unverified")
env.C_CVar.GetCVarInfo=function()error("not registered")end;assert(read().status=="query-failed")
assert(called==0);print("P0562 read-only native blob CVar capability, unknown/locked/secure/secret refusal PASS")
