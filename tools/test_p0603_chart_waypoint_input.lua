-- Actual projection and chart-owned input functions; native APIs are mocked.
local root=assert(arg[1]);local L={Theme={mediaRoot="media/",activeQuest={ambientFont="GameFontNormal"}}}
local modules={}
function L:RegisterModule(name,m) modules[name]=m;return m end
function L:GetModule(name) return modules[name] end
local secret=setmetatable({}, {__index=function() error("secret read") end,__tostring=function()error("secret formatted")end})
function issecretvalue(v)return rawequal(v,secret)end
assert(loadfile(root..'/Logres/Navigation/NavigationSourceProbe.lua'))(nil,L)
assert(loadfile(root..'/Logres/Navigation/MinimapPreview.lua'))(nil,L)
local P,O=L.MinimapProjection,L.LiveMinimapQuests
local base={mapID=1436,instanceID=0,floorKey="outdoor-zone:1436",generation=1,x=400,y=1000,
    radius=100,width=328,height=328,mapWidth=1000,mapHeight=2000,rotating=false,shape="SQUARE",
    facing=0,zoom=0,surfaceScope="outdoor-zone-trial",combat=false,build="71309"}
local function copy(v)local t={};for k,x in pairs(v)do t[k]=x end;return t end
local function near(a,b)assert(math.abs(a-b)<1e-6,tostring(a).." ~= "..tostring(b))end
for z=0,5 do for _,angle in ipairs({0,.4,math.pi/2,math.pi,5.8})do
    local v=copy(base);v.zoom=z;v.radius=233.333/(1+z);v.rotating=angle~=0;v.facing=angle
    for _,offset in ipairs({{0,0},{.6,.4},{-.8,.5},{.3,-.9},{-.3,-.5}})do
        local x,y=offset[1]*v.radius,offset[2]*v.radius
        local a={mapID=v.mapID,instanceID=v.instanceID,floorKey=v.floorKey,generation=v.generation,x=v.x+x,y=v.y+y}
        local q=assert(P:Project(v,a));if q.inside then local k=assert(P:Unproject(v,q.x,q.y));near(k.x,a.x/v.mapWidth);near(k.y,a.y/v.mapHeight)end
    end
end end
assert(not P:Unproject(base,165,0));assert(not P:Unproject(base,0,-165))
local v=copy(base);v.shape="ROUND";assert(not P:Unproject(v,150,150))
v=copy(base);v.x=5;assert(not P:Unproject(v,-100,0));v=copy(base);v.mapWidth=secret;assert(not P:Unproject(v,0,0))
assert(not P:Unproject(base,secret,0));assert(not P:Unproject(secret,0,0))
local methods={}
local function frame(parent)return setmetatable({parent=parent,shown=true,scripts={}}, {__index=methods})end
function CreateFrame(_,_,parent)return frame(parent)end
function methods:Hide()self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
function methods:Show()self.shown=true end
function methods:IsShown()return self.shown end
function methods:IsVisible()return self.shown and (not self.parent or self.parent:IsVisible())end
function methods:SetAllPoints(f)self.anchor=f end
function methods:SetFrameStrata(s)self.strata=s end
function methods:SetFrameLevel(n)self.level=n end
function methods:SetFixedFrameStrata(v)self.fixedStrata=v end
function methods:SetFixedFrameLevel(v)self.fixedLevel=v end
function methods:EnableMouse(v)self.mouse=v end
function methods:EnableMouseWheel(v)self.wheel=v end
function methods:SetMouseClickEnabled(v)self.click=v end
function methods:SetMouseMotionEnabled(v)self.motion=v end
function methods:SetPropagateMouseClicks(v)self.clickPropagate=v end
function methods:SetPropagateMouseMotion(v)self.motionPropagate=v end
function methods:IsMouseClickEnabled()return self.click end
function methods:IsMouseMotionEnabled()return self.motion end
function methods:CreateFontString()return frame(self)end
function methods:CreateTexture()return frame(self)end
function methods:SetPoint(...)end
function methods:SetTextColor(...)end
function methods:SetText(t)self.text=t end
function methods:SetColorTexture(...)end
function methods:SetHeight(h)end
function methods:SetWidth(w)end
function methods:SetScript(event,fn)self.scripts[event]=fn end
function methods:GetCenter()return 500,400 end
function methods:GetEffectiveScale()return .8 end
local ctrl,alt,shift,locked,held,rule=false,false,false,false,false,false
local px,py=400,320
function IsControlKeyDown()return ctrl end
function IsAltKeyDown()return alt end
function IsShiftKeyDown()return shift end
function InCombatLockdown()return locked end
function IsMouseButtonDown()return held end
function GetCursorPosition()return px,py end
Enum={GameRule={WorldMapTrackingPinDisabled=2}}
C_GameRules={IsGameRuleActive=function(id)assert(id==2);return rule end}
local waypoint,sets,clears,refused,allowed=nil,0,0,false,true
UiMapPoint={CreateFromCoordinates=function(id,x,y)return {uiMapID=id,position={GetXY=function()return x,y end}}end}
local nativeMode,readbackMode,readbackID="ordinary","ordinary",nil
local directReads,mappedReads=0,0
C_Map={GetUserWaypoint=function()
        if waypoint==nil or waypoint==secret then return waypoint end
        if nativeMode=="secret-map" then return {uiMapID=secret} end
        return setmetatable({uiMapID=readbackID or waypoint.uiMapID},{__index=function(_,key)
            if key=="position" then directReads=directReads+1;error("native point.position unavailable") end
        end})
    end,CanSetUserWaypointOnMap=function()return allowed end,
    GetUserWaypointPositionForMap=function(id)
        mappedReads=mappedReads+1
        if not waypoint or waypoint==secret or id~=waypoint.uiMapID then return nil end
        if readbackMode=="nil" then return nil end
        if readbackMode=="secret" then return secret end
        if readbackMode=="secret-x" then return {GetXY=function()return secret,.5 end} end
        if readbackMode=="error" then error("mapped getter unavailable") end
        if readbackMode=="bad-coordinate" then return {GetXY=function()return 2,.5 end} end
        if readbackMode=="wrong-position" then return {GetXY=function()return .1,.1 end} end
        return waypoint.position
    end,
    SetUserWaypoint=function(p)if refused then return false end;assert(not locked and ctrl);sets=sets+1;waypoint=p;return true end,
    ClearUserWaypoint=function()assert(not locked and ctrl);clears=clears+1;waypoint=nil end}
local s=L.MinimapPreview:NewLiveShell();s.root=frame();s.CanWaypointInput=function(_,view)return not view or view.build=="71309" end
O.root=frame();O.running=true;O.presented=true;O.shellRoot=s.root;O.lastDraw=copy(base)
local current=copy(base);function O:Context()return copy(current)end
local function update()s:UpdateWaypointInput()end
update();assert(not s.waypointInput)
ctrl=true;held=true;update();assert(not s.waypointInput);held=false;update()
local f=assert(s.waypointInput);assert(f:IsShown() and f.anchor==O.root and f.click and f.motion and not f.wheel and not f.clickPropagate and not f.motionPropagate)
local function down(b)f.scripts.OnMouseDown(f,b)end
local function up(b)f.scripts.OnMouseUp(f,b)end
local function click(b)down(b);up(b)end
click("LeftButton");assert(sets==1 and waypoint.uiMapID==1436 and s.waypointResult=="waypoint-placed");local x,y=waypoint.position:GetXY();near(x,.4);near(y,.5)
px,py=400+82*.8,320+41*.8;click("LeftButton");assert(sets==2);x,y=waypoint.position:GetXY();near(x,.45);near(y,.4875)
assert(s.waypointResult=="waypoint-placed" and mappedReads==3 and directReads==0)
-- Unreadable existing position must not replace/clear native state. Preserve
-- previous waypoint, with a specific refusal reason and no retry.
local original=waypoint
for _,mode in ipairs({"nil","secret","secret-x","error","bad-coordinate"}) do
    readbackMode=mode;click("LeftButton");assert(sets==2 and waypoint==original and s.waypointResult=="waypoint-source-position-unverified")
    click("RightButton");assert(clears==0 and waypoint==original and s.waypointResult=="waypoint-source-position-unverified")
end
readbackMode="ordinary";nativeMode="secret-map";click("LeftButton");assert(sets==2 and waypoint==original and s.waypointResult=="waypoint-source-map-unverified");nativeMode="ordinary"
readbackID=999;click("LeftButton");assert(sets==2 and waypoint==original and s.waypointResult=="waypoint-source-position-unverified");readbackID=nil
refused=true;click("LeftButton");assert(sets==2 and waypoint==original and clears==0 and s.waypointResult=="waypoint-place-refused");refused=false
click("RightButton");assert(clears==1 and waypoint==nil and s.waypointResult=="waypoint-cleared");click("RightButton");assert(clears==1)
-- Release, movement, combat, wrong button, restricted source, map/zoom changes.
down("LeftButton");ctrl=false;update();assert(not f:IsShown() and not s.waypointGesture);up("LeftButton");assert(sets==2)
ctrl=true;update();down("LeftButton");px=px+10;up("LeftButton");assert(sets==2 and s.waypointResult=="waypoint-gesture-cancelled")
down("LeftButton");locked=true;up("LeftButton");assert(sets==2);update();assert(not f:IsShown());locked=false;update()
down("LeftButton");up("RightButton");assert(clears==1 and sets==2)
down("LeftButton");current.zoom=1;up("LeftButton");assert(sets==2);current.zoom=0
waypoint=secret;click("LeftButton");assert(sets==2 and s.waypointResult=="waypoint-source-unverified");waypoint=nil
allowed=false;click("LeftButton");assert(sets==2 and s.waypointResult=="waypoint-place-unavailable");allowed=true
refused=true;click("LeftButton");assert(sets==2 and s.waypointResult=="waypoint-place-refused");refused=false
rule=true;update();assert(not f:IsShown());rule=false;update();assert(f:IsShown())
alt=true;update();assert(not f:IsShown());alt=false;shift=true;update();assert(not f:IsShown());shift=false;update()
current.surfaceScope="indoor-zone-comparison";update();assert(not f:IsShown());current.surfaceScope=base.surfaceScope;update()
current.build="unknown";update();assert(not f:IsShown());current.build=base.build;update();assert(f:IsShown())
-- Real mode cancel preserves native state and removes pending gesture.
down("LeftButton");s:CancelWaypointInput();up("LeftButton");assert(sets==2 and not f:IsShown() and not O.waypointShell)
-- An initial write with a mismatched post-write readback is not PASS and
-- does not trigger a speculative retry or a destructive clear.
ctrl=true;update();assert(f:IsShown());readbackMode="wrong-position"
click("LeftButton");assert(sets==3 and clears==1 and s.waypointResult=="waypoint-place-unconfirmed")
readbackMode="ordinary";click("RightButton");assert(clears==2 and not waypoint)
-- The point's own native map may differ from the destination map. Validate
-- its mapped coordinates in its own map before atomically replacing it.
waypoint=UiMapPoint.CreateFromCoordinates(1415,.2,.4);click("LeftButton")
assert(sets==4 and waypoint.uiMapID==1436 and s.waypointResult=="waypoint-placed")
assert(directReads==0)
print("P0603/P0604 round-trip projection, scaled cursor, native map readback, place/relocate/clear, refusal, no direct native position reads PASS; client UNVERIFIED")
