-- Actual source-provider and probe contracts. No native presentation access.
local root=assert(arg[1]);local modules,L={},{}
function L:RegisterModule(name,def) modules[name]=def;return def end
function L:GetModule(name)return modules[name]end
local secret=setmetatable({},{__index=function() error('secret indexed')end,__tostring=function()error('secret formatted')end})
local map,kind,ready,active,finished,required=1436,'monster',false,true,false,10
local objectiveRows={[1]={{123,nil,17}}}
local localSpawns={{49,50},{51,50},{51,50}};local extra,trigger,nested,vendors
local faction=0;local waypoint=nil
local npc={spawns=function()return {[40]=localSpawns}end}
local object={spawns=function()return {[40]={{50,49},{50,51}}}end,factionID=function()return faction end,waypoints=function()return waypoint end}
local item={npcDrops=function()return {123}end,objectDrops=function()return {456}end,itemDrops=function()return nested end,vendors=function()return vendors end}
local env={issecretvalue=function(v)return rawequal(v,secret)end,
 C_Map={GetBestMapForUnit=function()return map end},
 LibQuestieDB={readMode='source',flavor={name='Forever'},RequireContract=function(v)return v<=5 end,
 Quest={objectives=function()return objectiveRows end,extraObjectives=function()return extra end,triggerEnd=function()return trigger end},Npc=npc,Object=object,Item=item},
 C_QuestLog={IsOnQuest=function()return active end,ReadyForTurnIn=function()return ready end,
 GetQuestObjectives=function()return {{type=kind,finished=finished,numRequired=required,numFulfilled=1}}end}}
env._G=env;setmetatable(env,{__index=_G})
assert(loadfile(root..'/Logres/Navigation/QuestieDBNearby.lua','t',env))(nil,L)
assert(loadfile(root..'/Logres/Navigation/NavigationSourceProbe.lua','t',env))(nil,L)
local N,P=modules.QuestieDBNearby,modules.NavigationSourceProbe
N.moduleEnabled=true;N.mapID=1436;N.areaID=40;N.areaMapping={[1436]=40}
local accepted={{questID=1},{questID=1}}
local footprint={x=500,y=500,mapWidth=1000,mapHeight=1000,radius=100}
local function read()return P:ReadObjectiveTerritories(1436,accepted,footprint)end
local result=read();assert(result.checked==1 and result.withheld==0 and #result.regions==1 and result.points==2)
assert(result.regions[1].points[1].x==.49 and result.regions[1].points[2].x==.51)
-- P0601: optional display identity does not change admission or export text.
do
    local original=env.C_QuestLog.GetQuestObjectives
    local titleCalls=0
    env.C_QuestLog.GetTitleForQuestID=function(id)assert(id==1);titleCalls=titleCalls+1;return "Westfall Supplies"end
    env.C_QuestLog.GetQuestObjectives=function()return {{type="monster",finished=false,numRequired=10,numFulfilled=1,text="Supplies recovered: 1/10"}}end
    local r=read();assert(r.points==2 and r.regions[1].name=="Westfall Supplies" and r.regions[1].objectives[1]=="Supplies recovered: 1/10")
    assert(titleCalls==1 and not r.decisions[1]:find("Supplies"))
    accepted[1].name="Accepted name";env.C_QuestLog.GetTitleForQuestID=function()return secret end
    r=read();assert(r.points==2 and r.regions[1].name=="Accepted name")
    accepted[1].name=secret;env.C_QuestLog.GetQuestObjectives=function()return {{type="monster",finished=false,numRequired=10,numFulfilled=1,text=secret}}end
    r=read();assert(r.points==2 and r.regions[1].name==nil and #r.regions[1].objectives==0)
    env.C_QuestLog.GetTitleForQuestID=nil;accepted[1].name=nil;env.C_QuestLog.GetQuestObjectives=original
    print("P0601 optional quest title and verified unfinished progress, secret/absent text fallback PASS")
end
-- Icon metadata differs from live required count; never confuse it with progress.
assert(objectiveRows[1][1][3]~=required)
for _,change in ipairs({function()ready=true end,function()active=false end,function()finished=true end,function()finished=secret end,function()required=secret end,function()kind='event' end,function()map=1437 end,function()extra={{}}end,function()trigger={'a'}end,function()objectiveRows[2]={{456}}end,function()localSpawns[1][3]=4 end,function()localSpawns[1][3]=secret end})do
 change();result=read();assert(#result.regions==0 and result.withheld==1,result.lastWithheld)
 map,kind,ready,active,finished,required=1436,'monster',false,true,false,10;extra,trigger=nil,nil;objectiveRows[2]=nil;localSpawns[1][3]=nil
end
localSpawns={{49,50}};assert(#read().regions==0)
localSpawns={{49,50},{51,50}};for i=3,33 do localSpawns[i]={49+i/100,50}end;assert(read().points==33)
localSpawns={{49,50},{51,50}}
kind='object';objectiveRows={[2]={{456,nil,0}}};assert(read().points==2)
faction=1;assert(#read().regions==0);faction=0;waypoint={{}};assert(#read().regions==0);waypoint=nil
kind='item';objectiveRows={[3]={{789,nil,0}}};assert(read().points==4)
nested={123};assert(#read().regions==0);nested=nil;vendors={456};assert(#read().regions==0);vendors=nil
local orig=env.C_QuestLog.GetQuestObjectives
for _,rows in ipairs({secret,{{type='item',finished=false,numRequired=5,numFulfilled=1},{type='item'}},{[2]={type='item',finished=false}},{{type='item',finished=secret,numRequired=5,numFulfilled=1}}})do
 env.C_QuestLog.GetQuestObjectives=function()return rows end;assert(#read().regions==0)
end
env.C_QuestLog.GetQuestObjectives=orig
for i=2,30 do accepted[#accepted+1]={questID=i} end
result=read();assert(result.checked==30 and #result.regions==16 and result.points==64 and result.withheld==14)
print('P0559 actual provider/probe single live objective, direct item drops, refusal and source budgets PASS')
-- P0560: independent log-only candidates, multiple objective kinds, dense
-- geography, local filtering, partial identity, and precise diagnostic reasons.
accepted={};env.C_QuestLog.GetNumQuestLogEntries=function()return 4 end
local logIDs={0,55,55,0};env.C_QuestLog.GetQuestIDForLogIndex=function(i)return logIDs[i]end
local function live(k,done)return {type=k,finished=done,numRequired=10,numFulfilled=done and 10 or 1}end
objectiveRows={[1]={{123,nil,17},{124,nil,17}},[2]={{456,nil,0}}}
env.C_QuestLog.GetQuestObjectives=function()return {live('monster',false),live('monster',false),live('object',false)}end
localSpawns={{49,50},{51,50}};result=read();assert(result.checked==1 and result.points==4 and result.regions[1].questID==55 and result.logStatus=='ordinary-log')
assert(result.decisions[1]:find('55:historical%-spawn%-support:4'))
env.C_QuestLog.GetQuestObjectives=function()return {live('monster',true),live('monster',false),live('object',false)}end
result=read();assert(result.points==2 and result.decisions[1]:find('historical%-partial%-kind'))
env.C_QuestLog.GetQuestObjectives=function()return {live('monster',true),live('monster',false),live('object',true)}end
result=read();assert(result.points==0 and result.lastWithheld=='mixed-progress-identity-unverified')
env.C_QuestLog.GetQuestObjectives=function()return {live('monster',false)}end
result=read();assert(result.lastWithheld=='objective-type-count-mismatch')
objectiveRows={[1]={{123,nil,17}}};localSpawns={}
for i=1,80 do localSpawns[i]={70+i/100,50}end
for i=81,160 do localSpawns[i]={49+i/100,50}end
result=read();assert(result.points==64 and result.decisions[1]:find('historical%-local%-subset'))
for _,p in ipairs(result.regions[1].points)do assert(p.x<.52 and p.distance==nil)end
localSpawns={{70,70},{71,71}};result=read();assert(result.points==0 and result.lastWithheld=='insufficient-local-spawns')
localSpawns={{49,50},{51,50}};logIDs[3]=secret;result=read();assert(result.points==2 and result.logStatus=='partial-log')
print('P0560 log-only membership, multiple kinds, partial progress identity, dense local subset, offscreen and diagnostic decisions PASS')

-- P0561: exact progress-validated identity is order-independent. Never use
-- a completed objective's locations; refuse ambiguous or restricted text.
local function named(kind,done,label)
 local row=live(kind,done); row.text=label..(done and ": 10/10" or ": 1/10"); return row
end
env.GetLocale=function()return "enUS" end
npc.name=function(id)return id==123 and "Watchman" or "Watcher" end
npc.spawns=function(id) return {[40]=id==123 and {{48,50},{48.1,50}} or {{52,50},{52.1,50}}} end
objectiveRows={[1]={{123,nil,17},{124,nil,17}}}
env.C_QuestLog.GetQuestObjectives=function()return {named("monster",false,"Watcher slain"),named("monster",true,"Watchman slain")}end
result=read();assert(result.points==2 and result.decisions[1]:find("historical%-identified%-progress"));for _,p in ipairs(result.regions[1].points)do assert(p.x>.51)end
-- Same-kind names must identify exactly one tuple, all rows must match.
for _,rows in ipairs({{named("monster",false,"Watch"),named("monster",true,"Watchman slain")},{named("monster",false,"Watcher slain"),named("monster",true,"Watcher slain")},{named("monster",false,"Watcher slain"),named("monster",true,"Unknown")}})do
 env.C_QuestLog.GetQuestObjectives=function()return rows end;assert(read().lastWithheld=="mixed-progress-identity-unverified")
end
local rows={named("monster",false,"Watcher slain"),named("monster",true,"Watchman slain")}
env.C_QuestLog.GetQuestObjectives=function()return rows end
rows[1].text="Watcher slain: 9/10";assert(read().points==0);rows[1].text=secret;assert(read().points==0);rows[1]=named("monster",false,"Watcher slain")
npc.name=function()return "Watcher" end;assert(read().points==0)
npc.name=function(id)return id==123 and "Watchman" or "Watcher" end
env.GetLocale=function()return "frFR" end;assert(read().points==0);env.GetLocale=function()return "enUS" end
-- Plain exact item names, independent of database and live order.
objectiveRows={[3]={{789,nil,0},{790,nil,0}}}
item.name=function(id)return id==789 and "Token" or "Badge" end
item.npcDrops=function(id)return {id==789 and 123 or 124}end;item.objectDrops=function()return nil end
env.C_QuestLog.GetQuestObjectives=function()return {named("item",false,"Badge"),named("item",true,"Token")}end
result=read();assert(result.points==2 and result.decisions[1]:find("historical%-identified%-progress"));for _,p in ipairs(result.regions[1].points)do assert(p.x>.51)end
-- P0563: documented Forever leading counter and whitespace before colon.
local itemRows={named("item",false,"Badge"),named("item",true,"Token")}
env.C_QuestLog.GetQuestObjectives=function()return itemRows end
itemRows[1].text="1/10 Badge";itemRows[2].text="10/10 Token"
result=read();assert(result.points==2 and result.decisions[1]:find("historical%-identified%-progress"));for _,p in ipairs(result.regions[1].points)do assert(p.x>.51)end
itemRows[1].text="Badge : 1/10";assert(read().points==2)
itemRows[1].text="2/10 Badge";assert(read().points==0)
itemRows[1].text="1/10 Unknown Badge";assert(read().points==0)
itemRows[1].text="1/10 ";assert(read().points==0)
itemRows[1].text=secret;assert(read().points==0)
print("P0563 Forever leading progress, suffix whitespace, exact matching and restricted/mismatch refusal PASS")
-- Large valid direct-drop arrays were wrongly rejected by P0560's 16-source
-- cap. Local selection remains bounded; malformed or oversized lists refuse.
objectiveRows={[3]={{789,nil,0}}};env.C_QuestLog.GetQuestObjectives=function()return {live("item",false)}end
local ids={};for i=1,40 do ids[i]=i end;item.npcDrops=function()return ids end
npc.spawns=function(id)return {[40]={{49+id/100,50},{51+id/100,50}}}end
result=read();assert(result.points==64 and result.decisions[1]:find("historical%-local%-subset"))
ids[41]=secret;assert(read().lastWithheld=="item-source-shape");ids[41]=nil;ids[42]=42;assert(read().lastWithheld=="item-source-shape");ids[42]=nil
for i=41,65 do ids[i]=i end;assert(read().lastWithheld=="item-source-limit")
print('P0561 unique identity, completed-source exclusion, ambiguity, secret text, locale and broad direct-drop list PASS')

-- P0562: exact optional objective text (not entity names), collision and
-- reason diagnostics; no unrestricted text exported or source-order guess.
objectiveRows={[1]={{123,"Deactivate Alpha",17},{124,"Deactivate Beta",17}}}
npc.spawns=function(id)return {[40]=id==123 and {{48,50},{48.1,50}} or {{52,50},{52.1,50}}}end
local aliasRows={named("monster",false,"Deactivate Beta"),named("monster",true,"Deactivate Alpha")}
env.C_QuestLog.GetQuestObjectives=function()return aliasRows end
result=read();assert(result.points==2 and result.decisions[1]:find("historical%-identified%-progress"));for _,p in ipairs(result.regions[1].points)do assert(p.x>.51)end
objectiveRows[1][1][2]="Deactivate Beta";result=read();assert(result.points==0 and result.decisions[1]:find("g1%-ambiguous"))
objectiveRows[1][1][2]=secret;result=read();assert(result.points==0 and result.decisions[1]:find("g1%-alias%-secret"))
objectiveRows[1][1][2]="Deactivate Alpha";env.GetLocale=function()return "frFR" end;result=read();assert(result.points==0 and result.decisions[1]:find("g1%-no%-match"));env.GetLocale=function()return "enUS" end
aliasRows[1].text=secret;result=read();assert(result.points==0 and result.decisions[1]:find("g1%-text%-secret"))
aliasRows[1].text="Deactivate Beta: 9/10";result=read();assert(result.points==0 and result.decisions[1]:find("g1%-text%-format"))
aliasRows[1]=named("monster",false,"Unknown");result=read();assert(result.points==0 and result.decisions[1]:find("g1%-no%-match"));assert(not result.decisions[1]:find("Unknown"))
for _,d in ipairs(result.decisions)do assert(#d<=72)end
print("P0562 exact tuple text, alias collision, restricted/format refusal and bounded decision PASS")

-- P0573: chart-specific service geography does not alter compass quotas or eligibility.
map=1436;N.moduleEnabled=true;N.complete=true;N.serviceEnabled=true;N.serviceStatus="ready";N.serviceTruncated=false
N.serviceRows={{x=.51,y=.5,npcID=1,name="Historical vendor",serviceKinds={"flight","vendor"}},
 {x=.52,y=.5,npcID=1,serviceKinds={"flight","vendor"}}, {x=.48,y=.5,npcID=2,serviceKinds={"repair"}},
 {x=.6,y=.6,npcID=3,serviceKinds={"inn"}},{x=.9,y=.9,npcID=4,serviceKinds={"inn"}}}
local function services(enabled)return N:QueryChartServices(1436,500,500,1000,1000,100,enabled)end
local sr=services({vendor=true,repair=true,inn=true});assert(sr.status=="historical-service-index" and #sr.rows==3)
assert(sr.rows[1].npcID==1 and sr.rows[1].name=="Historical vendor" and sr.rows[1].kind=="vendor" and sr.rows[1].x==.51 and sr.rows[2].npcID==2)
assert(#services({flight=false,repair=true}).rows==1)
map=1437;assert(services({inn=true}).status=="service-map-unverified");map=1436
N.serviceRows={};for i=1,70 do N.serviceRows[i]={npcID=i,x=.5+i/10000,y=.5,serviceKind="inn"}end
sr=services({inn=true});assert(#sr.rows==64 and sr.status=="historical-service-subset")
N.serviceEnabled=false;assert(#services({inn=true}).rows==0)
print("P0573 chart service exact-map, role filter, dedup and budget PASS")
