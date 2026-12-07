local _, Logres = ...
local Journal = {}
Logres.CraftJournal = Journal

-- Source calls are optional and read-only; ordinary nil is distinct from a
-- failed/restricted query. Never inspect or format a restricted value.
local function ordinary(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue,v)
    return ok and secret == false
end
local function field(t,k)
    if not ordinary(t) or type(t) ~= "table" then return nil,false end
    local ok,v=pcall(function() return t[k] end)
    if ok and ordinary(v) then return v,true end
    return nil,false
end
local function read(fn,...)
    if not ordinary(fn) or type(fn) ~= "function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok and ordinary(v) then return v,true end
    return nil,false
end
local function integer(v,lo,hi)
    if ordinary(v) and type(v)=="number" and v>=lo and v<=hi and v==math.floor(v) then return v end
end
local function stringValue(v)
    if ordinary(v) and type(v)=="string" and #v>0 and #v<=100 and not v:find("[%c|]") then return v end
end
local function query(db,key,id)
    return read(field(db,key),id)
end
local function ids(list,limit,optional)
    if not ordinary(list) then return nil end
    if list==nil and optional then return {} end
    if type(list)~="table" then return nil end
    local out,seen={},{}
    for i=1,limit+1 do
        local v,ok=field(list,i)
        if not ok then return nil end
        if v==nil then return out end
        local id=integer(v,1,2147483647)
        if not id or i>limit or seen[id] then return nil end
        seen[id]=true;out[#out+1]=id
    end
end
local function has(list,id)
    for _,v in ipairs(list or {}) do if v==id then return true end end
    return false
end
local function maskHas(mask,bit)
    return mask and bit and bit>0 and mask%(bit*2)>=bit
end
local function flag(npc,id,role)
    local enums=field(_G.LibQuestieDB,"Enum")
    local flags=field(enums,"npcFlags")
    local bit=integer(field(flags,role),1,1073741824)
    if not bit then return false end
    local n=bit
    while n>1 and n%2==0 do n=n/2 end
    return n==1 and maskHas(integer(query(npc,"npcFlags",id),0,2147483647),bit)
end
local function compatible(value,faction)
    return value==faction or value=="AH"
end
local function location(context,area,hint)
    if hint and hint.locationPolicy=="instance-name-only" then
        return read(_G.GetLocale)=="enUS" and hint.localityHintEnUS or nil
    end
    local best
    for map,mapped in pairs(context.mapping) do
        if mapped==area and (not best or map<best) then best=map end
    end
    if not best then return nil end
    local info=read(field(_G.C_Map,"GetMapInfo"),best)
    local name=stringValue(field(info,"name"))
    if not name then return nil end
    -- Preserve the corroborated zone alongside the curated locality, without
    -- duplicating a zone-only hint or changing the instance-only policy.
    if hint and hint.localityHintEnUS and read(_G.GetLocale)=="enUS" then
        local locality=hint.localityHintEnUS
        if locality~=name then return locality..", "..name end
    end
    return name
end
local function resolveNPC(context,id,faction,role,hint)
    local npc=_G.NpcDB
    local name=stringValue(query(npc,"name",id))
    local friendliness=stringValue(query(npc,"friendlyToFaction",id))
    local area=integer(query(npc,"zoneID",id),1,2147483647)
    if not name or not area or not compatible(friendliness,faction) then return nil end
    if hint and (hint.expectedAreaID~=area or hint.expectedFriendlyToFaction~=friendliness) then return nil end
    if role and not flag(npc,id,role) then return nil end
    local spawns=query(npc,"spawns",id)
    local rows=field(spawns,area)
    local found=false
    for i=1,32 do
        local pair,ok=field(rows,i)
        if not ok or pair==nil then break end
        local x,y=field(pair,1),field(pair,2)
        if ordinary(x) and ordinary(y) and type(x)=="number" and type(y)=="number" then
            if x>=0 and x<=100 and y>=0 and y<=100 then found=true;break end
            if x==-1 and y==-1 and hint and hint.locationPolicy=="instance-name-only" then found=true;break end
        end
    end
    if not found then return nil end
    local place=location(context,area,hint)
    if place then return {name=name,place=place,id=id,area=area} end
end
local function selectNPC(context,records,allowed,faction,role,additional)
    local best,seen=nil,{}
    local function consider(id,hint)
        if seen[id] then return end
        seen[id]=true
        if allowed and not has(allowed,id) then return end
        if hint and not compatible(hint.expectedFriendlyToFaction,faction) then
            if not additional then return end
            hint=nil
        end
        local row=resolveNPC(context,id,faction,role,hint)
        -- A currently composed book vendor may have moved since the catalog.
        -- Retry its identity without the curated hint, never without the role.
        if not row and additional and hint then row=resolveNPC(context,id,faction,role,nil) end
        if row and (not best or (row.area==context.currentArea and best.area~=context.currentArea)) then best=row end
    end
    for _,record in ipairs(records or {}) do consider(record.npcID,record) end
    if additional and allowed then
        table.sort(allowed)
        for _,id in ipairs(allowed) do consider(id,nil) end
    end
    return best
end
local function questState(id)
    local active,ok=read(field(_G.C_QuestLog,"IsOnQuest"),id)
    local done,known=read(field(_G.C_QuestLog,"IsQuestFlaggedCompleted"),id)
    if not ok or not known or type(active)~="boolean" or type(done)~="boolean" or (active and done) then return nil,nil end
    return active,done
end
local function questPrerequisites(db,id)
    for _,spec in ipairs({{"preQuestGroup",true},{"preQuestSingle",false}}) do
        local raw,ok=query(db,spec[1],id)
        if not ok then return false end
        local list=ids(raw,64,true)
        if not list then return false end
        local matched=0
        for _,prereq in ipairs(list) do
            local _,done=questState(prereq)
            if done==nil then return false end
            if done then matched=matched+1 end
        end
        if #list>0 and ((spec[2] and matched~=#list) or (not spec[2] and matched==0)) then return false end
    end
    return true
end
local function questRequirements(db,id,skillID,rank)
    local pair=query(db,"requiredSkill",id)
    if integer(field(pair,1),1,1000)~=skillID or integer(field(pair,2),0,300)~=rank.requiredSkill then return false end
    if integer(query(db,"requiredLevel",id),0,100)~=rank.requiredCharacterLevel then return false end
    local alternative,ok=query(db,"requiredRanks",id)
    if not ok then return false end
    if alternative~=nil then
        local first,known=field(alternative,1)
        if not known or first~=nil then return false end
    end
    local races,known=query(db,"requiredRaces",id)
    if not known then return false end
    if races~=nil then
        races=integer(races,0,2147483647)
        if not races then return false end
        if races>0 then
            local okRace,_,_,raceID=pcall(_G.UnitRace,"player")
            local race=okRace and integer(raceID,1,1000)
            local masks=field(field(_G.LibQuestieDB,"Enum"),"raceMaskById")
            local bit=race and integer(field(masks,race),1,1073741824)
            if not maskHas(races,bit) then return false end
        end
    end
    return true
end
local function uncertain(reason)
    return "Seek further guidance; "..reason..".",false
end
function Journal.Resolve(entry,level,faction,context)
    local prof=Logres.CraftJournalCatalog[entry.skillID]
    local skill=integer(entry.baseRank,0,300)
    local cap=integer(entry.baseCap,1,300)
    if not prof or not skill or not cap or skill>cap then return uncertain("your base rank is unverified") end
    if cap==prof.terminalCap then
        if skill==cap then return "You have mastered this craft.",true end
        return "Practice your craft until skill "..cap..".",true
    end
    local rank
    for _,row in ipairs(prof.ranks) do if row.currentCap==cap then rank=row;break end end
    if not rank then return uncertain("your trained rank is unverified") end
    if skill<rank.requiredSkill then return "Reach skill "..rank.requiredSkill.." to advance.",true end
    if rank.requiredCharacterLevel>0 then
        if not integer(level,1,1000) then return uncertain("your character level is unverified") end
        if level<rank.requiredCharacterLevel then return "Reach character level "..rank.requiredCharacterLevel.." to advance.",true end
    end
    if faction~="A" and faction~="H" then return uncertain("your faction is unverified") end
    if not context then return uncertain("the route is uncharted") end
    if rank.method=="trainer" then
        local npc=selectNPC(context,rank.trainerCandidates,nil,faction,"TRAINER",false)
        if npc then return "Seek "..npc.name.." in "..npc.place.." for "..rank.rank.." training.",true end
    elseif rank.method=="book" then
        local db=_G.ItemDB
        local name=stringValue(query(db,"name",rank.itemID))
        local required,known=query(db,"requiredLevel",rank.itemID)
        if not name or not known or (required~=nil and (not integer(required,0,100) or (required>0 and (not level or required>level)))) then return uncertain("the book is unverified") end
        local count=integer(read(_G.GetItemCount,rank.itemID,false,false),0,1000000)
        -- Unknown ownership does not invalidate an independently verified vendor route.
        if count and count>0 then return "Study "..name.." from your bags.",true end
        local vendors=ids(query(db,"vendors",rank.itemID),128,false)
        local npc=vendors and selectNPC(context,rank.expectedVendorRecords,vendors,faction,"VENDOR",true)
        if npc then
            local verb=count==nil and "Obtain " or "Purchase "
            return verb..name.." from "..npc.name.." in "..npc.place..".",true
        end
    elseif rank.method=="quest" then
        local id=rank.questIDsByFaction[faction] or rank.questIDsByFaction.AH
        local db=_G.QuestDB
        local name=id and stringValue(query(db,"name",id))
        if not name or not questRequirements(db,id,entry.skillID,rank) then return uncertain("the quest requirements are unverified") end
        local active,done=questState(id)
        if active==nil then return uncertain("your quest progress is unverified") end
        if done then return "Verify your training; the advancement quest is complete.",false end
        if active then return "Complete "..name.." to advance.",true end
        if not questPrerequisites(db,id) then return uncertain("the quest prerequisites are unverified") end
        local starts=query(db,"startedBy",id)
        local npcs=ids(field(starts,1),64,false)
        local npc=npcs and selectNPC(context,rank.expectedStarterRecords,npcs,faction,nil,false)
        if npc then return "Seek "..npc.name.." in "..npc.place.." for "..name..".",true end
    end
    return uncertain("the next route is unverified")
end

function Journal.Sample(wantRoutes)
    local source=Logres.NPCTrainerProfessionContext.Read()
    local model={rows={},lines={},learned=#source.owned,unknownSlots=source.unknownSlots or (source.status=="unavailable" and 1 or 0),verifiedRoutes=0,uncertainRoutes=0,reason=source.status}
    local context,level,faction
    if wantRoutes then
        level=integer(read(_G.UnitLevel,"player"),1,1000)
        local token=read(_G.UnitFactionGroup,"player")
        faction=token=="Alliance" and "A" or token=="Horde" and "H" or nil
        local ok,value=pcall(function() return Logres:GetModule("QuestieDBNearby"):GetCraftJournalContext() end)
        if ok then context=value end
    end
    for _,entry in ipairs(source.owned) do
        local line=entry.name.." "..entry.level.."/"..entry.cap
        if entry.modifier and entry.modifier>0 then line=line.." (+"..entry.modifier..")" end
        if not entry.baseRank then line=line.." (base unverified)" end
        model.lines[#model.lines+1]=line
        if wantRoutes then
            local ok,action,verified=pcall(Journal.Resolve,entry,level,faction,context)
            if not ok then action,verified=uncertain("the route is unavailable") end
            model.rows[#model.rows+1]={title=line,action=action}
            if verified then model.verifiedRoutes=model.verifiedRoutes+1 else model.uncertainRoutes=model.uncertainRoutes+1 end
        end
    end
    if #model.lines==0 then model.lines[1]="No verified learned professions" end
    if model.unknownSlots>0 or source.status=="unavailable" then model.lines[#model.lines+1]="Some skill data is unavailable" end
    return model
end

-- Owned presentation only. The chart controls lifetime; this module never
-- controls a stock frame or performs a profession/quest transaction.
local EVENTS={"SKILL_LINES_CHANGED","PLAYER_LEVEL_UP","QUEST_LOG_UPDATE","QUEST_TURNED_IN","BAG_UPDATE_DELAYED",
    "ADDON_RESTRICTION_STATE_CHANGED","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","ZONE_CHANGED_NEW_AREA","ZONE_CHANGED","ZONE_CHANGED_INDOORS","ADDON_LOADED"}
local function label(parent,font,text,anchor,x,y)
    local f=parent:CreateFontString(nil,"OVERLAY",font)
    f:SetPoint(anchor,parent,anchor,x,y);f:SetTextColor(.94,.84,.62,1);f:SetText(text)
    return f
end
local function anchor(frame,point,relative,x,y)
    frame:ClearAllPoints();frame:SetPoint(point,relative,point,x,y)
end
local function hideTooltip(s)
    if s and s.button and GameTooltip and read(GameTooltip.IsOwned,GameTooltip,s.button)==true then GameTooltip:Hide() end
end
local function originalLayout(shell)
    local group=shell.progression
    anchor(shell.progressionXPPlate,"TOP",group,0,-14)
    anchor(shell.progressionHearthPlate,"BOTTOM",group,0,14)
    anchor(shell.progressionXPCaption,"TOP",group,0,-68)
    anchor(shell.progressionHearthCaption,"BOTTOM",group,0,2)
    shell.progressionDivider:Show()
end
local function journalLayout(shell,s)
    local group=shell.progression
    anchor(shell.progressionXPPlate,"TOP",group,0,-4)
    anchor(shell.progressionHearthPlate,"TOP",group,0,-84)
    anchor(shell.progressionXPCaption,"TOP",group,0,-54)
    anchor(shell.progressionHearthCaption,"TOP",group,0,-134)
    shell.progressionDivider:Hide()
    s.button:Show();s.caption:Show()
end
local function close(s)
    s.open=false
    if s.model then s.model.rows={};s.model.verifiedRoutes=0;s.model.uncertainRoutes=0 end
    if s.panel then s.panel:Hide() end
    hideTooltip(s)
end
function Journal:Refresh(shell,reason)
    local s=shell.craftJournal
    if not s or not s.running then return end
    local ok,model=pcall(Journal.Sample,s.open)
    if not ok then model={lines={"Skill data unavailable"},rows={},reason="source-failed",unknownSlots=1,verifiedRoutes=0,uncertainRoutes=0} end
    -- If a required refresh capability is absent, never retain definitive
    -- route advice that could go stale while the journal is open.
    if not (s.events.SKILL_LINES_CHANGED and s.events.PLAYER_LEVEL_UP
        and s.events.QUEST_LOG_UPDATE and s.events.BAG_UPDATE_DELAYED
        and s.events.PLAYER_REGEN_ENABLED and s.events.PLAYER_REGEN_DISABLED
        and s.events.ADDON_RESTRICTION_STATE_CHANGED) then
        for _,row in ipairs(model.rows) do row.action="Reopen when live skill and route updates are available." end
        model.verifiedRoutes=0;model.uncertainRoutes=#model.rows
        model.reason="refresh-events-unavailable"
    end
    s.model=model;s.reason=reason..":"..model.reason;s.refreshes=(s.refreshes or 0)+1
    hideTooltip(s)
    if not s.open then return end
    local count=#model.rows
    -- Fixed six owned slots plus a status line; shrink attached parchment to
    -- the actual number of rows without reparenting or resizing the chart.
    local height=56+math.max(count,1)*48+(model.unknownSlots>0 and 16 or 0)
    s.panel:SetSize(460,height)
    for i,row in ipairs(s.rows) do
        local value=model.rows[i]
        if value then row.title:SetText(value.title);row.action:SetText(value.action);row.frame:Show()
        else row.frame:Hide() end
    end
    s.empty:SetText(count==0 and model.lines[1] or "")
    s.warning:SetText(model.unknownSlots>0 and "Some skill data is unavailable." or "")
    s.panel:Show()
end
function Journal:Build(shell)
    if shell.craftJournal then return shell.craftJournal.built and shell.craftJournal or nil end
    local s={running=false,open=false,events={}}
    shell.craftJournal=s
    local theme=Logres.Theme.activeQuest
    local group=shell.progression
    local button=CreateFrame("Button",nil,group)
    s.button=button;button:Hide();button:SetSize(48,48);button:SetPoint("TOP",group,"TOP",0,-164)
    button:EnableMouse(true);button:EnableMouseWheel(false);button:RegisterForClicks("LeftButtonUp")
    local base=button:CreateTexture(nil,"BACKGROUND");base:SetAllPoints(button)
    base:SetTexture(Logres.Theme.mediaRoot.."Compass\\chart_medallion.tga")
    -- Use the exact owned profession-trainer glyph from the chart service
    -- atlas; preserve its 100:80 aspect ratio inside the existing ring.
    local icon
    local artOK=pcall(function()
        local policy=Logres.Theme.minimapServiceArt
        local coords=policy.coords.Pt
        icon=button:CreateTexture(nil,"ARTWORK");icon:Hide()
        icon:SetSize(30,24);icon:SetPoint("CENTER",button,"CENTER",0,0)
        local loaded=icon:SetTexture(policy.texture)
        assert(ordinary(loaded) and loaded~=false)
        local cropped=icon:SetTexCoord(coords[1],coords[2],coords[3],coords[4])
        assert(ordinary(cropped) and cropped~=false)
        icon:Show()
    end)
    if not artOK then
        if icon then pcall(icon.Hide,icon) end
        label(button,theme.ambientFont,"Pt","CENTER",0,0)
    end
    s.caption=label(group,theme.ambientFont,"Professions","TOP",0,-214);s.caption:Hide()
    local panel=CreateFrame("Frame",nil,shell.root)
    s.panel=panel;panel:Hide();panel:SetPoint("TOP",shell.root,"BOTTOM",0,5);panel:SetSize(460,104)
    panel:EnableMouse(false);panel:EnableMouseWheel(false)
    -- Stretched accepted panel art follows the content height. No native
    -- strata, geometry, zoom, drag, input or restoration state is changed.
    local paper=panel:CreateTexture(nil,"BACKGROUND");paper:SetAllPoints(panel);paper:SetTexture(theme.assets.panel)
    label(panel,theme.titleFont,"Craft Journal","TOP",0,-14)
    local rule=panel:CreateTexture(nil,"ARTWORK");rule:SetTexture(theme.assets.dividerPlain);rule:SetSize(396,2);rule:SetPoint("TOP",panel,"TOP",0,-38)
    s.rows={}
    for i=1,6 do
        local row=CreateFrame("Frame",nil,panel);row:SetSize(414,48);row:SetPoint("TOPLEFT",panel,"TOPLEFT",23,-44-(i-1)*48);row:Hide()
        local title=label(row,theme.titleFont,"","TOPLEFT",0,0)
        local action=label(row,theme.ambientFont,"","TOPLEFT",0,-20)
        action:SetWidth(410);action:SetJustifyH("LEFT");action:SetJustifyV("TOP");action:SetWordWrap(true)
        s.rows[i]={frame=row,title=title,action=action}
    end
    s.empty=label(panel,theme.ambientFont,"","TOPLEFT",23,-48)
    s.warning=label(panel,theme.ambientFont,"","BOTTOMLEFT",23,8)
    button:SetScript("OnEnter",function()
        if not s.running or not GameTooltip then return end
        pcall(function()
            Journal:Refresh(shell,"hover")
            GameTooltip:SetOwner(button,"ANCHOR_TOP");GameTooltip:SetText("Professions")
            for _,line in ipairs(s.model.lines) do GameTooltip:AddLine(line,.94,.84,.62,true) end
            GameTooltip:Show()
        end)
    end)
    button:SetScript("OnLeave",function() pcall(hideTooltip,s) end)
    button:SetScript("OnClick",function()
        if not s.running or not shell.progressionRunning then return end
        local ok=pcall(function()
            if s.open then close(s) else
                if Logres.QuestJournal then Logres.QuestJournal:Close(shell) end
                s.open=true;Journal:Refresh(shell,"unfold")
            end
        end)
        if not ok then pcall(close,s);s.reason="render-failed" end
    end)
    button:SetScript("OnHide",function() pcall(close,s) end)
    local driver=CreateFrame("Frame",nil,group);s.driver=driver
    driver:SetScript("OnEvent",function(_,event,addon)
        if not s.running then return end
        if event=="ADDON_LOADED" and (not ordinary(addon) or addon~="QuestieDB") then return end
        local ok=pcall(Journal.Refresh,Journal,shell,event)
        if not ok then pcall(close,s);s.reason="render-failed" end
    end)
    s.built=true
    return s
end
function Journal:Start(shell)
    local s=self:Build(shell)
    if not s then return end
    if s.running then return end
    s.running=true;s.events={}
    for _,event in ipairs(EVENTS) do
        local result,ok=read(s.driver.RegisterEvent,s.driver,event)
        if ok and result~=false then s.events[event]=true end
    end
    journalLayout(shell,s)
    self:Refresh(shell,"open")
end
function Journal:Stop(shell)
    local s=shell.craftJournal
    if not s then return end
    s.running=false;s.model=nil;s.events={};s.reason="closed"
    if s.driver then pcall(s.driver.UnregisterAllEvents,s.driver) end
    pcall(close,s)
    if s.button then pcall(s.button.Hide,s.button) end
    if s.caption then pcall(s.caption.Hide,s.caption) end
    if s.built then pcall(originalLayout,shell) end
end
function Journal:Status(shell)
    local s=shell.craftJournal or {}
    local m=s.model or {}
    local count=0;for _ in pairs(s.events or {}) do count=count+1 end
    local result={running=s.running==true,open=s.open==true,reason=s.reason or "not-built",learned=m.learned,
        unknownSlots=m.unknownSlots,verifiedRoutes=m.verifiedRoutes,uncertainRoutes=m.uncertainRoutes,refreshes=s.refreshes or 0,eventCount=count}
    for i,row in ipairs(m.rows or {}) do result["route"..i]=row.title..": "..row.action end
    return result
end
-- P0605: a second attached journal, with the same owned parchment and ring.
-- Paginate the complete accepted log; no invisible click plane or map input.
local QuestJournal={}
Logres.QuestJournal=QuestJournal
local QUEST_PAGE=8
local function questClose(s)
    s.open=false;s.page=1;s.model=nil
    if s.panel then s.panel:Hide() end
    if GameTooltip and s.button then pcall(function() if GameTooltip:IsOwned(s.button) then GameTooltip:Hide() end end) end
    for _,row in ipairs(s.rows or {}) do
        row.id=nil;row.titleText=nil;row.downID=nil
        if GameTooltip then pcall(function() if GameTooltip:IsOwned(row.frame) then GameTooltip:Hide() end end) end
        row.frame:Hide()
    end
end
function QuestJournal:Close(shell)
    if shell.questJournal then questClose(shell.questJournal) end
end
local function questInput()
    return Logres.QuestFocus and Logres.QuestFocus:Active() and read(InCombatLockdown)==false
end
function QuestJournal:Refresh(shell)
    local s=shell.questJournal
    if not s or not s.running or not s.open then return end
    local focus=Logres.QuestFocus
    local ok,model=pcall(function() return focus:ReadModel() end)
    if not ok or type(model)~="table" then questClose(s);s.reason="quest-source-failed";return end
    s.model=model;s.reason=model.reason
    local pages=math.max(1,math.ceil(#model.rows/QUEST_PAGE))
    s.page=math.min(math.max(1,s.page or 1),pages)
    local can=questInput()==true
    s.auto:EnableMouse(can and focus.eventsReady==true)
    s.autoTitle:SetText(model.mode=="auto" and "Automatic focus  ·  Selected" or "Automatic focus")
    s.autoTitle:SetTextColor(model.mode=="auto" and 1 or .8,model.mode=="auto" and .88 or .72,.55,1)
    s.mode:SetText(not can and "Focus selection unavailable" or model.pending and "Waiting for native focus" or model.mode=="manual" and "Manual focus" or "Nearest quest in this zone")
    for i,row in ipairs(s.rows) do
        local value=model.rows[(s.page-1)*QUEST_PAGE+i]
        if GameTooltip then pcall(function() if GameTooltip:IsOwned(row.frame) then GameTooltip:Hide() end end) end
        if value then
            row.id=value.id;row.titleText=value.title
            row.title:SetText(value.title)
            row.distance:SetText(value.distance and string.format("%.0f yd",value.distance) or "Location unverified")
            row.title:SetTextColor(model.focused==value.id and 1 or .86,model.focused==value.id and .9 or .78,.62,1)
            row.state:SetText(model.focused==value.id and "Focused" or "")
            row.frame:EnableMouse(can);row.frame:Show()
        else row.id=nil;row.titleText=nil;row.frame:EnableMouse(false);row.frame:Hide() end
    end
    s.empty:SetText(#model.rows==0 and "No accepted quests available." or "")
    s.pageText:SetText(string.format("%d local · %d accepted   |   %d / %d",model.localCount,#model.rows,s.page,pages))
    s.prev:EnableMouse(s.page>1);s.next:EnableMouse(s.page<pages)
    s.panel:Show()
end
function QuestJournal:Build(shell)
    if shell.questJournal then return shell.questJournal.built and shell.questJournal or nil end
    local s={open=false,page=1,running=false,rows={}}
    shell.questJournal=s
    local theme=Logres.Theme.activeQuest
    local group=shell.progression
    local button=CreateFrame("Button",nil,group)
    s.button=button;button:Hide();button:SetSize(48,48);button:SetPoint("TOP",group,"TOP",0,-196)
    button:EnableMouse(true);button:EnableMouseWheel(false);button:RegisterForClicks("LeftButtonUp")
    local base=button:CreateTexture(nil,"BACKGROUND");base:SetAllPoints(button)
    base:SetTexture(Logres.Theme.mediaRoot.."Compass\\chart_medallion.tga")
    local icon=button:CreateTexture(nil,"ARTWORK");icon:SetSize(27,31);icon:SetPoint("CENTER",button,"CENTER",0,0)
    local art=Logres.Theme.compass and Logres.Theme.compass.assets and Logres.Theme.compass.assets.questDestination
    local loaded,artOK=read(icon.SetTexture,icon,art)
    if not art or not artOK or loaded==false then icon:Hide();label(button,theme.titleFont,"Q","CENTER",0,0) end
    s.caption=label(group,theme.ambientFont,"Quests","TOP",0,-246);s.caption:Hide()
    local panel=CreateFrame("Frame",nil,shell.root)
    s.panel=panel;panel:Hide();panel:SetPoint("TOP",shell.root,"BOTTOM",0,5);panel:SetSize(460,376)
    if type(panel.SetClampedToScreen)=="function" then pcall(panel.SetClampedToScreen,panel,true) end
    panel:EnableMouse(false);panel:EnableMouseWheel(false)
    local paper=panel:CreateTexture(nil,"BACKGROUND");paper:SetAllPoints(panel);paper:SetTexture(theme.assets.panel)
    label(panel,theme.titleFont,"Quest Journal","TOP",0,-13)
    s.mode=label(panel,theme.ambientFont,"","TOP",0,-34)
    local rule=panel:CreateTexture(nil,"ARTWORK");rule:SetTexture(theme.assets.dividerPlain);rule:SetSize(396,2);rule:SetPoint("TOP",panel,"TOP",0,-49)
    local function control(parent,w,h,point,x,y,fn)
        local b=CreateFrame("Button",nil,parent);b:SetSize(w,h);b:SetPoint(point,parent,point,x,y)
        b:EnableMouse(true);b:EnableMouseWheel(false);b:RegisterForClicks("LeftButtonUp")
        b:SetScript("OnClick",fn);return b
    end
    s.auto=control(panel,414,25,"TOPLEFT",23,-52,function()
        if not s.open or not s.running or not questInput() then return end
        pcall(Logres.QuestFocus.Auto,Logres.QuestFocus)
        QuestJournal:Refresh(shell)
    end)
    s.autoTitle=label(s.auto,theme.titleFont,"Automatic focus","LEFT",0,0)
    for i=1,QUEST_PAGE do
        local entry={}
        entry.frame=control(panel,414,32,"TOPLEFT",23,-82-(i-1)*32,function()
            local down=entry.downID;entry.downID=nil
            if not s.running or not s.open or not entry.id or entry.id~=down or not questInput() then return end
            local active=Logres:GetModule("ActiveQuest")
            if active and type(active.FocusQuestID)=="function" then pcall(active.FocusQuestID,active,entry.id) end
            QuestJournal:Refresh(shell)
        end)
        entry.frame:SetScript("OnMouseDown",function(_,button)
            entry.downID=ordinary(button) and button=="LeftButton" and entry.id or nil
        end)
        entry.title=label(entry.frame,theme.ambientFont,"","TOPLEFT",0,-2)
        entry.title:SetWidth(280);entry.title:SetJustifyH("LEFT");entry.title:SetWordWrap(true);entry.title:SetHeight(29)
        entry.distance=label(entry.frame,theme.ambientFont,"","TOPRIGHT",0,-2)
        entry.state=label(entry.frame,theme.ambientFont,"","BOTTOMRIGHT",0,2)
        entry.frame:SetScript("OnEnter",function()
            if s.open and entry.titleText and GameTooltip then pcall(function()
                GameTooltip:SetOwner(entry.frame,"ANCHOR_TOP");GameTooltip:SetText(entry.titleText);GameTooltip:Show()
            end) end
        end)
        entry.frame:SetScript("OnLeave",function() if GameTooltip then pcall(function() if GameTooltip:IsOwned(entry.frame) then GameTooltip:Hide() end end) end end)
        entry.frame:Hide();s.rows[i]=entry
    end
    s.empty=label(panel,theme.ambientFont,"","TOPLEFT",23,-88)
    s.prev=control(panel,30,24,"BOTTOMLEFT",20,10,function() if s.open and s.page>1 then s.page=s.page-1;QuestJournal:Refresh(shell) end end)
    s.next=control(panel,30,24,"BOTTOMRIGHT",-20,10,function() if s.open and s.model and s.page*QUEST_PAGE<#s.model.rows then s.page=s.page+1;QuestJournal:Refresh(shell) end end)
    label(s.prev,theme.titleFont,"‹","CENTER",0,0);label(s.next,theme.titleFont,"›","CENTER",0,0)
    s.pageText=label(panel,theme.ambientFont,"","BOTTOM",0,16)
    button:SetScript("OnClick",function()
        if not s.running or not shell.progressionRunning then return end
        local worked=pcall(function()
            if s.open then questClose(s) else
                if shell.craftJournal then close(shell.craftJournal) end
                s.open=true;s.page=1;QuestJournal:Refresh(shell)
            end
        end)
        if not worked then pcall(questClose,s);s.reason="quest-render-failed" end
    end)
    button:SetScript("OnEnter",function()
        if s.running and GameTooltip then pcall(function()
            GameTooltip:SetOwner(button,"ANCHOR_TOP");GameTooltip:SetText("Quest Journal")
            GameTooltip:AddLine("Select a quest or follow the nearest verified destination.",.94,.84,.62,true);GameTooltip:Show()
        end) end
    end)
    button:SetScript("OnLeave",function() if GameTooltip then pcall(function() if GameTooltip:IsOwned(button) then GameTooltip:Hide() end end) end end)
    button:SetScript("OnHide",function() pcall(questClose,s) end)
    s.built=true;return s
end
function QuestJournal:Start(shell)
    if not shell.craftJournal or not shell.craftJournal.running then return end
    local s=self:Build(shell)
    if not s or s.running then return end
    local group=shell.progression;local craft=shell.craftJournal
    group:SetSize(96,258)
    anchor(shell.progressionXPPlate,"TOP",group,0,-4)
    anchor(shell.progressionHearthPlate,"TOP",group,0,-68)
    anchor(craft.button,"TOP",group,0,-132)
    anchor(shell.progressionXPCaption,"TOP",group,0,-54)
    anchor(shell.progressionHearthCaption,"TOP",group,0,-118)
    anchor(craft.caption,"TOP",group,0,-182)
    s.running=true;s.reason="closed"
    s.button:Show();s.caption:Show()
    if Logres.QuestFocus then Logres.QuestFocus.shell=shell end
end
function QuestJournal:Stop(shell)
    local s=shell.questJournal
    if not s then return end
    s.running=false;s.reason="closed";questClose(s)
    if s.button then s.button:Hide() end
    if s.caption then s.caption:Hide() end
    if Logres.QuestFocus and Logres.QuestFocus.shell==shell then Logres.QuestFocus.shell=nil end
    shell.progression:SetSize(96,232)
    if shell.craftJournal and shell.craftJournal.built then journalLayout(shell,shell.craftJournal) end
end
function QuestJournal:Status(shell)
    local s=shell.questJournal or {};local model=s.model or {}
    return {running=s.running==true,open=s.open==true,reason=s.reason or "not-built",page=s.page,
        localCount=model.localCount,acceptedCount=model.rows and #model.rows,focused=model.focused,mode=model.mode}
end

return Journal
