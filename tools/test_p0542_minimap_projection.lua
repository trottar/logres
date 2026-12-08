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
miniMap=111;assert(capture().reason=="minimap-map-mismatch");miniMap=map
rotating=true;facing=secret;assert(capture().reason=="map-or-view-unavailable");facing=math.pi
assert(capture().reason=="ordinary-world-basis-candidate");rotating=false
worldSecret=true;assert(capture().reason=="world-conversion-inconsistent");worldSecret=false
axisFlip=true;assert(capture().reason=="world-axis-unverified");axisFlip=false
instance=2;assert(capture().reason=="player-world-mismatch");instance=0
intent.shape="UNKNOWN";assert(capture().reason=="shape-unverified");intent=nil
assert(capture().reason=="live-lease-unavailable")
print("P0542 actual-source projection, context guards, manual world basis, provider snapshot/cache isolation PASS; live alignment UNVERIFIED")
-- P0543: absent optional map ID permits ONLY independently corroborated basis.
intent={width=328,height=328,shape="SQUARE",zoom=0}
miniMap=nil;s=capture();assert(s.reason=="ordinary-world-basis-candidate" and s.minimapMapStatus=="absent")
assert(s.mapIdentityEvidence=="world-corroborated-without-minimap-id" and s.floorEvidence=="UNVERIFIED")
local getter=env.C_Minimap.GetUiMapID;env.C_Minimap.GetUiMapID=nil
s=capture();assert(s.reason=="ordinary-world-basis-candidate" and s.minimapMapStatus=="api-unavailable")
instance=2;assert(capture().reason=="player-world-mismatch");instance=0
worldSecret=true;assert(capture().reason=="world-conversion-inconsistent");worldSecret=false
axisFlip=true;assert(capture().reason=="world-axis-unverified");axisFlip=false
env.C_Minimap.GetUiMapID=function()error("restricted")end
assert(capture().reason=="minimap-map-unverified")
env.C_Minimap.GetUiMapID=getter;miniMap=secret;assert(capture().reason=="minimap-map-unverified")
miniMap=0;assert(capture().reason=="minimap-map-invalid");miniMap=map
assert(capture().mapIdentityEvidence=="matched-minimap-map")
-- Fresh query uses the existing production eligibility engine, not the stale cache.
local active,complete={},{}
env.C_QuestLog={IsOnQuest=function(id)return active[id]==true end,
 IsQuestFlaggedCompleted=function(id)return complete[id]==true end}
env.QuestDB={Get=function(id,key)if key=="name" then return "quest" end end}
env.LibQuestieDB={RequireContract=function()return true end}
env.UnitLevel=function()return 20 end
nearby.rows={{npcID=1,x=.4,y=.5,questIDs={1,2}}, {npcID=1,x=.9,y=.5,questIDs={1,2}},
 {npcID=2,x=.41,y=.5,questIDs={3}}, {npcID=3,x=.42,y=.5,questIDs={4}},
 {npcID=4,x=.43,y=.5,questIDs={5}}, {npcID=5,x=.44,y=.5,questIDs={6}}}
nearby.observedNoOfferNPCIDs={[3]=true};active[2]=true;complete[5]=true
local query=nearby:QueryQuestGeography(map,.4,.5,1000,2000,200,{[6]=true})
assert(#query.rows==3 and query.vetoed==1 and query.checked==4,query.status..":"..#query.rows..":"..query.checked)
assert(#query.rows[1].questIDs==1 and query.rows[1].questIDs[1]==1 and query.rows[2].x==.9)
assert(nearby.questEligibilityCache[2][1]==false and nearby.questEligibilityChecksThisRefresh==11)
active[1]=true;query=nearby:QueryQuestGeography(map,.4,.5,1000,2000,200,{[6]=true});assert(#query.rows==1)
active[1]=nil
assert(#nearby:QueryQuestGeography(secret,.4,.5,1000,2000,200,{}).rows==0)
local D=Logres.QuestOpportunityDensity
local function row(n,x,y,ids)return {mapID=map,npcID=n,x=x,y=y,questIDs=ids}end
local model=D:Build(map,1000,1000,.4,.5,100,{row(1,.4,.5,{1})},{})
assert(#model.cells==1);local cell=model.cells[1];near(cell.weight,1)
near(D:Opacity(model,cell.x,cell.y),.28*(1-math.exp(-.8)))
assert(D:Opacity(model,cell.x+136,cell.y)==0)
local dup=D:Build(map,1000,1000,.4,.5,100,{row(1,.4,.5,{1,1}),row(1,.4,.5,{1})},{})
near(dup.cells[1].weight,1)
local alt=D:Build(map,1000,1000,.4,.5,100,{row(1,.4,.5,{1}),row(1,.48,.5,{1})},{})
assert(#alt.cells==2);near(alt.cells[1].weight,.5);near(alt.cells[2].weight,.5)
local multi=D:Build(map,1000,1000,.4,.5,100,{row(1,.4,.5,{1,2})},{})
near(multi.cells[1].weight,1.2)
local native=D:Build(map,1000,1000,.4,.5,100,{row(1,.4,.5,{1})},{{questID=1,x=.48,y=.5}})
assert(#native.cells==1 and native.cells[1].x>450);near(native.cells[1].weight,1)
local shared=D:Build(map,1000,1000,.4,.5,100,{row(1,.4,.5,{1}),row(2,.48,.5,{1})},{})
near(shared.cells[1].weight,.5);near(shared.cells[2].weight,.5)
local saturated=D:Build(map,1000,1000,.4,.5,100,{row(1,.4,.5,{1,2}),row(2,.4,.5,{3})},{})
near(saturated.cells[1].weight,1.5);assert(D:Opacity(saturated,cell.x,cell.y)<.28)
assert(#D:Build(map,1000,1000,.4,.5,100,{row(1,secret,.5,{1})},{}).cells==0)
assert(D:Opacity(secret,0,0)==nil)
s=capture();assert(s.densityChecks>0 and s.densityProviderRows>0 and s.densityCells>0 and s.densityCenterAlpha>=0)
local requests=0
local oldRead=env.C_QuestLog.IsOnQuest
env.C_QuestLog.GetQuestsOnMap=function(m)
 assert(m==map);return {{questID=6,mapID=map,x=.45,y=.5,isQuestStart=true},
 {questID=2,mapID=map,x=.46,y=.5,isQuestStart=false},
 {questID=5,mapID=map,x=.46,y=.5,isQuestStart=true},
 {questID=999,mapID=map,x=.46,y=.5,isQuestStart=true}}
end
env.C_QuestLog.IsOnQuest=function(id)if id==999 then return secret end;return oldRead(id) end
env.C_QuestLine={GetAvailableQuestLines=function()return {} end,RequestQuestLinesForMap=function() requests=requests+1 end}
s=capture();assert(s.densityNativeRows==1 and s.densityAcceptedRows==1 and requests==0)
assert(s.densityMapStatus=="ordinary-list" and s.densityLineStatus=="ordinary-list")
-- P0554: optional readiness is positive ordinary true only, live scratch only.
local probe=modules.NavigationSourceProbe
local function readiness(value,enabled,fail)
    local scratch={currentMapID=map,playerX=.4,playerY=.5,mapWidth=1000,mapHeight=2000,
        viewRadius=100,secretSkipCount=0,failureCount=0,captureTurnInPlacement=enabled}
    local result={mapID=map,playerX=.4,playerY=.5,mapWidth=1000,mapHeight=2000,radius=100}
    env.C_QuestLog.ReadyForTurnIn=function(id) assert(id==2);if fail then error("unavailable") end;return value end
    local _,accepted=probe:CaptureQuestDensityEvidence(scratch,result)
    assert(#accepted==1 and accepted[1].questID==2)
    return accepted[1].readyForTurnIn
end
assert(readiness(true,true)==true and readiness(true,false)==nil)
assert(readiness(false,true)==nil and readiness(secret,true)==nil and readiness(1,true)==nil and readiness(nil,true)==nil and readiness(true,true,true)==nil)
env.C_QuestLog.ReadyForTurnIn=nil
print("P0554 actual quest map readiness classification PASS")
local prior=nearby.rows;nearby.rows={}
for i=1,80 do nearby.rows[i]={npcID=100+i,x=.4,y=.5,questIDs={100+i}} end
local bounded=nearby:QueryQuestGeography(map,.4,.5,1000,2000,200,{})
assert(bounded.checked==64 and bounded.limited and bounded.status=="query-partial" and #bounded.rows==64)
-- P0553: actual provider continuation, no repeated checks across a generation.
local function batchQuery(job, native)
    return nearby:QueryQuestGeography(map,.4,.5,1000,2000,200,native or {},job)
end
local priorTruncated=nearby.questIDTruncated;nearby.questIDTruncated=false
local calls={};local priorGet=env.QuestDB.Get
function env.QuestDB.Get(id,key) if key=="name" then calls[id]=(calls[id] or 0)+1 end;return priorGet(id,key) end
local job={};local first=batchQuery(job)
assert(first.checked==64 and first.totalChecked==64 and first.pending and first.passes==1 and first.status=="query-partial")
local second=batchQuery(job)
assert(second.checked==16 and second.totalChecked==80 and second.passes==2 and not second.pending and not second.limited and second.status=="home-zone-index" and #second.rows==80)
for _,n in pairs(calls) do assert(n==1,"eligibility repeated in same generation") end
assert(nearby.questEligibilityChecksThisRefresh==11,"compass cache budget changed")
-- An ordinary rejected quest stays rejected; no memo-based stale promotion.
complete[101]=true;job={};first=batchQuery(job);second=batchQuery(job)
assert(second.totalChecked==80 and second.withheld==1 and #second.rows==79)
complete[101]=nil
-- Strict day/revision/row identity/native-offer generation guards.
for _,kind in ipairs({"day","revision","rows","nativeIDs","origin","state"}) do
    job={};assert(batchQuery(job).pending)
    local oldRows,oldDay,oldRev,oldState=nearby.rows,day,nearby.questGeographyRevision,nearby.state
    if kind=="day" then day=day+1 elseif kind=="revision" then nearby.questGeographyRevision=(oldRev or 0)+1
    elseif kind=="rows" then nearby.rows={table.unpack(oldRows)} elseif kind=="state" then nearby.state="fixture-state-changed" end
    local refused=kind=="origin" and nearby:QueryQuestGeography(map,.401,.5,1000,2000,200,{},job)
        or batchQuery(job,kind=="nativeIDs" and {[999]=true} or {})
    assert(refused.batchReason=="generation-invalidated" and refused.limited and not refused.pending and #refused.rows==0,kind)
    nearby.rows,day,nearby.questGeographyRevision,nearby.state=oldRows,oldDay,oldRev,oldState
end
-- No unbounded retries after four passes; >256 unique NPC quests remains partial.
nearby.rows={};for i=1,270 do nearby.rows[i]={npcID=100+i,x=.4,y=.5,questIDs={100+i}} end
job={};for pass=1,4 do
    local b=batchQuery(job);assert(b.checked==64 and b.totalChecked==64*pass and b.passes==pass and b.limited and b.pending==(pass<4))
    assert((b.budgetSubset==true)==(pass==4) and #b.rows==64*pass)
end
local exhausted=batchQuery(job);assert(exhausted.batchReason=="generation-invalidated" and not exhausted.budgetSubset)
-- P0556: actual provider -> scratch capture -> geographic model. A terminal
-- subset keeps only positively evaluated offers; no pending publication.
local function subsetCapture(batch)
    local scratch={currentMapID=map,playerX=.4,playerY=.5,mapWidth=1000,mapHeight=2000,
        viewRadius=100,secretSkipCount=0,failureCount=0,densityBatch=batch}
    local result={mapID=map,playerX=.4,playerY=.5,mapWidth=1000,mapHeight=2000,radius=100}
    local m,accepted=probe:CaptureQuestDensityEvidence(scratch,result)
    return result,m,accepted
end
-- 270 local historical IDs; first 250 completed, with one explicitly active.
-- Only six evaluated new IDs could contribute to the terminal subset.
for i=101,350 do complete[i]=true end
active[351]=true
job={};for pass=1,4 do
    local r,m,a=subsetCapture(job)
    assert(r.densityPasses==pass and r.densityTotalChecks==pass*64 and #a==1)
    assert(r.densityStatus=="query-partial" and r.densityLimited==true)
    assert(r.densityBudgetSubset==(pass==4))
    if pass<4 then assert(r.densityPending and #m.cells==0 and m.status=="pending")
    else assert(not r.densityPending and r.densityProviderRows==5 and m.status=="chart-candidate" and #m.cells>0) end
end
local r=subsetCapture(nil);assert(not r.densityBudgetSubset and r.densityPasses==1)
local r=subsetCapture(job);assert(not r.densityBudgetSubset and r.densityBatchReason=="generation-invalidated")
for i=101,350 do complete[i]=nil end;active[351]=nil
print("P0556 actual provider/capture terminal subset, positive-only rows, manual isolation PASS")
-- Failed eligibility or unavailable calendar never authorizes continuation.
nearby.rows={};for i=1,80 do nearby.rows[i]={npcID=100+i,x=.4,y=.5,questIDs={100+i}} end
local calendar=env.C_DateAndTime;env.C_DateAndTime=nil
local noClock=batchQuery({});assert(noClock.checked==64 and noClock.limited and not noClock.pending and not noClock.budgetSubset);env.C_DateAndTime=calendar
local oldCheck=env.C_QuestLog.IsOnQuest;env.C_QuestLog.IsOnQuest=function(id)if id==101 then return true end;return oldCheck(id) end
job={};local b=batchQuery(job);assert(b.pending);b=batchQuery(job);assert(#b.rows==79 and b.withheld==1);env.C_QuestLog.IsOnQuest=oldCheck
nearby.rows=prior;nearby.questIDTruncated=priorTruncated
print("P0553 provider finite batches, no repeated eligibility, total cap, negative memo, generation cancellation, unavailable calendar PASS")
-- Same map ID/instance is insufficient if actual player coordinates disagree.
miniMap=nil
local oldUnitPosition=env.UnitPosition
env.UnitPosition=function(u)local n,w,z,i=oldUnitPosition(u);return n+6,w,z,i end
s=capture();assert(s.reason=="player-world-mismatch" and s.mapIdentityEvidence=="UNVERIFIED")
env.UnitPosition=oldUnitPosition;miniMap=map
local oldTime=env.time;env.time=function()return secret end;env.GetServerTime=function()return 1796144500 end
assert(capture().sampleTime==1796144500);env.time=oldTime
-- Cap the actual cell pool, retain padded offscreen tails, use world-stable cells.
local dense={}
for y=0,11 do for x=0,11 do
 local id=y*12+x+1;dense[#dense+1]=row(id,(1000+32*x)/3000,(1000+32*y)/3000,{id})
end end
local capped=D:Build(map,3000,3000,.4,.4,1000,dense,{})
assert(#capped.cells==128 and capped.status=="model-partial")
local tail=D:Build(map,1000,1000,.4,.5,100,{row(1,.54,.5,{1})},{})
assert(#tail.cells==1 and tail.cells[1].x>500 and D:Opacity(tail,500,tail.cells[1].y)>0)
local stable=D:Build(map,1000,1000,.41,.51,100,{row(1,.54,.5,{1})},{})
near(stable.cells[1].x,tail.cells[1].x);near(stable.cells[1].y,tail.cells[1].y)
print("P0543 actual-source optional map identity, fresh isolated eligibility and Gaussian model PASS; no live rendering")
-- P0544 moving view reads must not run a fresh source query or overwrite the
-- last explicit panel sample. Shared world corroboration still applies.
local owner=modules.NavigationSourceProbe
local savedSample,savedCount=owner.minimapProjectionSample,owner.minimapProjectionCount
local savedQuery=nearby.QueryQuestGeography
nearby.QueryQuestGeography=function() error("movement queried provider") end
local savedRead=env.C_QuestLog.GetQuestsOnMap
env.C_QuestLog.GetQuestsOnMap=function() error("movement queried quest source") end
local live=owner:ReadMinimapProjection(nil,false)
assert(live.reason=="ordinary-world-basis-candidate" and live.densityStatus=="not-sampled",live.reason)
assert(owner.minimapProjectionSample==savedSample and owner.minimapProjectionCount==savedCount)
nearby.QueryQuestGeography=savedQuery;env.C_QuestLog.GetQuestsOnMap=savedRead
print("P0544 live view is shared read-only geometry, no eligibility rescan or manual sample overwrite PASS")

;(function()
    local old=env.C_Map.GetMapInfo
    local mapType,infoID=4,map
    env.C_Map.GetMapInfo=function()return {mapType=mapType,mapID=infoID,parentMapID=1415} end
    local v=probe:ReadMinimapProjection(nil,false)
    assert(v.instanceLocalMap==true,"exact local map ID not admitted")
    mapType=5;assert(probe:ReadMinimapProjection(nil,false).instanceLocalMap==true)
    mapType=3;assert(probe:ReadMinimapProjection(nil,false).instanceLocalMap==true)
    mapType=2;assert(probe:ReadMinimapProjection(nil,false).instanceLocalMap==false)
    mapType=4;infoID=map+1;assert(probe:ReadMinimapProjection(nil,false).instanceLocalMap==false)
    infoID=secret;assert(probe:ReadMinimapProjection(nil,false).instanceLocalMap==false)
    env.C_Map.GetMapInfo=old
    print("P0610 native local map identity, supported map types and refusal PASS")
end)()
