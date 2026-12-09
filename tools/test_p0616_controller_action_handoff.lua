-- Actual Context.lua, MainReplacement.lua, StockReplacement.lua ownership seams.
local root=assert(arg[1]);local mods={};local secret=setmetatable({}, {__index=function()error('secret indexed')end,__tostring=function()error('secret formatted')end})
local locked,mode,core,immersion=false,false,false,true
local L={};function L:RegisterModule(n,m)mods[n]=m;function m:IsEnabled()return true end;return m end
function L:GetModule(n)return assert(mods[n],n)end
function L:GetPreference(n)assert(n=='immersionEnabled');return immersion end
local log={};local restoredMain,restoredSides=false,false
local failHide=false
local function rootFrame(id,shown)
 return {shown=shown,Hide=function(self)assert(not locked,'insecure hide in combat');assert(restoredMain and restoredSides,'hide before native restoration');if failHide and id=='utility' then error('hide refused')end;self.shown=false;log[#log+1]='hide:'..id end,Show=function(self)assert(not locked,'insecure show in combat');self.shown=true;log[#log+1]='show:'..id end}
end
local function buttons(id)return {{activationFeedbackFrame=rootFrame(id..'-feedback',true)}}end
local function clear(o)o.bindingRoutingEnabled=false;o.bindingsApplied=false;o.pendingBindingRefresh=false end
local function route(o)o.bindingRoutingEnabled=true;o.bindingsApplied=true;o.pendingBindingRefresh=false end
local primary={cluster=rootFrame('primary',true),buttons=buttons('primary')};route(primary);mods.PrimaryActions=primary
local keys={'secondary','utility','bar4','bar5'}
local sides={clusters={},extraSourceVisibility={bar4=true,bar5=false}};mods.SecondaryUtilityActions=sides
for _,key in ipairs(keys)do local c={frame=rootFrame(key,key~='bar5'),buttons=buttons(key)};route(c);sides.clusters[key]=c end
function sides:RefreshExtraVisibility()assert(not L.controllerKeyboardYielded);return true end
local owner=setmetatable({}, {__index=function()error('native frame inspected')end,__newindex=function()error('native frame mutated')end})
local reads=0
local env=setmetatable({issecretvalue=function(v)return rawequal(v,secret)end,InCombatLockdown=function()return locked end,
 InputUtil={IsGamepadUIEnabled=function()reads=reads+1;return mode end},Enum={BindingContext={GamepadModeInGameCore=9}},
 C_KeyBindings={IsBindingContextActive=function(i)assert(i==9);return core end},GamepadMainActionBarFrame=owner}, {__index=_G});env._G=env
for _,p in ipairs({'Logres/Actions/MainReplacement.lua','Logres/Actions/StockReplacement.lua','Logres/Actions/Context.lua'})do assert(loadfile(root..'/'..p,'t',env))(nil,L)end
local c,main,stock=mods.ActionContext,mods.MainActionReplacement,mods.StockActionReplacement
local actualMainEngage,actualMainReconcile,actualStockEnable=main.Engage,main.Reconcile,stock.EnableReplacement
local failMain,failStock,manual=false,false,false
main.appliedEnabled=true;main.pending=false;main.sessionArmed=true
function main:Release()assert(not locked);log[#log+1]='restore-main';if failMain then return false end;restoredMain=true;self.appliedEnabled=false;self.pending=false;clear(primary);if manual then route(primary)end;return true end
function main:Engage()assert(primary.cluster.shown and not L.controllerKeyboardYielded,'reacquire hidden keyboard');log[#log+1]='engage-main';restoredMain=false;self.appliedEnabled=true;route(primary);return true end
function main:Reconcile(reason)return actualMainReconcile(self,reason)end
stock.appliedEnabled=true;stock.pending=false
function stock:DisableReplacement()assert(not locked);log[#log+1]='restore-sides';if failStock then return false end;restoredSides=true;self.appliedEnabled=false;self.pending=false;self.requestedEnabled=false;for _,k in ipairs(keys)do clear(sides.clusters[k])end;return true end
function stock:RequestEnabled(v)if not v then return self:DisableReplacement()end;assert(not L.controllerKeyboardYielded and primary.cluster.shown and sides.clusters.secondary.frame.shown);log[#log+1]='engage-sides';restoredSides=false;self.appliedEnabled=true;for _,k in ipairs(keys)do route(sides.clusters[k])end;return true end
mods.ImmersionController={IsEnabled=function()return true end}
local function run()c:ReconcileControllerActions('fixture')end
local function assertShown()assert(primary.cluster.shown and sides.clusters.secondary.frame.shown and sides.clusters.utility.frame.shown and sides.clusters.bar4.frame.shown and not sides.clusters.bar5.frame.shown)end
local function assertHidden()assert(L.controllerKeyboardYielded);assert(not primary.cluster.shown);for _,k in ipairs(keys)do assert(not sides.clusters[k].frame.shown and not sides.clusters[k].buttons[1].activationFeedbackFrame.shown)end;assert(not primary.buttons[1].activationFeedbackFrame.shown)end
run();assert(#log==0 and not L.controllerKeyboardYielded);assertShown()
mode=true;core=false;run();assert(#log==0 and c.controllerActionWaitingForCore);assertShown()
core=true;env.GamepadMainActionBarFrame=secret;run();assert(#log==0);env.GamepadMainActionBarFrame=owner
mode=secret;run();assert(#log==0);mode=true
locked=true;local before=reads;run();assert(reads==before and #log==0 and c.controllerActionPending);locked=false
failMain=true;run();assert(not L.controllerKeyboardYielded and c.controllerActionPending);assertShown();failMain=false
failStock=true;run();assert(not L.controllerKeyboardYielded and c.controllerActionPending);assertShown();failStock=false
manual=true;run();assert(not L.controllerKeyboardYielded and c.controllerActionReason=='keyboard-route-retained');assertShown();manual=false
failHide=true;run();assert(not L.controllerKeyboardYielded and c.controllerActionPending);assertShown();failHide=false
log={};run();assertHidden();assert(log[1]=='restore-main' and log[2]=='restore-sides' and log[3]=='hide:primary');assert(c.controllerActionReason=='native-controller-owned' and not c.controllerActionPending)
local n=#log;run();assert(#log==n,'idempotence')
assert(not actualMainEngage(main) and not actualStockEnable(stock),'direct native mode acquisition refusal');assertHidden()
mode=false;core=false;locked=true;before=reads;run();assert(reads==before and L:ControllerActionYield());assertHidden();locked=false
log={};run();assertShown();assert(not L.controllerKeyboardYielded and not c.controllerActionPending and main.appliedEnabled and stock.appliedEnabled);assert(log[#log-1]=='engage-main' and log[#log]=='engage-sides')
mode=true;core=true;run();assertHidden();immersion=false;run();assertShown();assert(not L.controllerKeyboardYielded and c.controllerActionReason=='immersion-off');assert(L:ControllerActionYield())
immersion=true;run();assertHidden();assert(c:RestoreControllerKeyboardPresentation());assertShown();assert(not L.controllerKeyboardYielded)
print('P0616 actual-source OOC handoff, native owner opacity, failed restore, retained route, hide rollback, combat deferral, native mode and MKB restore PASS')
