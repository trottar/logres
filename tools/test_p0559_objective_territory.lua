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
