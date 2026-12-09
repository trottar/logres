local _, Logres = ...

local PULSE_SECONDS = 3.0
local MAX_OBJECTIVES = 8
local MAX_PRESENTATION_ROWS = 2
local TEXT_LIMIT = 86
local PRESENTATION_WIDTH = 520
local PRESENTATION_HEIGHT = 32
local FALLBACK_Y = -5
local PREVIEW_TEXT = "PREVIEW · Objective progress · 3/10"

-- Only known, numbered quest-objective information messages are candidates.
-- In particular, ERR_QUEST_UNKNOWN_COMPLETE has no objective identity and
-- must remain Blizzard-owned. IDs are resolved by name per client build.
local NATIVE_OBJECTIVE_INFO = {
    { id = "LE_GAME_ERR_QUEST_ADD_KILL_SII", format = "ERR_QUEST_ADD_KILL_SII" },
    { id = "LE_GAME_ERR_QUEST_ADD_FOUND_SII", format = "ERR_QUEST_ADD_FOUND_SII" },
    { id = "LE_GAME_ERR_QUEST_ADD_ITEM_SII", format = "ERR_QUEST_ADD_ITEM_SII" },
    { id = "LE_GAME_ERR_QUEST_ADD_PLAYER_KILL_SII", format = "ERR_QUEST_ADD_PLAYER_KILL_SII" },
    { id = "LE_GAME_ERR_QUEST_OBJECTIVE_COMPLETE_S", format = "ERR_QUEST_OBJECTIVE_COMPLETE_S" },
}

local Progress = Logres:RegisterModule("QuestObjectiveProgress", {
    autoEnable = true,
})

local function isSecret(value)
    if type(issecretvalue) ~= "function" then
        return false
    end

    local ok, result = pcall(issecretvalue, value)
    return ok and result or false
end

local function trimText(value, limit)
    if #value <= limit then
        return value
    end

    return value:sub(1, limit - 3) .. "..."
end

local function readField(value, expectedType, label, allowNil)
    if value == nil then
        if allowNil then
            return nil, nil, false
        end

        return nil, label .. "-missing", false
    end

    if isSecret(value) then
        return nil, label .. "-secret", true
    end

    if type(value) ~= expectedType then
        return nil, label .. "-invalid", false
    end

    return value, nil, false
end

-- This is an *identity-gated presentation* filter, never an error-frame hide.
-- Unknown types and all failures pass through the original Blizzard method.
local function knownNativeObjectiveFormat(messageType)
    if isSecret(messageType) or type(messageType) ~= "number" then
        return nil
    end
    for _, entry in ipairs(NATIVE_OBJECTIVE_INFO) do
        local id = _G[entry.id]
        if id ~= nil and not isSecret(id) and type(id) == "number"
            and id == messageType then
            return _G[entry.format], entry.id == "LE_GAME_ERR_QUEST_OBJECTIVE_COMPLETE_S"
        end
    end
    return nil
end

local function rowMatchesNativeText(row, format, message)
    if isSecret(format) or type(format) ~= "string" then
        return false
    end
    if isSecret(message) or type(message) ~= "string" then
        return false
    end
    local name = row.text
    if isSecret(name) or type(name) ~= "string" then return false end
    -- Objective text from GetQuestObjectives can already include the N/M
    -- suffix. Accept it only when it is the same sanitized numeric progress.
    local fulfilled, required = row.fulfilled, row.required
    if isSecret(fulfilled) or isSecret(required)
        or type(fulfilled) ~= "number" or type(required) ~= "number"
        or fulfilled < 0 or required <= 0 then return false end
    local count = string.format("%.0f/%.0f", fulfilled, required)
    local stem = name
    if name:sub(-#count) == count then
        stem = name:sub(1, #name - #count):gsub("[%s:]+$", "")
    end
    if message == name then return true end
    -- The source supports both "/" objectives and localized formatted
    -- quest progress. If the format is incompatible, fail open.
    local formatted, expected = pcall(string.format, format, stem, fulfilled, required)
    if formatted and expected == message then return true end
    if row.finished == true then
        formatted, expected = pcall(string.format, format, stem)
        if formatted and expected == message then return true end
    end
    return false
end

function Progress:ShouldSuppressNativeObjective(messageType, message)
    if not self.moduleEnabled or not self.immersionEnabled
        or self.previewMode or not self.timerAvailable then return false end
    local format, completionOnly = knownNativeObjectiveFormat(messageType)
    if format == nil then return false end
    if isSecret(message) or type(message) ~= "string" then return false end
    -- A native info message may precede QUEST_LOG_UPDATE. Resample the
    -- addon-owned quest source once; this uses the normal baseline/diff gate,
    -- not native Blizzard frame visibility or any periodic polling.
    self:Refresh("native-objective-info", false)
    if not self.pulseShown or not self.nativePulseRows
        or self.nativePulseQuestID ~= self.currentQuestID then return false end
    for _, row in ipairs(self.nativePulseRows) do
        if (not completionOnly or row.finished == true)
            and rowMatchesNativeText(row, format, message) then
            self.nativeObjectiveSuppressed = self.nativeObjectiveSuppressed + 1
            self.lastNativeObjectiveDecision = "matched-owned-pulse"
            return true
        end
    end
    return false
end

function Progress:InstallNativeObjectiveGate()
    if self.nativeInfoFrame then return true end
    local frame = _G.UIErrorsFrame
    if frame == nil or isSecret(frame) then
        self.lastNativeObjectiveDecision = "frame-unavailable"
        return false
    end
    if type(InCombatLockdown) ~= "function" or InCombatLockdown() then
        self.lastNativeObjectiveDecision = "combat-or-lockdown-unavailable"
        return false
    end
    local prior = frame.ShouldDisplayMessageType
    if isSecret(prior) or type(prior) ~= "function" then
        self.lastNativeObjectiveDecision = "message-policy-unavailable"
        return false
    end
    local function scopedPolicy(owner, messageType, message)
        -- Never replace Blizzard's blacklist, throttle, or other decisions.
        local ok, nativeDecision = pcall(prior, owner, messageType, message)
        if not ok then return true end -- preserve information on failure
        if isSecret(nativeDecision) or nativeDecision ~= true then
            return nativeDecision
        end
        if isSecret(owner) or owner ~= frame then return nativeDecision end
        local success, suppress = pcall(self.ShouldSuppressNativeObjective,
            self, messageType, message)
        if success and suppress == true then return false end
        return nativeDecision
    end
    local ok = pcall(function() frame.ShouldDisplayMessageType = scopedPolicy end)
    if not ok or isSecret(frame.ShouldDisplayMessageType)
        or frame.ShouldDisplayMessageType ~= scopedPolicy then
        self.lastNativeObjectiveDecision = "policy-install-unavailable"
        return false
    end
    self.nativeInfoFrame = frame
    self.nativeInfoPrior = prior
    self.nativeInfoPolicy = scopedPolicy
    self.lastNativeObjectiveDecision = "scoped-policy-installed"
    return true
end

function Progress:RestoreNativeObjectiveGate()
    local frame = self.nativeInfoFrame
    if frame then
        if type(InCombatLockdown) ~= "function" or InCombatLockdown() then
            -- The still-installed policy is inert when the module is disabled.
            self.lastNativeObjectiveDecision = "combat-restoration-deferred-inert"
            return false
        end
        if not isSecret(frame) and not isSecret(frame.ShouldDisplayMessageType)
            and frame.ShouldDisplayMessageType == self.nativeInfoPolicy then
            pcall(function() frame.ShouldDisplayMessageType = self.nativeInfoPrior end)
        end
    end
    self.nativeInfoFrame = nil
    self.nativeInfoPolicy = nil
    self.nativeInfoPrior = nil
    return true
end

function Progress:HidePulse(reason)
    self.pulseGeneration = self.pulseGeneration + 1
    self.pulseShown = false
    self.nativePulseRows = nil
    self.nativePulseQuestID = nil

    if self.root then
        self.root:Hide()
    end

    if reason then
        self.lastPresentationReason = reason
    end
end

function Progress:ClearBaseline(reason, errorText, secretObserved)
    self.currentQuestID = nil
    self.baselineRows = nil
    self.baselineRowCount = 0
    self.lastSampleReason = reason
    self.lastError = errorText
    self.lastSecret = secretObserved and true or false
    self:HidePulse(reason)
end

function Progress:ReadActiveQuestID()
    self.superTrackedAPIAvailable =
        C_SuperTrack ~= nil
        and type(C_SuperTrack.GetSuperTrackedQuestID) == "function"

    self.selectedQuestAPIAvailable =
        C_QuestLog ~= nil
        and type(C_QuestLog.GetSelectedQuest) == "function"

    if self.superTrackedAPIAvailable then
        local ok, questID =
            pcall(C_SuperTrack.GetSuperTrackedQuestID)

        if not ok then
            return nil,
                "super-track-call-failed",
                "GetSuperTrackedQuestID call failed",
                false
        end

        if questID ~= nil then
            if isSecret(questID) then
                return nil,
                    "super-track-secret",
                    nil,
                    true
            end

            if type(questID) ~= "number" then
                return nil,
                    "super-track-invalid",
                    "GetSuperTrackedQuestID returned non-number",
                    false
            end

            if questID < 0 then
                return nil,
                    "super-track-invalid",
                    "GetSuperTrackedQuestID returned negative ID",
                    false
            end

            if questID > 0 then
                return questID, "super-tracked", nil, false
            end
        end
    end

    if Logres.QuestFocus and Logres.QuestFocus:Active() and self.superTrackedAPIAvailable then
        return nil,"no-active-quest",nil,false
    end
    if self.selectedQuestAPIAvailable then
        local ok, questID =
            pcall(C_QuestLog.GetSelectedQuest)

        if not ok then
            return nil,
                "selected-quest-call-failed",
                "GetSelectedQuest call failed",
                false
        end

        if questID ~= nil then
            if isSecret(questID) then
                return nil,
                    "selected-quest-secret",
                    nil,
                    true
            end

            if type(questID) ~= "number" then
                return nil,
                    "selected-quest-invalid",
                    "GetSelectedQuest returned non-number",
                    false
            end

            if questID < 0 then
                return nil,
                    "selected-quest-invalid",
                    "GetSelectedQuest returned negative ID",
                    false
            end

            if questID > 0 then
                return questID, "selected-quest", nil, false
            end
        end
    end

    if not self.superTrackedAPIAvailable
        and not self.selectedQuestAPIAvailable
    then
        return nil,
            "quest-id-api-unavailable",
            "quest identity APIs unavailable",
            false
    end

    return nil, "no-active-quest", nil, false
end

-- P0473: user-initiated focus cycling, independent of watch membership and
-- without altering Blizzard's quest selection or watched-quest list.
local MAX_CYCLE_LOG_ENTRIES = 128
local function focusOrdinary(value)
    if type(issecretvalue) ~= "function" then return false end
    local ok,secret=pcall(issecretvalue,value)
    return ok and secret==false
end

-- P0605: one accepted-log focus policy, using the existing native writer.
-- State is session-local: an unexplained native selection is preserved as
-- manual, and only confirmed auto-owned tracking may be cleared by Auto.
local Focus={mode="auto",reason="not-enabled"}
Logres.QuestFocus=Focus
local function focusRead(fn,...)
    if type(fn)~="function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok and focusOrdinary(v) then return v,true end
    return nil,false
end
local function focusID(v)
    return focusOrdinary(v) and type(v)=="number" and v>=0 and v<=2147483647 and v%1==0
end
local function focusNative()
    local v,ok=focusRead(C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID)
    if ok and (v==nil or focusID(v)) then return v or 0,true end
    return nil,false
end
local function focusUnlocked()
    return focusRead(InCombatLockdown)==false
end
function Focus:Active()
    if self.enabled~=true then return false end
    local active=Logres:GetModule("ActiveQuest")
    return self.enabled==true and Progress.moduleEnabled==true and Progress.immersionEnabled==true
        and Progress.proximityFocusEnabled==true and Progress.previewMode==nil
        and active and active.moduleEnabled==true and active.previewMode==nil
end
function Focus:Notify()
    if Logres.QuestJournal and self.shell then pcall(Logres.QuestJournal.Refresh,Logres.QuestJournal,self.shell) end
end
function Focus:Invalidate(reason)
    local changed=self.cache~=nil or self.rank~=nil or self.reason~=reason
    self.cache=nil;self.rank=nil;self.reason=reason or "invalidated"
    if changed then self:Notify() end
end
function Focus:Observe()
    local id,ok=focusNative()
    if not ok then self.reason="native-focus-unverified";return nil end
    if self.pending then
        -- Reentrant SUPER_TRACKING_CHANGED may precede the setter return.
        if id==self.pending.id then
            self.observed=id;self.autoID=self.pending.mode=="auto" and id>0 and id or nil
            self.mode=self.pending.mode;self.manualID=self.mode=="manual" and id>0 and id or nil
            if not self.writing then self.pending=nil end
            return id
        elseif self.writing or id==self.pending.previous then return id
        else self.pending=nil end
    end
    if self.observed~=id then
        self.mode=id>0 and "manual" or "auto"
        self.manualID=id>0 and id or nil;self.autoID=nil
        self.blockedTarget=nil;self.reason=id>0 and "external-manual" or "native-cleared"
        self.observed=id
    end
    return id
end
function Focus:BeginWrite(id)
    local previous=focusNative()
    if previous==nil then return nil end
    local ticket={id=id,previous=previous,mode=self.intent=="auto" and "auto" or "manual",
        oldMode=self.mode,oldManual=self.manualID,oldAuto=self.autoID}
    self.pending=ticket;self.writing=true
    return ticket
end
function Focus:FinishWrite(ticket,applied)
    if not ticket then return end
    self.writing=false
    if not applied then
        self.pending=nil;self.mode=ticket.oldMode;self.manualID=ticket.oldManual;self.autoID=ticket.oldAuto
        self.observed=ticket.previous;self:Observe();self.reason="native-focus-refused"
    else
        self.mode=ticket.mode
        self.manualID=ticket.mode=="manual" and ticket.id>0 and ticket.id or nil
        -- Do not claim ownership before confirmation.
        self:Observe()
        self.reason=self.pending and "native-focus-pending" or (self.mode=="manual" and "manual-focus" or "automatic-focus")
    end
    self:Notify()
end
function Focus:OnNativeEvent()
    if not self:Active() then return end
    self:Observe();self:Notify()
end
function Focus:Start()
    self.enabled=true;self.eventsReady=Progress.focusEventsReady==true;self.mode="auto";self.manualID=nil;self.autoID=nil;self.observed=nil
    self.pending=nil;self.writing=false;self.blockedTarget=nil;self:Invalidate("startup");self:Observe()
end
function Focus:Stop()
    self.enabled=false;self.pending=nil;self.writing=false;self:Invalidate("inactive")
end
local function focusTitle(id)
    local title=focusRead(C_QuestLog and C_QuestLog.GetTitleForQuestID,id)
    if type(title)=="string" and #title>0 and #title<=160 and not title:find("[%c|]") then return title end
    return "Quest "..id
end
local function idListEqual(a,b)
    if not a or not b or #a~=#b then return false end
    for i,id in ipairs(a) do if id~=b[i] then return false end end
    return true
end
local function sameContext(a,b)
    return a and b and a.map==b.map and a.w==b.w and a.h==b.h and a.instanced==b.instanced
end
-- One bounded generation, advanced in the existing compass motion cadence.
-- Never publish partial rankings while a zone/log generation is being built.
local QUESTS_PER_PULSE=4
local TOTAL_POINT_CAP=32768
function Focus:Sample()
    if not self:Active() or not focusUnlocked() then self:Invalidate("inactive-or-combat");return end
    if not self.eventsReady then self:Invalidate("focus-events-unavailable");return end
    local probe=Logres:GetModule("NavigationSourceProbe")
    if not probe or type(probe.ReadProximityContext)~="function" then self:Invalidate("source-unavailable");return end
    local ok,context=pcall(probe.ReadProximityContext,probe)
    if not ok or not context then self:Invalidate("zone-context-unverified");return end
    local provider=Logres:GetModule("QuestieDBNearby")
    local revision=provider and provider.questGeographyRevision or 0
    local cache=self.cache
    if not cache or not sameContext(cache.context,context) or cache.revision~=revision then
        local ids=Progress:ReadCycleQuestIDs()
        if not ids then self:Invalidate("accepted-log-unverified");return end
        local got,native=pcall(probe.ReadProximityNativeDestinations,probe,context.map)
        cache={context=context,ids=ids,index=1,points=0,rows={},revision=revision,native=got and native or {}}
        self.cache=cache;self.rank=nil
    end
    local ids=cache.ids
    if not cache.complete then
        for i=cache.index,math.min(#ids,cache.index+QUESTS_PER_PULSE-1) do
            local id=ids[i]
            local got,points,reason,ready,providerReason=pcall(probe.ReadProximityQuest,probe,context.map,id,cache.native)
            local row={id=id,reason=got and reason or "source-failed",ready=got and ready==true,
                providerReason=got and providerReason or nil}
            if got and type(points)=="table" and #points>0 and cache.points+#points<=TOTAL_POINT_CAP then
                row.points=points;cache.points=cache.points+#points
                if row.ready then row.name=focusTitle(id) end
            elseif got and points then row.reason="zone-generation-budget" end
            cache.rows[i]=row;cache.index=i+1
        end
        if cache.index<=#ids then self.reason="zone-ranking-pending";return end
        cache.complete=true
    end
    if self.rank and sameContext(self.rank.context,context) then
        local dx=(context.x-self.rank.context.x)*context.w
        local dy=(context.y-self.rank.context.y)*context.h
        if dx*dx+dy*dy<25 then return end
    end
    local rows,localIDs,turnIns={},{},{}
    for _,entry in ipairs(cache.rows) do
        local nearest,nearestPoint
        for _,point in ipairs(entry.points or {}) do
            local dx=(point.x-context.x)*context.w;local dy=(point.y-context.y)*context.h
            local d2=dx*dx+dy*dy
            if not nearest or d2<nearest or (d2==nearest and (point.x<nearestPoint.x
                or (point.x==nearestPoint.x and point.y<nearestPoint.y))) then nearest=d2;nearestPoint=point end
        end
        rows[#rows+1]={id=entry.id,distance=nearest and math.sqrt(nearest),reason=entry.reason}
        if entry.ready and nearestPoint then
            turnIns[#turnIns+1]={questID=entry.id,role="quest",readyForTurnIn=true,name=entry.name,
                x=nearestPoint.x,y=nearestPoint.y,source=entry.reason,
                historicalTurnIn=entry.reason=="historical-turn-in"}
        end
    end
    table.sort(rows,function(a,b)
        if a.distance and b.distance and a.distance~=b.distance then return a.distance<b.distance end
        if (a.distance~=nil)~=(b.distance~=nil) then return a.distance~=nil end
        return a.id<b.id
    end)
    for _,row in ipairs(rows) do if row.distance then localIDs[#localIDs+1]=row.id end end
    -- Preserve the publication token while only player distance changes.
    -- The chart can update its marker set without rebuilding density.
    local previous=cache.turnInRows
    local same=previous and #previous==#turnIns
    if same then
        for i,row in ipairs(turnIns) do
            local old=previous[i]
            if old.questID~=row.questID or old.x~=row.x or old.y~=row.y or old.source~=row.source then same=false;break end
        end
    end
    if not same then cache.turnInRows=turnIns end
    local oldCount=self.rank and #self.rank.ids
    self.rank={rows=rows,ids=localIDs,context=context};self.reason="zone-ranking-ready"
    self:Notify()
    if oldCount~=#localIDs then
        local active=Logres:GetModule("ActiveQuest")
        if active and type(active.Refresh)=="function" then pcall(active.Refresh,active,"proximity-rank") end
    end
end
-- P0612: one published, complete accepted-log generation supplies the
-- optional turn-in rows to both renderers. No native/DB reads in consumers.
function Focus:ReadTurnInRows(map,instanced)
    local cache=self.cache
    local provider=Logres:GetModule("QuestieDBNearby")
    if not self:Active() or not self.eventsReady or not cache or not cache.complete
        or not self.rank or cache.context.map~=map or cache.context.instanced~=instanced
        or cache.revision~=(provider and provider.questGeographyRevision or 0) then return nil end
    return cache.turnInRows
end
function Focus:MergeTurnInRows(nativeRows,turnIns)
    if not turnIns or #turnIns==0 then return nativeRows,0 end
    local rows,seen,added={},{},0
    for _,row in ipairs(nativeRows) do
        rows[#rows+1]=row
        if row.role=="quest" then seen[row.questID]=true end
    end
    for _,row in ipairs(turnIns) do
        if not seen[row.questID] then
            seen[row.questID]=true;rows[#rows+1]=row;added=added+1
        end
    end
    return rows,added
end
function Focus:TurnInDecisions()
    local result={}
    for _,row in ipairs(self.cache and self.cache.rows or {}) do
        local reason=row.reason or "unknown"
        result[#result+1]=row.id..":"..(row.ready and "ready:" or "")..reason
        if row.providerReason then
            result[#result+1]=row.id..":provider:"..row.providerReason
        end
    end
    return result
end
function Focus:ReadModel()
    local ids=Progress:ReadCycleQuestIDs()
    local model={rows={},localCount=0,mode=self.mode,focused=self.observed and self.observed>0 and self.observed or nil,reason=self.reason,pending=self.pending~=nil}
    if not ids then model.reason="accepted-log-unverified";return model end
    local probe=Logres:GetModule("NavigationSourceProbe")
    local ok,context=pcall(function() return probe:ReadProximityContext() end)
    local fresh=self:Active() and focusUnlocked() and self.rank and self.cache and self.cache.complete and idListEqual(self.cache.ids,ids)
        and ok and sameContext(self.rank.context,context)
    model.rankingReady=fresh==true
    model.rankingPending=self.cache~=nil and not self.cache.complete
    local seen={}
    if fresh then
        for _,entry in ipairs(self.rank.rows) do
            model.rows[#model.rows+1]={id=entry.id,title=focusTitle(entry.id),distance=entry.distance,reason=entry.reason}
            if entry.distance then model.localCount=model.localCount+1 end
            seen[entry.id]=true
        end
    end
    for _,id in ipairs(ids) do if not seen[id] then model.rows[#model.rows+1]={id=id,title=focusTitle(id)} end end
    return model
end
function Focus:LocalIDs()
    if not self.rank or not self.cache or not self.cache.complete then return {},"cycle-local-unavailable" end
    local ids=Progress:ReadCycleQuestIDs()
    if not idListEqual(self.cache.ids,ids) then return {},"cycle-local-unavailable" end
    local probe=Logres:GetModule("NavigationSourceProbe")
    local ok,context=pcall(function() return probe:ReadProximityContext() end)
    if not ok or not sameContext(self.rank.context,context) then return {},"cycle-local-unavailable" end
    -- Explicit cycle uses the current position, not a stale movement sample.
    self.rank=nil;self:Sample()
    return self.rank and self.rank.ids or {},self.rank and "cycle-local-ready" or "cycle-local-unavailable"
end
function Focus:Auto()
    if not self:Active() or not self.eventsReady or not focusUnlocked() or focusNative()==nil then return false,"automatic-focus-unavailable" end
    self:Observe();self.pending=nil;self.mode="auto";self.manualID=nil
    -- Explicit Auto authorizes transition away from the currently tracked
    -- accepted quest; preserve non-quest native tracking.
    self.autoID=self.observed and self.observed>0 and self.observed or nil
    self.blockedTarget=nil;self:Notify();return true,"automatic-focus-selected"
end
function Focus:Pulse()
    if not self:Active() then return end
    if not focusUnlocked() then self:Invalidate("combat");return end
    local current=self:Observe()
    if current==nil then self:Invalidate("native-focus-unverified");return end
    self:Sample()
    if not self.rank or self.pending then return end
    local accepted=false
    for _,id in ipairs(self.cache.ids) do if id==self.manualID then accepted=true;break end end
    if self.mode=="manual" and accepted then return end
    if self.mode=="manual" then self.mode="auto";self.manualID=nil end
    -- Do not displace a native waypoint, vignette or other supertracking.
    local track=C_SuperTrack
    if focusRead(track and track.IsSuperTrackingUserWaypoint)~=false then self.reason="other-navigation-active";return end
    local anything=focusRead(track and track.IsSuperTrackingAnything)
    if anything~=false and (anything~=true or focusRead(track and track.IsSuperTrackingQuest)~=true or current==0) then
        self.reason="other-navigation-active";return
    end
    local first=self.rank.rows[1]
    local target=first and first.distance and first.id or 0
    if target==0 and self.cache.context.instanced==true then
        self.reason="instance-destination-unverified";return
    end
    -- Keep a confirmed automatic focus within five yards of the nearest.
    if target>0 and current==self.autoID then
        for _,row in ipairs(self.rank.rows) do
            if row.id==current and row.distance and row.distance<=first.distance+5 then target=current;break end
        end
    end
    if target==current then self.blockedTarget=nil;return end
    if target==0 and (not self.autoID or self.autoID~=current) then return end
    if target==self.blockedTarget then return end
    self.blockedTarget=target
    self.intent="auto"
    local ok,changed,reason=pcall(Progress.RequestAutomaticFocus,Progress,target)
    self.intent=nil
    self.reason=ok and reason or "automatic-focus-failed"
    if not ok or not changed then self:Notify() end
end
function Focus:Status()
    return {active=self:Active(),enabled=self.enabled==true,eventsReady=self.eventsReady==true,
        progressEnabled=Progress.moduleEnabled==true,immersionEnabled=Progress.immersionEnabled==true,
        preferenceEnabled=Progress.proximityFocusEnabled==true,mode=self.mode,manualID=self.manualID,automaticID=self.autoID,
        localCount=self.rank and #self.rank.ids or 0,acceptedCount=self.cache and #self.cache.ids or 0,
        processed=self.cache and self.cache.index-1 or 0,points=self.cache and self.cache.points or 0,
        pending=self.pending~=nil,reason=self.reason,mapID=self.rank and self.rank.context.map,
        turnInRows=self.cache and self.cache.turnInRows and #self.cache.turnInRows or 0}
end

function Progress:ReadCycleQuestIDs()
    if not C_QuestLog
        or type(C_QuestLog.GetNumQuestLogEntries) ~= "function"
        or type(C_QuestLog.GetQuestIDForLogIndex) ~= "function"
    then
        return nil, "cycle-log-api-unavailable"
    end

    local ok, count = pcall(C_QuestLog.GetNumQuestLogEntries)
    if not ok then return nil, "cycle-log-count-failed" end
    if isSecret(count) then return nil, "cycle-log-count-secret" end
    if not focusOrdinary(count) then return nil,"cycle-log-count-unverified" end
    if type(count) ~= "number" or count < 0 or count > MAX_CYCLE_LOG_ENTRIES
        or count % 1 ~= 0 then
        return nil, "cycle-log-count-invalid-or-excessive"
    end

    local ids, seen = {}, {}
    self.cycleZeroRowsSkipped = 0
    for index = 1, count do
        local readOK, questID = pcall(C_QuestLog.GetQuestIDForLogIndex, index)
        if not readOK then return nil, "cycle-quest-read-failed" end
        if isSecret(questID) then return nil, "cycle-quest-secret" end
        if not focusOrdinary(questID) then return nil,"cycle-quest-unverified" end
        -- Forever can return numeric 0 for quest-log headers; other clients
        -- return nil. Neither is a quest, and neither should abort cycling.
        if questID == 0 then
            self.cycleZeroRowsSkipped = self.cycleZeroRowsSkipped + 1
        elseif questID ~= nil then
            if type(questID) ~= "number" or questID <= 0
                or questID % 1 ~= 0 then
                return nil, "cycle-quest-invalid"
            end
            if not seen[questID] then
                seen[questID] = true
                ids[#ids + 1] = questID
            end
        end
    end
    return ids, "cycle-log-ready"
end

-- Only callers with a validated accepted-log ID may reach the shared writer.
local function applyFocusedQuest(nextQuestID)
    local ticket=Focus:Active() and Focus:BeginWrite(nextQuestID) or nil
    if Focus:Active() and not ticket then return false,"focus-native-unverified" end
    local applied = pcall(C_SuperTrack.SetSuperTrackedQuestID, nextQuestID)
    if ticket then Focus:FinishWrite(ticket,applied) end
    if not applied then return false, "cycle-set-refused" end

    local readOK, confirmed = pcall(C_SuperTrack.GetSuperTrackedQuestID)
    if readOK and focusOrdinary(confirmed)
        and ((type(confirmed) == "number" and confirmed == nextQuestID) or (confirmed==nil and nextQuestID==0)) then
        return true, "cycle-confirmed", nextQuestID
    end
    -- The SUPER_TRACKING_CHANGED event is the native source of eventual
    -- presentation refresh; never invent synchronous confirmation.
    return true, "cycle-requested-unconfirmed", nextQuestID
end

function Progress:AdvanceFocusedQuest()
    if not C_SuperTrack
        or type(C_SuperTrack.SetSuperTrackedQuestID) ~= "function"
        or type(C_SuperTrack.GetSuperTrackedQuestID) ~= "function"
    then
        return false, "cycle-supertrack-api-unavailable"
    end

    local ids, listReason = self:ReadCycleQuestIDs()
    if not ids then return false, listReason end
    if Focus:Active() then
        if not focusUnlocked() then return false,"focus-combat-or-unknown" end
        ids,listReason=Focus:LocalIDs()
    end
    if #ids==0 or (#ids<2 and not Focus:Active()) then return false, "cycle-no-alternative" end

    local currentID, currentReason, currentError, currentSecret =
        self:ReadActiveQuestID()
    if currentSecret or currentError then
        return false, currentReason or "cycle-current-unknown"
    end
    local currentIndex = 0
    for index = 1, #ids do
        if ids[index] == currentID then
            currentIndex = index
            break
        end
    end
    if #ids==1 and currentIndex==1 then return false,"cycle-no-alternative" end
    local nextQuestID = ids[(currentIndex % #ids) + 1]
    return applyFocusedQuest(nextQuestID)
end

-- P0544: explicit targeted focus, not a second persisted selection authority.
function Progress:RequestFocus(questID)
    if type(issecretvalue) ~= "function" then return false,"focus-secret-gate-unavailable" end
    local ok, restricted = pcall(issecretvalue,questID)
    if not ok or restricted ~= false or type(questID) ~= "number" or questID <= 0
        or questID % 1 ~= 0 then return false,"focus-invalid-id" end
    if not C_SuperTrack or type(C_SuperTrack.SetSuperTrackedQuestID) ~= "function"
        or type(C_SuperTrack.GetSuperTrackedQuestID) ~= "function" then
        return false,"focus-api-unavailable"
    end
    local lockOK, locked=pcall(InCombatLockdown)
    local lockClassOK, lockSecret=pcall(issecretvalue,locked)
    if not lockOK or not lockClassOK or lockSecret~=false or (locked~=false and locked~=nil) then
        return false,"focus-combat-or-unknown"
    end
    local ids,why=self:ReadCycleQuestIDs()
    if not ids then return false,why end
    for _,id in ipairs(ids) do
        if id==questID then return applyFocusedQuest(questID) end
    end
    return false,"focus-not-accepted"
end


-- Automatic requests share the exact native writer. Zero is the stock clear
-- sentinel, allowed only for a positively identified Logres-owned auto focus.
function Progress:RequestAutomaticFocus(questID)
    if not Focus:Active() or Focus.intent~="auto" or not focusUnlocked()
        or not focusID(questID) or not Focus.rank or Focus.pending then return false,"automatic-focus-unavailable" end
    if questID==0 then
        if #Focus.rank.ids~=0 or not Focus.autoID or focusNative()~=Focus.autoID then return false,"automatic-clear-unowned" end
        return applyFocusedQuest(questID)
    end
    for _,id in ipairs(Focus.rank.ids) do if id==questID then return self:RequestFocus(questID) end end
    return false,"automatic-focus-not-local"
end

function Progress:ReadLocalCycleQuestIDs()
    if Focus:Active() then
        if not Focus.rank then return {},"cycle-local-unavailable" end
        return Focus.rank.ids,"cycle-local-ready"
    end
    return self:ReadCycleQuestIDs()
end

function Progress:ReadObjectives(questID)
    self.objectiveAPIAvailable =
        C_QuestLog ~= nil
        and type(C_QuestLog.GetQuestObjectives) == "function"

    if not self.objectiveAPIAvailable then
        return nil,
            "objective-api-unavailable",
            "GetQuestObjectives unavailable",
            false
    end

    local ok, objectives =
        pcall(C_QuestLog.GetQuestObjectives, questID)

    if not ok then
        return nil,
            "objective-call-failed",
            "GetQuestObjectives call failed",
            false
    end

    if objectives == nil then
        return nil, "objectives-unavailable", nil, false
    end

    if isSecret(objectives) then
        return nil, "objectives-secret", nil, true
    end

    if type(objectives) ~= "table" then
        return nil,
            "objectives-invalid",
            "GetQuestObjectives returned non-table",
            false
    end

    local rows = {}

    for index, objective in ipairs(objectives) do
        if index > MAX_OBJECTIVES then
            return nil,
                "objective-count-exceeds-limit",
                "objective count exceeds production limit",
                false
        end

        if isSecret(objective) then
            return nil,
                "objective-row-secret",
                nil,
                true
        end

        if type(objective) ~= "table" then
            return nil,
                "objective-row-invalid",
                "objective row is not a table",
                false
        end

        local text, textError, textSecret =
            readField(
                objective.text,
                "string",
                "objective-text",
                false
            )

        if textError then
            return nil, textError, nil, textSecret
        end

        if text == "" then
            return nil, "objective-text-empty", nil, false
        end

        local finished, finishedError, finishedSecret =
            readField(
                objective.finished,
                "boolean",
                "objective-finished",
                true
            )

        if finishedError then
            return nil,
                finishedError,
                nil,
                finishedSecret
        end

        local fulfilled, fulfilledError, fulfilledSecret =
            readField(
                objective.numFulfilled,
                "number",
                "objective-fulfilled",
                true
            )

        if fulfilledError then
            return nil,
                fulfilledError,
                nil,
                fulfilledSecret
        end

        local required, requiredError, requiredSecret =
            readField(
                objective.numRequired,
                "number",
                "objective-required",
                true
            )

        if requiredError then
            return nil,
                requiredError,
                nil,
                requiredSecret
        end

        if fulfilled ~= nil and fulfilled < 0 then
            return nil,
                "objective-fulfilled-negative",
                "objective fulfilled count is negative",
                false
        end

        if required ~= nil and required < 0 then
            return nil,
                "objective-required-negative",
                "objective required count is negative",
                false
        end

        rows[#rows + 1] = {
            text = text,
            finished = finished,
            fulfilled = fulfilled,
            required = required,
        }
    end

    if #rows == 0 then
        return rows, "objectives-empty", nil, false
    end

    return rows, "objectives-ready", nil, false
end

function Progress:SetBaseline(questID, rows, reason)
    self.currentQuestID = questID
    self.baselineRows = rows
    self.baselineRowCount = #rows
    self.baselineCaptureCount =
        self.baselineCaptureCount + 1
    self.lastSampleReason = reason or "baseline"
    self.lastError = nil
    self.lastSecret = false
end

function Progress:StableObjectiveText(row)
    local label = row.text

    if type(row.fulfilled) == "number"
        and type(row.required) == "number"
        and row.required > 0
    then
        local prefix = string.format(
            "%.0f/%.0f",
            row.fulfilled,
            row.required
        )
        local prefixLength = #prefix

        if label:sub(1, prefixLength) == prefix then
            local nextCharacter =
                label:sub(
                    prefixLength + 1,
                    prefixLength + 1
                )

            if nextCharacter == " " then
                local remainder =
                    label:sub(prefixLength + 1)

                label =
                    remainder:gsub("^%s+", "")
            end
        end
    end

    return label
end

function Progress:NormalizeObjectiveLabel(row)
    return trimText(
        self:StableObjectiveText(row),
        TEXT_LIMIT
    )
end

function Progress:FormatRow(row)
    local label =
        self:NormalizeObjectiveLabel(row)

    if row.finished == true then
        return label .. "  ·  Complete"
    end

    if type(row.fulfilled) == "number"
        and type(row.required) == "number"
        and row.required > 0
    then
        return string.format(
            "%s  ·  %.0f/%.0f",
            label,
            row.fulfilled,
            row.required
        )
    end

    return nil
end

function Progress:FindChangedRows(previousRows, currentRows)
    local changed = {}
    local changedRows = {}
    local completed = false
    local maximum =
        math.max(#previousRows, #currentRows)

    for index = 1, maximum do
        local previous = previousRows[index]
        local current = currentRows[index]

        if previous and current then
            local previousIdentity =
                self:StableObjectiveText(previous)
            local currentIdentity =
                self:StableObjectiveText(current)

            if previousIdentity == currentIdentity then
                local countChanged =
                    type(previous.fulfilled) == "number"
                    and type(current.fulfilled) == "number"
                    and type(previous.required) == "number"
                    and type(current.required) == "number"
                    and (
                        previous.fulfilled ~= current.fulfilled
                        or previous.required ~= current.required
                    )

                local finishedChanged =
                    type(previous.finished) == "boolean"
                    and type(current.finished) == "boolean"
                    and previous.finished ~= current.finished

                if countChanged or finishedChanged then
                    local line = self:FormatRow(current)

                    if line then
                        changed[#changed + 1] = line
                        changedRows[#changedRows + 1] = current

                        if finishedChanged and current.finished == true then
                            completed = true
                        end
                    end
                end
            end
        end
    end

    self.pendingNativeRows = changedRows
    return changed, completed
end

function Progress:PresentLines(lines, reason, completed)
    if not self.moduleEnabled then
        self:HidePulse("module-disabled")
        return false, "module-disabled"
    end

    if not self.immersionEnabled then
        self:HidePulse("immersion-off")
        return true, "suppressed-immersion-off"
    end

    if not self.timerAvailable then
        self:HidePulse("timer-unavailable")
        return false, "timer-unavailable"
    end

    local visible = {}
    local count = math.min(
        #lines,
        MAX_PRESENTATION_ROWS
    )

    for index = 1, count do
        visible[#visible + 1] = lines[index]
    end

    if #visible == 0 then
        return false, "no-presentable-change"
    end

    self.pulseGeneration = self.pulseGeneration + 1
    self.nativePulseRows = nil
    self.nativePulseQuestID = nil
    local generation = self.pulseGeneration

    Logres.ContextVisual.SetComplete(
        self.contextSurface,
        completed == true
    )
    self.lastCompletionPresentation = completed == true

    self.text:SetText(table.concat(visible, "\n"))
    self.root:Show()
    self.pulseShown = true
    self.lastPresentationReason =
        reason or "objective-change"

    C_Timer.After(PULSE_SECONDS, function()
        if not self.moduleEnabled then
            return
        end

        if self.pulseGeneration ~= generation then
            return
        end

        self.pulseShown = false
        self.nativePulseRows = nil
        self.nativePulseQuestID = nil
        self.root:Hide()
        self.lastPresentationReason = "timeout"
    end)

    return true, "shown"
end

function Progress:Refresh(reason, forceBaseline)
    local questID, questReason, questError, questSecret =
        self:ReadActiveQuestID()

    if questID == nil then
        self:ClearBaseline(
            questReason or reason or "no-active-quest",
            questError,
            questSecret
        )
        return false
    end

    local rows, objectiveReason, objectiveError, objectiveSecret =
        self:ReadObjectives(questID)

    if rows == nil then
        self:ClearBaseline(
            objectiveReason or reason or "objectives-unavailable",
            objectiveError,
            objectiveSecret
        )
        return false
    end

    self.lastError = nil
    self.lastSecret = false
    self.lastSampleReason =
        reason or objectiveReason or questReason or "refresh"

    local identityChanged =
        self.currentQuestID ~= questID

    if forceBaseline
        or identityChanged
        or self.baselineRows == nil
    then
        if identityChanged then
            self:HidePulse("quest-identity-changed")
        end

        self:SetBaseline(
            questID,
            rows,
            reason or "baseline"
        )
        return true
    end

    local changed, completed =
        self:FindChangedRows(
            self.baselineRows,
            rows
        )
    local changedRows = self.pendingNativeRows or {}
    self.pendingNativeRows = nil

    self.currentQuestID = questID
    self.baselineRows = rows
    self.baselineRowCount = #rows

    if #changed == 0 then
        return true
    end

    self.meaningfulChangeCount =
        self.meaningfulChangeCount + #changed

    if not self.immersionEnabled then
        self.suppressedCount =
            self.suppressedCount + 1
        self:HidePulse("objective-change-immersion-off")
        return true
    end

    self.pulseCount = self.pulseCount + 1
    local displayed, state = self:PresentLines(
        changed,
        reason or "objective-change",
        completed
    )
    if displayed and state == "shown" then
        self.nativePulseRows = {}
        for index = 1, math.min(#changedRows, MAX_PRESENTATION_ROWS) do
            self.nativePulseRows[index] = changedRows[index]
        end
        self.nativePulseQuestID = questID
    end

    return true
end

function Progress:ApplyPreferences(preferences)
    self.immersionEnabled =
        preferences.immersionEnabled == true
    self.proximityFocusEnabled = preferences.activeQuestEnabled == true
    if not self.immersionEnabled or not self.proximityFocusEnabled then
        Focus:Invalidate("preference-off")
    end

    if not self.immersionEnabled then
        self:HidePulse("immersion-off")
    end
end

function Progress:BuildCurrentPreviewLines()
    local questID =
        self:ReadActiveQuestID()

    if questID == nil then
        return nil
    end

    local rows =
        self:ReadObjectives(questID)

    if rows == nil then
        return nil
    end

    local lines = {}
    local completed = false
    local count =
        math.min(
            #rows,
            MAX_PRESENTATION_ROWS
        )

    for index = 1, count do
        local line =
            self:FormatRow(rows[index])

        if line then
            lines[#lines + 1] = line

            if rows[index].finished == true then
                completed = true
            end
        end
    end

    if #lines == 0 then
        return nil
    end

    return lines, completed
end

function Progress:ShowPreview()
    if not self.moduleEnabled then
        return false, "module-disabled"
    end

    self.previewCount = self.previewCount + 1

    if not self.immersionEnabled then
        self:HidePulse("immersion-off")
        return true, "suppressed-immersion-off"
    end

    local lines, completed =
        self:BuildCurrentPreviewLines()

    if lines then
        local ok, state =
            self:PresentLines(
                lines,
                "preview-current",
                completed
            )

        if ok and state == "shown" then
            return true, "shown-current"
        end

        return ok, state
    end

    local ok, state =
        self:PresentLines(
            { PREVIEW_TEXT },
            "preview-fallback",
            false
        )

    if ok and state == "shown" then
        return true, "shown-fallback"
    end

    return ok, state
end

function Progress:GetDebugStatus()
    return {
        moduleEnabled = self.moduleEnabled == true,
        rootReady = self.root ~= nil,
        textReady = self.text ~= nil,
        contextVisualReady = self.contextSurface ~= nil,
        lastCompletionPresentation = self.lastCompletionPresentation == true,
        eventFrameReady = self.eventFrame ~= nil,
        timerAvailable = self.timerAvailable == true,
        objectiveAPIAvailable =
            self.objectiveAPIAvailable == true,
        superTrackedAPIAvailable =
            self.superTrackedAPIAvailable == true,
        selectedQuestAPIAvailable =
            self.selectedQuestAPIAvailable == true,
        immersionEnabled = self.immersionEnabled == true,

        questLogEventRegistered =
            self.eventRegistration.QUEST_LOG_UPDATE == true,
        questWatchEventRegistered =
            self.eventRegistration.QUEST_WATCH_UPDATE == true,
        superTrackingEventRegistered =
            self.eventRegistration.SUPER_TRACKING_CHANGED == true,
        worldEventRegistered =
            self.eventRegistration.PLAYER_ENTERING_WORLD == true,

        questLogEventCount = self.questLogEventCount,
        questWatchEventCount = self.questWatchEventCount,
        superTrackingEventCount =
            self.superTrackingEventCount,
        worldEventCount = self.worldEventCount,

        baselineCaptureCount =
            self.baselineCaptureCount,
        meaningfulChangeCount =
            self.meaningfulChangeCount,
        pulseCount = self.pulseCount,
        suppressedCount = self.suppressedCount,
        previewCount = self.previewCount,

        currentQuestID = self.currentQuestID,
        baselineRowCount = self.baselineRowCount,
        pulseShown = self.pulseShown == true,
        nativeObjectiveGateInstalled = self.nativeInfoFrame ~= nil,
        nativeObjectiveSuppressed = self.nativeObjectiveSuppressed,
        lastNativeObjectiveDecision = self.lastNativeObjectiveDecision,

        lastSecret = self.lastSecret == true,
        lastSampleReason = self.lastSampleReason,
        lastPresentationReason =
            self.lastPresentationReason,
        lastError = self.lastError,
    }
end

function Progress:OnInitialize()
    self.moduleEnabled = false
    self.immersionEnabled = false
    self.proximityFocusEnabled = false

    self.objectiveAPIAvailable =
        C_QuestLog ~= nil
        and type(C_QuestLog.GetQuestObjectives) == "function"
    self.superTrackedAPIAvailable =
        C_SuperTrack ~= nil
        and type(C_SuperTrack.GetSuperTrackedQuestID) == "function"
    self.selectedQuestAPIAvailable =
        C_QuestLog ~= nil
        and type(C_QuestLog.GetSelectedQuest) == "function"
    self.timerAvailable =
        C_Timer ~= nil
        and type(C_Timer.After) == "function"

    self.currentQuestID = nil
    self.baselineRows = nil
    self.baselineRowCount = 0

    self.questLogEventCount = 0
    self.questWatchEventCount = 0
    self.superTrackingEventCount = 0
    self.worldEventCount = 0

    self.baselineCaptureCount = 0
    self.meaningfulChangeCount = 0
    self.pulseCount = 0
    self.suppressedCount = 0
    self.previewCount = 0
    self.pulseGeneration = 0
    self.pulseShown = false
    self.nativePulseRows = nil
    self.nativePulseQuestID = nil
    self.nativeInfoFrame = nil
    self.nativeInfoPrior = nil
    self.nativeInfoPolicy = nil
    self.nativeObjectiveSuppressed = 0
    self.lastNativeObjectiveDecision = "not-installed"

    self.lastSecret = false
    self.lastSampleReason = "initialize"
    self.lastPresentationReason = "initialize"
    self.lastError = nil

    local surface = Logres.ContextVisual.Create(
        UIParent,
        "LogresQuestObjectiveProgress",
        "objective"
    )
    local root = surface.root
    root:SetSize(
        PRESENTATION_WIDTH,
        PRESENTATION_HEIGHT
    )

    root:SetPoint(
        "CENTER",
        UIParent,
        "CENTER",
        0,
        FALLBACK_Y
    )
    Logres.Layout.Bind(root, "contextObjective", "CENTER", "CENTER")
    root:SetFrameStrata("BACKGROUND")
    root:EnableMouse(false)
    root:Hide()

    local text = surface.text

    self.root = root
    self.text = text
    self.contextSurface = surface
    self.lastCompletionPresentation = false

    local eventFrame = CreateFrame("Frame")
    local events = {
        "QUEST_LOG_UPDATE",
        "QUEST_WATCH_UPDATE",
        "SUPER_TRACKING_CHANGED",
        "PLAYER_ENTERING_WORLD",
        "PLAYER_MAP_CHANGED",
        "ZONE_CHANGED_NEW_AREA",
        "QUEST_ACCEPTED",
        "QUEST_REMOVED",
        "ADDON_RESTRICTION_STATE_CHANGED",
        "PLAYER_REGEN_DISABLED",
        "PLAYER_REGEN_ENABLED",
        "ADDON_LOADED",
    }

    self.eventRegistration = {}
    self.focusEventsReady=true

    for index = 1, #events do
        local event = events[index]
        local ok,registered = pcall(
            eventFrame.RegisterEvent,
            eventFrame,
            event
        )

        self.eventRegistration[event] =
            ok and true or false
        if event=="QUEST_LOG_UPDATE" or event=="SUPER_TRACKING_CHANGED" or event=="PLAYER_ENTERING_WORLD"
            or event=="ADDON_RESTRICTION_STATE_CHANGED" or event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_REGEN_ENABLED" then
            if not ok or not focusOrdinary(registered) or registered==false then self.focusEventsReady=false end
        end
    end

    eventFrame:SetScript("OnEvent", function(_, event, addon)
        if not self.moduleEnabled then
            return
        end

        if event == "QUEST_LOG_UPDATE" then
            Focus:Invalidate(event)
            self.questLogEventCount =
                self.questLogEventCount + 1
            self:Refresh(event, false)
            return
        end

        if event == "QUEST_WATCH_UPDATE" then
            self.questWatchEventCount =
                self.questWatchEventCount + 1
            self:Refresh(event, false)
            return
        end

        if event == "SUPER_TRACKING_CHANGED" then
            Focus:OnNativeEvent()
            self.superTrackingEventCount =
                self.superTrackingEventCount + 1
            self:Refresh(event, true)
            return
        end

        if event == "PLAYER_ENTERING_WORLD" then
            Focus:Invalidate(event)
            self.worldEventCount =
                self.worldEventCount + 1
            self:Refresh(event, true)
        elseif event~="ADDON_LOADED" or (focusOrdinary(addon) and addon=="QuestieDB") then
            Focus:Invalidate(event)
        end
    end)

    self.eventFrame = eventFrame
end

function Progress:OnEnable()
    self.moduleEnabled = true

    self:SubscribePreferences(function(preferences)
        self:ApplyPreferences(preferences)
    end)

    self:ApplyPreferences(Logres:GetPreferences())
    Focus:Start()
    self:Refresh("enable", true)
    self:InstallNativeObjectiveGate()
end

function Progress:OnDisable()
    Focus:Stop()
    self.moduleEnabled = false
    self:RestoreNativeObjectiveGate()
    self:ClearBaseline(
        "module-disabled",
        nil,
        false
    )
end

-- P0357: command-invoked, addon-owned F.6 structural diagnostic.
function Progress:RunDevObjectiveProgressCheck(emit)
    local status =
        Logres:GetModuleStatus("QuestObjectiveProgress")
    local progress =
        Logres:GetModule("QuestObjectiveProgress")
    local debugStatus = progress:GetDebugStatus()

    local identityAPIAvailable =
        debugStatus.superTrackedAPIAvailable == true
        or debugStatus.selectedQuestAPIAvailable == true

    local baselineCoherent =
        (
            debugStatus.currentQuestID == nil
            and debugStatus.baselineRowCount == 0
        )
        or (
            type(debugStatus.currentQuestID) == "number"
            and debugStatus.currentQuestID > 0
            and type(debugStatus.baselineRowCount) == "number"
            and debugStatus.baselineRowCount >= 0
        )

    local policyCoherent =
        debugStatus.immersionEnabled == true
        or debugStatus.pulseShown == false

    local passed =
        status.initialized == true
        and status.enabled == true
        and debugStatus.moduleEnabled == true
        and debugStatus.rootReady == true
        and debugStatus.textReady == true
        and debugStatus.eventFrameReady == true
        and debugStatus.timerAvailable == true
        and debugStatus.objectiveAPIAvailable == true
        and identityAPIAvailable
        and debugStatus.questLogEventRegistered == true
        and debugStatus.questWatchEventRegistered == true
        and debugStatus.superTrackingEventRegistered == true
        and debugStatus.worldEventRegistered == true
        and baselineCoherent
        and policyCoherent
        and debugStatus.lastError == nil

    emit(string.format(
        "Logres objectiveprogresscheck: %s (initialized=%s enabled=%s module=%s immersion=%s api=%s identityAPI=%s timer=%s events=%s/%s/%s/%s eventCounts=%s/%s/%s/%s baselines=%s changes=%s pulses=%s suppressed=%s previews=%s shown=%s questID=%s rows=%s secret=%s sampleReason=%s presentationReason=%s error=%s)",
        passed and "PASS" or "FAIL",
        tostring(status.initialized),
        tostring(status.enabled),
        tostring(debugStatus.moduleEnabled),
        tostring(debugStatus.immersionEnabled),
        tostring(debugStatus.objectiveAPIAvailable),
        tostring(identityAPIAvailable),
        tostring(debugStatus.timerAvailable),
        tostring(debugStatus.questLogEventRegistered),
        tostring(debugStatus.questWatchEventRegistered),
        tostring(debugStatus.superTrackingEventRegistered),
        tostring(debugStatus.worldEventRegistered),
        tostring(debugStatus.questLogEventCount),
        tostring(debugStatus.questWatchEventCount),
        tostring(debugStatus.superTrackingEventCount),
        tostring(debugStatus.worldEventCount),
        tostring(debugStatus.baselineCaptureCount),
        tostring(debugStatus.meaningfulChangeCount),
        tostring(debugStatus.pulseCount),
        tostring(debugStatus.suppressedCount),
        tostring(debugStatus.previewCount),
        tostring(debugStatus.pulseShown),
        tostring(debugStatus.currentQuestID),
        tostring(debugStatus.baselineRowCount),
        tostring(debugStatus.lastSecret),
        tostring(debugStatus.lastSampleReason),
        tostring(debugStatus.lastPresentationReason),
        tostring(debugStatus.lastError)
    ))
end
