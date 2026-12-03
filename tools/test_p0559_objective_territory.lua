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
local function read()return P:ReadObjectiveTerritories(1436,accepted)end
local result=read();assert(result.checked==1 and result.withheld==0 and #result.regions==1 and result.points==2)
assert(result.regions[1].points[1].x==.49 and result.regions[1].points[2].x==.51)
-- Icon metadata differs from live required count; never confuse it with progress.
assert(objectiveRows[1][1][3]~=required)
for _,change in ipairs({function()ready=true end,function()active=false end,function()finished=true end,function()finished=secret end,function()required=secret end,function()kind='event' end,function()map=1437 end,function()extra={{}}end,function()trigger={'a'}end,function()objectiveRows[2]={{456}}end,function()localSpawns[1][3]=4 end,function()localSpawns[1][3]=secret end})do
 change();result=read();assert(#result.regions==0 and result.withheld==1,result.lastWithheld)
 map,kind,ready,active,finished,required=1436,'monster',false,true,false,10;extra,trigger=nil,nil;objectiveRows[2]=nil;localSpawns[1][3]=nil
end
localSpawns={{49,50}};assert(#read().regions==0)
localSpawns={{49,50},{51,50}};for i=3,33 do localSpawns[i]={49+i/100,50}end;assert(#read().regions==0)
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
result=read();assert(result.checked==16 and result.status=='bounded-partial' and result.points==64)
print('P0559 actual provider/probe single live objective, direct item drops, refusal and source budgets PASS')
