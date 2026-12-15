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
local JOURNAL_WIDTH=460
local function journalHeight(count,unknownSlots)
    return 56+math.max(count,1)*48+(unknownSlots>0 and 16 or 0)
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
function Journal:Close(shell)
    if shell.craftJournal then close(shell.craftJournal) end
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
    local prior=s.model
    s.model=model;s.reason=reason..":"..model.reason;s.refreshes=(s.refreshes or 0)+1
    hideTooltip(s)
    if not s.open then
        if shell.questJournal and shell.questJournal.open and Logres.QuestJournal
            and (not prior or prior.learned~=model.learned or prior.unknownSlots~=model.unknownSlots) then
            local worked=pcall(Logres.QuestJournal.Refresh,Logres.QuestJournal,shell)
            if not worked then
                Logres.QuestJournal:Close(shell);shell.questJournal.reason="quest-render-failed"
            end
        end
        return
    end
    local count=#model.rows
    -- Fixed six owned slots plus a status line; shrink attached parchment to
    -- the actual number of rows without reparenting or resizing the chart.
    local height=journalHeight(count,model.unknownSlots)
    s.panel:SetSize(JOURNAL_WIDTH,height)
    for i,row in ipairs(s.rows) do
        local value=model.rows[i]
        if value then row.title:SetText(value.title);row.action:SetText(value.action);row.frame:Show()
        else row.frame:Hide() end
    end
    s.empty:SetText(count==0 and model.lines[1] or "")
    s.warning:SetText(model.unknownSlots>0 and "Some skill data is unavailable." or "")
    s.panel:Show()
    if Logres.ControllerChartFocus then Logres.ControllerChartFocus:ValidateSelection() end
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
    s.panel=panel;panel:Hide();panel:SetPoint("TOP",shell.root,"BOTTOM",0,5);panel:SetSize(JOURNAL_WIDTH,104)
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
-- P0613: one read-only, quest-ID-specific hover model for owned journal
-- rows and accepted chart markers. No selection, requests, or update driver.
local QuestHover={last={reason="not-sampled"}}
Logres.QuestHover=QuestHover
local HOVER_LIMIT=8
local function hoverText(v,limit)
    if ordinary(v) and type(v)=="string" and #v>0 and #v<=limit and not v:find("[%c|]") then return v end
end
local function hoverDB()
    local lib=field(_G,"LibQuestieDB")
    if read(field(lib,"RequireContract"),1)~=true then return nil end
    local mode=field(lib,"readMode")
    local flavor
    if mode=="source" then flavor=field(field(lib,"flavor"),"name")
    elseif mode=="baked" then
        flavor=read(field(C_AddOns,"GetAddOnMetadata") or GetAddOnMetadata,"QuestieDB","X-Flavor")
    end
    if flavor=="Forever" then return field(lib,"Quest"),field(lib,"Item") end
end
local function rewardRows(model,countFn,itemFn,id,kind,items)
    local countValue
    if kind=="choices" then countValue=read(countFn,id,false) else countValue=read(countFn,id) end
    local count=integer(countValue,0,100)
    if not count then model.partial=true;return end
    if count>HOVER_LIMIT then model.partial=true end
    for i=1,math.min(count,HOVER_LIMIT) do
        if not ordinary(itemFn) or type(itemFn)~="function" then model.partial=true;return end
        local ok,name,texture,quantity,quality,_,itemID=pcall(itemFn,i,id)
        if ok then
            name=hoverText(name,160)
            itemID=integer(itemID,1,2147483647)
            if not name and itemID then name=hoverText(query(items,"name",itemID),160) end
            quantity=integer(quantity,1,1000000)
            if name and quantity then
                local row={name=name,quantity=quantity,texture=integer(texture,1,2147483647),quality=integer(quality,0,8)}
                model[kind][#model[kind]+1]=row
            else model.partial=true end
        else model.partial=true end
    end
end
function QuestHover:Read(id,title)
    local model={title=hoverText(title,160) or "Quest",summary={},progress={},items={},choices={},reputation={},reason="quest-unverified"}
    id=integer(id,1,2147483647)
    if not id or read(InCombatLockdown)~=false or read(field(C_QuestLog,"IsOnQuest"),id)~=true then return model end
    model.reason="accepted"
    model.title=hoverText(read(field(C_QuestLog,"GetTitleForQuestID"),id),160) or model.title
    model.ready=read(field(C_QuestLog,"ReadyForTurnIn"),id)
    local db,items=hoverDB()
    local summary=query(db,"objectivesText",id)
    for i=1,4 do
        local value,ok=field(summary,i)
        if not ok or value==nil then break end
        local line=hoverText(value,600)
        if line then model.summary[#model.summary+1]=line end
    end
    local live=read(field(C_QuestLog,"GetQuestObjectives"),id)
    for i=1,HOVER_LIMIT do
        local row,ok=field(live,i)
        if not ok or row==nil then break end
        local line=hoverText(field(row,"text"),280)
        local finished=field(row,"finished")
        if line and type(finished)=="boolean" then model.progress[#model.progress+1]={text=line,finished=finished} end
    end
    if #model.summary==0 and #model.progress>0 then model.summarySource="live-objectives"
    elseif #model.summary>0 then model.summarySource="questiedb-objectives" end
    model.xp=integer(read(GetQuestLogRewardXP,id),0,2147483647)
    model.money=integer(read(GetQuestLogRewardMoney,id),0,2147483647)
    if model.xp==nil or model.money==nil then model.partial=true end
    rewardRows(model,GetNumQuestLogRewards,GetQuestLogRewardInfo,id,"items",items)
    -- Default/false excludes currencies; choices remain separate from fixed items.
    rewardRows(model,GetNumQuestLogChoices,GetQuestLogChoiceInfo,id,"choices",items)
    local reps=query(db,"reputationReward",id)
    for i=1,HOVER_LIMIT do
        local row,ok=field(reps,i)
        if not ok or row==nil then break end
        local factionID=integer(field(row,1),1,2147483647)
        local amount=integer(field(row,2),-1000000,1000000)
        if factionID and amount and amount~=0 then
            local faction=read(field(C_Reputation,"GetFactionDataByID"),factionID)
            local name=hoverText(field(faction,"name"),100) or hoverText(read(GetFactionInfoByID,factionID),100)
            if name then model.reputation[#model.reputation+1]={name=name,amount=amount} end
        end
    end
    return model
end
local QUALITY_COLORS={ [0]={.62,.62,.62},[1]={1,1,1},[2]={.12,1,.0},[3]={.0,.44,.87},[4]={.64,.21,.93},[5]={1,.5,.0},[6]={.90,.80,.50},[7]={.0,.8,1},[8]={.0,.8,1} }
local function coinText(copper)
    local parts={}
    local gold=math.floor(copper/10000);local silver=math.floor(copper/100)%100;local rest=copper%100
    if gold>0 then parts[#parts+1]=gold.."g" end
    if silver>0 then parts[#parts+1]=silver.."s" end
    if rest>0 then parts[#parts+1]=rest.."c" end
    return table.concat(parts," ")
end
function QuestHover:Show(owner,anchorPoint,id,title,distance,hint)
    if not GameTooltip then return false end
    local model=self:Read(id,title)
    self.last={questID=integer(id,1,2147483647),reason=model.reason,summarySource=model.summarySource,
        summaryLines=#model.summary,progressLines=#model.progress,guaranteed=#model.items,choices=#model.choices,
        reputation=#model.reputation,rewardPartial=model.partial==true,xpKnown=model.xp~=nil,moneyKnown=model.money~=nil}
    GameTooltip:SetOwner(owner,anchorPoint);GameTooltip:SetText(model.title,1,.84,.52)
    local function line(text,r,g,b) GameTooltip:AddLine(text,r or .94,g or .84,b or .62,true) end
    if model.reason=="accepted" then
        if model.ready==true then line("Ready to turn in",.95,.79,.42) end
        if ordinary(distance) and type(distance)=="number" and distance>=0 and distance<10000000 then line(string.format("%.0f yd",distance)) end
        for _,text in ipairs(model.summary) do line(text) end
        if #model.progress>0 then
            if #model.summary>0 then line("Objectives",.95,.79,.42) end
            for _,row in ipairs(model.progress) do line(row.text,row.finished and .60 or .94,row.finished and .85 or .84,.62) end
        end
        if #model.summary==0 and #model.progress==0 then line("Quest summary unavailable",.65,.62,.56) end
        if (model.xp or 0)>0 or (model.money or 0)>0 or #model.items>0 or #model.choices>0 or #model.reputation>0 then
            line(" ");line("Rewards",.95,.79,.42)
            if (model.xp or 0)>0 then line(model.xp.." experience") end
            if (model.money or 0)>0 then line(coinText(model.money)) end
            local function rewards(rows)
                for _,row in ipairs(rows) do
                    local color=QUALITY_COLORS[row.quality] or {.94,.84,.62}
                    local icon=row.texture and ("|T"..row.texture..":16:16|t ") or ""
                    line(icon..row.name..(row.quantity>1 and (" ×"..row.quantity) or ""),color[1],color[2],color[3])
                end
            end
            if #model.items>0 then line("Guaranteed",.95,.79,.42);rewards(model.items) end
            if #model.choices>0 then line("Choose one",.95,.79,.42);rewards(model.choices) end
            if #model.reputation>0 then line("Base reputation",.95,.79,.42) end
            for _,row in ipairs(model.reputation) do line(string.format("%+d %s",row.amount,row.name)) end
        end
        if model.partial then line("Some reward details unavailable",.65,.62,.56) end
    end
    if hint then line(hint) end
    GameTooltip:Show();return true
end
function QuestHover:Status() return self.last end

-- P0605/P0606: the same attached parchment as Craft, with a bounded owned
-- scrolling viewport. Fixed Auto row; no page controls or clamping into chart.
local QuestJournal={}
Logres.QuestJournal=QuestJournal
local QUEST_ROW=48
local QUEST_TOP=78
local QUEST_BOTTOM=20
local QUEST_MIN=QUEST_TOP+QUEST_ROW+QUEST_BOTTOM
local QUEST_SLOTS=6
local function hideRowTooltip(row)
    if GameTooltip then pcall(function() if GameTooltip:IsOwned(row.frame) then GameTooltip:Hide() end end) end
end
local function questClose(s)
    s.open=false;s.offset=1;s.model=nil;s.visibleRows=0
    if s.panel then s.panel:Hide() end
    if s.scroll then s.scroll:Hide() end
    if GameTooltip and s.button then pcall(function() if GameTooltip:IsOwned(s.button) then GameTooltip:Hide() end end) end
    for _,row in ipairs(s.rows or {}) do
        row.id=nil;row.titleText=nil;row.downID=nil
        hideRowTooltip(row);row.frame:EnableMouse(false);row.frame:Hide()
    end
end
function QuestJournal:Close(shell)
    if shell.questJournal then questClose(shell.questJournal) end
end
local function questInput()
    return Logres.QuestFocus and Logres.QuestFocus:Active() and read(InCombatLockdown)==false
end
local function finite(v)
    return ordinary(v) and type(v)=="number" and v==v and math.abs(v)<1000000
end
-- The accepted Craft height is content-sized. Match it except for a one-row
-- minimum and a finite screen-space cap. Prefer below, flip only if a usable
-- viewport cannot fit below. Never let clamping push it across the footer.
local function questLayout(shell,s)
    local model=shell.craftJournal and shell.craftJournal.model
    local count=model and integer(model.learned,0,6)
    local unknown=model and integer(model.unknownSlots,0,6)
    local preferred=math.max(QUEST_MIN,journalHeight(count or 0,unknown or 0))
    local root=shell.root
    local bottom,top=read(root.GetBottom,root),read(root.GetTop,root)
    local scale=read(root.GetEffectiveScale,root)
    local screenBottom,screenTop=read(UIParent and UIParent.GetBottom,UIParent),read(UIParent and UIParent.GetTop,UIParent)
    local screenScale=read(UIParent and UIParent.GetEffectiveScale,UIParent)
    if not (finite(bottom) and finite(top) and top>bottom and finite(scale) and scale>0
        and finite(screenBottom) and finite(screenTop) and screenTop>screenBottom and finite(screenScale) and screenScale>0) then
        return false,"quest-geometry-unverified"
    end
    local low=screenBottom*screenScale/scale
    local high=screenTop*screenScale/scale
    local below=math.floor(bottom-low+5-4)
    local above=math.floor(high-top+5-4)
    local placement,available="below",below
    if available<QUEST_MIN then placement,available="above",above end
    if available<QUEST_MIN then return false,"quest-insufficient-space" end
    local height=math.min(preferred,available)
    if s.panelHeight~=height or s.placement~=placement then
        s.panel:ClearAllPoints()
        if placement=="below" then s.panel:SetPoint("TOP",root,"BOTTOM",0,5)
        else s.panel:SetPoint("BOTTOM",root,"TOP",0,-5) end
        s.panel:SetSize(JOURNAL_WIDTH,height)
        s.viewport:SetSize(414,height-QUEST_TOP-QUEST_BOTTOM)
        s.scroll:SetHeight(height-QUEST_TOP-QUEST_BOTTOM)
    end
    s.preferredHeight=preferred;s.panelHeight=height;s.placement=placement
    s.visibleRows=math.min(QUEST_SLOTS,math.floor((height-QUEST_TOP-QUEST_BOTTOM)/QUEST_ROW))
    return true
end
local function scrollTo(shell,s,offset)
    if not s.running or not s.open or not s.model or not finite(offset) then return end
    local limit=math.max(1,#s.model.rows-s.visibleRows+1)
    local newOffset=math.min(limit,math.max(1,math.floor(offset+.5)))
    if newOffset~=s.offset then
        s.offset=newOffset
        -- A recycled row must not inherit a previous mouse-down gesture.
        for _,row in ipairs(s.rows) do row.downID=nil end
        QuestJournal:Refresh(shell)
    end
end
function QuestJournal:Refresh(shell)
    local s=shell.questJournal
    if not s or not s.running or not s.open then return end
    local focus=Logres.QuestFocus
    local ok,model=pcall(function() return focus:ReadModel() end)
    if not ok or type(model)~="table" then questClose(s);s.reason="quest-source-failed";return end
    local laid,why=questLayout(shell,s)
    if not laid then questClose(s);s.reason=why;return end
    s.model=model;s.reason=model.reason
    local limit=math.max(1,#model.rows-s.visibleRows+1)
    s.offset=math.min(math.max(1,s.offset or 1),limit)
    local can=questInput()==true
    local canAuto=can and focus.eventsReady==true
    local locating=canAuto and not model.rankingReady and (model.rankingPending or
        (model.reason~="zone-context-unverified" and model.reason~="source-unavailable"
            and model.reason~="focus-events-unavailable" and model.reason~="accepted-log-unverified"))
    s.auto:EnableMouse(canAuto)
    s.autoTitle:SetText("Automatic focus")
    s.autoTitle:SetTextColor(model.mode=="auto" and 1 or .94,model.mode=="auto" and .9 or .84,.62,1)
    s.mode:SetText(not canAuto and "Unavailable" or model.pending and "Waiting" or model.mode=="manual" and "[ ]" or "[x]")
    for i,row in ipairs(s.rows) do
        local value=i<=s.visibleRows and model.rows[s.offset+i-1] or nil
        if not value or row.id~=value.id then hideRowTooltip(row);row.downID=nil end
        if value then
            row.id=value.id;row.titleText=value.title;row.hoverDistance=value.distance
            row.title:SetText(value.title)
            local selected=model.focused==value.id
            local distance=value.distance and string.format("%.0f yd",value.distance)
                or (locating and "Locating..." or "Location unknown")
            row.distance:SetText((selected and "Focused  ·  " or "")..distance)
            row.title:SetTextColor(selected and 1 or .94,selected and .92 or .84,selected and .68 or .62,1)
            row.distance:SetTextColor(selected and 1 or .94,selected and .90 or .84,.62,1)
            if selected then row.mark:Show() else row.mark:Hide() end
            row.frame:EnableMouse(can);if not can then hideRowTooltip(row) end;row.frame:Show()
        else row.id=nil;row.titleText=nil;row.frame:EnableMouse(false);row.frame:Hide() end
    end
    s.empty:SetText(#model.rows==0 and "No accepted quests available." or "")
    local summary=model.rankingReady and string.format("%d local  ·  %d accepted",model.localCount,#model.rows)
        or (locating and "Locating quests  ·  " or "Local routes unavailable  ·  ")..#model.rows.." accepted"
    s.summary:SetText(summary)
    s.syncScroll=true
    s.scroll:SetMinMaxValues(1,limit)
    s.scroll:SetValue(s.offset)
    if limit>1 then
        local length=s.panelHeight-QUEST_TOP-QUEST_BOTTOM
        s.thumb:SetSize(8,math.max(18,math.floor(length*s.visibleRows/#model.rows)))
        s.scroll:Show()
    else s.scroll:Hide() end
    s.syncScroll=false
    s.panel:Show()
    if Logres.ControllerChartFocus then Logres.ControllerChartFocus:ValidateSelection() end
end
function QuestJournal:ControllerChoose(shell,entry,expected)
    local s=shell.questJournal
    if not s or not s.running or not s.open or not entry or not expected or entry.id~=expected
        or not questInput() then return false end
    local found=false
    for _,row in ipairs(s.rows) do if row==entry then found=true;break end end
    if not found or not entry.frame:IsVisible() then return false end
    local active=Logres:GetModule("ActiveQuest")
    if not active or type(active.FocusQuestID)~="function" then return false end
    local ok=pcall(active.FocusQuestID,active,entry.id)
    QuestJournal:Refresh(shell)
    return ok
end
function QuestJournal:ControllerScroll(shell,delta)
    local s=shell.questJournal
    if not s or not s.running or not s.open or not s.model or not questInput() then return nil end
    local prior=s.offset
    scrollTo(shell,s,prior+delta)
    if s.offset==prior or not s.open then return nil end
    local row=s.rows[delta>0 and s.visibleRows or 1]
    return row and row.id
end
function QuestJournal:Build(shell)
    if shell.questJournal then return shell.questJournal.built and shell.questJournal or nil end
    local s={open=false,offset=1,running=false,rows={}}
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
    s.panel=panel;panel:Hide();panel:SetPoint("TOP",shell.root,"BOTTOM",0,5);panel:SetSize(JOURNAL_WIDTH,QUEST_MIN)
    -- Match Craft Journal: inherit the shared chart root alpha.
    panel:EnableMouse(false);panel:EnableMouseWheel(false)
    local paper=panel:CreateTexture(nil,"BACKGROUND");paper:SetAllPoints(panel);paper:SetTexture(theme.assets.panel)
    label(panel,theme.titleFont,"Quest Journal","TOP",0,-14)
    local rule=panel:CreateTexture(nil,"ARTWORK");rule:SetTexture(theme.assets.dividerPlain);rule:SetSize(396,2);rule:SetPoint("TOP",panel,"TOP",0,-38)
    local function control(parent,w,h,point,x,y,fn)
        local b=CreateFrame("Button",nil,parent);b:SetSize(w,h);b:SetPoint(point,parent,point,x,y)
        b:EnableMouse(true);b:EnableMouseWheel(false);b:RegisterForClicks("LeftButtonUp")
        b:SetScript("OnClick",fn);return b
    end
    s.auto=control(panel,414,28,"TOPLEFT",23,-44,function()
        if not s.open or not s.running or not questInput() then return end
        pcall(Logres.QuestFocus.Auto,Logres.QuestFocus)
        QuestJournal:Refresh(shell)
    end)
    s.autoTitle=label(s.auto,theme.titleFont,"Automatic focus","LEFT",0,0)
    s.mode=label(s.auto,theme.ambientFont,"","RIGHT",0,0)
    local viewport=CreateFrame("Frame",nil,panel);s.viewport=viewport
    viewport:SetPoint("TOPLEFT",panel,"TOPLEFT",23,-QUEST_TOP);viewport:SetSize(414,QUEST_ROW)
    viewport:EnableMouse(false);viewport:EnableMouseWheel(true)
    local function wheel(_,delta)
        if not finite(delta) or delta==0 then return end
        scrollTo(shell,s,s.offset+(delta>0 and -1 or 1))
    end
    viewport:SetScript("OnMouseWheel",wheel)
    for i=1,QUEST_SLOTS do
        local entry={}
        entry.frame=control(viewport,392,QUEST_ROW,"TOPLEFT",0,-(i-1)*QUEST_ROW,function()
            local down=entry.downID;entry.downID=nil
            if not s.running or not s.open or not entry.id or entry.id~=down or not questInput() then return end
            local active=Logres:GetModule("ActiveQuest")
            if active and type(active.FocusQuestID)=="function" then pcall(active.FocusQuestID,active,entry.id) end
            QuestJournal:Refresh(shell)
        end)
        entry.frame:EnableMouseWheel(true);entry.frame:SetScript("OnMouseWheel",wheel)
        entry.frame:SetScript("OnMouseDown",function(_,button)
            entry.downID=ordinary(button) and button=="LeftButton" and entry.id or nil
        end)
        entry.title=label(entry.frame,theme.titleFont,"","TOPLEFT",8,0)
        entry.title:SetWidth(378);entry.title:SetJustifyH("LEFT");entry.title:SetJustifyV("TOP");entry.title:SetWordWrap(true);entry.title:SetHeight(30)
        entry.distance=label(entry.frame,theme.ambientFont,"","BOTTOMLEFT",8,4)
        entry.mark=entry.frame:CreateTexture(nil,"ARTWORK");entry.mark:SetTexture(theme.assets.glyph)
        entry.mark:SetSize(8,8);entry.mark:SetPoint("TOPLEFT",entry.frame,"TOPLEFT",-2,-5);entry.mark:Hide()
        entry.frame:SetScript("OnEnter",function()
            if s.open and entry.titleText and GameTooltip then pcall(function()
                QuestHover:Show(entry.frame,"ANCHOR_TOP",entry.id,entry.titleText,entry.hoverDistance)
            end) end
        end)
        entry.frame:SetScript("OnLeave",function() entry.downID=nil;hideRowTooltip(entry) end)
        entry.frame:Hide();s.rows[i]=entry
    end
    local rail=CreateFrame("Slider",nil,viewport);s.scroll=rail
    rail:SetPoint("TOPRIGHT",viewport,"TOPRIGHT",0,0);rail:SetSize(14,QUEST_ROW)
    rail:SetOrientation("VERTICAL");rail:SetMinMaxValues(1,1);rail:SetValueStep(1)
    local track=rail:CreateTexture(nil,"BACKGROUND");track:SetTexture("Interface\\Buttons\\WHITE8x8")
    track:SetPoint("TOP",rail,"TOP",0,0);track:SetPoint("BOTTOM",rail,"BOTTOM",0,0);track:SetWidth(2);track:SetVertexColor(.46,.32,.17,.9)
    rail:SetThumbTexture("Interface\\Buttons\\WHITE8x8");s.thumb=rail:GetThumbTexture()
    s.thumb:SetVertexColor(.86,.68,.36,1);s.thumb:SetSize(8,18)
    rail:SetScript("OnValueChanged",function(_,value) if not s.syncScroll then scrollTo(shell,s,value) end end)
    rail:EnableMouseWheel(true);rail:SetScript("OnMouseWheel",wheel);rail:Hide();s.scrollReady=true
    s.empty=label(viewport,theme.ambientFont,"","TOPLEFT",0,0)
    s.summary=label(panel,theme.ambientFont,"","BOTTOM",0,7)
    button:SetScript("OnClick",function()
        if not s.running or not shell.progressionRunning then return end
        local worked=pcall(function()
            if s.open then questClose(s) else
                if shell.craftJournal then
                    close(shell.craftJournal)
                    Journal:Refresh(shell,"quest-unfold")
                end
                s.open=true;s.offset=1;QuestJournal:Refresh(shell)
            end
        end)
        if not worked then pcall(questClose,s);s.reason="quest-render-failed" end
    end)
    button:SetScript("OnEnter",function()
        if s.running and GameTooltip then pcall(function()
            GameTooltip:SetOwner(button,"ANCHOR_TOP");GameTooltip:SetText("Quest Journal")
            GameTooltip:AddLine("Select a quest or follow the nearest verified destination.",.94,.84,.62,true)
            if s.reason=="quest-insufficient-space" then GameTooltip:AddLine("Move the chart to make room for the journal.",.94,.84,.62,true) end
            GameTooltip:Show()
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
    return {running=s.running==true,open=s.open==true,reason=s.reason or "not-built",
        offset=s.offset,visibleRows=s.visibleRows,preferredHeight=s.preferredHeight,panelHeight=s.panelHeight,
        placement=s.placement,scrollReady=s.scrollReady==true,rankingReady=model.rankingReady,
        localCount=model.localCount,acceptedCount=model.rows and #model.rows,focused=model.focused,mode=model.mode}
end
