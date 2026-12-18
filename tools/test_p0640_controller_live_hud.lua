-- Actual source adapter with ordinary data, native read-only references and owned views.
local root=assert(arg[1]);local f=assert(io.open(root.."/Logres/Actions/Context.lua"));local text=f:read("*a");f:close()
local cap=assert(text:match("(local function controllerOrdinary.-)\nfunction Logres:NativeControllerActionsReady"))
local field=assert(text:match("(local function paletteField.-)\nlocal function paletteBuildReady"))
local body=assert(text:match("(%-%- Begin P0640 live controller HUD adapter.-)%-%- End P0640 live controller HUD adapter%."))
local secret={};function issecretvalue(v) return rawequal(v,secret) end
local combat,mode,core,immersion,bags,shown,build,page,special= false,true,true,true,false,0,(arg[2] or "71427"),1,false
local wrongBinding,restrictedSlot,restrictedCount,restrictedIcon,restrictedUsability=false,false,false,false,false
local function frame()
    local o={shown=false,events={},groups={}}
    function o:Hide() self.shown=false end;function o:Show() self.shown=true end
    function o:SetAllPoints() end;function o:SetFrameStrata() end;function o:EnableMouse(v) assert(v==false) end;function o:EnableMouseWheel(v) assert(v==false) end
    function o:SetScript(_,cb) self.cb=cb end
    function o:RegisterEvent(event) self.events[event]=true end
    function o:UnregisterAllEvents() self.events={} end
    return o
end
function CreateFrame(kind,...) assert(kind=="Frame");return frame() end
UIParent=frame();function InCombatLockdown() return combat end
function GetBuildInfo() return "1.60.1",build,"date",16001 end
InputUtil={IsGamepadUIEnabled=function() return mode end};Enum={BindingContext={GamepadModeInGameCore=1}}
C_KeyBindings={IsBindingContextActive=function(i) assert(i==1);return core end}
GamepadMode={FrameControlsManager={GetShownFrameCount=function() return shown end}}
function IsAnyBagOpen() return bags end
local function registry()
    local o={callbacks={}}
    function o:RegisterCallback(event,cb,owner) assert(not self.callbacks[event]);self.callbacks[event]={cb=cb,owner=owner} end
    function o:UnregisterCallback(event,owner) local v=self.callbacks[event];if v then assert(v.owner==owner);self.callbacks[event]=nil end end
    function o:emit(event) local v=self.callbacks[event];if v then v.cb() end end
    return o
end
EventRegistry=registry();local unit=registry()
unit.TopCenteredAnchor={Bar={}};unit.LeftCenteredAnchor={Bar={}};unit.RightCenteredAnchor={Bar={}};unit.BottomCenteredAnchor={Bar={}}
local active=unit.TopCenteredAnchor.Bar
local stanceBar={};unit.actionBars={stanceBar=stanceBar}
local bonus,stanceIndex,stanceFirst=false,"3",1200
Enum.GamepadStanceBarOverride={None=1,Page1LeftBar=2,Page1RightBar=3,Page1BottomBar=4,
    Page2TopBar=5,Page2LeftBar=6,Page2RightBar=7,Page2BottomBar=8,Page3TopBar=9,
    Page3LeftBar=10,Page3RightBar=11,Page3BottomBar=12}
function GetCVar(k) assert(k=="GamepadStanceBarOverride");return stanceIndex end
function unit:GetCurrentPage() return page end;function unit:GetActiveBar() return active end
GamepadMainActionBarFrame={PageUnit=unit}
local nativeButtons={};local installs=0;local nativeCalls=0
for _,name in ipairs({"TopCenteredAnchor","LeftCenteredAnchor","RightCenteredAnchor","BottomCenteredAnchor"}) do
    local bar=unit[name].Bar;bar.buttons={};nativeButtons[name]=bar.buttons
    function bar:GetActionButtonByIndex(i) return self.buttons[i] end
    for i=1,8 do bar.buttons[i]={ApplyPressedStyle=function() nativeCalls=nativeCalls+1 end} end
end
function hooksecurefunc(owner,method,cb)
    assert(not combat and method=="ApplyPressedStyle" and not owner.hooked)
    installs=installs+1;owner.hooked=true;local prior=owner[method]
    owner[method]=function(...) prior(...);cb(...) end
end
local keys={"PADDLEFT","PADDUP","PADDRIGHT","PADDDOWN","PAD3","PAD4","PAD2","PAD1"}
local util={GAMEPADLEFTMOD="PADLTRIGGER",GAMEPADRIGHTMOD="PADRTRIGGER",GAMEPADLEFTTARGETMODIFIER="PADLSHOULDER",GAMEPADRIGHTTARGETMODIFIER="PADRSHOULDER",OPENRADIAL="PADFORWARD",TOGGLEPINGSYSTEM="PADRSTICK",TOGGLEUIFOCUS="PADBACK"}
function GetBindingKey(command)
    assert(combat==false,"combat binding read forbidden")
    local i=tonumber(command:match("^GAMEPADACTIONBUTTON(%d+)$"));if i then return wrongBinding and "PAD1" or keys[i] end
    return util[command]
end
function GetBindingText(key) return key end
local queried={};local duration={};local forbiddenCooldownQueries=0
GamepadActionBarBindingUtil={GetGamepadStorageSlotIndexFromPageAndPageUnitSlotID=function(p,s)
    assert(p==page and (s<=4 or s>=9) and s<=32,"reserved or wrong page requested");queried[#queried+1]={p,s}
    return 1000+28*(p-1)+s-1-(s>=9 and 4 or 0)
end}
C_GamepadUI={IsValidGamepadActionStorageSlotIndex=function(id) return (id>=1000 and id<1084) or (id>=1200 and id<1208) end,
    GetFirstGamepadActionBarStorageSlotIndexForActiveStance=function()return stanceFirst end}
C_ActionBar={HasAction=function(id) if restrictedSlot then return secret end;return id%5~=0 end,
    GetActionTexture=function(id) return restrictedIcon and secret or id+2000 end,
    IsUsableAction=function() if restrictedUsability then return secret,false end;return true,false end,
    IsActionInRange=function(id) return id%3~=0 end,
    IsCurrentAction=function(id) return id%4==0 end,
    GetActionDisplayCount=function() return restrictedCount and secret or "2" end,
    GetActionCooldownDuration=function() if combat then forbiddenCooldownQueries=forbiddenCooldownQueries+1;error("protected cooldown query in combat") end;return duration end}
for _,key in ipairs({"IsPossessBarVisible","HasVehicleActionBar","HasOverrideActionBar","HasTempShapeshiftActionBar","HasExtraActionBar"}) do C_ActionBar[key]=function() return special end end
C_ActionBar.HasBonusActionBar=function() return bonus end
local pet=true;local class="HUNTER";local unknownClass=false;function UnitExists() return pet end;function PetHasActionBar() return pet end;function UnitClassBase() return class end;function UnitClass() return "Localized", unknownClass and secret or "HUNTER" end
NUM_PET_ACTION_SLOTS=10
local petNames={"PET_ACTION_ATTACK","PET_ACTION_FOLLOW","PET_ACTION_MOVE_TO","PET_MODE_PASSIVE","PET_MODE_DEFENSIVEASSIST","PET_MODE_ASSIST","spell"}
local restrictedPet,restrictedSpell,restrictedCommandIcon,iconOnly=false,false,false,false
local numericTokens,unknownSlot,secretToken=false,false,false
PET_FOLLOW_TEXTURE="Interface\\Icons\\Ability_Tracking"
PET_ATTACK_TEXTURE="Interface\\Icons\\Ability_GhoulFrenzy"
PET_MODE_DEFENSIVEASSIST="Defensive"
local alternateName=false
function GetPetActionInfo(i)
    if unknownSlot and i==8 then return "unqualified",4999,nil,false,nil,nil,0 end
    local n=petNames[i];if not n then return end
    if secretToken and i==1 then return n,4001,secret,true end
    if numericTokens and i<=6 then return n,4000+i,1,i==1 end
    if restrictedPet and i==1 then return secret,4001,true,true end
    if iconOnly and i==1 then return secret,"PET_ATTACK_TEXTURE",true,true,nil,nil,secret end
    if restrictedSpell and i==1 then return n,4001,true,true,nil,nil,secret end
    if restrictedCommandIcon and i==1 then return n,secret,true,true end
    if i==2 then return n,PET_FOLLOW_TEXTURE,true,false end
    if alternateName and i==5 then return "Defensive",4005,false,false end
    return n,4000+i,i<=6,i==1,nil,nil,i==7 and 101 or nil
end
unit.LeftClassAction={HasAvailablePetActions=function() return true end};unit.RightClassAction={PET_BAR_UPDATE=function() end}
GamepadPetActionFlyout={buttonFromAction={}};GamepadPetSpellFlyout={}
for i=1,6 do GamepadPetActionFlyout.buttonFromAction[petNames[i]]={} end
local glyphStyle="ps"
InputIconTextureSetUtility={GetNormalActiveInputIconButtonTexture=function(key) return "gamepad-"..glyphStyle.."-"..key:lower().."-normal" end}
C_Timer=setmetatable({}, {__index=function() error("no timer allowed") end})
local Logres={controllerKeyboardYielded=true,Theme={action={}},ControllerHUDVisual={}}
local probe={controllerPetYielded=false,acquisitions=0}
function probe:RequestControllerPresentation(want)
    self.wanted=want
    if combat then assert(not want,"no acquisition during lockdown");return false,"pet-yield-combat-deferred" end
    if want and not self.controllerPetYielded then self.acquisitions= self.acquisitions+1 end
    self.controllerPetYielded=want;return true,"mock-pet-yield"
end
function Logres:GetModule(k) assert(k=="PetActionExecutionProbe");return probe end
function Logres:GetPreference() return immersion end
function Logres:NativeControllerActionsReady() return not combat and mode and core end
function Logres:SubscribePreferences(cb) self.pref=cb;return function() self.pref=nil end end
local Visual=Logres.ControllerHUDVisual;Visual.Recipes={}
for _,k in ipairs({"primary","secondary","utility","bar4","bar5","pet"}) do Visual.Recipes[#Visual.Recipes+1]={key=k,alpha=k=="primary" and 1 or .85} end
local plan={};function Visual.Plan() return plan,"ready" end
function Visual.Build(view) for _,r in ipairs(Visual.Recipes) do view.groups[r.key]={SetAlpha=function(self,v) self.alpha=v end,SetShown=function(self,v) self.shown=v end} end end
local planWrites=0
function Visual.ApplyPlan(view,p) assert(combat==false and p==plan);planWrites=planWrites+1;view.plan=p end
local cancelDuringPaint=false
function Visual.Highlight(view,layer) view.highlight=layer end
function Visual.Pressed(view,layer,index,v) view.pressed=view.pressed or {};view.pressed[layer..index]=v end
function Visual.ClearPressed(view) view.pressed={} end
function Visual.Paint(view,model) view.model=model;if cancelDuringPaint then Logres.ControllerHUDLive:OnEvent("ADDON_ACTION_BLOCKED","Logres","SetCooldownFromDurationObject") end;return 37 end
assert(load("local Logres=...\n"..cap.."\n"..field.."\n"..body))(Logres)
local h=Logres.ControllerHUDLive
local ok,reason=h:Toggle();assert(ok,reason);assert(h.armed and h.view.shown and h.compare and h.slots==28 and h.petCommands==6)
assert(#queried==28 and h.view.model.primary[5].label=="Use" and h.view.model.primary[8].label=="Jump")
assert(installs==0 and h.pressReason=="combat-failure-observer-withdrawn")
-- Exact new-character class override fixture; no native storage
-- changes or alternate renderer. All eight stance slots are native IDs.
bonus=true;h:OnEvent("UPDATE_BONUS_ACTIONBAR")
assert(h.shown and h.stanceLayer=="bar4" and h.view.model.bar4[1].slot==1200 and h.view.model.bar4[8].slot==1207)
assert(h.view.model.secondary[1].slot==1004 and h.slots==28)
active=stanceBar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.shown and h.layer=="bar4")
combat=true;h:OnEvent("ACTIONBAR_UPDATE_USABLE");assert(h.shown and h.layer=="bar4" and h.view.model.bar4[2].combatCooldown)
combat=false;stanceFirst=secret;h:OnEvent("UPDATE_BONUS_ACTIONBAR");assert(not h.shown and h.reason=="stance-storage-or-owner-unverified")
stanceFirst=1200;stanceIndex="5";page=2;h:OnEvent("UPDATE_BONUS_ACTIONBAR")
assert(h.shown and h.stanceLayer=="primary" and h.slots==32 and h.view.model.primary[8].slot==1207 and not h.view.model.primary[5].label)
stanceIndex="invalid";h:OnEvent("UPDATE_BONUS_ACTIONBAR");assert(not h.shown and h.reason=="stance-mapping-unverified")
stanceIndex="1";active=unit.TopCenteredAnchor.Bar;h:OnEvent("UPDATE_BONUS_ACTIONBAR");assert(h.shown and h.stanceLayer=="none")
bonus=secret;h:OnEvent("UPDATE_BONUS_ACTIONBAR");assert(not h.shown and h.reason=="stance-bonus-unverified")
bonus=false;active=unit.TopCenteredAnchor.Bar;page=1;h:OnEvent("UPDATE_BONUS_ACTIONBAR")
assert(h.shown and h.stanceLayer=="none" and h.slots==28 and h.view.model.primary[5].label=="Use")
print("P0671 R1 actual stance storage model, native layer, page, combat and refusal PASS")
local top=nativeButtons.TopCenteredAnchor
local right=nativeButtons.RightCenteredAnchor
top[1]:ApplyPressedStyle(true);assert(not h.view.pressed.primary1 and nativeCalls==1)
active=unit.RightCenteredAnchor.Bar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.layer=="bar4")
right[3]:ApplyPressedStyle(true);assert(not h.view.pressed.bar43)
page=2;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.page==2)
EventRegistry:emit("Gamepad.ShowMainMenu");assert(not h.view.shown)
EventRegistry:emit("Gamepad.HideMainMenu");page=1;active=unit.TopCenteredAnchor.Bar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.view.shown and h.layer=="primary")
assert(h.view.highlight=="primary" and h.view.model.primary[1].key==nil and h.view.model.primary[5].glyph=="gamepad-ps-pad3-normal" and h.view.model.bar5[1].glyph=="gamepad-ps-padlshoulder-normal")
assert(h.petYielded and h.petReason=="pet-native-coverage" and h.view.model.pet[2].texture==PET_FOLLOW_TEXTURE)
alternateName=true;h:OnEvent("PET_BAR_UPDATE");assert(h.petCommands==6 and not h.petYielded and h.petReason=="pet-partial-coverage")
alternateName=false;restrictedPet=true;h:OnEvent("PET_BAR_UPDATE");assert(h.petCommands==5 and not h.petYielded)
restrictedPet=false;class=nil;h:OnEvent("PET_UI_UPDATE");assert(h.petCommands==6 and h.petYielded);class="HUNTER"
restrictedSpell=true;h:OnEvent("PET_BAR_UPDATE");assert(h.petCommands==6 and h.petYielded and h.petSlotClasses=="CCCCCCSEEE" and h.petNativeOwners);restrictedSpell=false
restrictedCommandIcon=true;h:OnEvent("PET_BAR_UPDATE");assert(h.petCommands==6 and h.petYielded and h.view.model.pet[1].texture==PET_ATTACK_TEXTURE);restrictedCommandIcon=false
iconOnly=true;h:OnEvent("PET_BAR_UPDATE");assert(h.petCommands==6 and not h.petYielded and h.petSlotClasses=="PCCCCCSEEE" and h.view.model.pet[1].texture==PET_ATTACK_TEXTURE);iconOnly=false
unknownClass=true;class=secret;h:OnEvent("PET_BAR_UPDATE");assert(h.petCommands==6 and not h.petYielded and not h.petNativeOwners and h.petSlotClasses=="PPPPPPUEEE");unknownClass=false;class="HUNTER"
h:OnEvent("PET_BAR_UPDATE");assert(h.petYielded and h.petSlotClasses=="CCCCCCSEEE")
numericTokens=true;h:OnEvent("PET_BAR_UPDATE");assert(h.petYielded and h.petSlotClasses=="CCCCCCSEEE" and h.petSlotEvidence:sub(1,4)=="NCIE")
unknownSlot=true;h:OnEvent("PET_BAR_UPDATE");assert(not h.petYielded and h.petSlotClasses=="CCCCCCSUEE" and h.petSlotEvidence:sub(29,32)=="EOIZ")
unknownSlot=false;secretToken=true;h:OnEvent("PET_BAR_UPDATE");assert(not h.petYielded and h.petSlotClasses=="PCCCCCSEEE" and h.petSlotEvidence:sub(1,4)=="RCIE")
secretToken=false;h:OnEvent("PET_BAR_UPDATE");assert(h.petYielded);numericTokens=false;h:OnEvent("PET_BAR_UPDATE")
glyphStyle="xbox1";h:OnEvent("GAME_PAD_CONNECTED");assert(h.view.model.primary[5].glyph=="gamepad-xbox1-pad3-normal")
active=unit.RightCenteredAnchor.Bar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.layer=="bar4" and h.view.highlight=="bar4" and h.view.groups.bar4.alpha==1)
active=unit.TopCenteredAnchor.Bar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.view.highlight=="primary")
assert(h.view.model.secondary[1].slot==1004 and h.view.model.bar4[1].slot==1012 and h.view.model.utility[1].slot==1020)
assert(h.view.model.pet[1].active and h.view.model.pet[6].texture==4006 and h.view.model.bar5[6].label=="Page 1")
assert(h.view.model.primary[2].duration==duration and h.view.model.primary[2].count=="2")
page=2;active=unit.LeftCenteredAnchor.Bar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT")
assert(h.page==2 and h.layer=="secondary" and h.view.model.secondary[1].slot==1032 and h.view.groups.secondary.alpha==1 and h.view.highlight=="secondary")
assert(h:ToggleFade()=="contextual-opacity" and h.view.groups.primary.alpha==0 and h.view.groups.secondary.alpha==1 and h.view.highlight=="secondary")
local beforeCombat=#queried;local beforePlan=planWrites;local beforeAcquisitions=probe.acquisitions
combat=true;h:OnEvent("PLAYER_REGEN_DISABLED")
assert(h.armed and h.view.shown and h.reason=="live-comparison" and h.layer=="secondary")
assert(next(unit.callbacks) and next(EventRegistry.callbacks) and next(h.events.events))
assert(h.view.groups.primary.alpha==1 and h.view.groups.secondary.alpha==1)
assert(#queried==beforeCombat+28 and planWrites==beforePlan and h.view.model.primary[2].duration==nil and h.view.model.primary[2].combatCooldown==true)
page=3;active=unit.RightCenteredAnchor.Bar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT")
assert(h.armed and h.view.shown and h.page==3 and h.layer=="bar4" and h.view.highlight=="bar4")
assert(h.view.model.bar4[1].slot==1068 and h.view.groups.bar4.alpha==1 and h.petYielded and probe.acquisitions==beforeAcquisitions)
assert(h.view.model.bar4[1].duration==nil and h.view.model.bar4[1].combatCooldown==true and h.view.model.primary[2].count=="2")
local beforeState=#queried;h:OnEvent("ACTIONBAR_UPDATE_STATE");assert(#queried==beforeState+28 and h.view.shown)
unknownSlot=true;h:OnEvent("PET_BAR_UPDATE");assert(h.armed and h.view.shown and not probe.wanted and probe.controllerPetYielded and probe.acquisitions==beforeAcquisitions)
unknownSlot=false;h:OnEvent("PET_BAR_UPDATE");assert(not probe.wanted and probe.acquisitions==beforeAcquisitions)
restrictedCount=true;h:OnEvent("ACTIONBAR_UPDATE_COOLDOWN");assert(h.view.shown and h.view.model.primary[2].count==nil);restrictedCount=false
restrictedUsability=true;h:OnEvent("ACTIONBAR_UPDATE_USABLE");assert(h.armed and not h.view.shown and h.reason=="slot-usability-unverified");restrictedUsability=false
h:OnEvent("ACTIONBAR_UPDATE_USABLE");assert(h.view.shown)
EventRegistry:emit("Gamepad.ShowMainMenu");assert(h.armed and not h.view.shown)
EventRegistry:emit("Gamepad.HideMainMenu");assert(h.armed and h.view.shown)
special=true;h:OnEvent("UPDATE_OVERRIDE_ACTIONBAR");assert(h.armed and not h.view.shown);special=false
h:OnEvent("UPDATE_OVERRIDE_ACTIONBAR");assert(h.view.shown)
-- Unknown combat state and binding invalidation fail open without a binding query.
combat=secret;local beforeUnknown=#queried;h:OnEvent("ACTIONBAR_UPDATE_STATE");assert(h.armed and not h.view.shown and h.reason=="combat-state-unverified" and #queried==beforeUnknown)
combat=true;h:OnEvent("UPDATE_BINDINGS");assert(h.armed and not h.view.shown and h.reason=="native-binding-layout-unverified")
combat=false;h:OnEvent("PLAYER_REGEN_ENABLED");assert(h.armed and h.view.shown and h.view.model.primary[2].duration==duration)
assert(h.view.groups.primary.alpha==0 and planWrites==beforePlan)
restrictedCount=true;h:OnEvent("ACTIONBAR_UPDATE_COOLDOWN");assert(h.view.shown and h.view.model.primary[1].count==nil);restrictedCount=false
restrictedSlot=true;h:OnEvent("ACTIONBAR_SLOT_CHANGED");assert(not h.view.shown and h.reason=="slot-presence-unverified" and h.armed);restrictedSlot=false
restrictedIcon=true;h:OnEvent("ACTIONBAR_SLOT_CHANGED");assert(not h.view.shown and h.reason=="slot-texture-unverified");restrictedIcon=false
restrictedUsability=true;h:OnEvent("ACTIONBAR_UPDATE_USABLE");assert(not h.view.shown and h.reason=="slot-usability-unverified");restrictedUsability=false
h:OnEvent("ACTIONBAR_SLOT_CHANGED");assert(h.view.shown)
combat=false;page=4;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(not h.view.shown and h.reason=="native-special-or-unknown-page")
page=3;active={};unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(not h.view.shown and h.reason=="native-targeting-or-override-layer")
unit.FriendlyTargetingActionBar={};unit.HostileTargetingActionBar={}
active=unit.FriendlyTargetingActionBar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.view.shown and h.layer=="targeting-friendly" and h.view.groups.primary.alpha==1)
active=unit.HostileTargetingActionBar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.view.shown and h.layer=="targeting-hostile" and h.view.groups.secondary.alpha==.85)
combat=true;h:OnEvent("PLAYER_REGEN_DISABLED");assert(h.view.shown and h.layer=="targeting-hostile")
combat=false;h:OnEvent("PLAYER_REGEN_ENABLED");assert(h.view.shown and h.layer=="targeting-hostile")
active=unit.BottomCenteredAnchor.Bar;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.view.shown and h.layer=="utility" and h.view.model.utility[8].slot==1083 and h.view.highlight=="utility")
special=true;h:OnEvent("UPDATE_OVERRIDE_ACTIONBAR");assert(not h.view.shown);special=false
wrongBinding=true;h:OnEvent("UPDATE_BINDINGS");assert(not h.view.shown and h.reason=="native-binding-layout-unverified");wrongBinding=false
pet=false;h:OnEvent("UNIT_PET");assert(h.view.shown and not h.view.model.pet and h.petCommands==0 and not h.petYielded)
EventRegistry:emit("Gamepad.ShowMainMenu");assert(not h.view.shown);unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(not h.view.shown)
core=false;EventRegistry:emit("Gamepad.HideMainMenu");assert(not h.view.shown and h.reason=="native-core-inactive");core=true;unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(h.view.shown)
shown=1;EventRegistry:emit("UIParentPanelManager.ShowUIPanel");assert(not h.view.shown)
-- True owned focus can display the same ordinary Logres model during the
-- native-backed panel without transferring any gameplay action input.
Logres.ControllerPanelFocus={token={},PresentationOwned=function()return true end}
h:Refresh("owned-panel-focus-changed")
assert(h.shown and h.reason=="logres-owned-panel")
Logres.ControllerPanelFocus.PresentationOwned=function()return false end
h:Refresh("owned-panel-focus-changed");assert(not h.shown and h.reason=="native-modal")
Logres.ControllerPanelFocus=nil
shown=0;Logres.MinimapLiveActive=true;EventRegistry:emit("UIParentPanelManager.HideUIPanel")
assert(not h.view.shown and h.reason=="logres-panel-focus");Logres.MinimapLiveActive=false
h:OnEvent("ACTIONBAR_UPDATE_STATE");assert(h.view.shown)
local beforeScale=planWrites;local beforeScaleRead=#queried
combat=true;h:OnEvent("UI_SCALE_CHANGED");assert(h.armed and not h.view.shown and h.reason=="layout-combat-deferred" and planWrites==beforeScale and #queried==beforeScaleRead)
h:OnEvent("ACTIONBAR_UPDATE_STATE");assert(not h.view.shown and planWrites==beforeScale and #queried==beforeScaleRead)
combat=false;h:OnEvent("PLAYER_REGEN_ENABLED");assert(h.armed and h.view.shown and planWrites==beforeScale+1)
EventRegistry:emit("WorldMapOnHide");h:Toggle();assert(not h.armed and not h.view.shown and not next(unit.callbacks) and not next(EventRegistry.callbacks) and not next(h.events.events) and not Logres.pref and not probe.controllerPetYielded);unit:emit("ACTIVE_ACTION_BAR_UPDATED_EVENT");assert(not h.view.shown)
assert(h:Toggle());assert(installs==0);Logres.pref({immersionEnabled=false});assert(not h.armed and not h.view.shown);top[1]:ApplyPressedStyle(true);assert(not h.view.pressed.primary1)
assert(h:Toggle());cancelDuringPaint=true;h:OnEvent("ACTIONBAR_UPDATE_STATE");assert(not h.armed and not h.view.shown and h.blocked and h.reason=="ADDON_ACTION_BLOCKED")
assert(h.blockedAddon=="Logres" and h.blockedOperation=="SetCooldownFromDurationObject" and h.blockedStage=="paint")
assert(forbiddenCooldownQueries==0);assert(not h:Toggle())
-- A fresh session must still be explicitly armed OOC, and a protected event
-- delivered while painting in combat must immediately disarm and stay off.
assert(load("local Logres=...\n"..cap.."\n"..field.."\n"..body))(Logres);h=Logres.ControllerHUDLive
combat=true;assert(not h:Toggle() and not h.armed)
combat=false;cancelDuringPaint=false;assert(h:Toggle());combat=true;h:OnEvent("PLAYER_REGEN_DISABLED");assert(h.armed and h.view.shown)
cancelDuringPaint=true;h:OnEvent("ACTIONBAR_UPDATE_STATE");assert(not h.armed and not h.view.shown and h.blocked and h.reason=="ADDON_ACTION_BLOCKED")
assert(not next(unit.callbacks) and not next(EventRegistry.callbacks) and not next(h.events.events))
combat=false;h:OnEvent("PLAYER_REGEN_ENABLED");assert(not h.armed and not h.view.shown and not h:Toggle())
assert(forbiddenCooldownQueries==0 and installs==0)
-- P0655 partial coverage: existing secure radial owns pet interaction;
-- only the duplicate inert comparison is omitted. Actual Probe transaction
-- is independently covered in test_p0655_pet_radial.lua.
assert(load("local Logres=...\n"..cap.."\n"..field.."\n"..body))(Logres);h=Logres.ControllerHUDLive
combat=false;cancelDuringPaint=false;page=1;active=unit.TopCenteredAnchor.Bar;pet=true;unknownSlot=true
local securePlan={{key="pet",radialRatio=1.25}};local radialWrites=0;local pendingRelease=false
function Visual.Plan(ratio) if ratio then assert(ratio==1.25);return securePlan end;return plan end
function Visual.ApplyPlan(view,p) assert(combat==false and (p==plan or p==securePlan));planWrites=planWrites+1;view.plan=p end
function probe:ControllerRadialScale() assert(not combat);return 1.25 end
function probe:RequestControllerRadial(p,slots)
    if combat then assert(not p);pendingRelease=true;return false,"deferred" end
    if p then assert(p==securePlan[1] and slots[1]==1 and slots[6]==6 and not self.controllerPetYielded);radialWrites=radialWrites+1 end
    self.controllerPetRadialActive=p~=nil;return true,p and "secure" or "keyboard"
end
assert(h:Toggle());assert(h.view.shown and h.petRadialActive and not h.view.model.pet and radialWrites==1 and h.view.plan==securePlan)
h:OnEvent("ACTIONBAR_UPDATE_STATE");assert(radialWrites==1)
combat=true;h:OnEvent("PLAYER_REGEN_DISABLED");assert(h.view.shown and h.petRadialActive and not h.view.model.pet and radialWrites==1)
unknownSlot=false;h:OnEvent("PET_BAR_UPDATE");assert(h.view.shown and h.petRadialActive and not probe.controllerPetYielded)
h:Stop("test-stop");assert(pendingRelease and probe.controllerPetRadialActive and not h.armed)
combat=false;probe:RequestControllerRadial(nil);assert(not probe.controllerPetRadialActive)
-- P0658: user-approved native-only pet presentation retains stock-first
-- lease even with uncovered slot; no new secure radial acquisition.
assert(load("local Logres=...\n"..cap.."\n"..field.."\n"..body))(Logres);h=Logres.ControllerHUDLive
Logres.ControllerCrossbar={preferNativePet=true,Begin=function() return true end,Release=function(self) self.token=nil;self.hidden=false;return true end,
    Suspend=function(self) self.hidden=false;return true end,VisualRestored=function(self) return not self.hidden end,ReleaseShoulders=function() end,
    ReconcileShoulders=function() end,ReconcileModifierPrompts=function() end,ReleaseModifierPrompts=function() end,
    Reconcile=function(self,unit,wanted)
        if not wanted then self:Suspend();return false end
        if not self.token and combat~=false then return false end
        self.token=self.token or {};self.hidden=true;return true
    end,GetAudit=function() return {} end}
unknownSlot=true;local beforeRadial=radialWrites;assert(h:Toggle())
assert(h.shown and h.nativePetPreferred and h.petYielded and not h.view.model.pet and radialWrites==beforeRadial)
assert(h.petSlotClasses=="CCCCCCSUEE");assert(h.normalPresentationOwner=="logres" and h.view.groups.primary.shown)
-- PLAYER_REGEN_DISABLED can be delivered before the lockdown flips.
-- No early native lease withdrawal, model parse, or visual switch.
-- The existing P0668 real visual owner seam must also conceal native art
-- during qualified OOC panel focus (and restore it on actual refusal).
shown=1;EventRegistry:emit("UIParentPanelManager.ShowUIPanel")
Logres.ControllerPanelFocus={token={},PresentationOwned=function()return true end}
h:Refresh("owned-panel-focus-changed")
assert(h.shown and h.normalPresentationOwner=="logres" and Logres.ControllerCrossbar.hidden and h.reason=="logres-owned-panel")
Logres.ControllerPanelFocus=nil;h:Refresh("owned-panel-focus-changed")
assert(not h.shown and not Logres.ControllerCrossbar.hidden)
shown=0;EventRegistry:emit("UIParentPanelManager.HideUIPanel")
assert(h.shown and h.normalPresentationOwner=="logres")
local original=Logres.ControllerCrossbar.token;local beforeEarly=h.refreshes
h:OnEvent("PLAYER_REGEN_DISABLED")
assert(h.shown and h.normalPresentationOwner=="logres" and h.view.groups.primary.shown and h.earlyCombatRetained==1 and h.refreshes==beforeEarly)
assert(Logres.ControllerCrossbar.token==original and Logres.ControllerCrossbar.hidden)
-- A transient refusal immediately before lockdown must not release the
-- already-restored native fallback or resurrect the keyboard pet grid.
local before=probe.acquisitions;restrictedSlot=true;h:OnEvent("ACTIONBAR_SLOT_CHANGED")
assert(h.armed and not h.shown and probe.controllerPetYielded and probe.wanted and h.petYieldReason=="native-pet-lease-retained")
restrictedSlot=false;combat=true;h:OnEvent("PLAYER_REGEN_DISABLED");assert(h.shown and h.nativePetPreferred and h.petYielded and not h.view.model.pet and probe.wanted and probe.acquisitions==before)
assert(h.normalPresentationOwner=="logres");for _,key in ipairs({"primary","secondary","bar4","utility"}) do assert(h.view.groups[key].shown==true) end
assert(Logres.ControllerCrossbar.token==original and Logres.ControllerCrossbar.hidden)
-- P0669 direct chart visibility is not a controller input modal.
Logres.MinimapLiveActive=true;Logres.ControllerDirectCombatChartView=true
h:OnEvent("ACTIONBAR_UPDATE_USABLE")
assert(h.shown and h.normalPresentationOwner=="logres" and Logres.ControllerCrossbar.token==original)
Logres.ControllerPanelFocus={token={}}
local source,why=h:Source();assert(not source and why=="logres-panel-focus")
Logres.ControllerPanelFocus={pending=true};source,why=h:Source();assert(not source and why=="logres-panel-focus")
Logres.ControllerPanelFocus=nil
Logres.ControllerChartBack={pending=true};source,why=h:Source();assert(not source and why=="logres-panel-focus")
Logres.ControllerChartBack=nil;shown=1;source,why=h:Source();assert(not source and why=="native-modal");shown=0
Logres.ControllerDirectCombatChartView=false;source,why=h:Source();assert(not source and why=="logres-panel-focus")
Logres.MinimapLiveActive=false
-- True combat model refusal falls back, and the full model returns to
-- the exact same Logres presentation without a new protected lease.
restrictedUsability=true;h:OnEvent("ACTIONBAR_UPDATE_USABLE");assert(not h.shown and not Logres.ControllerCrossbar.hidden and Logres.ControllerCrossbar.token==original)
restrictedUsability=false;h:OnEvent("ACTIONBAR_UPDATE_USABLE");assert(h.shown and h.normalPresentationOwner=="logres" and Logres.ControllerCrossbar.token==original)
combat=false;h:OnEvent("PLAYER_REGEN_ENABLED");assert(h.shown and h.normalPresentationOwner=="logres" and Logres.ControllerCrossbar.token==original)
combat=false;h:Toggle();assert(not h.armed and not probe.controllerPetYielded and not h.nativePetPreferred)
print("P0640/P0650/P0655/P0658 live source slot/page/layer/pet, ordinary/secret, combat continuity, lifecycle and fallback PASS")


-- P0671: actual default start reuses the same HUD Start path; no timer
-- inside the renderer, no repeat after a real attempt or explicit OFF.
assert(load("local Logres=...\n"..cap.."\n"..field.."\n"..body))(Logres);h=Logres.ControllerHUDLive
combat=false;mode=true;core=true;shown=0
assert(h:StartAutomatic());assert(h.armed and h.shown and h.autoAttempted and h.autoReason=="automatic-started")
assert(not h:StartAutomatic())
assert(h:Toggle());assert(not h.armed and h.autoSuppressed and not h:StartAutomatic())
assert(h:Toggle());assert(h.armed and not h.autoSuppressed)
h:Stop("PLAYER_ENTERING_WORLD");assert(not h.armed and not h.autoAttempted)
assert(h:StartAutomatic());assert(h.armed)
h:Stop("INPUT_DEVICE_INTERFACE_TRANSITION");mode=false
assert(not h:StartAutomatic() and not h.armed);mode=true
assert(h:StartAutomatic());assert(h.armed and h.autoAttempted)
h:Stop("user-stopped")
print("P0671 production automatic HUD start, actual explicit stop, lifecycle reentry, no repeat and mode refusal PASS")

-- Actual manual Start must recover a stale keyboard lease through Context,
-- and refuse rather than bypass it when existing ownership cannot yield.
assert(load("local Logres=...\n"..cap.."\n"..field.."\n"..body))(Logres);h=Logres.ControllerHUDLive
combat=false;mode=true;core=true;shown=0;Logres.controllerKeyboardYielded=false
local oldGet=Logres.GetModule;local calls=0;local permit=false
local context={IsEnabled=function()return true end,ReconcileControllerActions=function(_,reason,settled)
 assert(reason=="hud-start-request" and settled==true);calls=calls+1;if permit then Logres.controllerKeyboardYielded=true end end}
function Logres:GetModule(k) if k=="ActionContext" then return context end;return oldGet(self,k)end
local ok,why=h:Toggle();assert(not ok and why=="keyboard-owner-not-yielded" and calls==1 and not h.armed)
permit=true;assert(h:Toggle());assert(h.armed and h.shown and calls==2 and Logres.controllerKeyboardYielded)
h:Stop("user-stopped");Logres.GetModule=oldGet
print("P0672 actual manual HUD start reuses current ownership, refusal PASS")
