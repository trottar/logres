-- Real module lifecycle and explicit read-only roster probe. No WoW claim.
local root=assert(arg[1]);local modules={};local locked=false;local secret=setmetatable({}, {__tostring=function()error('secret inspected')end,__eq=function()error('secret compared')end})
local prefs={immersionEnabled=true,screenSpaceEnemyFrameEnabled=false}
local targetKind='player';local currentName=secret;local writes=0;local driverFail=false;local bindFail=false;local textFail=false;local eventsFail=false
local L={Theme={hudTypography={targetName={.97,.91,.80,1}}},Layout={Bind=function(frame,key)assert(key=='targetFallback');return not bindFail end}}
function L:RegisterModule(name,opts) local m=opts or {};modules[name]=m;return m end
function L:GetModule(name)return modules[name]end
function L:GetPreference(key)return prefs[key]end
local function protectedWrite() assert(locked==false,'insecure combat mutation');writes=writes+1 end
local function frame(secure)
 local f={shown=true,attributes={},scripts={},registered={},alpha=1}
 function f:Hide()if secure then protectedWrite()end;self.shown=false end
 function f:Show()if secure then protectedWrite()end;self.shown=true end
 function f:EnableMouse(v)if secure then protectedWrite()end;self.mouse=v end
 function f:IsMouseEnabled()return self.mouse end
 function f:SetAttribute(k,v)protectedWrite();self.attributes[k]=v end
 function f:GetAttribute(k)return self.attributes[k]end
 function f:RegisterForClicks(v)self.clicks=v end
 function f:SetScript(k,v)self.scripts[k]=v end
 function f:RegisterEvent(k)if eventsFail and k=='PLAYER_TARGET_CHANGED'then return false end;self.registered[k]=true end
 function f:RegisterUnitEvent(k,u)self.registered[k]=u end
 function f:UnregisterAllEvents()self.registered={}end
 function f:SetAlpha(v)protectedWrite();self.alpha=v end
 function f:GetAlpha()return self.alpha end
 function f:CreateFontString()local fs=frame(false);function fs:SetText(v)if textFail and rawequal(v,secret)then error('native consumer refused')end;self.text=v end;return fs end
 for _,k in ipairs({'SetSize','SetPoint','SetFrameStrata','SetFrameLevel','SetWidth','SetJustifyH','SetTextColor','SetShadowColor','SetShadowOffset','ClearAllPoints'})do f[k]=function()end end
 return f
end
local native=frame(false);native.mouse=true
local container,main=frame(false),frame(false);local context={}
for _,k in ipairs({'Auras','RaidTargetIcon','QuestIcon','PingIconFrame','HighLevelTexture','LeaderIcon','GuideIcon','BossIcon','PvpIcon','PvpBackgroundIcon','PrestigePortrait','PrestigeBadge','PetBattleIcon','NumericalThreat'})do context[k]=frame(false)end
native.TargetFrameContainer=container;native.TargetFrameContent={TargetFrameContentMain=main,TargetFrameContentContextual=context}
local raid=false;local grouped=true;local groupFrames={};local queries=0
local env={Logres=L,UIParent={},TargetFrame=native,issecretvalue=function(v)return rawequal(v,secret)end,
 InCombatLockdown=function()return locked end,CreateFrame=function(_,_,_,template)return frame(template~=nil)end,
 RegisterUnitWatch=function()protectedWrite()end,UnregisterUnitWatch=function()protectedWrite()end,
 RegisterStateDriver=function(button,state,rule)protectedWrite();assert(state=='logresplayermenu' and rule=='[combat] hide; [@target,noexists] hide; ready');if driverFail then return false end;button.driver=rule end,
 UnitExists=function(u)if u=='target'then return targetKind~='none' end;return groupFrames[u]~=nil end,
 UnitIsPlayer=function(u)if u=='target'then return targetKind=='unknown' and secret or targetKind=='player' or targetKind=='self' end;return u~='party4' end,
 UnitIsUnit=function(u,v)assert(v=='player');if u=='target'then return targetKind=='self'end;return u=='raid1' end,
 UnitName=function()return currentName end,IsInRaid=function()return raid end,IsInGroup=function()return grouped end,
 UnitInParty=function(u)return not raid and (u:match('^party[1-3]$')~=nil or u=='nameplate1')end,
 UnitInRaid=function(u)if raid and u=='raid2' then return 2 end;if raid and u=='nameplate2' then return secret end end,
 UnitIsVisible=function()return true end,
 C_NamePlate={GetNamePlateForUnit=function(u,forbidden)assert(forbidden==false);queries=queries+1;if u=='party3' then error('refused')end;return groupFrames[u] and groupFrames[u].anchor end},
 C_NamePlateManager={IsNamePlateUnitBehindCamera=function(u)return u=='raid3'end}}
env._G=env;setmetatable(env,{__index=_G})
local function loadSource(name)assert(loadfile(root..'/'..name,'t',env))(nil,L)end
loadSource('Logres/Immersion/TargetFrameReplacement.lua');local T=modules.TargetFrameReplacement
T.SubscribePreferences=function(self,fn)self.pref=fn end;T.OwnCleanup=function()end
T:OnInitialize();T:OnEnable();assert(T.playerMenuEventsReady and T.eventFrame.registered.PLAYER_TARGET_CHANGED and T.eventFrame.registered.UNIT_NAME_UPDATE=='target')
assert(T:RequestEnabled(true,'fixture'));assert(T.appliedEnabled and not native.mouse and T.playerMenu.shown)
assert(rawequal(T.playerMenuName.text,secret));assert(T.playerMenu.attributes.unit=='target' and T.playerMenu.attributes['*type2']=='togglemenu')
assert(not T.interaction.shown and not T.interactionMouseOwnedByLogres)
local function event(e)T.eventFrame.scripts.OnEvent(T.eventFrame,e)end
local function nativeState(state) -- model the restricted handler, never call addon protected mutations
 local b=T.playerMenu;assert(load(b.attributes['_onstate-logresplayermenu'],'native-hide-only','t',{newstate=state,self={Hide=function()b.shown=false end,Show=function()error('driver may not reveal stale target')end}}))()
end
targetKind='npc';event('PLAYER_TARGET_CHANGED');assert(not T.playerMenu.shown and T.appliedEnabled)
targetKind='self';event('PLAYER_TARGET_CHANGED');assert(not T.playerMenu.shown)
targetKind='player';event('PLAYER_TARGET_CHANGED');assert(T.playerMenu.shown)
-- P0619: source-qualified native controller menu fallback, only while chart open.
local controllerMenuReady=true
function L:ControllerChartTargetMenuReady() return self.MinimapLiveActive==true and self.controllerKeyboardYielded==true and controllerMenuReady end
L.MinimapLiveActive=true;L.controllerKeyboardYielded=true;L:RefreshControllerChartPlayerMenu()
assert(not T.playerMenu.shown and T.playerMenuChartYielded and T.playerMenuReason=='controller-chart-native-menu')
event('PLAYER_TARGET_CHANGED');assert(not T.playerMenu.shown)
L.MinimapLiveActive=false;L:RefreshControllerChartPlayerMenu();assert(T.playerMenu.shown and not T.playerMenuChartYielded)
L.MinimapLiveActive=true;L:RefreshControllerChartPlayerMenu();assert(not T.playerMenu.shown)
L.controllerKeyboardYielded=false;L:RefreshControllerChartPlayerMenu();assert(T.playerMenu.shown and not T.playerMenuChartYielded)
L.controllerKeyboardYielded=true;controllerMenuReady=false;L:RefreshControllerChartPlayerMenu();assert(T.playerMenu.shown)
controllerMenuReady=true;L:RefreshControllerChartPlayerMenu();assert(not T.playerMenu.shown)
locked=true;local beforeChart=writes;L.MinimapLiveActive=false;L:RefreshControllerChartPlayerMenu();assert(writes==beforeChart and not T.playerMenu.shown)
locked=false;event('PLAYER_REGEN_ENABLED');assert(T.playerMenu.shown)
L.controllerKeyboardYielded=false;L.MinimapLiveActive=false
locked=true;nativeState('hide');local before=writes;event('PLAYER_REGEN_DISABLED');targetKind='npc';event('PLAYER_TARGET_CHANGED');assert(writes==before and not T.playerMenu.shown)
locked=false;nativeState('ready');assert(not T.playerMenu.shown);event('PLAYER_REGEN_ENABLED');assert(not T.playerMenu.shown)
targetKind='player';event('PLAYER_TARGET_CHANGED');assert(T.playerMenu.shown)
targetKind='none';nativeState('hide');event('PLAYER_TARGET_CHANGED');assert(not T.playerMenu.shown)
targetKind='player';event('PLAYER_TARGET_CHANGED');assert(T.playerMenu.shown)
prefs.screenSpaceEnemyFrameEnabled=true;T.pref(nil,nil,{screenSpaceEnemyFrameEnabled=true});assert(not T.playerMenu.shown and T.interactionMouseOwnedByLogres)
prefs.screenSpaceEnemyFrameEnabled=false;T.pref(nil,nil,{screenSpaceEnemyFrameEnabled=true});assert(T.playerMenu.shown and not T.interactionMouseOwnedByLogres)
-- Unknown classification must restore native stock before withdrawing the owned menu.
targetKind='unknown';event('PLAYER_TARGET_CHANGED');assert(native.mouse and container.alpha==1 and not T.appliedEnabled and not T.playerMenu.shown)
targetKind='player';assert(T:RequestEnabled(true,'retry'));textFail=true;event('UNIT_NAME_UPDATE');assert(native.mouse and not T.appliedEnabled and not T.playerMenu.shown);textFail=false
assert(T:RequestEnabled(true,'retry'));prefs.immersionEnabled=false;assert(T:RequestEnabled(false,'off'));assert(native.mouse and not T.playerMenu.shown)
prefs.immersionEnabled=true;T.playerMenuReady=false;T.playerMenuBuildFailed=false;driverFail=true;assert(not T:RequestEnabled(true,'driver-refusal'));assert(native.mouse and not T.playerMenu.shown and not T.appliedEnabled)
-- Full group probe uses only ordinary roster tokens, never requests forbidden frames.
loadSource('Logres/HUD/WorldTargetProbe.lua');local P=modules.WorldTargetProbe
local anchor={IsForbidden=function()return false end,IsProtected=function()return false end,IsShown=function()return true end}
groupFrames={party1={anchor=anchor},party2={},party3={},party4={anchor=anchor}}
local g=P:SampleGroupAnchors();assert(g.members==3 and g.accessible==1 and g.absent==1 and g.refused==1 and g.unknown==1 and queries==3)
P:ObserveGroupAnchorEvent('NAME_PLATE_UNIT_ADDED','nameplate1',{anchorSafe=true});P:ObserveGroupAnchorEvent('NAME_PLATE_UNIT_ADDED',secret,{anchorSafe=true});P:ObserveGroupAnchorEvent('NAME_PLATE_UNIT_ADDED','nameplate9',{anchorSafe=true});assert(P.groupAnchorAdded==1 and P.groupAnchorAddedAccessible==1)
raid=true;groupFrames={raid1={anchor=anchor},raid2={anchor={IsForbidden=function()return true end,IsProtected=function()error('forbidden inspected')end}}};g=P:SampleGroupAnchors();assert(g.members==1 and g.unsafe==1 and g.accessible==0);P:ObserveGroupAnchorEvent('NAME_PLATE_UNIT_ADDED','nameplate2',{anchorSafe=true});assert(P.groupAnchorAdded==1)
raid=false;grouped=false;before=queries;g=P:SampleGroupAnchors();assert(g.reason=='not-grouped' and queries==before)
local status=P:GetGroupAnchorIncidentStatus();assert(status.reason=='not-grouped' and status.addedAccessible==1)
print('P0609 actual-source PASS: secure visible menu, combat hide-only, no stale reveal, screen preference, opaque name, native restore/refusal, bounded roster and ordinary event anchor evidence')
