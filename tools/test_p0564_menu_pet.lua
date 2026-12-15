-- Actual-source fixtures for menu geometry and pet row event recovery.
local root=assert(arg[1])
local function read(path)local f=assert(io.open(root..'/'..path));local s=f:read('*a');f:close();return s end
local source=read('Logres/HUD/HUD.lua')
local function slice(a,b)
 local i=assert(source:find(a,1,true));local j=assert(source:find(b,i+#a,1,true));return source:sub(i,j-1)
end
local secret=setmetatable({},{__tostring=function()error('secret formatted')end,__index=function()error('secret indexed')end})
local function frame()
 local f={shown=true,attrs={}}
 function f:Show()self.shown=true end;function f:Hide()self.shown=false end;function f:IsShown()return self.shown end
 function f:SetSize(w,h)self.width=w;self.height=h end;function f:GetSize()return self.width,self.height end
 function f:EnableMouse(v)self.mouse=v end
 function f:SetFrameStrata()end;function f:SetFrameLevel()end;function f:RegisterForClicks()end
 function f:SetAttribute(k,v)self.attrs[k]=v end;function f:GetAttribute(k)return self.attrs[k]end
 function f:SetScript(_,handler)self.handler=handler end
 return f
end
local present=true;local fail=false;local locked=false
local pet,resource=frame(),frame();resource:SetSize(268,20)
local row={frame=pet,nameText={SetText=function(_,v)assert(rawequal(v,secret));if fail then error('name consumer unavailable') end end},healthBar={status={SetValue=function(_,v)assert(rawequal(v,secret))end}},healthText={SetFormattedText=function(_,fmt,v)assert(fmt=='%.0f%%' and rawequal(v,secret))end}}
local HUD={root=frame(),allyRowsByUnit={pet=row},resourceBar=resource}
local env={Logres={},HUD=HUD,issecretvalue=function(v)return rawequal(v,secret)end,UnitExists=function()return present end,UnitName=function()return secret end,UnitHealthPercent=function()return secret end,ALLY_UNITS={'pet'},CreateFrame=frame,UIParent=frame(),InCombatLockdown=function()return locked end}
env._G=env;setmetatable(env,{__index=_G})
assert(load(slice('local function petVisibilityUnlocked()','function HUD:UpdateTarget()'),'HUD actual source','t',env))()
local eventCode=slice('    local allyRosterEventFrame = CreateFrame("Frame")','function HUD:OnEnable()')
assert(load('local self=HUD\n'..eventCode:gsub('end%s*$',''),'roster handler','t',env))()
local function event(e)HUD.allyRosterEventFrame.handler(nil,e)end
present=false;event('UNIT_PET');assert(not pet.shown and HUD.petRowReason=='absent')
present=true;event('PET_UI_UPDATE');assert(pet.shown and HUD.petRowReason=='shown' and HUD.petRowEvent=='PET_UI_UPDATE')
present=secret;event('UNIT_PET');assert(not pet.shown and HUD.petRowReason=='existence-unverified')
present=true;fail=true;event('PET_UI_UPDATE');assert(not pet.shown and HUD.petRowFailures==1)
fail=false;event('PET_UI_UPDATE');assert(HUD:GetPetRowIncidentStatus().petRowShown and HUD.petRowRefreshes==5)
present=false;event('GROUP_ROSTER_UPDATE');assert(not pet.shown)
present=true;event('PLAYER_ENTERING_WORLD');assert(pet.shown)
local owner;local allowBind=true;local anchor={};local L={Layout={Bind=function(f,k,p,r)assert(k=='playerReaction' and p=='CENTER' and r=='CENTER');if allowBind then f.anchor=anchor;return true end;return false end}}
function L:RegisterModule(_,def)owner=def;return def end
function L:GetModule(name)assert(name=='HUD');return HUD end
env.Logres=L
assert(loadfile(root..'/Logres/Immersion/PlayerFrameReplacement.lua','t',env))(nil,L)
owner:OnInitialize();assert(owner:IsInteractionReady());assert(owner.interaction.width==268 and owner.interaction.height==20 and owner.interaction.anchor==anchor)
assert(owner.interaction.attrs['*type2']=='togglemenu' and not owner.interaction.shown and owner.interaction.mouse==false)
owner:EnableInteraction();assert(owner:GetMenuIncidentStatus().mouseOwned);owner:DisableInteraction()
allowBind=false;owner:OnInitialize();assert(not owner:IsInteractionReady());assert(not owner.interaction.shown and owner.interaction.mouse==false)
allowBind=true;resource.width=secret;owner:OnInitialize();assert(not owner:IsInteractionReady());assert(not owner.interaction.shown)
print('P0564 pet lifecycle, ordinary/opaque boundaries, menu footprint/anchor and unavailable geometry refusal PASS')

-- P0610 direct visible group action with native ordinary/instance routing.
local group,category,raid,canLeave=true,false,false,true
local home,inside,menus=0,0,0
local leave=frame();leave.label={SetText=function(_,t)leave.text=t end,SetTextColor=function()end}
HUD.groupLeaveButton=leave
local nativeRefusal=false
local callFail=false
env.LE_PARTY_CATEGORY_INSTANCE=2
env.IsInGroup=function(c)if c~=nil then assert(c==2);return category end;return group end
env.IsInRaid=function()return raid end
env.PartyUtil={CanLeaveInstance=function()return canLeave end}
env.C_PartyInfo={LeaveParty=function()assert(not locked and group and not category);if callFail then error("refused") end;home=home+1;return nativeRefusal and false or nil end}
env.ConfirmOrLeaveParty=function()assert(not locked and group and category and canLeave);inside=inside+1 end
env.UnitPopup_OpenMenu=function(which,data)assert(which=="SELF" and data.unit=="player" and data.ownerFrame==leave);menus=menus+1 end
HUD:RefreshGroupLeave();assert(leave.shown and leave.mouse and leave.text=="Leave party")
HUD:GroupLeaveClick(leave,"LeftButton");assert(home==1 and HUD.groupLeaveResult=="native-requested-unconfirmed")
HUD:GroupLeaveClick(leave,"RightButton");assert(menus==1 and home==1)
category=true;HUD:GroupLeaveClick(leave,"LeftButton");assert(inside==0 and HUD.groupLeaveResult=="group-category-changed")
HUD:GroupLeaveClick(leave,"LeftButton");assert(inside==1 and home==1)
canLeave=false;HUD:RefreshGroupLeave();assert(leave.text=="Group actions")
HUD:GroupLeaveClick(leave,"LeftButton");assert(menus==2 and inside==1)
canLeave=true;HUD:GroupLeaveClick(leave,"LeftButton");assert(inside==1 and HUD.groupLeaveResult=="group-category-changed")
locked=true;event("PLAYER_REGEN_DISABLED");assert(not leave.mouse and HUD.groupLeaveReason=="combat-deferred")
HUD:GroupLeaveClick(leave,"LeftButton");assert(inside==1)
locked=false;event("PLAYER_REGEN_ENABLED");assert(leave.mouse)
category=false;raid=true;HUD:RefreshGroupLeave();assert(leave.text=="Leave raid")
callFail=true;HUD:GroupLeaveClick(leave,"LeftButton");assert(HUD.groupLeaveResult=="native-call-refused" and home==1);callFail=false
nativeRefusal=true;env.C_PartyInfo.LeaveParty=function()return false end;HUD:GroupLeaveClick(leave,"LeftButton");assert(HUD.groupLeaveResult=="native-call-refused")
category=secret;HUD:RefreshGroupLeave();assert(leave.text=="Group actions");HUD:GroupLeaveClick(leave,"LeftButton");assert(menus==3 and home==1)
group=secret;HUD:RefreshGroupLeave();assert(not leave.shown and not leave.mouse);HUD:GroupLeaveClick(leave,"LeftButton");assert(menus==3)
group=false;event("GROUP_ROSTER_UPDATE");assert(not leave.shown)
print("P0610 direct home/instance/raid leave, native menu fallback, stale-category and restricted/combat refusal PASS")
