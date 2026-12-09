-- Actual-source quest hover reader/presentation. No game client or native state changes.
local root=assert(arg[1]);local L={}
local secret=setmetatable({},{__index=function()error("secret indexed")end,__tostring=function()error("secret formatted")end,__len=function()error("secret counted")end})
local id=92750;local accepted=true;local locked=false;local reads=0;local calls={};local hovered={};local lines={}
local function check(q) assert(q==id,"wrong quest ID");reads=reads+1 end
local env={issecretvalue=function(v)return rawequal(v,secret)end,
 InCombatLockdown=function()return locked end,
 C_QuestLog={IsOnQuest=function(q)check(q);return accepted end,ReadyForTurnIn=function(q)check(q);return true end,
 GetTitleForQuestID=function(q)check(q);return "Detonation at a Distance" end,
 GetQuestObjectives=function(q)check(q);return {{text="Remote Detonator Kit: 1/1",finished=true},{text=secret,finished=false}} end},
 LibQuestieDB={readMode="source",flavor={name="Forever"},RequireContract=function(v)assert(v==1);return true end,
 Quest={objectivesText=function(q)check(q);return {"Bring the kit to the Dwarven District.",secret,"|T123|t unsafe"}end,
 reputationReward=function(q)check(q);return {{72,250},{secret,400}}end},
 Item={name=function(i)assert(i==22);return "Stored reward" end}},
 C_Reputation={GetFactionDataByID=function(f)assert(f==72);return {name="Stormwind"}end},
 GetQuestLogRewardXP=function(q)check(q);return 1250 end,GetQuestLogRewardMoney=function(q)check(q);return 10234 end,
 GetNumQuestLogRewards=function(q)check(q);return 2 end,GetNumQuestLogChoices=function(q,includeCurrencies)check(q);assert(includeCurrencies==false);return 1 end,
 GetQuestLogRewardInfo=function(i,q)check(q);if i==1 then return "Guaranteed reward",123,2,2,true,21 else return nil,456,1,3,true,22 end end,
 GetQuestLogChoiceInfo=function(i,q)check(q);assert(i==1);return "Choice reward",789,1,4,true,23 end,
 GameTooltip={SetOwner=function(_,owner,anchor)assert(owner==hovered and anchor=="ANCHOR_TOP");lines={}end,
 SetText=function(_,title)lines[#lines+1]=title end,AddLine=function(_,line,r,g,b,wrap)assert(type(line)=="string" and wrap==true);lines[#lines+1]=line end,
 Show=function()calls.shown=(calls.shown or 0)+1 end}}
env._G=env;setmetatable(env,{__index=_G})
assert(loadfile(root.."/Logres/Navigation/CraftJournal.lua","t",env))(nil,L)
local H=assert(L.QuestHover);assert(reads==0 and H:Status().reason=="not-sampled")
local m=H:Read(id,"Fallback");assert(m.ready==true and m.title=="Detonation at a Distance" and m.summarySource=="questiedb-objectives")
assert(#m.summary==1 and #m.progress==1 and m.progress[1].finished and m.xp==1250 and m.money==10234)
assert(#m.items==2 and m.items[1].texture==123 and m.items[1].quality==2 and m.items[1].quantity==2 and m.items[2].name=="Stored reward")
assert(#m.choices==1 and m.choices[1].name=="Choice reward" and #m.reputation==1 and m.reputation[1].name=="Stormwind" and m.reputation[1].amount==250 and not m.partial)
assert(H:Show(hovered,"ANCHOR_TOP",id,"Fallback",483,"Click: focus quest"));local all=table.concat(lines,"\n")
for _,v in ipairs({"Detonation at a Distance","Ready to turn in","483 yd","Bring the kit","Remote Detonator Kit: 1/1","1250 experience","1g 2s 34c","Guaranteed","|T123:16:16|t Guaranteed reward ×2","Choose one","Choice reward","Base reputation","+250 Stormwind","Click: focus quest"})do assert(all:find(v,1,true),v)end
assert(not all:find("unsafe",1,true));assert(H:Status().guaranteed==2 and H:Status().choices==1 and H:Status().xpKnown)
local old=reads;locked=true;m=H:Read(id,"Title");assert(m.reason=="quest-unverified" and reads==old and #m.items==0);locked=false
accepted=false;m=H:Read(id,"Title");assert(m.reason=="quest-unverified" and #m.items==0 and reads==old+1);accepted=true
-- Unavailable provider still preserves native progress and rewards; no guessed historical data.
env.LibQuestieDB.flavor.name="Wrong";m=H:Read(id,"Fallback");assert(#m.summary==0 and m.summarySource=="live-objectives" and #m.items==1 and #m.reputation==0 and m.partial)
env.LibQuestieDB.flavor.name="Forever";env.LibQuestieDB.readMode="baked";env.C_AddOns={GetAddOnMetadata=function(addon,key)assert(addon=="QuestieDB" and key=="X-Flavor");return "Forever" end}
assert(H:Read(id,"Title").summarySource=="questiedb-objectives")
-- Missing/restricted return values are never formatted as zero or guessed rewards.
env.GetQuestLogRewardXP=function(q)check(q);return secret end;env.GetQuestLogRewardMoney=function(q)check(q);error("unavailable")end
local itemCalls=0;env.GetNumQuestLogRewards=function(q)check(q);return 100 end
env.GetQuestLogRewardInfo=function(i,q)check(q);itemCalls=itemCalls+1;return secret,secret,secret,secret,secret,secret end
m=H:Read(id,"Title");assert(m.xp==nil and m.money==nil and m.partial and #m.items==0 and itemCalls==8)
env.GetNumQuestLogChoices=function(q)check(q);return secret end;m=H:Read(id,"Title");assert(#m.choices==0 and m.partial)
H:Show(hovered,"ANCHOR_TOP",id,"Title",secret);all=table.concat(lines,"\n");assert(all:find("Some reward details unavailable",1,true) and not H:Status().xpKnown and not H:Status().moneyKnown)
old=reads;m=H:Read(secret,"Title");assert(m.reason=="quest-unverified" and reads==old)
print("P0613 actual-source quest-ID hover, QuestieDB objective/reputation, native XP/coin/items/choices, ordinary refusal, bounded reads and tooltip PASS")
