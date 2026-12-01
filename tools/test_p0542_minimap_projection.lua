-- Actual production geographic snapshot/projection functions with ordinary
-- fixture data. Does not establish live client geographic alignment.
local root=assert(arg[1])
local modules, Logres={},{}
function Logres:RegisterModule(name,def) modules[name]=def;return def end
function Logres:GetModule(name) return modules[name] end
local secret=setmetatable({}, {__index=function() error("secret indexed") end,
    __tostring=function() error("secret formatted") end})
local function vector(x,y) return {GetXY=function()return x,y end} end
local playerX,playerY,map,miniMap=0.4,0.5,1453,1453
local mapWidth,mapHeight=1000,2000
local radius,zoom,rotating,facing=100,0,false,0
local token,instance,axisFlip=0,0,false
local worldSecret=false
local day=1
local env={Logres=Logres,issecretvalue=function(v)return rawequal(v,secret)end,
    C_Map={GetBestMapForUnit=function()return map end,
        GetPlayerMapPosition=function(m,u) assert(m==map and u=="player");return vector(playerX,playerY) end,
        GetMapWorldSize=function(m) assert(m==map);return mapWidth,mapHeight end,
        GetMapInfo=function(m)return {mapType=3,parentMapID=1415} end,
        GetWorldPosFromMapPos=function(m,v)
            assert(m==map);if worldSecret then return secret,secret end
            local x,y=v:GetXY();return token,vector(3000-y*mapHeight,5000-x*mapWidth*(axisFlip and -1 or 1))
        end},
    C_Minimap={GetUiMapID=function()return miniMap end,GetViewRadius=function()return radius end},
    C_DateAndTime={GetCurrentCalendarTime=function()return {year=2026,month=12,monthDay=day} end},
    C_CVar={GetCVarBool=function(k)assert(k=="rotateMinimap");return rotating end},
    Minimap={GetZoom=function()return zoom end},GetPlayerFacing=function()return facing end,
    CreateVector2D=vector,UnitPosition=function(u)assert(u=="player");return 3000-playerY*mapHeight,5000-playerX*mapWidth,0,instance end,
    GetBuildInfo=function()return "1.60.1","71139" end,time=function()return 1796109851 end}
env._G=env;setmetatable(env,{__index=_G})
assert(loadfile(root..'/Logres/Navigation/QuestieDBNearby.lua','t',env))(nil,Logres)
assert(loadfile(root..'/Logres/Navigation/NavigationSourceProbe.lua','t',env))(nil,Logres)
local P=Logres.MinimapProjection
local function near(x,y)assert(math.abs(x-y)<0.00001,tostring(x).." vs "..tostring(y))end
local view={mapID=map,instanceID=0,floorKey="fixture-floor",generation=1,x=400,y=1000,
    radius=100,width=328,height=200,rotating=false,shape="SQUARE"}
local point={mapID=map,instanceID=0,floorKey="fixture-floor",generation=1,x=450,y=950}
local p=assert(P:Project(view,point));near(p.x,82);near(p.y,50);assert(p.inside)
view.rotating=true;view.facing=math.pi/2
p=assert(P:Project(view,point));near(p.x,82);near(p.y,-50)
view.rotating=false;point.x,point.y=490,1090
assert(P:Project(view,point).inside);view.shape="ROUND";assert(not P:Project(view,point).inside)
view.shape="SQUARE";point.x=510;p=assert(P:Project(view,point));assert(not p.inside and p.x>164)
for _,k in ipairs({"mapID","instanceID","floorKey","generation","x","y"}) do
 local v=point[k];point[k]=secret;assert(not P:Project(view,point));point[k]=v
end
for _,k in ipairs({"mapID","instanceID","floorKey","generation"}) do
 local v=point[k];point[k]=type(v)=="number" and v+1 or "other";assert(not P:Project(view,point));point[k]=v
end
for _,v in ipairs({0,-1,math.huge,0/0,secret})do local old=view.radius;view.radius=v;assert(not P:Project(view,point));view.radius=old end
view.rotating=true;view.facing=nil;assert(not P:Project(view,point));view.rotating=false
assert(not P:Project(secret,point));assert(not P:Project(view,secret))
local nearby=modules.QuestieDBNearby
nearby.moduleEnabled=true;nearby.complete=true;nearby.mapID=map;nearby.areaID=1519;nearby.areaMapping={[map]=1519}
nearby.rows={};for i=1,12 do nearby.rows[i]={npcID=i,x=i/100,y=0.5,questIDs={i,i+100}} end
nearby.questEligibilityCalendarDay=20261201
nearby.questEligibilityCache={[1]={true,"fixture"},[2]={false,"fixture"},[3]={true,"fixture"}}
nearby.observedNoOfferNPCIDs={[3]=true};nearby.questEligibilityChecksThisRefresh=11
nearby.questIDTruncated=true
-- This path must not call native eligibility, index rebuild or change counters.
function nearby:EligibilityForQuest()error("unexpected eligibility mutation")end
local rows=nearby:GetQuestGeographySnapshot(map)
assert(rows.status=="index-partial" and #rows.rows==12 and rows.cachedEligible==1 and rows.unknown==20)
assert(rows.rows[1].questIDs[1].status=="cached-eligible" and rows.rows[2].questIDs[1].status=="cached-rejected")
assert(rows.rows[3].questIDs[1].status=="vetoed" and rows.rows[3].questIDs[2].status=="vetoed")
assert(nearby.questEligibilityChecksThisRefresh==11)
rows.rows[1].questIDs[1].questID=99;assert(nearby.rows[1].questIDs[1]==1)
day=2;assert(nearby:GetQuestGeographySnapshot(map).cachedEligible==0);day=1
assert(nearby:GetQuestGeographySnapshot(123).status=="map-context-unverified")
assert(nearby:GetQuestGeographySnapshot(secret).status=="map-context-unverified")
nearby.complete=false;assert(nearby:GetQuestGeographySnapshot(map).status=="index-unavailable");nearby.complete=true
local intent={width=328,height=328,shape="SQUARE",zoom=0}
modules.NativeAccess={GetLiveProjectionIntent=function()return intent end}
local probe=modules.NavigationSourceProbe
probe.currentMapID=999;probe.captureCount=7;probe.secretSkipCount=2
local logs={};local function capture() return probe:CaptureMinimapProjection(function(line) logs[#logs+1]=line end) end
local s=capture();assert(s.reason=="ordinary-world-basis-candidate",s.reason)
assert(s.alignment=="UNVERIFIED" and s.floorEvidence=="UNVERIFIED" and s.worldToken==0 and s.instanceID==0)
assert(s.sampleTime==1796109851 and s.build=="71139" and s.geographyRows==12 and s.geographyCachedEligible==1)
near(s.eastNorth,0);near(s.eastWest,-1);near(s.southNorth,-1);near(s.southWest,0);near(s.playerResidual,0)
assert(probe.currentMapID==999 and probe.captureCount==7 and probe.secretSkipCount==2)
assert(probe.minimapProjectionSample==s and probe.minimapProjectionCount==1 and #logs>20)
zoom=2;assert(capture().reason=="map-or-view-unavailable");zoom=0
miniMap=111;assert(capture().reason=="map-or-view-unavailable");miniMap=map
rotating=true;facing=secret;assert(capture().reason=="map-or-view-unavailable");facing=math.pi
assert(capture().reason=="ordinary-world-basis-candidate");rotating=false
worldSecret=true;assert(capture().reason=="world-conversion-inconsistent");worldSecret=false
axisFlip=true;assert(capture().reason=="world-axis-unverified");axisFlip=false
instance=2;assert(capture().reason=="player-world-mismatch");instance=0
intent.shape="UNKNOWN";assert(capture().reason=="shape-unverified");intent=nil
assert(capture().reason=="live-lease-unavailable")
print("P0542 actual-source projection, context guards, manual world basis, provider snapshot/cache isolation PASS; live alignment UNVERIFIED")
