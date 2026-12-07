-- Actual-source resolver and addon-owned journal lifecycle; no WoW API claim.
local root=arg[1] or "."
local L={Theme={mediaRoot="test/",activeQuest={titleFont="title",ambientFont="ambient",assets={panel="paper",dividerPlain="rule"}}}}
local function load(name) return assert(loadfile(root.."/Logres/"..name))("Logres",L) end
local secret=setmetatable({}, {__tostring=function() error("secret formatted") end,__lt=function() error("secret compared") end})
function issecretvalue(v) return rawequal(v,secret) end
function L:RegisterModule(name,module) self[name]=module;return module end
function L:GetModule(name) return self[name] end
load("Quest/TrainerProfessionContext.lua");load("Navigation/QuestieDBNearby.lua")
load("Navigation/CraftJournalCatalog.lua");load("Navigation/CraftJournal.lua")
local J=L.CraftJournal
local all={};local areaMap={};local items={};local quests={};local maps={};local flags={TRAINER=16,VENDOR=128}
local function add(records,flag)
    local out={}
    for _,v in ipairs(records or {}) do
        local id,area=v.npcID,v.expectedAreaID
        if not all[id] then all[id]={name="NPC "..id,zoneID=area,friendlyToFaction=v.expectedFriendlyToFaction,npcFlags=flag or 0,spawns={[area]={{v.locationPolicy and -1 or 20,v.locationPolicy and -1 or 40}}}} end
        if flag then all[id].npcFlags=flag end
        areaMap[area+10000]=area;maps[area+10000]={name="Area "..area}
        out[#out+1]=id
    end
    return out
end
for _,p in pairs(L.CraftJournalCatalog) do
    for _,r in ipairs(p.ranks) do
        if r.method=="trainer" then add(r.trainerCandidates,flags.TRAINER)
        elseif r.method=="book" then items[r.itemID]={name="Book "..r.itemID,vendors=add(r.expectedVendorRecords,flags.VENDOR),requiredLevel=r.requiredCharacterLevel}
        else
            local starts=add(r.expectedStarterRecords)
            for faction,id in pairs(r.questIDsByFaction) do
                local filtered={}
                for _,npc in ipairs(starts) do if all[npc].friendlyToFaction==faction or all[npc].friendlyToFaction=="AH" then filtered[#filtered+1]=npc end end
                quests[id]={name="Quest "..id,requiredSkill={0,r.requiredSkill},requiredLevel=r.requiredCharacterLevel,requiredRaces=0,startedBy={filtered},requiredRanks={}}
            end
        end
    end
end
for skill,p in pairs(L.CraftJournalCatalog) do for _,r in ipairs(p.ranks) do for _,id in pairs(r.questIDsByFaction or {}) do quests[id].requiredSkill[1]=skill end end end
-- Source support parser requires the exact supported table shape and >=40 rows.
for i=1,40 do areaMap[20000+i]=20000+i;maps[20000+i]={name="Other"} end
local current=1519+10000
C_Map={GetBestMapForUnit=function() return current end,GetMapInfo=function(id) return maps[id] end}
LibQuestieDB={readMode="baked",RequireContract=function(v) return v<=5 end,Enum={npcFlags=flags,raceMaskById={[1]=1,[2]=2}},Support={Get=function(name)
    assert(name=="ZoneDB");local t={"return {"};for m,a in pairs(areaMap) do t[#t+1]="["..m.."]="..a.."," end;t[#t+1]="}";return {private={uiMapIdToAreaId=table.concat(t)}}
end}}
C_AddOns={GetAddOnMetadata=function(_,key) if key=="X-Flavor" then return "Forever" end end}
local function db(rows,keys)
    local out={};for _,key in ipairs(keys) do out[key]=function(id) return rows[id] and rows[id][key] end end;return out
end
NpcDB=db(all,{"name","zoneID","friendlyToFaction","npcFlags","spawns"})
ItemDB=db(items,{"name","vendors","requiredLevel"})
QuestDB=db(quests,{"name","requiredSkill","requiredLevel","requiredRaces","requiredRanks","startedBy","preQuestGroup","preQuestSingle"})
local active,done={},{}
C_QuestLog={IsOnQuest=function(id) return active[id]==true end,IsQuestFlaggedCompleted=function(id) return done[id]==true end}
local ownedBook=0
function GetItemCount() return ownedBook end
function GetLocale() return "enUS" end
function UnitFactionGroup() return "Alliance" end
function UnitLevel() return 60 end
function UnitRace() return "Human","Human",1 end
L.QuestieDBNearby.moduleEnabled=true
local ctx=assert(L.QuestieDBNearby:GetCraftJournalContext());assert(ctx.currentArea==1519)
local transitions=0
for skill,p in pairs(L.CraftJournalCatalog) do
    for _,rank in ipairs(p.ranks) do if rank.currentCap>0 then
        for _,faction in ipairs({"A","H"}) do
            local e={skillID=skill,baseRank=rank.requiredSkill,baseCap=rank.currentCap}
            local action,ok=J.Resolve(e,60,faction,ctx)
            assert(ok,p.name.." "..rank.rank.." "..faction..": "..action)
            e.baseRank=rank.requiredSkill-1
            action,ok=J.Resolve(e,60,faction,ctx);assert(ok and action:find("Reach skill",1,true))
            if rank.requiredCharacterLevel>0 then e.baseRank=rank.requiredSkill;action,ok=J.Resolve(e,rank.requiredCharacterLevel-1,faction,ctx);assert(ok and action:find("Reach character level",1,true)) end
            transitions=transitions+1
        end
    end end
    assert(J.Resolve({skillID=skill,baseRank=300,baseCap=300},60,"A",ctx):find("mastered"))
    assert(J.Resolve({skillID=skill,baseRank=299,baseCap=300},60,"A",ctx):find("Practice"))
end
assert(transitions==72)
local function result(skill,base,cap,faction,context) return J.Resolve({skillID=skill,baseRank=base,baseCap=cap},60,faction or "A",context or ctx) end
assert(result(129,15,75):find("50"))
assert(result(356,125,150):find("Booty Bay"))
ownedBook=1;assert(result(356,125,150):find("Study"));ownedBook=0
ownedBook=secret;local action,ok=result(356,125,150);assert(not ok and action:find("ownership"));ownedBook=0
local original=items[16083].vendors;items[16083].vendors={};action,ok=result(356,125,150);assert(not ok);items[16083].vendors=original
local fisher=all[2626];local prev=fisher.npcFlags;fisher.npcFlags=0;action,ok=result(356,125,150);assert(not ok);fisher.npcFlags=prev
active[6607]=true;assert(result(356,225,225):find("Complete"));active[6607]=nil
 done[6607]=true;action,ok=result(356,225,225);assert(not ok and action:find("complete"));done[6607]=nil
local q=quests[6607];q.requiredSkill={185,225};action,ok=result(356,225,225);assert(not ok);q.requiredSkill={356,225}
q.preQuestGroup={100};action,ok=result(356,225,225);assert(not ok);done[100]=true;assert(select(2,result(356,225,225)));q.preQuestGroup=nil
q.requiredRaces=2;assert(not select(2,result(356,225,225)));q.requiredRaces=0
q.startedBy={{1}};assert(not select(2,result(356,225,225)));q.startedBy={{12919}}
assert(result(333,200,225):find("Uldaman"))
local oldContract=LibQuestieDB.RequireContract;LibQuestieDB.RequireContract=function() return false end;assert(not L.QuestieDBNearby:GetCraftJournalContext());LibQuestieDB.RequireContract=oldContract
local professions={{"Alchemy",171,50,75,0},{"Fishing",356,125,150,0},{"First Aid",129,15,75,0}}
function GetProfessions() return 1,nil,3,2,nil end
function GetProfessionInfo(i) local p=professions[i];return p[1],1,p[3],p[4],0,0,p[2],p[5] end
local m=J.Sample(true);assert(m.learned==3 and #m.rows==3 and m.verifiedRoutes==3 and m.unknownSlots==0)
professions[1][5]=10;assert(J.Sample(true).uncertainRoutes==1)
C_SkillInfo={GetSkillLineInfoByID=function() return {rank=50,maxRank=75,modifier=10} end}
assert(J.Sample(true).verifiedRoutes==3)
professions[1][3]=secret;assert(J.Sample(true).unknownSlots==1 and J.Sample(true).learned==2);professions[1][3]=50
local oldList=GetProfessions;GetProfessions=function() return secret,nil,3,2 end;assert(J.Sample(true).unknownSlots==1);GetProfessions=oldList
-- Addon-owned widgets: record only model presentation and lifecycle intent.
local methods={}
local function widget(parent) return setmetatable({parent=parent,shown=true,scripts={},events={}}, {__index=methods}) end
for _,name in ipairs({"SetPoint","ClearAllPoints","SetAllPoints","SetTextColor","SetTexture","SetTexCoord","EnableMouse","EnableMouseWheel","RegisterForClicks","SetWidth","SetJustifyH","SetJustifyV","SetWordWrap"}) do methods[name]=function() end end
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:SetText(s) self.text=s end
function methods:CreateTexture() return widget(self) end
function methods:CreateFontString() return widget(self) end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false;if self.scripts.OnHide then self.scripts.OnHide() end end
function methods:SetScript(name,fn) self.scripts[name]=fn end
local refused
function methods:RegisterEvent(e) if e==refused then return false end;self.events[e]=true end
function methods:UnregisterAllEvents() self.events={} end
function CreateFrame(_,_,p) return widget(p) end
local tooltip={lines={}}
GameTooltip={SetOwner=function(_,owner) tooltip.owner=owner end,SetText=function(_,s) tooltip.title=s;tooltip.lines={} end,AddLine=function(_,s) tooltip.lines[#tooltip.lines+1]=s end,Show=function() tooltip.shown=true end,Hide=function() tooltip.shown=false;tooltip.owner=nil end,IsOwned=function(_,b) return tooltip.owner==b end}
local shell={root=widget(),progression=widget(),progressionXPPlate=widget(),progressionHearthPlate=widget(),progressionXPCaption=widget(),progressionHearthCaption=widget(),progressionDivider=widget(),progressionRunning=true}
J:Start(shell);local s=shell.craftJournal;assert(s.running and s.button.shown and not s.panel.shown)
s.button.scripts.OnEnter();assert(tooltip.shown and #tooltip.lines==3)
s.button.scripts.OnClick();assert(s.panel.shown and s.open and s.rows[1].frame.shown and not tooltip.shown)
professions[3][3]=50;s.driver.scripts.OnEvent(nil,"SKILL_LINES_CHANGED");assert(s.rows[2].action.text:find("training"))
s.button.scripts.OnClick();assert(not s.open and not s.panel.shown and not J:Status(shell).route1)
s.button.scripts.OnClick();s.button.scripts.OnEnter();J:Stop(shell);assert(not s.running and not s.open and not s.panel.shown and not s.button.shown and not tooltip.shown and next(s.driver.events)==nil)
refused="SKILL_LINES_CHANGED";J:Start(shell);s.button.scripts.OnClick();assert(J:Status(shell).verifiedRoutes==0 and J:Status(shell).uncertainRoutes==3);J:Stop(shell)
print("P0597 actual-source Craft Journal PASS: 72 faction transitions, thresholds, mastery, trainer/book/quest validation, secret/unknown data, modifier corroboration, tooltip/unfold/event refresh/close")
