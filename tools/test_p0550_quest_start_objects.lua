-- Actual bounded object index, query, geographic model and atlas sampling.
local root=assert(arg[1]);local modules,L={},{}
L.Theme={mediaRoot="Interface\\AddOns\\Logres\\Media\\",minimapQuestField={texture="fixture"}}
function L:RegisterModule(name,def) modules[name]=def;return def end
function L:GetModule(name)return modules[name]end
local secret=setmetatable({},{__index=function()error('secret indexed')end,__tostring=function()error('secret formatted')end})
local map,level,race=1436,16,1
local ids={};for i=1,195 do ids[i]=i end
for _,id in ipairs({415106,415107,417072,500001,500002,500003,500004,500005})do ids[#ids+1]=id end
local data={
 [415106]={starts={79007},spawns={[17]={{46.36,73.9}}}},
 [415107]={starts={79008},spawns={[40]={{37.41,50.7}}}},
 [417072]={starts={79192},spawns={[17]={{46.39,73.82}}}},
 [500001]={starts={80001},spawns={[40]={{41,53,secret}}}},
 [500002]={starts={80002},spawns={[40]={{41,53,2}}}},
 [500003]={starts={80003},spawns={[40]={{41,53}}},faction=4},
 [500004]={starts={80004},spawns={[40]={{41,53}}},waypoints={[40]={{41,53}}}},
 [500005]={starts=secret},
}
local objectsRead,startsRead=0,0
local object={GetAllIds=function()objectsRead=objectsRead+1;return ids end,
 questStarts=function(id)startsRead=startsRead+1;return data[id] and data[id].starts end,
 spawns=function(id)return data[id].spawns end,factionID=function(id)return data[id].faction or 0 end,
 waypoints=function(id)return data[id].waypoints end}
local areaMap={'return {'};for i=1,54 do if i~=36 then areaMap[#areaMap+1]='['..(1400+i)..']='..i..',' end end
areaMap[#areaMap+1]='[1436]=40,}'
local active,completed={},{}
local questRows={[79008]={requiredLevel=14,requiredRaces=1,nextQuestInChain=79192},[79007]={requiredRaces=2},[79192]={preQuestSingle={79008}},[500]={}}
local env={issecretvalue=function(v)return rawequal(v,secret)end,Logres=L,
 LibQuestieDB={readMode='source',flavor={name='Forever'},RequireContract=function(v)return v<=5 end,
  Enum={raceMaskById={[1]=1,[2]=2}},Support={Get=function()return {private={uiMapIdToAreaId=table.concat(areaMap,'\n')}}end}},
 NpcDB={GetAllIds=function()return {415107}end,zoneID=function()return 40 end,questStarts=function()return {500}end,
  spawns=function()return {[40]={{41.4,53.3}}}end,name=function()return 'Fixture NPC'end},ObjectDB=object,
 QuestDB={Get=function(id,key)local row=questRows[id];if key=='name' then return row and 'fixture quest' end;return row and row[key] end},
 UnitLevel=function()return level end,UnitRace=function()return 'fixture','fixture',race end,
 C_QuestLog={IsOnQuest=function(id)return active[id] or false end,IsQuestFlaggedCompleted=function(id)return completed[id] or false end,
    GetQuestsOnMap=function()return {}end},C_QuestLine={GetAvailableQuestLines=function()return {}end},
 C_Map={GetBestMapForUnit=function()return map end,GetMapInfo=function()return nil end},
 CreateFrame=function()return {RegisterEvent=function(self,e)self[e]=true end,SetScript=function(self,k,cb)self[k]=cb end}end}
env._G=env;setmetatable(env,{__index=_G})
assert(loadfile(root..'/Logres/Navigation/QuestieDBNearby.lua','t',env))(nil,L)
assert(loadfile(root..'/Logres/Navigation/NavigationSourceProbe.lua','t',env))(nil,L)
assert(loadfile(root..'/Logres/Navigation/MinimapPreview.lua','t',env))(nil,L)
local N=modules.QuestieDBNearby;N:OnInitialize();N.moduleEnabled=true;N:StartIndex('fixture')
assert(N.scanning and N.objectIndexStatus=='indexing' and objectsRead==1)
N:ScanChunk();assert(N.complete and N.state=='ready' and #N.rows==1 and N.scanning)
assert(#N:GetQuestGeographySnapshot(map).rows==1,'unpublished objects leaked')
local rev=N.questGeographyRevision
N:ScanChunk();assert(startsRead==96 and N.scanning)
N:ScanChunk();assert(startsRead==192 and N.scanning)
N:ScanChunk();assert(not N.scanning and N.frame.OnUpdate==nil and N.questGeographyRevision==rev+1)
assert(N.objectIndexStatus=='ready-partial' and #N.objectRows==1 and N.objectWithheld==4)
assert(N.objectRows[1].objectID==415107 and N.objectRows[1].npcID==nil and math.abs(N.objectRows[1].x-.3741)<1e-9)
assert(#N.rows==1 and #N.serviceRows==0)
N:StartIndex('same-map');assert(objectsRead==1,'same-map rescan')
local function query(native)return N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,native or {})end
local q=query();assert(q.status=='home-zone-index' and q.checked==1 and q.objectChecked==1 and q.objectRows==1 and #q.rows==2)
assert(q.nearestObjectID==415107 and q.nearestObjectQuestID==79008 and q.nearestObjectReason=='player-requirements-satisfied')
local D=L.QuestOpportunityDensity;local model=D:Build(map,3500,2333.333,.414,.533,233.333,q.rows,{})
assert(#model.cells==2,'typed IDs collided')
local atObject=D:Opacity(model,.3741*3500,.507*2333.333)
assert(atObject>.14,'eligible object density too weak')
local R=L.MinimapQuestRegions
local view={mapID=map,instanceID=0,floorKey='fixture',generation=1,x=.414*3500,y=.533*2333.333,radius=233.333,width=328,height=328,rotating=false,shape='SQUARE'}
local mesh=R:PrepareMesh(model,view);assert(mesh.peak>.9 and next(mesh.tiles),'eligible object field absent')
N.observedNoOfferNPCIDs={[415107]=true};q=query();assert(q.vetoed==1 and q.objectRows==1 and #q.rows==1)
local only=D:Build(map,3500,2333.333,.414,.533,233.333,q.rows,{})
assert(#only.cells==1 and D:Opacity(only,.3741*3500,.507*2333.333)>.14)
assert(next(R:PrepareMesh(only,view).tiles),'object-only field absent')
N.observedNoOfferNPCIDs={}
local probe=modules.NavigationSourceProbe
local sourceQuery=N.QueryQuestGeography
local function capture()
 local scratch={currentMapID=map,playerX=.414,playerY=.533,mapWidth=3500,mapHeight=2333.333,viewRadius=233.333,secretSkipCount=0,failureCount=0}
 local result={mapID=map,mapWidth=3500,mapHeight=2333.333,playerX=.414,playerY=.533,radius=233.333}
 local model,accepted=probe:CaptureQuestDensityEvidence(scratch,result)
 return model,accepted,result
end
active[501]=true;env.C_QuestLog.GetQuestsOnMap=function()return {{questID=501,mapID=map,x=.4,y=.5,isQuestStart=false}}end
local m,accepted,r=capture();assert(#m.cells==2 and #accepted==1 and accepted[1].questID==501 and r.objectQualifiedRows==1)
active[79008]=true;m,accepted,r=capture();assert(#m.cells==1 and #accepted==1 and r.objectQualifiedRows==0);active[79008]=nil
-- Force the combined model cap through the actual evidence entry point.
N.QueryQuestGeography=function(self,...)
 local q=sourceQuery(self,...)
 for i=0,143 do q.rows[#q.rows+1]={mapID=map,objectID=100000+i,x=.414+(i%12-5.5)*32/3500,y=.533+(math.floor(i/12)-5.5)*32/2333.333,questIDs={100000+i}} end
 q.objectRows=q.objectRows+144;return q
end
m,accepted,r=capture();assert(#m.cells==1 and #accepted==1 and r.objectModelStatus=='object-model-cap-npc-fallback')
N.QueryQuestGeography=sourceQuery;active[501]=nil;env.C_QuestLog.GetQuestsOnMap=function()return {}end
for _,change in ipairs({function()active[79008]=true end,function()completed[79008]=true end,function()level=13 end,function()race=2 end,function()active[79192]=true end})do
 change();q=query();assert(q.objectRows==0 and q.objectWithheld==1 and #q.rows==1)
 active,completed,level,race={},{},16,1
end
q=query({[79008]=true});assert(q.objectRows==0 and #q.rows==1 and q.objectChecked==0,'native precedence lost')
-- Native proof occupies the same model independently; accepted quests do not.
q=query();model=D:Build(map,3500,2333.333,.414,.533,233.333,q.rows,{{questID=79008,x=.3741,y=.507}});assert(#model.cells==2)
-- Optional object budget does not consume the historical 64-NPC budget.
for i=1,40 do local id=90000+i;questRows[id]={};N.objectRows[#N.objectRows+1]={objectID=id,x=.414,y=.533,questIDs={id}}end
q=query();assert(q.objectLimited and q.objectChecked==32 and q.checked==1 and q.status=='home-zone-index')
-- P0553: optional objects are deferred during NPC continuation; they get
-- precisely the historical independent 32-check cap on the final NPC pass.
local oldRows=N.rows;N.rows={};env.C_DateAndTime={GetCurrentCalendarTime=function()return {year=2026,month=12,monthDay=2}end}
for i=1,80 do local id=92000+i;questRows[id]={};N.rows[#N.rows+1]={npcID=id,x=.414,y=.533,questIDs={id}}end
local batch={};local first=N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{},batch)
assert(first.pending and first.checked==64 and first.objectChecked==0 and first.objectDeferred and not first.objectLimited)
local last=N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{},batch)
assert(not last.pending and last.checked==16 and last.totalChecked==80 and last.objectChecked==32 and last.objectLimited and last.status=='home-zone-index')
N.rows=oldRows;env.C_DateAndTime=nil
print('P0553 NPC batches preserve independent final object budget PASS')
-- Old object rows are not visible after a map change; cancel cleanly.
map=1433;N:StartIndex('map-change');assert(#N.objectRows==0 and N.scanning and objectsRead==2)
N:OnDisable();assert(not N.scanning and N.frame.OnUpdate==nil and #N.objectRows==0)
-- Missing ObjectDB leaves old NPC index usable.
map=1436;env.ObjectDB=nil;N.moduleEnabled=true;N:StartIndex('no-object');N:ScanChunk()
assert(N.complete and not N.scanning and N.objectIndexStatus=='object-reader-unavailable' and #query().rows==1)
print('P0550 actual-source object-start indexing, source/identity isolation, phase/faction/moving/secret veto, eligibility, native priority, bounded query, sampled field, zone/OFF fallback PASS')

-- P0555: reproduce the city-wide historical cap with the actual NPC scanner.
-- Compass retains 32; chart can qualify an eligible ID beyond 32.  A distant
-- truly truncated history does not disable the local four-pass generation.
local starts,spawns={},{}
for i=1,4 do starts[i]={} end
for i=1,80 do local id=100000+i;starts[1][i]=id;questRows[id]={} end
for i=1,257 do local id=200000+i;starts[2][i]=id;questRows[id]={} end
starts[3]={300001};questRows[300001]={}
starts[4]={400001,secret,400003};questRows[400001]={};questRows[400003]={}
spawns[1]={{41.4,53.3},{42,53.3}};spawns[2]={{99,99}};spawns[3]={{41,53}};spawns[4]={{99,1}}
env.NpcDB.GetAllIds=function()return {1,2,3,4} end
env.NpcDB.questStarts=function(id)return starts[id] end
env.NpcDB.spawns=function(id)return {[40]=spawns[id]} end
env.C_DateAndTime={GetCurrentCalendarTime=function()return {year=2026,month=12,monthDay=2}end}
local function rebuild()
 N.complete=false;N:StartIndex('history-fixture');N:ScanChunk();assert(N.complete and not N.scanning)
end
rebuild()
assert(N.questIDTruncated and N.geographyHistoryTruncated and not N.geographyHistoryUnlocated)
assert(#N.rows[1].questIDs==32 and #N.rows[1].geographyQuestIDs==80 and N.rows[1].geographyHistoryComplete)
assert(N.rows[1].geographyQuestIDs==N.rows[2].geographyQuestIDs,'spawn histories must share storage')
assert(#N.rows[3].geographyQuestIDs==256 and not N.rows[3].geographyHistoryComplete)
assert(N:GetQuestGeographySnapshot(map).status=='index-partial','global diagnostic must remain honest')
for i=1,32 do completed[100000+i]=true end
local job={};local first=N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{},job)
assert(first.pending and first.checked==64 and first.localHistoryIncomplete==0 and first.completenessReason=='local-history-complete')
local last=N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{},job)
assert(last.status=='home-zone-index' and last.checked==17 and last.totalChecked==81 and not last.pending)
assert(#last.rows==3 and #last.rows[1].questIDs==48 and last.rows[1].questIDs[1]==100033,'eligible beyond compass cap missing')
-- Boundary is inclusive. Incomplete local histories cannot start continuation.
local partial=N:QueryQuestGeography(map,.99,.99,3500,2333.333,600,{}, {})
assert(partial.status=='query-partial' and not partial.pending and partial.localHistoryIncomplete==1 and partial.batchReason=='local-history-incomplete')
partial=N:QueryQuestGeography(map,.99,.01,3500,2333.333,600,{}, {})
assert(partial.status=='index-partial' and not partial.pending and partial.localHistoryIncomplete==1,'restricted history promoted')
-- Unlocalized spawn uncertainty is global and cannot be bypassed.
spawns[2]={{99,99},{secret,99}};rebuild()
assert(N.geographyHistoryUnlocated)
partial=N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{}, {})
assert(not partial.pending and partial.completenessReason=='history-location-unverified')
spawns[2]={{99,99}};rebuild();N.truncated=true
partial=N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{}, {})
assert(not partial.pending and partial.completenessReason=='spawn-index-truncated')
-- Source generation invalidation remains mandatory.
N.truncated=false;job={};assert(N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{},job).pending)
N:InvalidateEligibility('fixture');assert(N:QueryQuestGeography(map,.414,.533,3500,2333.333,600,{},job).batchReason=='generation-invalidated')
print('P0555 actual-source history separation, local completeness, beyond-cap eligibility, remote/local/unlocated and spawn truncation, generation guard PASS')
