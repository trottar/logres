local root=assert(arg[1])
local events, calls, grouped, locked={},0,true,false
local secret=setmetatable({},{__tostring=function()error('secret formatted')end})
local L={DEVELOPMENT=true,VERSION='fixture'}
function L:RegisterEvent(e,f)events[e]=f end
function L:RegisterModule(_,m)return m end
function L:GetModule(n)if n=='ImmersionController' then return {GetRecoveryStatus=function()return {partyFrameSuppressionDesired=false}end}end end
function L:GetModuleSnapshot()return {}end
local env=setmetatable({issecretvalue=function(v)return rawequal(v,secret)end,LE_PARTY_CATEGORY_INSTANCE=2,IsInGroup=function(c)if c then return false end;return grouped end,IsInRaid=function()return false end,InCombatLockdown=function()return locked end,Screenshot=function()calls=calls+1 end},{__index=_G})
assert(loadfile(root..'/Logres/Dev/Panel.lua','t',env))(nil,L)
local function journal()return env.LogresDiagnosticsDB.journal end
local function latest()return journal().incidents[#journal().incidents]end
local function trace(action,id)for _,e in ipairs(journal().events)do if e.action==action and (not id or e.fields.incident==id)then return e end end end
for _,e in ipairs({'GROUP_ROSTER_UPDATE','PLAYER_DEAD','PLAYER_ALIVE','PLAYER_UNGHOST'})do events[e](e)end
assert(trace('context-observed').fields.grouped==true and trace('context-observed').fields.stockSuppressionDesired==false)
assert(trace('transition-observed').fields.reason=='PLAYER_DEAD')
grouped=secret;events.GROUP_ROSTER_UPDATE('GROUP_ROSTER_UPDATE');assert(journal().events[#journal().events].fields.grouped==nil);grouped=true
function L:GetModuleSnapshot()assert(trace('capture-enter'));return {}end
assert(L:CaptureBugIncident());local first=latest();assert(first.snapshotStatus=='assembled' and calls==1 and trace('capture-enter',first.id))
assert(not L:CaptureBugIncident());local second=latest();assert(second.id~=first.id and trace('screenshot-deferred',second.id) and calls==1)
events.SCREENSHOT_SUCCEEDED();assert(first.screenshot=='succeeded' and trace('screenshot-succeeded',first.id))
function L:GetModuleSnapshot()return setmetatable({},{__len=function()error('injected snapshot failure')end})end
assert(L:CaptureBugIncident());local partial=latest();assert(partial.snapshotStatus=='partial-error' and calls==2 and trace('snapshot-result',partial.id).fields.result=='partial-error')
events.SCREENSHOT_FAILED();assert(partial.screenshot=='failed' and trace('screenshot-failed',partial.id))
env.Screenshot=function()error('native call refused')end;assert(not L:CaptureBugIncident());assert(latest().screenshot=='call-failed' and trace('screenshot-call-failed',latest().id))
env.Screenshot=nil;assert(not L:CaptureBugIncident());assert(trace('screenshot-unavailable',latest().id))
print('P0611 actual Panel capture provenance, correlation, snapshot failure, group/death events and secret refusal PASS')
