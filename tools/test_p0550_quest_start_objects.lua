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
