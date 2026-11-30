local root = arg[1] or '.'
local function source(path)
    local f = assert(io.open(root .. '/' .. path, 'rb'))
    local text = f:read('*a'); f:close(); return text
end
local C, N
local map = 1
local L = {RegisterModule=function(_, name, opts)
    local m = {options=opts}; if name=='Compass' then C=m else N=m end; return m
end}
local logSource = {moduleEnabled=true,currentMapID=1,mapWidth=1000,mapHeight=1000,availableQuestRows={},questMapRows={}}
function L:GetModule(name)
    if name=='NavigationSourceProbe' then return logSource end
    if name=='QuestieDBNearby' then return N end
end
local function widget()
    local o={shown=false}; function o:Show()self.shown=true end; function o:Hide()self.shown=false end
    function o:SetText(t)self.text=t end;function o:SetPoint(...)self.point={...}end
    return setmetatable(o,{__index=function()return function()end end})
end
local env={Logres=L,issecretvalue=function()return false end,
    LogresDB={schema=3,settings={immersionEnabled=false,activeQuestEnabled=false,ambientNPC_repair=false}},
    GetBuildInfo=function()return 'Forever','71139',nil,16001 end,
    InCombatLockdown=function()return false end,UnitGUID=function()return nil end,
    CheckInteractDistance=function()return nil end,
    C_Map={GetBestMapForUnit=function()return map end,GetPlayerMapPosition=function()return {GetXY=function()return .5,.5 end}end},
    C_Minimap={GetViewRadius=function()return 50 end}}
env._G=env;setmetatable(env,{__index=_G});math.atan2=math.atan2 or function(y,x)return math.atan(y,x)end
for _,path in ipairs({'Logres/Core/Database.lua','Logres/Core/Preferences.lua','Logres/Navigation/QuestieDBNearby.lua','Logres/Navigation/Compass.lua'}) do
    assert(load(source(path),path,'t',env))(nil,L)
end
L:InitializeDatabase()
assert(L:GetAmbientNPCPolicy().radius==50 and not L:GetAmbientNPCPolicy().enabled.repair)
assert(L:GetPreference('immersionEnabled')==false and L:GetPreference('activeQuestEnabled')==false)
assert(#L:GetAmbientNPCCategories()==17)
for _,bad in ipairs({9,201,1/0,0/0,50.5,'75'}) do assert(not pcall(L.SetPreference,L,'ambientNPCRadius',bad)) end
L.db.settings.ambientNPCRadius='broken';assert(L:GetAmbientNPCPolicy().radius==50)
local notifications, generalNotifications=0,0
local undoGeneral=L:SubscribePreferences(function()generalNotifications=generalNotifications+1 end)
local undo=L:SubscribeAmbientNPCPreferences(function(current, previous, changes)
    notifications=notifications+1;assert(current.ambientNPCRadius==100 and previous.ambientNPCRadius==50)
    assert(changes.ambientNPCRadius.old==50 and changes.ambientNPCRadius.new==100)
    current.ambientNPCRadius=1;previous.ambientNPCRadius=1
end)
L:SetPreference('ambientNPCRadius',100);assert(not L:SetPreference('ambientNPCRadius',100));undo()
assert(notifications==1 and generalNotifications==0 and L:GetAmbientNPCPolicy().radius==100)
L:SetPreference("immersionEnabled",true);assert(generalNotifications==1 and notifications==1)
undoGeneral()
local copy=L:GetAmbientNPCPolicy();copy.enabled.vendor=false;copy.radius=10
assert(L:GetAmbientNPCPolicy().enabled.vendor and L:GetAmbientNPCPolicy().radius==100)
-- Build a crowded synthetic area. The closest vendor appears AFTER the old
-- 96-per-role limit. Cross-zone service must appear, but its quest must not.
N.moduleEnabled=true;N.scanning=true;N.ids={};N.scanIndex=1;N.areaID=1;N.mapID=1;N.areaMapping={[1]=1};N.rows={};N.serviceRows={};N.serviceCategoryCached={}
N.serviceRoleMasks={repair=1,vendor=2,trainer=4};N.serviceEnabled=true;N.frame=widget();N.scanned=0;N.zoneNPCs=0;N.questNPCs=0
for i=1,100 do N.ids[i]=i end
N.ids[101]=101;N.ids[102]=102;N.ids[103]=103;N.ids[104]=104;N.idCount=#N.ids
local function npcFlag(id) if id==101 then return 3 elseif id==102 then return 5 elseif id==103 then return 1 elseif id==104 then return 3 else return 2 end end
N.npc={zoneID=function(id)return id==102 and 2 or 1 end,
    questStarts=function(id)return (id==102 or id==104) and {99} or {} end,
    npcFlags=npcFlag,name=function(id)return 'NPC'..id end,
}
N.npc.spawns=function(id)
    local y=id==101 and 49 or id==102 and 50 or id==103 and 48.5 or id==104 and 47 or 40.5
    return {[1]={{id==102 and 48 or 50,y}}}
end
N:ScanChunk();assert(N.scanning and N.scanned==96);N:ScanChunk()
assert(N.complete and #N.serviceRows==104 and #N.rows==1 and N.rows[1].npcID==104)
assert(N.serviceCrossZoneNPCs==1 and N.serviceCrossZoneSpawns==1)
assert(#N.serviceRows[101].serviceKinds==2 and not N.serviceTruncated)
N.EligibilityForQuest=function()return false,'fixture-unproven' end
local function query(offers) return N:GetNearbyRows(1,.5,.5,1000,1000,offers or {}) end
local function byID(rows,id) for _,row in ipairs(rows) do if row.npcID==id then return row end end end
local q,_,s=query();assert(byID(s,101).serviceKind=='vendor' and byID(s,102).serviceKind=='trainer')
assert(not byID(s,103),'disabled repair leaked')
L:SetPreference('ambientNPC_repair',true)
q,_,s=query();assert(byID(s,101).serviceKind=='repair' and byID(s,103).serviceKind=='repair')
assert(byID(s,102).serviceKind=='trainer','secondary role not used after preferred quota')
q,_,s=query({[99]=true});assert(q[1].npcID==104 and not byID(s,104) and N.serviceQuestDuplicates==1)
L:SetPreference('ambientNPC_quest',false);q,_,s=query({[99]=true});assert(#q==0 and N.questCategoryFiltered==1 and byID(s,104))
L:SetPreference('ambientNPCRadius',11);q,_,s=query();assert(#s==1 and byID(s,101) and N.serviceRadiusExcluded==103)
-- Exactly at threshold, ordinary same-map yards (binary-exact test geometry).
N.serviceRows={{x=.5,y=.375,npcID=900,name='Boundary',serviceKind='vendor',serviceKinds={'vendor'}}}
L:SetPreference('ambientNPCRadius',100);local _,_,bounds=N:GetNearbyRows(1,.5,.5,800,800,{})
assert(#bounds==1 and bounds[1].distanceYards==100)
L:SetPreference('ambientNPCRadius',99);_,_,bounds=N:GetNearbyRows(1,.5,.5,800,800,{});assert(#bounds==0)
for _,kind in ipairs(L:GetAmbientNPCCategories()) do L:SetPreference('ambientNPC_'..kind,false) end
L:SetPreference('ambientNPCRadius',200);q,_,s=query({[99]=true});assert(#q==0 and #s==0)
map=2;q,_,s=query();assert(#q==0 and s==nil);map=1
-- Actual Compass: disabled ambient NPCs leave native accepted focus and
-- non-NPC POI/tracking visible. Use distinct bearings to avoid collisions.
C.policyEligible=true;C.presentationActive=true;C.headingDegrees=0;C.frame=widget();C.availableQuestPoiFocus=widget()
for _,pool in ipairs({'availableQuestPoiMarkers','questDestinationMarkers','trackingMarkers','serviceMarkers'}) do
    C[pool]={};for i=1,8 do C[pool][i]=widget()end
end
logSource.superTrackedQuestID=7
logSource.questMapRows={{questID=7,role='quest',x=.5,y=.4,name='Focused'},
    {questID=99,role='poi',x=.52,y=.45,name='Ambient'}}
logSource.areaPoiRows={{id=12,x=.46,y=.47,name='Area'}}
logSource.vignetteRows={{role='tracking',x=.53,y=.47,name='Tracked'}}
C:RefreshAvailableQuestPOIs('test-all-off')
assert(C.questDestinationShown==1 and C.availableQuestPoiCandidates==1 and C.trackingCandidates==1 and C.dbServiceCandidateShown==0)
L:SetPreference('ambientNPC_quest',true);L:SetPreference('ambientNPCRadius',10)
C:RefreshAvailableQuestPOIs('test-small-radius');assert(C.questDestinationShown==1 and C.availableQuestPoiCandidates==1)
L:SetPreference('ambientNPCRadius',100);C:RefreshAvailableQuestPOIs('test-wide-radius')
assert(C.questDestinationShown==1 and C.availableQuestPoiCandidates==2)
-- Zone-wide bound and deliberately crowded refresh timing (offline only).
L:SetPreference('ambientNPC_vendor',true)
N.serviceRows={}
for i=1,8192 do
    N.serviceRows[i]={x=.5,y=.4+(i%100)*.0001,npcID=i,name='Dense',serviceKinds={'vendor'},serviceKind='vendor'}
end
N.ids={99999};N.scanIndex=1;N.idCount=1;N.scanning=true;N.complete=false;N.scanned=0
N.npc={zoneID=function()return 1 end,questStarts=function()return {} end,npcFlags=function()return 2 end,
    name=function()return 'Overflow' end,spawns=function()return {[1]={{50,49}}} end}
N:ScanChunk();assert(N.serviceTruncated and N.serviceStatus=='ready-partial' and #N.serviceRows==8192)
L:SetPreference('ambientNPCRadius',200)
local begin=os.clock()
for i=1,5 do local _,_,dense=query();assert(#dense==2 and N.serviceQuotaExcluded==8190) end
print(string.format('P0522 synthetic 8192-spawn refresh mean %.3f ms (offline, not client)',(os.clock()-begin)*200))
print('P0522 actual source PASS: saved prefs, validation, isolation, role choice, crowd cap, cross-zone service, native precedence, radius boundary, all-off, map isolation and focused/native roles')
