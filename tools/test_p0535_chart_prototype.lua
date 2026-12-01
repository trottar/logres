-- Actual source, ordinary scalar API and addon-owned mock widgets only.
local root = arg[1] or "."
local Logres = {}
local frames, methods = {}, {}
local function widget(parent)
    local w = setmetatable({parent=parent, shown=true, scripts={}}, {__index=methods})
    frames[#frames+1] = w
    return w
end
function methods:Hide() self.shown=false; if self.scripts.OnHide then self.scripts.OnHide(self) end end
function methods:Show() self.shown=true end
function methods:IsShown() return self.shown end
function methods:SetSize(w,h) self.width,self.height=w,h end
function methods:SetPoint(...) self.point={...} end
function methods:SetAllPoints(...) self.allPoints={...} end
function methods:SetFrameStrata(s) self.strata=s end
function methods:SetAlpha(v) self.alpha=v end
function methods:SetMovable(v) self.movable=v end
function methods:SetClampedToScreen(v) self.clamped=v end
function methods:SetTexture(t) self.texture=t end
function methods:SetTexCoord(...) self.coords={...} end
function methods:SetText(t) self.text=t end
function methods:SetTextColor(...) self.color={...} end
function methods:SetScript(event,fn) self.scripts[event]=fn end
function methods:SetEnabled(v) self.enabled=v end
function methods:RegisterForDrag(v) self.dragButton=v end
function methods:StartMoving() self.moving=true end
function methods:StopMovingOrSizing() self.moving=false end
function methods:EnableMouse(v) self.mouse=v end
function methods:EnableMouseWheel(v) self.wheel=v end
function methods:CreateTexture(...) return widget(self) end
function methods:CreateFontString(...) return widget(self) end
UIParent=widget()
function CreateFrame(_,_,parent) return widget(parent) end

function methods:ClearAllPoints() self.point=nil end
function methods:SetVertexColor(...) self.color={...} end
function methods:SetRotation(a) self.rotation=a end
function methods:SetWidth(w) self.width=w end
function methods:SetJustifyH(h) self.justify=h end
function methods:SetWordWrap(w) self.wrap=w end
function methods:RegisterEvent(event) self.events=self.events or {};self.events[event]=true end
function methods:UnregisterAllEvents() self.events={} end
local secret=setmetatable({}, {__tostring=function() error("secret formatted") end})
function issecretvalue(v) return rawequal(v,secret) end
local combat,enabled=false,true
function InCombatLockdown() return combat end
function Logres:GetPreference(n) assert(n=="immersionEnabled");return enabled end
local listener
function Logres:SubscribePreferences(f) assert(not listener);listener=f;return function() listener=nil end end
local xpModule
function Logres:RegisterModule(n,m) assert(n=="QuestXP");xpModule=m;return m end
function Logres:GetModule(n) assert(n=="QuestXP");return xpModule end
UnitXP=function() return 40 end;UnitXPMax=function() return 100 end;UnitLevel=function() return 18 end
GetXPExhaustion=function() return 80 end
IsPlayerAtEffectiveMaxLevel=function() return false end
Minimap=setmetatable({}, {__index=function() error("native accessed") end})
local px,py,art,zone=0.5,0.5,2,1416
local tiles={11,12,13,21,22,23}
local layers={{layerWidth=500,layerHeight=300,tileWidth=200,tileHeight=200}}
C_Map={GetBestMapForUnit=function() return zone end,GetMapArtID=function() return art end,
    GetMapWorldSize=function() return 800,400 end,
    GetPlayerMapPosition=function() return {GetXY=function() return px,py end} end,
    GetMapArtLayers=function() return layers end,GetMapArtLayerTextures=function() return tiles end,
    GetMapInfo=function() return {name="Dun Morogh"} end}
assert(loadfile(root.."/Logres/Media/Theme.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/UI/PanelSurface.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/Quest/XP.lua"))("Logres",Logres)
assert(loadfile(root.."/Logres/Navigation/MinimapPreview.lua"))("Logres",Logres)
local c=Logres.AdventurersChart
assert(#frames==1 and not c.root and not Logres.MinimapPreview.root)
assert(c:Toggle());assert(c.root.shown and c.root.clamped and c.model and c.visibleTiles==6)
assert(c.pool[1].texture==11 and c.pool[2].texture==12 and c.pool[6].texture==23)
assert(math.abs(c.pool[3].coords[2]-0.5)<1e-8 and math.abs(c.pool[6].coords[4]-0.5)<1e-8)
assert(math.abs(c.pool[1].width/c.pool[1].height-1.2)<1e-8)
assert(c.model.radius==400 and c.model.sx==328 and c.model.sy==164)
local x,y=c:Project(0.75,0.25,c.generation);assert(x==246 and y==123)
local u,v=c:Unproject(x,y,c.generation);assert(u==0.75 and v==0.25)
assert(not c:Unproject(-1,0,c.generation));assert(not c:Unproject(100,0,c.generation-1))
assert(c.xp.earned==0.4 and c.xp.reserve==0.8 and c.xp.level==18 and not xpModule.baselineXP)
local old=c.generation
for i=1,10 do c:Zoom(1) end
assert(c.zoom==6 and not c.plus.enabled and c.generation>old and not c:Project(.5,.5,old))
assert(#c.pool==6 and c.visibleTiles<=6)
for i=1,10 do c:Zoom(-1) end
assert(c.zoom==1 and not c.minus.enabled)
px,py=.99,.01;c:Refresh();assert(c.model and not c:Unproject(328,0,c.generation))
-- Missing/restricted art clears ALL previously visible tiles and generation.
tiles[2]=secret;assert(not c:Refresh());assert(not c.model and c.visibleTiles==0 and not c.player.shown)
for _,t in ipairs(c.pool) do assert(not t.shown) end
assert(c.xp.earned==.4)
tiles[2]=12;assert(c:Refresh())
local ev=c.root.scripts.OnEvent
c.viewport.scripts.OnDragStart();assert(c.dragging and c.root.moving)
c.viewport.scripts.OnMouseUp(c.viewport,"LeftButton");assert(not c.dragging and c.dragStarts==c.dragStops)
ev(c.root,"PLAYER_STARTED_MOVING");assert(not c.model and not c:Refresh())
ev(c.root,"PLAYER_STOPPED_MOVING");assert(c.model)
ev(c.root,"ZONE_CHANGED_NEW_AREA");assert(not c.model)
zone=1417;art=3;assert(c:Refresh());assert(c.model.mapID==1417 and c.model.artID==3)
GetXPExhaustion=function() return secret end;ev(c.root,"UPDATE_EXHAUSTION");assert(c.xp.reserve==nil and c.xp.earned==.4)
UnitXP=function() return secret end;ev(c.root,"PLAYER_XP_UPDATE","player");assert(not c.xp.earned)
UnitXP=function() return 40 end
IsPlayerAtEffectiveMaxLevel=function() return true end;ev(c.root,"PLAYER_LEVEL_UP");assert(c.xp.reason=="level-cap")
IsPlayerAtEffectiveMaxLevel=function() return false end
c.viewport.scripts.OnDragStart();combat=true;ev(c.root,"PLAYER_REGEN_DISABLED");assert(not c.root.shown and not c.dragging and not listener and not next(c.root.events))
assert(not c:Toggle());combat=nil;assert(c:Toggle())
enabled=false;listener({immersionEnabled=false});assert(not c.root.shown and not listener and not c.model)
enabled=true;Logres.MinimapLiveActive=true;assert(not c:Toggle());Logres.MinimapLiveActive=nil
assert(c:Toggle());c:Hide();assert(not c.root.shown)
-- Explicit aura identity probe, no absence inference, no native mutation.
C_Secrets={ShouldUnitAuraIndexBeSecret=function(_,i) return i==2 end}
C_UnitAuras={GetAuraDataByIndex=function(_,i) assert(i==1);return {spellId=123,name="Ordinary Aura"} end}
local lines={};c:ProbeHearth(function(line) lines[#lines+1]=line end)
assert(c.auraReason=="partial-restricted" and c.auraEvidence[1]=="123 Ordinary Aura")
assert(c:GetDebugStatus().hearthAura1=="123 Ordinary Aura")
print("P0535 actual-source isolated chart tile order, crop, projection, drag, lifecycle, XP/rest and aura evidence PASS")
