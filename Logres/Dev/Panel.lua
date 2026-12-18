local _, Logres = ...

local PANEL_WIDTH = 620
local PANEL_HEIGHT = 590
local TAB_WIDTH = 46 -- 12 phase tabs fit the existing panel width
local TAB_HEIGHT = 24
local TAB_GAP = 0
local BUTTON_WIDTH = 180
local BUTTON_HEIGHT = 24
local BUTTON_GAP_X = 8
local BUTTON_GAP_Y = 6
local BUTTON_COLUMNS = 3
local MAX_ACTIONS_PER_PHASE = BUTTON_COLUMNS * 6
local PREVIEW_PAGE_SIZE = MAX_ACTIONS_PER_PHASE
local DEFAULT_PHASE = "G"

local MAX_DIAGNOSTIC_RUNS = 100
local MAX_DIAGNOSTIC_LINES = 120

local PHASES = {
    { id = "0", title = "Phase 0 — Foundation" },
    { id = "A", title = "Phase A — Core State Engine" },
    { id = "B", title = "Phase B — Core HUD" },
    { id = "C", title = "Phase C — Action Interface" },
    { id = "D", title = "Phase D — Immersion Controller" },
    { id = "E", title = "Phase E — Compass and Navigation" },
    { id = "F", title = "Phase F — Quest Experience" },
    { id = "G", title = "Phase G — Cinematic Camera" },
    { id = "H", title = "Phase H — Integration and Polish" },
    { id = "N", title = "Native UI — Stock Access (HUD controls)" },
    { id = "P", title = "Previews — All UI Areas" },
    { id = "M", title = "UI Mapping — Element Index" },
}

local PHASE_BY_ID = {}
for index = 1, #PHASES do
    PHASE_BY_ID[PHASES[index].id] = PHASES[index]
end

-- The first six call the unchanged NativeAccess:Toggle route. The final
-- three call NativeSurfaceReplacement:Toggle via a stable slash command.
-- Chat uses the existing Quiet Mode owner as a session-only SHOW/AUTO override.
-- Phase N is not a diagnostic action-registration bucket (122 unchanged).
local NATIVE_ACCESS_ACTIONS = {
    {label = "Stock", command = "nativeui all", domain = "all"},
    {label = "Map", command = "nativeui navigation", domain = "navigation"},
    {label = "Quests", command = "nativeui objectives", domain = "objectives"},
    {label = "XP", command = "nativeui progress", domain = "progress"},
    {label = "Menu", command = "nativeui menu", domain = "menu"},
    {label = "Cast", command = "nativeui casts", domain = "casts"},
    {label = "Pet Stock", command = "nativefallback pet", domain = "pet"},
    {label = "Buffs", command = "nativefallback buffs", domain = "playerBuffs"},
    {label = "Target", command = "nativefallback target", domain = "targetAuras"},
    {label = "Chat", command = "chat toggle", domain = "chat"},
}

-- P0439: independent Phase H panel controls for the existing world trial.
-- These are view-local entries, not registrations; the historical 122
-- diagnostic actions and all their original commands remain intact.
local WORLD_TRIAL_PANEL_ACTIONS = {
    {id = "worldTrialPanelOn", label = "World Trial ON", command = "worldtrial on"},
    {id = "worldTrialPanelOff", label = "World Trial OFF", command = "worldtrial off"},
    {id = "worldTrialPanelStatus", label = "World Trial Status", command = "worldtrial status"},
    {id = "nameplateLifecyclePanelStatus", label = "Nameplate Lifecycle", command = "nameplatelifecycle"},
    {id = "worldEnemyPanelOn", label = "World Enemy ON", command = "worldenemy on"},
    {id = "worldEnemyPanelOff", label = "World Enemy OFF", command = "worldenemy off"},
    {id = "worldEnemyPanelStatus", label = "World Enemy Status", command = "worldenemy status"},
    {id = "blipScaleTrial", label = "Blip Trial (reset 1)", command = "bliptrial next"},
    {id = "blipScaleRefresh", label = "Refresh Native Blips", command = "bliptrial refresh"},
    {id = "blipScaleRestore", label = "Restore Blips", command = "bliptrial restore"},
    {id = "cleanStockToggle", label = "Clean / Stock Blips", command = "bliptrial toggle"},
    {id = "indoorChartComparison", label = "Indoor Chart Trial", command = "indoorchart"},
}

-- P0614: read-only controller capability boundary and inert focus model.
-- No native focus-manager calls or input capture. All nodes are owned recipes.
do
    local Foundation = {}
    Logres.ControllerFoundation = Foundation
    local function ordinary(v)
        if type(issecretvalue) ~= "function" then return false end
        local ok, secret = pcall(issecretvalue, v)
        return ok and secret == false
    end
    local function field(t, k)
        if ordinary(t) and type(t) == "table" then
            local ok,v = pcall(function() return t[k] end)
            if ok and ordinary(v) then return v end
        end
    end
    local function ownedField(t, k, initial)
        if ordinary(t) and type(t) == "table" then
            local ok, v = pcall(function() return t[k] end)
            if ok and ordinary(v) then
                if v == nil then return initial end
                return v
            end
        end
    end
    local function read(fn, ...)
        if not ordinary(fn) or type(fn) ~= "function" then return nil end
        local ok, v = pcall(fn, ...)
        if ok and ordinary(v) then return v end
    end
    local function boolean(v)
        if ordinary(v) and type(v) == "boolean" then return v end
    end
    local function integer(v, lo, hi)
        if ordinary(v) and type(v) == "number" and v >= lo and v <= hi
            and v == math.floor(v) then return v end
    end
    local function loaded(name)
        local fn = field(C_AddOns, "IsAddOnLoaded")
        if type(fn) ~= "function" then return nil end
        local ok, _, complete = pcall(fn, name)
        if ok then return boolean(complete) end
    end
    local function familyCount(name, prefix, count, out, commands)
        local result = {name=name, total=count, known=0, padSlots=0, padKeys=0, mappedKeys=0, textKeys=0, contextKnown=0, contextActive=0}
        out.families[#out.families+1] = result
        if type(GetBindingKey) ~= "function" or not ordinary(GetBindingKey) then return end
        for i=1,count do
            local command = commands and commands[i] or (prefix and prefix..i or (i==1 and "LOGRES_NEXT_FOCUSED_QUEST" or "LOGRES_TOGGLE_MINIMAP"))
            local context=integer(read(field(C_KeyBindings,"GetBindingContextForAction"),command),0,1024)
            if context then
                local active=boolean(read(field(C_KeyBindings,"IsBindingContextActive"),context))
                if active~=nil then result.contextKnown=result.contextKnown+1 end
                if active==true then result.contextActive=result.contextActive+1 end
            end
            local ok, a, b, c, d, overflow = pcall(GetBindingKey, command)
            local complete = ok and ordinary(overflow) and overflow == nil
            local keys = {}
            if ok then
                local function inspect(k)
                    if not ordinary(k) then complete=false;return end
                    if k == nil then return end
                    if type(k) ~= "string" or #k > 64 or not k:match("^[%w%-]+$") then
                        -- Ordinary non-pad bindings may contain punctuation.
                        -- They are not needed for this controller-only audit.
                        if type(k) ~= "string" or #k > 64 then complete=false end
                        return
                    end
                    local base = k:match("(PAD[%w]+)$")
                    local nativePad=boolean(read(IsBindingForGamePad,k))
                    if nativePad==true or (nativePad==nil and base and (k == base or k:sub(-#base-1,-#base-1) == "-")) then
                        keys[#keys+1] = k
                        result.padKeys=result.padKeys+1
                        if base and integer(read(field(C_GamePad,"ButtonBindingToIndex"),base),0,1024) then
                            result.mappedKeys=result.mappedKeys+1
                        end
                        -- Query text only; never consume native markup as a texture.
                        local label=read(GetBindingText,k,1)
                        if type(label)=="string" and #label>0 and #label<=256 then
                            result.textKeys=result.textKeys+1
                        end
                    end
                end
                inspect(a);inspect(b);inspect(c);inspect(d)
            end
            if complete then result.known=result.known+1 end
            if #keys>0 then
                result.padSlots=result.padSlots+1
                out.rows[#out.rows+1]={command=command,keys=table.concat(keys,", ")}
            end
        end
    end
    function Foundation:Sample()
        local s={families={},rows={}}
        s.lockdown=boolean(read(InCombatLockdown))
        -- Do not query binding/configuration state in an unverified combat context.
        if s.lockdown~=false then s.reason="combat-or-unverified";self.sample=s;return s end
        s.enabled=boolean(read(field(C_GamePad,"IsEnabled")))
        s.usingPad=boolean(read(IsUsingGamepad))
        s.shift=boolean(read(IsShiftKeyDown));s.ctrl=boolean(read(IsControlKeyDown));s.alt=boolean(read(IsAltKeyDown))
        s.nativeMode=boolean(read(field(InputUtil,"IsGamepadUIEnabled")))
        s.nativeAddon=loaded("Blizzard_Gamepad")
        s.consolePort=loaded("ConsolePort")
        s.nativeManagerPresent=type(field(GamepadMode,"FrameControlsManager"))=="table"
        local context=integer(field(field(Enum,"BindingContext"),"GamepadModeInGameCore"),0,1024)
        if context then s.coreContext=boolean(read(field(C_KeyBindings,"IsBindingContextActive"),context)) end
        local devices=read(field(C_GamePad,"GetAllDeviceIDs"))
        if type(devices)=="table" then
            local n,valid=0,true
            for k,v in pairs(devices) do
                n=n+1
                if n>16 or not integer(k,1,16) or not integer(v,0,2147483647) then valid=false;break end
            end
            if valid and n==#devices then s.connectedCount=n end
        end
        s.mappedStateAPI=type(field(C_GamePad,"GetDeviceMappedState"))=="function"
        s.bindingTextAPI=ordinary(GetBindingText) and type(GetBindingText)=="function"
        -- Read only owned presentation/routing intent, never secure attributes or frame state.
        local primary=read(function() return Logres:GetModule("PrimaryActions") end)
        if primary then
            s.normalPage=integer(field(primary,"currentPage"),1,6)
            s.primaryRouted=boolean(field(primary,"bindingsApplied"))
            s.primaryPending=boolean(field(primary,"pendingBindingRefresh"))
        end
        local special,unknown=false,0
        for _,name in ipairs({"IsPossessBarVisible","HasVehicleActionBar","HasOverrideActionBar",
            "HasTempShapeshiftActionBar","HasExtraActionBar"}) do
            local v=boolean(read(field(C_ActionBar,name)))
            if v==true then special=true elseif v==nil then unknown=unknown+1 end
        end
        s.specialMode=special and "active" or (unknown==0 and "ordinary-flags-clear" or "unverified")
        familyCount("Primary","ACTIONBUTTON",12,s)
        familyCount("Secondary","MULTIACTIONBAR1BUTTON",12,s)
        familyCount("Utility","MULTIACTIONBAR2BUTTON",12,s)
        familyCount("Bar 4","MULTIACTIONBAR3BUTTON",12,s)
        familyCount("Bar 5","MULTIACTIONBAR4BUTTON",12,s)
        familyCount("Pet","BONUSACTIONBUTTON",10,s)
        familyCount("Logres navigation",nil,2,s)
        -- Native gamepad uses separate storage, not ACTIONBUTTON1..12.
        if s.nativeMode == true and s.coreContext == true then
            local native={families={},rows={}}
            familyCount("Native controller actions","GAMEPADACTIONBUTTON",8,native)
            local commands={"GAMEPADLEFTMOD","GAMEPADRIGHTMOD","OPENRADIAL","TOGGLEUIFOCUS",
                "GAMEPADLEFTTARGETMODIFIER","GAMEPADRIGHTTARGETMODIFIER","TOGGLEPINGSYSTEM"}
            familyCount("Native controller context",nil,#commands,native,commands)
            s.nativeFamilies=native.families;s.nativeRows=native.rows
        end
        local actionContext=read(function() return Logres:GetModule("ActionContext") end)
        if actionContext then
            s.keyboardYielded=boolean(ownedField(Logres,"controllerKeyboardYielded",false))
            s.actionHandoff=ownedField(actionContext,"controllerActionReason","not-attempted")
            s.paletteReason=ownedField(actionContext,"controllerPaletteReason","not-attempted")
            s.paletteCaptured=integer(ownedField(actionContext,"controllerPaletteCaptured",0),0,84)
            s.paletteLeased=integer(ownedField(actionContext,"controllerPaletteLeased",0),0,84)
            s.resourceLane=read(function() return Logres.Layout.GetControllerResourceStatus() end)
            s.legendReason=ownedField(actionContext,"controllerLegendReason","not-attempted")
            local scale=read(function() return Logres.Layout.GetControllerScaleStatus() end)
            if scale then s.uiScale=scale end
        end
        s.reason="sampled-not-execution-proof"
        self.sample=s
        return s
    end
    function Foundation:Report(emit,transition,stage)
        local s=self:Sample()
        s.transition=transition
        if transition then emit("Interface transition ("..(stage or "same-event sample").."): "..transition) end
        local function fmt(v) return v==nil and "unknown" or tostring(v) end
        emit("Controller capability: "..s.reason)
        emit("Gamepad enabled="..fmt(s.enabled).." using="..fmt(s.usingPad).." connected="..fmt(s.connectedCount))
        emit("Native interface="..fmt(s.nativeMode).." core context="..fmt(s.coreContext).." addon loaded="..fmt(s.nativeAddon))
        emit("Native manager accessible="..fmt(s.nativeManagerPresent).." ConsolePort loaded="..fmt(s.consolePort))
        emit("Owned normal page="..fmt(s.normalPage).." route applied="..fmt(s.primaryRouted).." pending="..fmt(s.primaryPending).." special flags="..fmt(s.specialMode))
        emit("Binding text API="..fmt(s.bindingTextAPI).." mapped-state API="..fmt(s.mappedStateAPI))
        emit("Current modifiers shift="..fmt(s.shift).." ctrl="..fmt(s.ctrl).." alt="..fmt(s.alt))
        for _,f in ipairs(s.families) do
            emit(string.format("%s: readable %d/%d; pad slots %d; keys %d; mapped %d; labels %d; active context %d/%d",f.name,f.known,f.total,f.padSlots,f.padKeys,f.mappedKeys,f.textKeys,f.contextActive,f.contextKnown))
        end
        for _,row in ipairs(s.rows) do emit(row.command..": "..row.keys) end
        for _,f in ipairs(s.nativeFamilies or {}) do
            emit(string.format("%s: readable %d/%d; pad slots %d; keys %d; mapped %d; labels %d; active context %d/%d",f.name,f.known,f.total,f.padSlots,f.padKeys,f.mappedKeys,f.textKeys,f.contextActive,f.contextKnown))
        end
        for _,row in ipairs(s.nativeRows or {}) do emit(row.command..": "..row.keys) end
        emit("Keyboard presentation yielded="..fmt(s.keyboardYielded).." handoff="..fmt(s.actionHandoff))
        emit("Controller palette="..fmt(s.paletteReason).." captured="..fmt(s.paletteCaptured).." leased="..fmt(s.paletteLeased))
        emit("Controller resource="..fmt(s.resourceLane).." legend="..fmt(s.legendReason))
        if s.uiScale then emit("Controller UI factor="..fmt(s.uiScale.factor).." scaled="..fmt(s.uiScale.scaled).." refused="..fmt(s.uiScale.refused).." reason="..fmt(s.uiScale.reason)) end
        emit("Presence/bindings are not proof of native focus ownership or combat execution.")
        return s
    end
    function Foundation:TransitionLabel(newMode,oldMode)
        local styles=field(Enum,"InputDeviceInterfaceType")
        local function label(value)
            value=integer(value,0,1024)
            if value==nil then return "unknown" end
            if value==integer(field(styles,"Gamepad"),0,1024) then return "gamepad" end
            if value==integer(field(styles,"Mkb"),0,1024) then return "mouse-keyboard" end
            return "other"
        end
        return label(oldMode).." -> "..label(newMode)
    end
    function Foundation:CanPreview()
        return read(InCombatLockdown)==false and read(function() return Logres:GetPreference("immersionEnabled") end)==true
    end
    function Foundation:Status()
        local s=self.sample or {}
        return {reason=s.reason or "not-sampled",enabled=s.enabled,usingPad=s.usingPad,
            connectedCount=s.connectedCount,nativeMode=s.nativeMode,coreContext=s.coreContext,
            nativeAddon=s.nativeAddon,consolePort=s.consolePort,normalPage=s.normalPage,
            primaryRouted=s.primaryRouted,specialMode=s.specialMode,transition=s.transition,
            observationArmed=self.observationArmed==true,observationReason=self.observationReason,
            previewOpen=self.previewOpen==true,previewReason=self.previewReason,
            selected=self.previewFocus and self.previewFocus.selected or nil}
    end
    -- Pure model: no frame references, native values or action callbacks.
    local Focus={}
    Focus.__index=Focus
    function Foundation.NewFocus()
        return setmetatable({generation=0,nodes={},byID={},open=false},Focus)
    end
    function Focus:Cancel()
        self.generation=self.generation+1;self.nodes={};self.byID={};self.selected=nil;self.open=false
    end
    function Focus:Replace(nodes)
        local old=self.selected
        self:Cancel()
        if not ordinary(nodes) or type(nodes)~="table" then return false end
        local count=0
        for k in pairs(nodes) do
            count=count+1
            if count>64 or not integer(k,1,64) then return false end
        end
        if count~=#nodes then return false end
        local clean,byID={},{}
        for i=1,count do
            local node=nodes[i]
            local id,x,y,enabled=field(node,"id"),field(node,"x"),field(node,"y"),field(node,"enabled")
            if type(id)~="string" or #id==0 or #id>64 or byID[id]
                or not integer(x,-10000,10000) or not integer(y,-10000,10000)
                or type(enabled)~="boolean" then return false end
            local copy={id=id,x=x,y=y,enabled=enabled}
            clean[i]=copy;byID[copy.id]=copy
        end
        self.nodes,self.byID=clean,byID;self.open=true
        if byID[old] and byID[old].enabled then self.selected=old end
        if not self.selected then
            for _,node in ipairs(clean) do if node.enabled then self.selected=node.id;break end end
        end
        return true
    end
    function Focus:Move(direction)
        local origin=self.byID[self.selected]
        if not ordinary(direction) or not self.open or not origin then return nil end
        local dx,dy=0,0
        if direction=="left" then dx=-1 elseif direction=="right" then dx=1
        elseif direction=="up" then dy=-1 elseif direction=="down" then dy=1 else return nil end
        local best,score
        for _,node in ipairs(self.nodes) do
            if node.enabled then
                local x,y=node.x-origin.x,node.y-origin.y
                local forward=x*dx+y*dy
                if forward>0 then
                    local cost=forward+2*math.abs(x*dy-y*dx)
                    if not score or cost<score or (cost==score and node.id<best.id) then best,score=node,cost end
                end
            end
        end
        if best then self.selected=best.id end
        return self.selected
    end
    function Focus:Confirm(generation,id)
        if not ordinary(generation) or not ordinary(id) then return nil end
        local node=self.byID[id]
        if self.open and generation==self.generation and id==self.selected and node and node.enabled then return id end
    end
end

local function ensureDiagnosticsDB()
    LogresDiagnosticsDB = LogresDiagnosticsDB or {}
    LogresDiagnosticsDB.schema = 1
    LogresDiagnosticsDB.runs = LogresDiagnosticsDB.runs or {}
    return LogresDiagnosticsDB
end

-- P0372: bounded incident journal. These are addon-owned transitions, not a
-- Blizzard frame inspector or a combat/secret-value sampler.
local JOURNAL_EVENTS = 384
local JOURNAL_INCIDENTS = 12
local JOURNAL_CONTEXT = 48
local TRACE_FIELDS = {
    reason = true, result = true, kind = true, questID = true,
    source = true, phase = true, status = true, parked = true,
    serviceIndex = true,
    applied = true, pending = true, incident = true, success = true,
    grouped = true, raid = true, instanceGroup = true, lockdown = true,
    stockSuppressionDesired = true, shown = true, mode = true,
}

local function ordinaryTraceValue(value)
    -- Any value may be secret-capable. Do not even compare against nil
    -- before the protected classification has returned an ordinary boolean.
    if type(issecretvalue) ~= "function" then return nil end
    local ok, secret = pcall(issecretvalue, value)
    if not ok or secret ~= false then return nil end
    if value == nil then return nil end
    local kind = type(value)
    if kind == "boolean" then return value end
    if kind == "number" then
        if value == value and value ~= math.huge and value ~= -math.huge
            and math.abs(value) <= 1000000000 then return value end
        return nil
    end
    if kind == "string" and #value <= 72
        and value:match("^[%w _%-%./:]+$") then return value end
    return nil
end

local function ensureIncidentJournal()
    local db = ensureDiagnosticsDB()
    if type(db.journal) ~= "table" or db.journal.schema ~= 1 then
        db.journal = { schema = 1, events = {}, incidents = {},
            sequence = 0, session = 0, dropped = 0 }
    end
    local journal = db.journal
    journal.events = type(journal.events) == "table" and journal.events or {}
    journal.incidents = type(journal.incidents) == "table" and journal.incidents or {}
    journal.sequence = type(journal.sequence) == "number" and journal.sequence or 0
    journal.session = type(journal.session) == "number" and journal.session or 0
    journal.dropped = type(journal.dropped) == "number" and journal.dropped or 0
    while #journal.events > JOURNAL_EVENTS do
        table.remove(journal.events, 1)
        journal.dropped = journal.dropped + 1
    end
    while #journal.incidents > JOURNAL_INCIDENTS do
        table.remove(journal.incidents, 1)
    end
    return journal
end

function Logres:TraceEvent(domain, action, details)
    if not self.DEVELOPMENT then return nil end
    domain, action = ordinaryTraceValue(domain), ordinaryTraceValue(action)
    if type(domain) ~= "string" or type(action) ~= "string" then return nil end
    local journal = ensureIncidentJournal()
    journal.sequence = journal.sequence + 1
    local entry = { sequence = journal.sequence, session = journal.session,
        time = type(time) == "function" and time() or 0,
        elapsed = type(GetTime) == "function" and math.floor(GetTime() * 1000) or 0,
        domain = domain, action = action }
    if type(details) == "table" then
        local selected = {}
        for key in pairs(TRACE_FIELDS) do
            local value = ordinaryTraceValue(details[key])
            if value ~= nil then selected[key] = value end
        end
        if next(selected) then entry.fields = selected end
    end
    journal.events[#journal.events + 1] = entry
    if #journal.events > JOURNAL_EVENTS then
        table.remove(journal.events, 1)
        journal.dropped = journal.dropped + 1
    end
    return entry.sequence
end

local function pickTraceStatus(source, names)
    if type(source) ~= "table" then return nil end
    local copy = {}
    for index = 1, #names do
        local key = names[index]
        local value = ordinaryTraceValue(source[key])
        if value ~= nil then copy[key] = value end
    end
    return copy
end

local function ownedTraceStatus(getter)
    local ok, result = pcall(getter)
    if ok and type(result) == "table" then return result end
    return nil
end

-- P0611: event-time ordinary group facts; never inspect a native party frame.
local function ordinaryGroupFact(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if not ok then return nil end
    value = ordinaryTraceValue(value)
    if type(value) == "boolean" then return value end
end

local function groupIncidentFacts()
    local category = ordinaryTraceValue(LE_PARTY_CATEGORY_INSTANCE)
    local instanceGroup
    if type(category) == "number" then instanceGroup = ordinaryGroupFact(IsInGroup, category) end
    local policy = ownedTraceStatus(function()
        return Logres:GetModule("ImmersionController"):GetRecoveryStatus()
    end)
    return {grouped = ordinaryGroupFact(IsInGroup), raid = ordinaryGroupFact(IsInRaid),
        instanceGroup = instanceGroup, lockdown = ordinaryGroupFact(InCombatLockdown),
        stockSuppressionDesired = policy and ordinaryTraceValue(policy.partyFrameSuppressionDesired)}
end

function Logres:CaptureBugIncident()
    local journal = ensureIncidentJournal()
    local alreadyPending = journal.pendingScreenshot ~= nil
    local id = journal.sequence + 1
    local incident = {
        id = id, session = journal.session,
        time = type(time) == "function" and time() or 0,
        version = self.VERSION,
        screenshot = alreadyPending and "previous-request-pending"
            or (type(Screenshot) == "function" and "requested" or "unavailable"),
        context = {}, snapshot = {},
    }
    local first = math.max(1, #journal.events - JOURNAL_CONTEXT + 1)
    for index = first, #journal.events do
        incident.context[#incident.context + 1] = journal.events[index]
    end
    -- Reserve a correlated marker before any snapshot getter runs. The
    -- journal context above intentionally contains only pre-click events.
    self:TraceEvent("incident", "capture-enter", {incident = id})
    local snapshotOK = pcall(function()
    incident.snapshot.groupContext = groupIncidentFacts()
    incident.snapshot.state = pickTraceStatus(ownedTraceStatus(function()
        return self:GetState()
    end), {"revision", "context", "combat", "pvpFlagged", "inInstance",
        "instanceType", "mounted", "resting", "onTaxi", "interacting",
        "interactionType", "changedBy"})
    -- P0492 L-055: read existing addon-owned policy/hover counters and
    -- ordinary OOC alphas. No root mutation, native UI or mouse-focus read.
    incident.snapshot.actionContext = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("ActionContext"):GetDebugStatus()
    end), {"moduleEnabled", "policyName", "primaryAlpha", "secondaryAlpha",
        "utilityAlpha", "bar4Alpha", "bar5Alpha", "petAlpha",
        "ownedPrimaryActualAlpha", "ownedSecondaryActualAlpha",
        "ownedUtilityActualAlpha", "ownedBar4ActualAlpha",
        "ownedBar5ActualAlpha", "ownedPetActualAlpha",
        "hoveredPrimary", "hoveredSecondary", "hoveredUtility",
        "hoveredBar4", "hoveredBar5", "hoveredPet",
        "hoverEnterCount", "hoverLeaveCount", "secureDriverReady",
        "secureFeedbackRefs", "secureDriverLastResult", "protectedRootSkips",
        "postCombatReconciles", "postCombatHoverRepairs",
        "postCombatHoverUnknown", "postCombatLastResult",
        "combatEnteredEvents", "combatLeftEvents", "combatEventLastPolicy",
        "secureRootDriverCount", "secureRootDriverLastResult", "secureRootAckCount",
        "combatEventLastDriver", "controllerActionNative", "controllerKeyboardYielded",
        "controllerActionPending", "controllerActionReason", "controllerCapability", "controllerStartupReason",
        "controllerStartupReconciles", "controllerStartupPending", "controllerStartupCallbacks", "controllerStartupPageOwner", "controllerPaletteReason",
        "controllerPaletteCaptured", "controllerPaletteLeased", "controllerResourceReason",
        "controllerLegendReason", "controllerLegendLeased"})
    incident.snapshot.mainActionReplacement = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("MainActionReplacement"):GetDebugStatus()
    end), {"sessionArmed","appliedEnabled","pending","editActive","admissionReason","admissionBonus","lastError","activations","restorations"})
    incident.snapshot.controllerScale = pickTraceStatus(ownedTraceStatus(function()
        return self.Layout.GetControllerScaleStatus()
    end), {"factor","scaled","refused","reason","auraTileSize","auraScaleReason"})
    incident.snapshot.activeQuest = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("ActiveQuest"):GetDebugStatus()
    end), {"presentationShown", "lastQuestID", "previewMode",
        "cycleButtonReady", "cycleCandidateCount", "cycleAttempts",
        "cycleZeroRowsSkipped", "lastCycleListReason",
        "lastCycleResult", "lastCycleQuestID"})
    incident.snapshot.preferences = pickTraceStatus(ownedTraceStatus(function()
        return self:GetPreferences()
    end), {"revision", "immersionEnabled", "activeQuestEnabled",
        "screenSpaceEnemyFrameEnabled"})
    incident.snapshot.enemyDisplay = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("HUD"):GetDebugStatus()
    end), {"enemyPreviewReady", "enemyPreviewVisible",
        "enemyPreviewTargetScale", "enemyPreviewAggroScale",
        "enemyPreviewAggroAlpha", "enemyWorldAttachmentEnabled",
        "enemyFallbackPreserved", "screenSpaceEnemyFrameEnabled"})
    incident.snapshot.petRow = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("HUD"):GetPetRowIncidentStatus()
    end), {"petRowReason","petRowEvent","petRowRefreshes","petRowFailures","petUIEventRegistered","petRowShown","petRowSecure","petRowVisibilityMode","petRowDriverRefused","petRowWanted"})
    incident.snapshot.playerMenu = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("PlayerFrameReplacement"):GetMenuIncidentStatus()
    end), {"anchorReady","mouseOwned","applied","pending"})
    incident.snapshot.selectedPlayerMenu = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("TargetFrameReplacement"):GetPlayerMenuIncidentStatus()
    end), {"ready","eventsReady","requestedVisible","reason","applied","pending"})
    incident.snapshot.groupLeave = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("HUD"):GetGroupLeaveIncidentStatus()
    end), {"shown","reason","result","attempts"})
    incident.snapshot.groupAnchorProbe = pickTraceStatus(ownedTraceStatus(function()
        local probe=self:GetModule("WorldTargetProbe")
        probe:SampleGroupAnchors()
        return probe:GetGroupAnchorIncidentStatus()
    end), {"reason","members","visible","accessible","absent","unsafe","refused","unknown","added","addedAccessible"})
    incident.snapshot.gossip = pickTraceStatus(ownedTraceStatus(function()
        return self.NPCGossipPresentation.GetAudit()
    end), {"enabled", "pending", "active", "opens", "deferrals", "closes",
        "last", "kind", "nativeActions", "questActions", "questBlocked"})
    incident.snapshot.controllerHUDLive = pickTraceStatus(ownedTraceStatus(function()
        return self.ControllerHUDLive:GetAudit()
    end), {"armed","shown","compare","automaticAttempted","automaticSuppressed","automaticReason","page","layer","stanceLayer","stanceReason","stanceCovered","slots","populated","petCommands","petReason","petSlotClasses","petNativeOwners","petSlotEvidence","petRadialActive","petRadialReason","allyAlignmentReason","normalPresentationOwner","earlyCombatRetained","stockMouseLease","stockVisualRestored","stockCrossbarReason","stockCrossbarLeased","stockCrossbarPending","stockCrossbarRefused","shoulderReason","shoulderLeased","modifierReason","modifierLeased","combatCooldownTransfers","nativePetPreferred","petYielded","petYieldReason","glyphRequests","pressReason","pressHooks","pressDowns","pressUps","blockedAddon","blockedOperation","blockedStage","blockedWidget","reason","refreshes","failures"})
    incident.snapshot.controllerCombatAudit = pickTraceStatus(ownedTraceStatus(function()
        return self.ControllerCombatAudit:GetAudit()
    end), {"events","logresEvents","otherEvents","unknownEvents","blockedRegistered","forbiddenRegistered","scope",
        "event","addon","addonKind","operation","operationKind","lockdown","stage","hudArmed","hudShown","hudReason",
        "hudRefreshes","keyboardYielded","paletteLeased","legendLeased","rootDrivers","combatEntries","combatExits"})
    incident.snapshot.controllerPanelFocus = pickTraceStatus(ownedTraceStatus(function()
        return self.ControllerPanelFocus:GetAudit()
    end), {"active","pending","owner","selected","reason","moves","confirms","backs","failures","blocked",
        "lastCommand","lastTarget","advances","cursorReason","cursorLeased","inspectionIssued"})
    incident.snapshot.parking = pickTraceStatus(ownedTraceStatus(function()
        return self.NPCGossipStockParking.GetAudit()
    end), {"enabled", "parked", "pending", "attempts", "parks", "restores",
        "deferrals", "failures", "last"})
    -- All Logres modules expose lifecycle state; no native frame introspection.
    incident.snapshot.modules = {}
    local moduleRows = ownedTraceStatus(function()
        return self:GetModuleSnapshot()
    end)
    if moduleRows then
        for index = 1, #moduleRows do
            incident.snapshot.modules[index] = pickTraceStatus(moduleRows[index],
                {"name", "initialized", "enabled", "autoEnable", "cleanupCount"})
        end
    end
    incident.snapshot.offer = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestOfferActionProbe"):GetDebugStatus()
    end), {"offerOpen", "currentQuestID", "actionAttemptCount", "blockedCount",
        "successCount", "failureCount", "pendingKind", "pendingState",
        "lastActionKind", "lastActionState", "lastActionCallOK",
        "lastActionEvent", "lastActionQuestID", "lastBlockedReason"})
    incident.snapshot.suppression = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestOfferStockSuppression"):GetDebugStatus()
    end), {"requestedEnabled", "appliedEnabled", "pending", "snapshotReady",
        "visualOwned", "visualFrameCount", "applyCount", "restoreCount",
        "failureCount", "emergencyRestoreCount", "lastReason", "lastError"})
    -- Only addon-owned, already collected controller counters and reasons.
    incident.snapshot.trainer = pickTraceStatus(ownedTraceStatus(function()
        return self.NPCTrainerLiveTrial.GetAudit()
    end), {"shown", "displays", "deferrals", "last", "selectedServiceIndex", "selectedCostCopper",
        "walletCopper", "trainLabel", "trainEnabled", "confirmationPending"})
    incident.snapshot.merchant = pickTraceStatus(ownedTraceStatus(function()
        return self.NPCMerchantCatalogue.GetAudit()
    end), {"result", "visit", "live", "starts", "restores", "pending", "goodbye", "tabsStyled", "pagerStyled", "nativeOwner"})
    incident.snapshot.registrar = pickTraceStatus(ownedTraceStatus(function()
        return self.NPCMerchantCatalogue.GuildGetAudit()
    end), {"result", "live", "visits", "closes", "deferrals", "actions", "rejected", "nativeOwner", "nativeControls"})
    incident.snapshot.flight = pickTraceStatus(ownedTraceStatus(function()
        return self.NPCFlightWindow.GetAudit()
    end), {"result", "live", "opens", "restores", "pending", "scaleMatched", "lastNodeState", "lastFareCopper",
        "hostGate", "hostChildren", "hostChild", "hostInventoryStatus", "hostResult", "centered", "routeRequests", "routes"})
    local flightChildren = ownedTraceStatus(function()
        return self.NPCFlightWindow.GetHostChildAudit()
    end)
    if incident.snapshot.flight and flightChildren then
        local copy = {}
        for index = 1, math.min(#flightChildren, 32) do
            copy[index] = pickTraceStatus(flightChildren[index],
                {"index", "role", "name", "kind", "input", "click", "motion", "children"})
        end
        incident.snapshot.flight.children = copy
    end
    incident.snapshot.professionPurchase = pickTraceStatus(ownedTraceStatus(function()
        return self.NPCTrainerProfessionPurchaseTrial.GetAudit()
    end), {"attempts", "requests", "deferrals", "failures", "last"})
    incident.snapshot.questCompletion = pickTraceStatus(ownedTraceStatus(function()
        local status = self:GetModule("QuestDialogue"):GetDebugStatus()
        return status.completionControl
    end), {"applied", "shown", "lastReason", "lastResult",
        "applyCount", "restoreCount", "blockedCount",
        "clickCount", "claimCalls", "choiceCount", "selectedChoiceIndex"})

    -- P0388: Logres-owned native objective information gate, no Blizzard frame read.
    incident.snapshot.objectiveInfo = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestObjectiveProgress"):GetDebugStatus()
    end), {"nativeObjectiveGateInstalled", "nativeObjectiveSuppressed",
        "lastNativeObjectiveDecision", "currentQuestID", "pulseShown",
        "lastPresentationReason"})
    incident.snapshot.playerHarmful = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("StatusAuras"):GetDebugStatus()
    end), {"playerShown", "playerVisible", "playerReason", "nativeActive",
        "nativeActivationReason", "stockPlayerHarmful", "stockPlayerPlacementReason",
        "stockPlacementRecoveries", "stockPlacementLastEvent", "stockRestrictionRegistered",
        "stockStyleReason", "stockStyleCount", "stockStylePending", "controllerStockScaleReason",
        "nativeScreenTargetEnabled", "nativeScreenTargetPending", "targetShown", "targetHelpfulShown", "targetHarmfulShown"})
    incident.snapshot.playerHelpful = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("PlayerHelpfulAuras"):GetDebugStatus()
    end), {"rootShown", "visibleCount", "lastPresentationReason", "secretSkipCount",
        "coverageReady", "lastRefreshReason", "restrictionRegistered",
        "restrictionRecoveryCount", "restrictionReconcileCount",
        "restrictionReconcileFailures", "restrictionRecoveryLastReason",
        "restrictionRecoveryLastCoverage", "nativeHelpfulActive",
        "nativeHelpfulLastResult", "nativeHelpfulAttempts"})
    -- P0495: addon-owned secure BUFFS fallback state, no native readback.
    incident.snapshot.buffCombatFallback = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("NativeSurfaceReplacement"):GetDebugStatus()
    end), {"buffCombatFallbackArmed", "buffCombatFallbackArmCount",
        "buffCombatFallbackDisarmCount", "buffCombatFallbackFailures",
        "buffCombatFallbackLastResult"})
    -- P0379: snapshot Logres-owned button input chain and geometry only.
    incident.snapshot.completionInput = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestDialogue"):GetDebugStatus().completionInput
    end), {"enterCount", "leaveCount", "downCount", "upCount",
        "dispatchCount", "lastInput", "buttonShown", "buttonVisible",
        "buttonMouseEnabled", "buttonLeft", "buttonRight", "buttonTop",
        "buttonBottom", "buttonLevel", "actionRootShown",
        "actionRootMouseEnabled"})
    local inputReport = ownedTraceStatus(function()
        return self:GetModule("QuestDialogue"):GetDebugStatus().completionInput
    end)
    local mapFields = {"phase", "buttonLeft", "buttonRight", "buttonTop",
        "buttonBottom", "labelLeft", "labelRight", "labelTop", "labelBottom",
        "scale", "cursorPixelsX", "cursorPixelsY", "cursorX", "cursorY"}
    incident.snapshot.completionEnterMap = inputReport and
        pickTraceStatus(inputReport.enterMap, mapFields) or nil
    incident.snapshot.completionDownMap = inputReport and
        pickTraceStatus(inputReport.downMap, mapFields) or nil
    incident.snapshot.completionView = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestDialogue"):GetDebugStatus()
    end), {"completeEventCount", "completionShownCount",
        "completionSkippedCount", "completionActive", "lastCompletionReason"})
    incident.snapshot.questGreeting = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestDialogue"):GetDebugStatus()
    end), {"questGreetingRegistered", "greetingEventCount",
        "lastGreetingAvailable", "lastGreetingActive", "lastGreetingStatus",
        "lastGreetingPresentationReason", "greetingStockParked"})
    -- P0431: Report Bug also performs an explicit contextual world-target
    -- capture. The probe owns any temporary hidden addon-frame attachment;
    -- this journal stores only its sanitized, scalar diagnostics.
    -- P0440: event-time nameplate evidence survives target changes and the
    -- post-combat screenshot; only the probe's owned scalar latches are saved.
    incident.snapshot.overheadNames = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("ImmersionController"):GetDebugStatus()
    end), {"overheadNamesActive", "overheadNamesPending", "overheadNamesReason",
        "overheadNamesApplied", "overheadNamesSkipped", "overheadNamesFailures"})
    incident.snapshot.nativeAccess = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("NativeAccess"):GetDebugStatus()
    end), {"objectiveTrackerReason", "objectiveTrackerPending", "objectiveTrackerManualOpen",
        "objectiveTrackerSecureGateArmed", "liveMinimapRequested", "liveMinimapLease",
        "liveMinimapFallback", "liveMinimapReason", "liveMinimapZoomEvent", "liveMinimapClosePending",
        "liveMinimapCloseSource", "liveMinimapCloseRetained",
        "liveMinimapPrepared", "liveMinimapVisible", "liveMinimapCombatStock", "liveMinimapLocationDeferred", "liveMinimapVisibilityReason", "liveMinimapVisibilityChanges", "liveMinimapVisibilityFailures",
        "liveMinimapBagLayerLease", "liveMinimapBagLayerPending", "liveMinimapBagLayerReason", "liveMinimapBagLayerFailures",
        "controllerRadialTrialReason", "controllerRadialTrialArmed",
        "controllerRadialAutoEnabled", "controllerRadialAutoBlocked", "controllerRadialAutoSuccesses", "controllerRadialAutoCloses",
        "controllerRadialSameDispatchSuccesses",
        "controllerRadialRepeatActive", "controllerRadialRepeatSuccesses",
        "controllerChartBackActive", "controllerChartBackPending", "controllerChartBackReason", "controllerChartBackRequests", "controllerChartBackCloses", "controllerChartBackFailures",
        "controllerChartBackBagWaiting", "controllerChartBackBagReason", "controllerChartBackBagRestores",
        "liveMinimapWorldMapPriorityRegistered", "liveMinimapWorldMapPriorityOpen", "liveMinimapWorldMapResume", "liveMinimapWorldMapPriorityPending", "liveMinimapWorldMapPriorityReason", "liveMinimapWorldMapPriorityFailures",
        "liveMinimapForegroundCount", "liveMinimapForegroundPending", "liveMinimapForegroundReason", "liveMinimapForegroundFailures", "liveMinimapForegroundRefusals",
        "liveMinimapTrimLease", "liveMinimapTrimReason",
        "liveMinimapMaskReason", "liveMinimapMaskObserved", "liveMinimapMaskObserver", "liveMinimapMaskLease",
        "liveMinimapStockMaskPolicy", "liveMinimapStockPolicyReason", "liveMinimapFooterReason", "liveMinimapFooterCount", "liveMinimapModifierEvent", "liveMinimapMoveMode",
        "liveMinimapZoomParkCount", "liveMinimapLocationOwned", "liveMinimapShapePublished",
        "liveMinimapPaletteCount", "liveMinimapDirectReason", "liveMinimapDirectActive", "liveMinimapDirectDown", "liveMinimapDirectUp", "liveMinimapDirectDrags", "liveMinimapDirectClicks", "liveMinimapDirectFailures", "liveMinimapWaypointInputReady", "liveMinimapWaypointInputActive", "liveMinimapWaypointAttempts", "liveMinimapWaypointResult",
        "liveMinimapMoveDown", "liveMinimapMoveUp", "liveMinimapMoveStarts", "liveMinimapMoveStops", "liveMinimapMoveSaves", "liveMinimapMoveFailures",
        "liveMinimapLauncherReason", "liveMinimapLauncherCount", "liveMinimapZoneFontReason",
        "liveMinimapIndependentReason", "liveMinimapIndependentLease",
        "liveMinimapRenderedZoom", "liveMinimapRenderedSquare", "liveMinimapRenderedFit", "liveMinimapTerrainOverlay",
        "liveMinimapUtilityTracking", "liveMinimapUtilityCalendar", "liveMinimapUtilityMail",
        "liveMinimapRequestedAlpha", "liveMinimapCapturedAlpha",
        "liveMinimapFitScale", "controllerChartScale", "liveMinimapViewWidth", "liveMinimapViewHeight",
        "liveMinimapClusterWidth", "liveMinimapClusterHeight", "liveMinimapTerrainWidth", "liveMinimapTerrainHeight",
        "nativeShows", "showRefolds", "combatShowDeferrals", "lastNativeShow",
        "refoldFailures", "lastRefoldEvent"})
    incident.snapshot.nativeQuestBlobCapability=pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("NativeAccess"):ProbeQuestBlobCapability()
    end), {"status","enabled","locked","secure","readOnly","setterPresent"})
    incident.snapshot.nativeBlipTrial=pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("NativeAccess"):GetBlipTrialStatus()
    end), {"active","step","pending","requestedScale","restorePolicy","wheelPolicy","reason","clean","cleanWanted","cleanReason","cleanRecoveryPending","cleanRecoveryAttempts","cleanRecoveryResult","trackingReplacement","playerCueArt","playerCueHoverReady","playerCueHoverShows"})
    incident.snapshot.liveMinimapProgression=pickTraceStatus(ownedTraceStatus(function()
        local shell=self:GetModule("NativeAccess").liveMapShell
        return shell and shell:GetLiveProgressionStatus()
    end), {"shown","reason","eventCount","refreshes","level","earned","reserve","xpReason","restReason",
        "hearthState","hearthReason","hearthSpellID","hearthDuration","hearthExpiration"})
    incident.snapshot.craftJournal=pickTraceStatus(ownedTraceStatus(function()
        local shell=self:GetModule("NativeAccess").liveMapShell
        return shell and Logres.CraftJournal and Logres.CraftJournal.Status(Logres.CraftJournal,shell)
    end), {"running","open","reason","learned","unknownSlots","verifiedRoutes","uncertainRoutes","refreshes","eventCount","route1","route2","route3","route4","route5","route6"})
    incident.snapshot.questFocus=pickTraceStatus(ownedTraceStatus(function()
        return Logres.QuestFocus and Logres.QuestFocus:Status()
    end), {"active","enabled","eventsReady","progressEnabled","immersionEnabled","preferenceEnabled","mode","manualID","automaticID","localCount","acceptedCount","processed","points","pending","reason","mapID","turnInRows"})
    do
        local decisions=ownedTraceStatus(function() return Logres.QuestFocus:TurnInDecisions() end)
        if decisions then
            local entries={}
            for i=1,math.min(#decisions,256) do
                local value=ordinaryTraceValue(decisions[i])
                if type(value)=="string" then entries[#entries+1]=value end
            end
            incident.snapshot.questTurnInDecisions=entries
        end
    end
    incident.snapshot.questJournal=pickTraceStatus(ownedTraceStatus(function()
        local shell=self:GetModule("NativeAccess").liveMapShell
        return shell and Logres.QuestJournal and Logres.QuestJournal:Status(shell)
    end), {"running","open","reason","offset","visibleRows","preferredHeight","panelHeight","placement","scrollReady","rankingReady","localCount","acceptedCount","focused","mode"})
    incident.snapshot.questHover=pickTraceStatus(ownedTraceStatus(function()
        return Logres.QuestHover and Logres.QuestHover:Status()
    end), {"questID","reason","summarySource","summaryLines","progressLines","guaranteed","choices","reputation","rewardPartial","xpKnown","moneyKnown"})
    incident.snapshot.controller=pickTraceStatus(ownedTraceStatus(function()
        return Logres.ControllerFoundation:Status()
    end), {"reason","enabled","usingPad","connectedCount","nativeMode","coreContext","nativeAddon","consolePort","normalPage","primaryRouted","specialMode","transition","observationArmed","observationReason","previewOpen","previewReason","selected"})
    local chartFields={"shown","reason","generation","zoom","visibleTiles","poolSize","eventCount","dragStarts","dragStops","hearthReason",
        "mapID","artID","layer","layerWidth","layerHeight","tileWidth","tileHeight","mapWidth","mapHeight","playerX","playerY","radius",
        "xpReason","restReason","earned","reserve","level","hearthSampleTime",
        "lastMapEvent","lastRefreshTrigger","lastFailureTrigger","lastFailureReason","refreshAttempts","refreshReused","refreshRenders","refreshFailures","moving","controlLost"}
    for _,key in ipairs({"mapID","artID","layer","layerWidth","layerHeight","tileWidth","tileHeight","mapWidth","mapHeight","radius","playerX","playerY","visibleTiles","generation"}) do
        chartFields[#chartFields+1]="lastGood_"..key
    end
    for i=1,40 do
        chartFields[#chartFields+1]="hearthAura"..i
        chartFields[#chartFields+1]="hearthDuration"..i
        chartFields[#chartFields+1]="hearthExpires"..i
    end
    incident.snapshot.adventurersChart=pickTraceStatus(ownedTraceStatus(function()
        return self.AdventurersChart:GetDebugStatus()
    end),chartFields)
    -- Explicit Report Bug only; ordinary named button evidence, not policy.
    local auditOK,auditReason,auditCount,auditUnnamed,auditNames = pcall(function()
        return self:GetModule("NativeAccess"):CaptureLiveMapButtonAudit()
    end)
    if auditOK then
        local audit = pickTraceStatus({reason=auditReason,count=auditCount,
            unnamed=auditUnnamed},{"reason","count","unnamed"})
        audit.names={}
        if type(auditNames)=="table" then
            for i=1,math.min(#auditNames,32) do
                local name=ordinaryTraceValue(auditNames[i])
                if name then audit.names[#audit.names+1]=name end
            end
        end
        incident.snapshot.minimapButtonAudit=audit
    end
    incident.snapshot.nameplateLifecycle = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("WorldTargetProbe"):GetDebugStatus()
    end), {"lifecycleEventFrameReady", "lifecycleNameplateAddedRegistered",
        "lifecycleNameplateRemovedRegistered", "lifecycleUnitTargetRegistered",
        "lifecycleRawEvents", "lifecycleAcceptedEvents", "lifecycleRejectedEvents",
        "lifecycleSecretTokens", "lifecycleAddedEvents", "lifecycleRemovedEvents",
        "lifecycleUnitTargetEvents", "lifecycleTargetAnchorsSeen",
        "lifecycleSecondaryAnchorsSeen", "lifecycleCombatAnchorsSeen",
        "lifecycleOutOfCombatAnchorsSeen", "lifecycleSecondaryTargetingPlayer",
        "lifecycleCombatHostileTargetingPlayer", "lifecycleLastEvent",
        "lifecycleLastRole", "lifecycleLastReaction", "lifecycleLastAnchor",
        "lifecycleLastPlayerTargeting", "lifecycleLastResult",
        "lifecycleSecretResults", "lifecycleFailures",
        "secondaryThreatEvents", "secondaryThreatPrimaryEvents",
        "secondaryThreatQualifiedEvents", "secondaryThreatNonprimaryEvents",
        "secondaryThreatNoTableEvents", "secondaryThreatDisagreementEvents",
        "secondaryThreatSecretEvents", "secondaryThreatFailureEvents",
        "secondaryThreatUnknownEvents", "secondaryThreatLastEvent",
        "secondaryThreatLastResult",
        "secondaryThreatBasicOrdinaryEvents", "secondaryThreatBasicPrimaryEvents",
        "secondaryThreatBasicNonprimaryEvents", "secondaryThreatBasicSecretEvents",
        "secondaryThreatBasicMissingEvents", "secondaryThreatBasicFailureEvents",
        "secondaryThreatBasicEligibleEvents", "secondaryThreatBasicEligibleDetailSecretEvents",
        "secondaryThreatDetailOrdinaryEvents", "secondaryThreatDetailTankingEvents",
        "secondaryThreatDetailSecretEvents", "secondaryThreatDetailMissingEvents",
        "secondaryThreatDetailFailureEvents", "secondaryThreatLastBasic",
        "secondaryThreatLastDetail"
        })
    -- P0441: additive, addon-owned live world trial result. Native
    -- presentation and unit interaction are never inspected or changed.
    incident.snapshot.worldEnemyLive = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("HUD"):GetDebugStatus()
    end), {"worldEnemyLiveRequested", "worldEnemyLiveVisible",
        "worldEnemyLiveLastReason", "worldEnemyLiveAttachments",
        "worldEnemyAuraRendererStyle", "worldEnemyAuraRendererBinds", "worldEnemyAuraRendererReleases",
        "worldEnemyAuraRendererRefusals", "worldEnemyAuraRendererReason",
        "worldEnemyAuraLayoutReason", "worldEnemyAuraLayoutClaims",
        "worldEnemyAuraLayoutRestores", "worldEnemyAuraLayoutRefusals",
        "worldEnemyLiveCombatAttaches", "worldEnemyLiveFailures",
        "worldEnemyLiveDetaches", "worldEnemyLiveRemovalResult",
        "worldEnemyLiveObservedTokenResolutions", "worldEnemyLiveUnknownTokenQueries",
        "worldEnemyLiveIgnoredOtherRemovals",
        "worldEnemyLiveContinuityRefreshes", "worldEnemyLiveReanchors",
        "worldEnemyLiveLastContinuityEvent", "worldEnemyLiveLastDetachReason",
        "worldEnemyScreenHandoffs", "worldEnemyScreenFallbackRefreshes",
        "worldEnemyScreenFallbackVisible",
        "worldEnemyLiveAnchorSource", "worldEnemyLiveLayout",
        "worldEnemyLivePresentation", "worldEnemyNativeVisualOwner",
        "worldEnemyNativeTransfers", "worldEnemyNativeRestoreCount",
        "worldEnemyNativeRestoreFailures", "worldEnemyNativeLastResult",
        "worldEnemyCastCueOwner", "worldEnemyNativeCastEligible",
        "worldEnemyNativeCastDimmed",
        "worldEnemyNativeAuraOwner", "worldEnemyNativeAuraLastResult",
        "worldEnemyNativeAuraTransfers", "worldEnemyNativeAuraRestores",
        "worldEnemySecondaryEnabled", "enemyFallbackPreserved",
        "worldEnemySecondaryTrialArmed", "worldEnemySecondaryTrialVisible",
        "worldEnemySecondaryTrialActive", "worldEnemySecondaryTrialPending",
        "worldEnemySecondaryTrialPoolCapacity", "worldEnemySecondaryTrialStableUpdates",
        "worldEnemySecondaryTrialInconclusiveHolds",
        "worldEnemySecondaryTrialInconclusiveWithdrawals",
        "worldEnemySecondaryTrialTokenReuse", "worldEnemySecondaryTrialIdentityDeferrals",
        "worldEnemySecondaryTrialPoolExhaustions", "worldEnemySecondaryTrialDemotionChecks",
        "worldEnemySecondaryTrialEligibleEvents", "worldEnemySecondaryTrialAttachments",
        "worldEnemySecondaryTrialDetaches", "worldEnemySecondaryTrialFailures",
        "worldEnemySecondaryTrialRestores", "worldEnemySecondaryTrialRestoreFailures",
        "worldEnemySecondaryTrialLastResult",
        "worldEnemySecondaryTrialLastDetachReason",
        "worldEnemySecondaryTrialIgnoredUnrelatedEvents"})
    -- P0448: source-vs-render evidence from Logres-owned aura state only.
    incident.snapshot.worldEnemyAuras = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("StatusAuras"):GetDebugStatus()
    end), {"worldEnemySourceAttachScans", "worldEnemySourceAttachFailures",
        "worldEnemySourceLastReason", "worldEnemySourceLastHarmful",
        "worldEnemySourceLastHelpful", "worldEnemySourceLastSecrets",
        "worldEnemySourceLastFailures", "worldEnemyLiveRenderAttempts",
        "worldEnemyLiveFailures", "worldEnemyLiveRenderLastResult",
        "worldEnemyLiveHarmfulSlots", "worldEnemyLiveHelpfulSlots",
        "worldEnemyLiveHarmfulShown", "worldEnemyLiveHelpfulShown",
        "worldEnemyNativeReady", "worldEnemyNativeReason",
        "worldEnemyNativeVisibilityProof", "worldEnemyScreenAuraOwned",
        "worldEnemyScreenAuraReason", "worldEnemyScreenAuraHandoffs",
        "worldEnemyScreenAuraRestores", "worldEnemyScreenAuraFailures"})
    incident.snapshot.worldTargetTrial = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("HUD"):GetDebugStatus()
    end), {"worldTrialRequested", "worldTrialVisible", "worldTrialLastReason",
        "worldTrialAttachCount", "worldTrialFailures", "worldTrialCombatHidden",
        "enemyFallbackPreserved", "enemyWorldAttachmentEnabled"})
    incident.snapshot.worldTarget = pickTraceStatus(ownedTraceStatus(function()
        local probe = self:GetModule("WorldTargetProbe")
        probe:CaptureManual()
        return probe:GetDebugStatus()
    end), {"moduleEnabled", "eventFrameReady", "proxyReady", "lastReason",
        "nameplateAPIAvailable", "behindCameraAPIAvailable",
        "targetChangedEvents", "nameplateAddedEvents",
        "nameplateRemovedEvents", "behindCameraChangedEvents",
        "anchorPresent", "behindCamera", "attachmentState", "worldCandidate",
        "fallback", "reactionCategory", "canAttack", "isFriend", "isTrivial",
        "liveEnemyLastEligibility", "liveEnemyCombatFallbacks",
        "secretSkipCount", "failureCount",
        "combatEventSamples", "outOfCombatEventSamples",
        "combatStateUnknownSamples", "targetAnchorEverSeenInCombat",
        "targetAnchorEverSeenOutOfCombat", "worldCandidateEverSeenOutOfCombat",
        "lastCombatEvent", "lastCombatPositiveEvent", "lastCombatAnchorPresent",
        "lastCombatFallback", "lastCombatAttachmentState",
        "lastOutOfCombatEvent"})
    -- P0476: only addon-owned compass candidate/centering state is sampled.
    incident.snapshot.compassNearNPC = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("Compass"):GetDebugStatus()
    end), {"npcArrivalLockActive", "npcArrivalLockSource", "npcArrivalLockTransition",
        "npcArrivalLockNPCID", "npcArrivalLockMapDistanceYards", "npcArrivalLockRendered", "serviceNearCenteredCandidates", "serviceNearUnverifiedHidden",
        "providerNearUnverifiedHidden", "serviceNearMapOnlyCandidates",
        "serviceNearMapOnlyShown", "providerNearMapOnlyCandidates",
        "serviceNearMapFallbackShown", "serviceNearBearingHeld", "dbServiceCandidateCount",
        "serviceNearProofSoftInteract", "serviceNearProofNameplate",
        "serviceNearProofOther", "nameplateEventRegistered",
        "dbServiceCandidateShown", "poiCollisionHiddenCount",
        "dbNearbyCount", "dbHistoricalQuestExcluded", "dbNativeOfferCount",
        "dbConfirmedQuestCandidates", "dbEligibilityQuestCandidates", "dbDualRoleServiceSuppressed",
        "npcArrivalRotationRecovered", "availableQuestPoiShown", "questDestinationCandidates",
        "questDestinationShown", "questTurnInFallbackCandidates", "focusedQuestID",
        "focusedMarkerKind", "focusedMarkerDistanceYards"})
    -- Corpse direction is an addon-owned derived map sample, never a read of
    -- native map-pin presentation or a replacement for Blizzard corpse access.
    incident.snapshot.compassCorpse = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("Compass"):GetDebugStatus()
    end), {"corpseAPIAvailable", "corpseEventRegistered", "corpseSourcePresent",
        "corpseMarkerShown", "corpseBearingDegrees", "corpseRelativeDegrees",
        "corpseMapID", "corpseDistanceYards", "corpseEdgeCued",
        "corpseSampleCount", "corpseSecretDeferrals", "lastCorpseReason"})
    -- Read only existing Logres-owned source snapshots. These distinguish a
    -- missing native current offer from a provider index/collision gap.
    incident.snapshot.questCompassSources = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("NavigationSourceProbe"):GetDebugStatus()
    end), {"availableQuestAPIAvailable", "availableQuestReason", "availableQuestScanned",
        "availableQuestNearby", "questMapStatus", "questMapScanned", "questMapNearby",
        "nativeForceStatus", "nativeTaskStatus", "nativeHubStatus", "nativeOfferNearby",
        "questLineRequestStatus", "questLineRequestAttemptCount", "currentMapID"})
    -- Last explicit sample; never resample or present it as current on Report Bug.
    incident.snapshot.minimapProjection = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("NavigationSourceProbe").minimapProjectionSample
    end), {"sample","sampleTime","build","reason","alignment","floorEvidence","mapID","minimapMapID","mapType","parentMapID",
        "playerX","playerY","mapWidth","mapHeight","radius","zoom","requestedZoom","rotating","facing",
        "terrainWidth","terrainHeight","shape","worldToken","instanceID","eastNorth","eastWest",
        "southNorth","southWest","playerResidual","geographyStatus","geographyRows",
        "geographyCachedEligible","geographyUnknown",
        "minimapMapStatus","mapIdentityEvidence","densityStatus","densityNativeRows","densityAcceptedRows","densityProviderRows","densityChecks","densityLimited","densityVetoed","densityWithheld","densityFailures",
        "densityMapStatus","densityLineStatus","densityCells","densityCenterAlpha","densityCompletenessReason","densityLocalHistoryIncomplete",
        "objectIndexStatus","objectIndexedRows","objectIndexWithheld","objectQualifiedRows","objectModelStatus","objectChecked","objectLimited","objectDeferred","objectWithheld","objectFailures","nearestObjectID","nearestObjectQuestID","nearestObjectReason"})
    local liveMinimapStatus = ownedTraceStatus(function()
        return Logres.LiveMinimapQuests:GetDebugStatus()
    end)
    incident.snapshot.liveMinimapQuests = pickTraceStatus(liveMinimapStatus, {"running","reason","combatPresentation","markerInputEnabled","mapID","instanceID","surfaceScope","projectionReason","projectionMapID","projectionMapType","projectionInstanceID","indoorTrialWanted","indoorTrialActive","indoorTrialCueShown","zoom","radius","densityReason","densitySource","acceptedSource","markerReady","questieState","markerReason","layerPolicy","overlayStrata","overlayLevel","overlayShown","markerStrata","markerLevel","cells","tiles","peakAlpha","regions","croppedRegions","peakPinAlpha","densityGain","compositeAlphaBound","renderPolicy","markerClickReady","peakDensity","fieldGrid","fieldMeshGrid","fieldMotionInterval","fieldRebuilds","fieldTranslations","fieldTileWrites","fieldPool","fieldFailures","perimeterReady","perimeterSegments","perimeterFailures","perimeterPool",
        "densityNativeRows","densityProviderRows","densityChecks","densityTotalChecks","densityPasses","densityPending","densityBatchReason","densityBudgetSubset","densityLimited","densityVetoed","densityWithheld","densityFailures","densityLineStatus","fieldReady","playerX","playerY",
        "objectIndexStatus","objectIndexedRows","objectIndexWithheld","objectQualifiedRows","objectModelStatus","objectChecked","objectLimited","objectDeferred","objectWithheld","objectFailures","nearestObjectID","nearestObjectQuestID","nearestObjectReason",
        "densityCompletenessReason","densityLocalHistoryIncomplete",
        "acceptedRows","turnInAdded","markers","overlapGroups","connectorReady","offsetMarkers","territoryReady","territorySource","territoryChecked","territoryWithheld","territoryRegions","territoryPoints","territoryLastWithheld","territoryStrokes","territoryHoverReady","territoryHoverCount","territoryHoverShows","territoryRenderReason","territoryLogStatus","territoryProjected","territoryProjectionRejected","territoryOffscreen","territoryVisibleSupports","focusHaloReady","queryCount","renderCount","queryFailures","focusAttempts","focusQuestID","focusResult","detailReady","detailCount","detailLiveCount","detailServiceCount","detailEdgeCount","detailReason","detailServiceReason","detailMailboxCount","detailMailboxOffsetCount","detailArtCount","detailArtFallbackCount","detailCorpseShown","detailCorpseArt","detailCorpseDistance","detailCorpseEdge","detailWaypointShown","detailWaypointArt","detailWaypointEdge","detailWaypointEdgeConflict","detailServiceCollisionOffsetCount","detailServiceCollisionOmittedCount","detailHoverReadyCount","detailHoverShows"})
    -- P0560: the existing scalar gate permits at most 72 characters.
    -- Preserve one bounded ordinary decision per quest, not a concatenated string.
    local territoryDecisions=liveMinimapStatus and liveMinimapStatus.territoryDecisions
    if type(territoryDecisions)=="table" then
        local entries={}
        for i=1,math.min(#territoryDecisions,32) do
            local value=ordinaryTraceValue(territoryDecisions[i])
            if type(value)=="string" then entries[#entries+1]=value end
        end
        incident.snapshot.liveMinimapTerritoryDecisions=entries
    end
    incident.snapshot.questCompassDB = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestieDBNearby"):GetDebugStatus()
    end), {"state", "map", "area", "zoneNPCs", "questNPCs", "spawns",
        "nearby", "truncated", "questIDTruncated", "serviceNearby", "serviceStatus",
        "geographyExpandedNPCs", "geographyHistoryTruncated", "geographyHistoryUnlocated",
        "objectIndexStatus", "objectIndexedRows", "objectIndexWithheld", "objectScanned", "objectIDCount",
        "radius", "questCategoryFiltered", "questRadiusExcluded", "serviceCategoryFiltered",
        "serviceRadiusExcluded", "serviceQuotaExcluded", "serviceQuestDuplicates",
        "serviceCached", "serviceTruncated", "serviceCrossZoneNPCs", "serviceCrossZoneSpawns",
        "eligibilityQualified", "eligibilityRejected", "eligibilityLimited",
        "eligibilityChecks", "eligibilityCache", "eligibilityLastReason",
        "eligibilityLastQuestID", "eligibilityLastNPCID", "eligibilityLastInvalidation",
        "eligibilityClosestRejectedNPCID", "eligibilityClosestRejectedQuestID",
        "eligibilityClosestRejectedReason", "eligibilityFirstQualifiedNPCID",
        "eligibilityFirstQualifiedQuestID", "lastTrigger", "requestedMap", "mappingEntries",
        "resolutionFailure", "providerHealth", "providerRegistered", "providerLoaded", "providerLoading",
        "providerEnabled", "providerLoadable", "providerInfoReason", "providerVersion", "providerFlavor",
        "providerMode", "providerLibrary", "providerNpc", "providerQuest", "providerContract",
        "providerContractReason", "providerContractVersion", "providerMinContract",
        "providerLoadAttempted", "providerLoadResult", "providerLoadReason", "providerWarning"})
    incident.snapshot.questPresentation = pickTraceStatus(ownedTraceStatus(function()
        return self:GetModule("QuestDialogue"):GetDebugStatus()
    end), {"rootShown", "presentationShown", "lastPresentationReason",
        "rootShowCount", "rootHideCount", "lastQuestID",
        "turninEventCount", "lastTurninQuestID",
        "questTurnedInRegistered", "nativeHandoffPending",
        "nativeHandoffHeldCount", "nativeHandoffRestoreCount",
        "progressBridgeHeldCount", "progressBridgeAdoptedCount",
        "progressBridgeRestoreCount", "progressBridgePending",
        "progressBridgeRebaseCount", "progressBridgeNewChildCount",
        "lastNativeHandoffReason", "lastNativeHandoffResult",
        "stockOfferSuppressionApplied", "lastStockOfferSuppressionResult",
        "progressActive", "progressOwned", "progressReadOnly", "lastProgressReason", "completionActive",
        "lastIncompleteItemReason", "lastIncompleteRecovery", "incompleteRecoveryPending", "incompleteRecoveryAttempts",
        "completionFallbackActive"})
    end)
    incident.snapshotStatus = snapshotOK and "assembled" or "partial-error"
    journal.incidents[#journal.incidents + 1] = incident
    if #journal.incidents > JOURNAL_INCIDENTS then table.remove(journal.incidents, 1) end
    self:TraceEvent("incident", "snapshot-result", {incident = id, result = incident.snapshotStatus})
    -- Record the marker even if a prior screenshot is still in flight.
    -- A second click must not steal the pending screenshot's correlation ID.
    if alreadyPending then
        self:TraceEvent("incident", "screenshot-deferred", {incident = id,
            result = "previous-request-pending"})
        return false, "screenshot-pending"
    end
    journal.pendingScreenshot = incident.id
    self:TraceEvent("incident", "button", {incident = id, result = incident.screenshot})
    -- Screenshot is a native client operation; Lua cannot read the image or
    -- choose its filename. Record BEFORE the possibly blocking API call.
    if type(Screenshot) ~= "function" then
        journal.pendingScreenshot = nil
        self:TraceEvent("incident", "screenshot-unavailable", {incident = id})
        return false, "screenshot-unavailable"
    end
    local ok = pcall(Screenshot)
    if not ok then
        incident.screenshot = "call-failed"
        journal.pendingScreenshot = nil
        self:TraceEvent("incident", "screenshot-call-failed", {incident = id})
        return false, "screenshot-call-failed"
    end
    return true, "screenshot-requested"
end

Logres:RegisterEvent("SCREENSHOT_SUCCEEDED", function()
    local journal = ensureIncidentJournal()
    local id = journal.pendingScreenshot
    if id == nil then return end
    journal.pendingScreenshot = nil
    for index = #journal.incidents, 1, -1 do
        if journal.incidents[index].id == id then
            journal.incidents[index].screenshot = "succeeded"
            break
        end
    end
    Logres:TraceEvent("incident", "screenshot-succeeded", {incident = id})
end)
Logres:RegisterEvent("SCREENSHOT_FAILED", function()
    local journal = ensureIncidentJournal()
    local id = journal.pendingScreenshot
    if id == nil then return end
    journal.pendingScreenshot = nil
    for index = #journal.incidents, 1, -1 do
        if journal.incidents[index].id == id then
            journal.incidents[index].screenshot = "failed"
            break
        end
    end
    Logres:TraceEvent("incident", "screenshot-failed", {incident = id})
end)
-- These are event notifications, not inferred native visibility or death cause.
for _, event in ipairs({"GROUP_ROSTER_UPDATE", "PLAYER_ENTERING_WORLD",
    "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED"}) do
    Logres:RegisterEvent(event, function(observed)
        local facts = groupIncidentFacts()
        if observed == "GROUP_ROSTER_UPDATE" or facts.grouped == true then
            facts.reason = observed
            Logres:TraceEvent("group", "context-observed", facts)
        end
    end)
end
for _, event in ipairs({"PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST"}) do
    Logres:RegisterEvent(event, function(observed)
        local facts = groupIncidentFacts()
        facts.reason = observed
        Logres:TraceEvent("life", "transition-observed", facts)
    end)
end
Logres:RegisterEvent("PLAYER_LOGIN", function()
    local journal = ensureIncidentJournal()
    journal.session = journal.session + 1
    -- A screenshot pending across reload is unknown, never a presumed success.
    if journal.pendingScreenshot ~= nil then
        for index = #journal.incidents, 1, -1 do
            if journal.incidents[index].id == journal.pendingScreenshot then
                journal.incidents[index].screenshot = "unconfirmed-after-reload"
                break
            end
        end
    end
    journal.pendingScreenshot = nil
    Logres:TraceEvent("session", "login", {source = Logres.VERSION})
    Logres:SubscribeState(function(current, _, changes, reason)
        for field in pairs(changes) do
            -- Compact state deltas: no native secret-capable fields or unit data.
            Logres:TraceEvent("state", field, {reason = reason, result = current[field]})
        end
    end)
    Logres:SubscribePreferences(function(_, _, changes, reason)
        for field in pairs(changes) do
            Logres:TraceEvent("preference", field, {reason = reason})
        end
    end)
    Logres:SubscribeAmbientNPCPreferences(function(_, _, changes, reason)
        for field in pairs(changes) do
            Logres:TraceEvent("preference", field, {reason = reason})
        end
    end)
end)

local createH2PanelBox

-- P0621: opt-in radial dispatch observation and post-native-close chart trial.
-- Native handlers/pages/labels and binding teardown are never replaced.
-- Only the explicitly armed, exact center-west action may advance the trial.
local RadialTrial={}
Logres.ControllerRadialTrial=RadialTrial
local function mapOrdinary(value)
    if type(issecretvalue)~="function" then return false end
    local ok,secret=pcall(issecretvalue,value)
    return ok and secret==false
end
local function mapFrameSafe(frame)
    local ok,safe=pcall(function()
        if not mapOrdinary(frame) or frame==nil then return false end
        local forbidden,protected=frame:IsForbidden(),frame:IsProtected()
        return mapOrdinary(forbidden) and mapOrdinary(protected) and forbidden==false and protected==false
    end)
    return ok and safe==true
end
local RADIAL_TRIAL_EVENTS={"Gamepad.ShowMainMenu","WorldMapOnShow","Gamepad.HideMainMenu","WorldMapOnHide"}
local BAG_BACK_EVENTS={"ContainerFrame.OpenBag","ContainerFrame.CloseBag"}
local function radialField(owner,key)
    if not mapOrdinary(owner) or owner==nil then return nil end
    local ok,value=pcall(function() return owner[key] end)
    if ok and mapOrdinary(value) then return value end
end
local function radialRead(fn,...)
    if not mapOrdinary(fn) or type(fn)~="function" then return nil end
    local ok,value=pcall(fn,...)
    if ok and mapOrdinary(value) then return value end
end
local function radialCall(object,method)
    return radialRead(radialField(object,method),object)
end
local function radialContext(owner)
    if not owner or not owner:IsEnabled() or Logres:GetPreference("immersionEnabled")~=true
        or radialRead(InCombatLockdown)~=false
        or radialRead(radialField(InputUtil,"IsGamepadUIEnabled"))~=true then return false end
    local ok,v,b,_,i=pcall(GetBuildInfo)
    return ok and mapOrdinary(v) and v=="1.60.1" and mapOrdinary(b) and (b=="71346" or b=="71427" or b=="71542")
        and mapOrdinary(i) and i==16001
end
function RadialTrial:IsChartFocusContext(native)
    return radialContext(native)
end
function RadialTrial:IsChartBackContext(trial)
    return self.controllerRadialTrial==trial and radialContext(trial.native)
end
local function radialOwners()
    local root=GamepadRadial
    if not mapFrameSafe(root) or radialCall(root,"GetParent")~=UIParent then return nil end
    local segment=radialField(root,"Segment5")
    if not mapFrameSafe(segment) or radialCall(segment,"GetParent")~=root
        or radialCall(segment,"GetID")~=5 or type(radialField(segment,"Trigger"))~="function" then return nil end
    return root,segment
end
local function radialMapHandler(root,segment)
    if radialField(root,"currentMainMenuPageIndex")~=2 then return false end
    local page=radialField(root,"currentPage")
    local center=radialField(radialField(root,"mainMenuPages"),2)
    local handler=radialField(segment,"handler")
    local button=QuestLogMicroButton
    return page~=nil and page==center and radialField(radialField(center,"buttons"),5)=="map"
        and mapOrdinary(button) and button~=nil and radialField(handler,"button")==button
end
-- P0623: log only owned repeat-trial transitions; diagnostic failure must
-- never affect native access or the route's safety gates.
local function repeatTrace(trial,action,reason)
    if trial.repeatDirect and type(Logres.TraceEvent)=="function" then
        pcall(Logres.TraceEvent,Logres,"controller-radial",action,{reason=reason,result=trial.completed})
    end
end
function RadialTrial:StopControllerRadialTrial(reason)
    local trial=self.controllerRadialTrial
    if not trial then return false end
    self.controllerRadialTrial=nil
    if trial.bagBackWait then self:TraceAutomaticBagBack("trial-ended") end
    trial.bagBackWait=nil;trial.chartBackRoot=nil;trial.dispatchTicket=nil
    if Logres.ControllerChartBack then pcall(Logres.ControllerChartBack.ReleaseFor,Logres.ControllerChartBack,trial.native,"radial-stopped") end
    self.controllerRadialTrialReason=reason
    -- P0625: an actual dispatch/setup/protected-action failure disables the
    -- automatic path for this session. Normal cancellation stays recoverable.
    if self.autoObserver and (reason=="ADDON_ACTION_BLOCKED" or reason=="ADDON_ACTION_FORBIDDEN"
        or (trial.automatic and not ({["sequence-refused"]=true,["non-map-segment"]=true,
            ["context-lost"]=true,["repeat-closed-prepared-chart-required"]=true,
            ["PLAYER_REGEN_DISABLED"]=true,["PLAYER_LOGOUT"]=true,["PLAYER_ENTERING_WORLD"]=true,
            ["INPUT_DEVICE_INTERFACE_TRANSITION"]=true,["GAME_PAD_DISCONNECTED"]=true,
            ["immersion-off"]=true,["superseded"]=true,["repeat-user-stopped"]=true,
            ["panel-module-disabled"]=true,["auto-user-stopped"]=true})[reason])) then
        self.autoBlocked=reason
    end
    if trial.events then pcall(trial.events.UnregisterAllEvents,trial.events) end
    if trial.unsubscribe then pcall(trial.unsubscribe) end
    if trial.registry then
        for _,event in ipairs(RADIAL_TRIAL_EVENTS) do
            pcall(trial.registry.UnregisterCallback,trial.registry,event,trial)
        end
        if trial.automatic then
            for _,event in ipairs(BAG_BACK_EVENTS) do
                pcall(trial.registry.UnregisterCallback,trial.registry,event,trial)
            end
        end
    end
    repeatTrace(trial,"disarmed",reason)
    if trial.emit then pcall(trial.emit,"Radial trial ended: "..reason) end
    return true
end
function RadialTrial:ObserveControllerRadialTrigger(segment)
    local trial=self.controllerRadialTrial
    if not trial or trial.stage~="map-open" then return end
    if not radialContext(trial.native) then self:StopControllerRadialTrial("context-lost");return end
    local root,west=radialOwners()
    if not mapOrdinary(segment) or not root or root~=trial.root or west~=trial.segment or segment~=west
        or not radialMapHandler(root,west) then self:StopControllerRadialTrial("non-map-segment");return end
    trial.stage="west-dispatched"
    self.controllerRadialTrialReason=trial.stage
    pcall(trial.emit,"Radial trial: center-west native map dispatch observed.")
end
-- P0622: source-qualified public registered-panel closure only, after native
-- radial dismissal has returned. Never call a native focus/binding method.
local function directMapOwner(trial)
    local frame=trial.map
    if not mapFrameSafe(frame) or not mapOrdinary(WorldMapFrame) or frame~=WorldMapFrame
        or radialCall(frame,"IsShown")~=true or radialCall(trial.root,"IsShown")~=false then return nil end
    local ok,manual=pcall(function() return frame.editModeManuallyShown end)
    if not ok or not mapOrdinary(manual) or (manual~=nil and manual~=false) then return nil end
    -- A registered, currently managed panel uses HideUIPanel's native secure
    -- delegate. Do not inspect layout attributes or the forbidden delegate.
    for _,area in ipairs({"left","center","right","doublewide","fullscreen"}) do
        if radialRead(GetUIPanel,area)==frame then return frame end
    end
end
-- P0626: only a coherent, visible prepared chart is eligible for the
-- automatic close intent. Manual trials retain their closed-chart contract.
local function automaticOpenChart(native)
    return native.liveMapRequested==true and native.liveMapVisible==true
        and not native.liveMapClosePending and not native.liveMapCombatStock
end
-- P0627: recovery belongs to the exact automatic chart handoff, not to
-- Blizzard's binding stack. A real bag close gets one deferred observation;
-- it can never acquire Back over an open bag or another native focus owner.
function RadialTrial:TraceAutomaticBagBack(reason)
    self.bagBackReason=reason
    if type(Logres.TraceEvent)=="function" then
        pcall(Logres.TraceEvent,Logres,"controller-chart-back","bag-recovery",{reason=reason,result=self.bagBackRestores or 0})
    end
end
function RadialTrial:AutomaticBagBackContext(trial)
    local native=trial.native
    return self.controllerRadialTrial==trial and trial.automatic==true
        and self.autoObserver~=nil and not self.autoSuspended and not self.autoBlocked
        and trial.chartBackRoot~=nil and native.liveMapShell~=nil
        and native.liveMapShell.root==trial.chartBackRoot
        and radialContext(native) and Logres:NativeControllerActionsReady()
        and native.worldMapPriorityRegistered and not native.worldMapPriorityOpen
        and not native.worldMapPriorityPending and not native.worldMapResume
        and native.liveMapPrepared and not native.liveMapPreparedInvalid
        and automaticOpenChart(native) and native:CanUsePreparedMap()
end
function RadialTrial:RememberAutomaticBagBack(trial,reason)
    if not self:AutomaticBagBackContext(trial) then return false end
    -- Replace the token on a genuine new open. An older deferred close
    -- cannot act on the newer bag session, even if the chart root is reused.
    trial.bagBackWait={root=trial.chartBackRoot}
    self:TraceAutomaticBagBack(reason)
    return true
end
function RadialTrial:CancelAutomaticBagBack(native,root)
    local trial=self.controllerRadialTrial
    if not trial or not trial.automatic or not trial.chartBackRoot
        or (native and trial.native~=native) or (root and trial.chartBackRoot~=root) then return end
    if trial.bagBackWait then self:TraceAutomaticBagBack("chart-ended") end
    trial.chartBackRoot=nil;trial.bagBackWait=nil
end
function RadialTrial:ObserveAutomaticBagEvent(trial,event)
    if self.controllerRadialTrial~=trial or not trial.automatic then return end
    if event=="ContainerFrame.OpenBag" then
        self:RememberAutomaticBagBack(trial,"bag-open-observed")
        return
    end
    local token=trial.bagBackWait
    if event~="ContainerFrame.CloseBag" or not token or token.queued then return end
    token.queued=true
    self:QueueControllerRadialTrial(trial,token)
end
function RadialTrial:CompleteAutomaticBagBack(trial,token)
    if self.controllerRadialTrial~=trial or trial.bagBackWait~=token then return end
    token.queued=false
    local open=radialRead(IsAnyBagOpen)
    if open==true then self:TraceAutomaticBagBack("bag-still-open");return end
    -- Consume this closure even on refusal; no retry timer or reassertion.
    trial.bagBackWait=nil
    if open~=false then self:TraceAutomaticBagBack("bag-state-unavailable");return end
    local root,segment=radialOwners()
    if not self:AutomaticBagBackContext(trial) or token.root~=trial.chartBackRoot
        or trial.stage~="armed" or root~=trial.root or segment~=trial.segment
        or radialCall(root,"IsShown")~=false then
        self:TraceAutomaticBagBack("bag-recovery-context-refused");return
    end
    -- Exact-build native focus manager processes CloseBag in an independent
    -- callback. Its registered focus count must be clear after dispatch.
    local manager=radialField(GamepadMode,"FrameControlsManager")
    if radialCall(manager,"GetShownFrameCount")~=0 then
        self:TraceAutomaticBagBack("bag-recovery-native-focus");return
    end
    local back=Logres.ControllerChartBack
    if not back or back.pending then self:TraceAutomaticBagBack("bag-recovery-back-unavailable");return end
    if back.lease then self:TraceAutomaticBagBack("bag-back-already-active");return end
    local ok,result=pcall(back.Arm,back,trial.native,trial)
    if self.controllerRadialTrial~=trial then return end
    if not ok or result~=true then self:TraceAutomaticBagBack("bag-recovery-arm-refused");return end
    self.bagBackRestores=(self.bagBackRestores or 0)+1
    self:TraceAutomaticBagBack("bag-back-restored")
end
function RadialTrial:CompleteControllerRadialTrial(trial)
    local native=trial.native
    if self.controllerRadialTrial~=trial then return end
    if not radialContext(native) or not native.worldMapPriorityRegistered or native.worldMapPriorityOpen
        or native.worldMapPriorityPending or native.worldMapResume
        or not native.liveMapPrepared or native.liveMapPreparedInvalid or not native:CanUsePreparedMap()
        or not Logres:NativeControllerActionsReady() then
        self:StopControllerRadialTrial("native-close-context-unverified");return
    end
    if trial.automatic and trial.closeIntent then
        -- The explicit close request was accepted while native priority owned
        -- the map. Never reopen, or infer closure from the native hide alone.
        if not trial.closeQueued or native.liveMapVisible~=false or native.liveMapRequested~=false
            or (Logres.ControllerChartBack and Logres.ControllerChartBack.pending) then
            self:StopControllerRadialTrial("chart-toggle-close-unconfirmed");return
        end
        self.controllerRadialAutoCloses=(self.controllerRadialAutoCloses or 0)+1
        trial.map=nil;trial.stage="armed";trial.closeIntent=nil;trial.closeQueued=nil
        self.controllerRadialTrialReason="direct-chart-toggle-closed"
        repeatTrace(trial,"handoff","direct-chart-toggle-closed")
        return
    end
    local ok,result=pcall(native.RequestLiveMinimap,native,true,"command")
    if self.controllerRadialTrial~=trial then return end
    if ok and mapOrdinary(result) and result==true and native.liveMapVisible==true then
        if trial.repeatDirect then
            trial.completed=trial.completed+1
            self.controllerRadialRepeatSuccesses=trial.completed
            if trial.automatic then self.controllerRadialAutoSuccesses=trial.completed end
            trial.map=nil
            trial.stage="armed"
            self.controllerRadialTrialReason="direct-chart-open-requested"
            repeatTrace(trial,"handoff","direct-chart-open-requested")
            if trial.automatic then
                trial.chartBackRoot=native.liveMapShell and native.liveMapShell.root
                trial.bagBackWait=nil
                if radialRead(IsAnyBagOpen)==true then self:RememberAutomaticBagBack(trial,"chart-open-with-bag") end
            end
            if Logres.ControllerChartBack then pcall(Logres.ControllerChartBack.Arm,Logres.ControllerChartBack,native,trial) end
            pcall(trial.emit,"Radial repeat trial: direct-chart-open-requested; close Logres before selecting again.")
        else
            self:StopControllerRadialTrial(trial.direct and "direct-chart-open-requested" or "chart-open-requested")
        end
    else self:StopControllerRadialTrial("chart-open-refused") end
end
function RadialTrial:RequestControllerRadialDirectClose(trial)
    if self.controllerRadialTrial~=trial or trial.stage~="direct-close-deferred" then return end
    local native=trial.native
    if not radialContext(native) or not Logres:NativeControllerActionsReady()
        or not native.worldMapPriorityRegistered or native.worldMapPriorityOpen~=true
        or native.worldMapPriorityPending or native.liveMapVisible or native.liveMapRequested
        or (trial.automatic and Logres.ControllerChartBack and Logres.ControllerChartBack.pending)
        or (trial.closeIntent and native.worldMapResume~=true)
        or (not trial.closeIntent and native.worldMapResume)
        or not native.liveMapPrepared or native.liveMapPreparedInvalid or not native:CanUsePreparedMap() then
        self:StopControllerRadialTrial("direct-close-context-unverified");return
    end
    local frame=directMapOwner(trial)
    if not frame or not mapOrdinary(HideUIPanel) or type(HideUIPanel)~="function" then
        self:StopControllerRadialTrial("direct-panel-owner-refused");return
    end
    if trial.automatic and trial.closeIntent then
        -- Only after exact west dispatch AND registered-panel verification.
        -- Native priority has already suspended the chart; clear its queued
        -- resume using the existing explicit request, not a raw state write.
        local ok,result=pcall(native.RequestLiveMinimap,native,false,"command")
        if self.controllerRadialTrial~=trial then return end
        if not ok or not mapOrdinary(result) or result~=true or native.worldMapResume~=false
            or not native.worldMapPriorityRegistered or native.worldMapPriorityPending or native.worldMapPriorityOpen~=true
            or (Logres.ControllerChartBack and Logres.ControllerChartBack.pending)
            or not native.liveMapPrepared or native.liveMapPreparedInvalid or not native:CanUsePreparedMap()
            or native.liveMapVisible~=false or native.liveMapRequested~=false
            or not radialContext(native) or not Logres:NativeControllerActionsReady()
            or directMapOwner(trial)~=frame then
            self:StopControllerRadialTrial("chart-toggle-close-refused");return
        end
        trial.closeQueued=true
    end
    trial.stage="direct-close-in-flight"
    self.controllerRadialTrialReason=trial.stage
    -- Standard public OOC panel API; the registered native delegate owns
    -- teardown. No raw Hide, native click simulation or protected methods.
    local ok,result=pcall(HideUIPanel,frame)
    if self.controllerRadialTrial~=trial then return end -- blocked/forbidden or context changed
    if not ok or not mapOrdinary(result) or result==false then
        self:StopControllerRadialTrial("direct-panel-close-failed");return
    end
    -- WorldMapOnHide runs BEFORE native ClearBindings. Require its matching
    -- callback AND synchronous return of the native close API before dispatch.
    if trial.stage~="direct-close-observed" or not mapOrdinary(WorldMapFrame) or frame~=WorldMapFrame or not mapFrameSafe(frame)
        or radialCall(frame,"IsShown")~=false or radialCall(trial.root,"IsShown")~=false then
        self:StopControllerRadialTrial("direct-panel-close-unconfirmed");return
    end
    pcall(trial.emit,"Radial direct trial: registered native panel close returned.")
    self:CompleteControllerRadialTrial(trial)
end
function RadialTrial:CompleteAutomaticRadialCancel(trial)
    local native=trial.native
    if self.controllerRadialTrial~=trial or trial.stage~="radial-cancel-deferred" then return end
    local root,segment=radialOwners()
    if not trial.automatic or not trial.closeIntent or self.autoSuspended or self.autoBlocked
        or root~=trial.root or segment~=trial.segment or radialCall(root,"IsShown")~=false
        or not radialContext(native) or not Logres:NativeControllerActionsReady()
        or not native.worldMapPriorityRegistered or native.worldMapPriorityOpen or native.worldMapPriorityPending
        or native.worldMapResume or not native.liveMapPrepared or native.liveMapPreparedInvalid
        or not automaticOpenChart(native) or not native:CanUsePreparedMap() then
        self:StopControllerRadialTrial("sequence-refused");return
    end
    -- The native radial has finished its own focus/binding teardown. Reuse
    -- Back's independent core-only/modal and combat checks; no forced lease.
    trial.stage="armed";trial.closeIntent=nil;trial.closeQueued=nil
    local back=Logres.ControllerChartBack
    if not back or back.pending or back.lease then self:StopControllerRadialTrial("sequence-refused");return end
    if radialRead(IsAnyBagOpen)==true and self:RememberAutomaticBagBack(trial,"radial-yielded-to-bag") then
        -- The known bag wedge is a recoverable native modal. Keep the
        -- automatic trial armed, with no Back lease, until its real close.
        self.controllerRadialTrialReason="radial-cancel-chart-retained-bag"
        repeatTrace(trial,"cancel","radial-cancel-chart-retained-bag")
        return
    end
    local ok,result=pcall(Logres.ControllerChartBack.Arm,Logres.ControllerChartBack,native,trial)
    if self.controllerRadialTrial~=trial then return end
    if not ok or result~=true then self:StopControllerRadialTrial("sequence-refused");return end
    trial.bagBackWait=nil
    self.controllerRadialTrialReason="radial-cancel-chart-retained"
    repeatTrace(trial,"cancel","radial-cancel-chart-retained")
end
function RadialTrial:QueueControllerRadialTrial(trial,bagToken)
    local consumed=false
    local function deferred()
        if consumed or self.controllerRadialTrial~=trial then return end
        consumed=true -- a retained callback cannot dispatch a later selection
        if bagToken then self:CompleteAutomaticBagBack(trial,bagToken);return end
        if trial.dispatchTicket~=deferred then return end
        trial.dispatchTicket=nil
        if trial.stage=="direct-close-deferred" then self:RequestControllerRadialDirectClose(trial)
        elseif trial.stage=="native-close-deferred" then self:CompleteControllerRadialTrial(trial)
        elseif trial.stage=="radial-cancel-deferred" then self:CompleteAutomaticRadialCancel(trial) end
    end
    if not bagToken then trial.dispatchTicket=deferred end
    local ok,result=pcall(function() return C_Timer.After(0,deferred) end)
    if not ok or not mapOrdinary(result) or result==false then self:StopControllerRadialTrial("deferred-dispatch-unavailable") end
end
-- P0633: the native recenter branch calls EndSelection AFTER radial Hide
-- returns, including its native focus restoration. A secure posthook here
-- can consume the already-qualified close ticket before the next paint.
-- Keep the original deferred path if the exact edge or readiness is absent.
function RadialTrial:ObserveRadialEndSelection(current)
    local trial=self.controllerRadialTrial
    if not trial or not trial.automatic or not trial.direct or trial.stage~="direct-close-deferred"
        or type(trial.dispatchTicket)~="function" or not self.autoObserver or self.autoSuspended or self.autoBlocked
        or not mapOrdinary(current) or current~=self.radialEndHookOwner or current~=trial.root then return end
    local root,segment=radialOwners()
    local native=trial.native
    -- Reuse the full existing mutation gates; do not consume the ticket if
    -- any native teardown state has not settled at the new source seam.
    if root~=trial.root or segment~=trial.segment or radialCall(root,"IsShown")~=false
        or not radialContext(native) or not Logres:NativeControllerActionsReady()
        or not native.worldMapPriorityRegistered or native.worldMapPriorityOpen~=true
        or native.worldMapPriorityPending or native.liveMapVisible or native.liveMapRequested
        or (Logres.ControllerChartBack and Logres.ControllerChartBack.pending)
        or (trial.closeIntent and native.worldMapResume~=true)
        or (not trial.closeIntent and native.worldMapResume)
        or not native.liveMapPrepared or native.liveMapPreparedInvalid or not native:CanUsePreparedMap()
        or not directMapOwner(trial) or not mapOrdinary(HideUIPanel) or type(HideUIPanel)~="function" then return end
    repeatTrace(trial,"selection","same-dispatch-close")
    trial.dispatchTicket() -- single-use; the queued fallback is now inert
    if self.controllerRadialTrial==trial and trial.stage=="armed" and trial.map==nil then
        self.sameDispatchSuccesses=(self.sameDispatchSuccesses or 0)+1
        repeatTrace(trial,"handoff","same-dispatch-complete")
    end
end
function RadialTrial:InstallRadialEndObservation(root)
    if self.radialEndHookOwner==root then return true end
    if self.radialEndHookAttempted then return false end
    local ok,v,b,_,i=pcall(GetBuildInfo)
    if not ok or not mapOrdinary(v) or v~="1.60.1" or not mapOrdinary(b) or (b~="71427" and b~="71542")
        or not mapOrdinary(i) or i~=16001 or type(radialField(root,"EndSelection"))~="function" then return false end
    self.radialEndHookAttempted=true
    local installed,result=pcall(hooksecurefunc,root,"EndSelection",function(current)
        local observed=pcall(self.ObserveRadialEndSelection,self,current)
        if not observed and self.controllerRadialTrial and self.controllerRadialTrial.automatic then
            self:StopControllerRadialTrial("radial-end-observer-error")
        end
    end)
    if not installed or not mapOrdinary(result) or result==false then return false end
    self.radialEndHookOwner=root
    return true
end
function RadialTrial:ObserveControllerRadialEvent(trial,event)
    if self.controllerRadialTrial~=trial then return end
    if not radialContext(trial.native) then self:StopControllerRadialTrial("context-lost");return end
    if event=="Gamepad.ShowMainMenu" and trial.stage=="armed" then
        if trial.repeatDirect then
            local native=trial.native
            local root,segment=radialOwners()
            if root~=trial.root or segment~=trial.segment or not Logres:NativeControllerActionsReady()
                or not native.worldMapPriorityRegistered or native.worldMapPriorityOpen or native.worldMapPriorityPending
                or (trial.automatic and Logres.ControllerChartBack and Logres.ControllerChartBack.pending)
                or native.worldMapResume or ((native.liveMapRequested or native.liveMapVisible)
                    and not (trial.automatic and automaticOpenChart(native))) or not native.liveMapPrepared
                or native.liveMapPreparedInvalid or not native:CanUsePreparedMap() then
                self:StopControllerRadialTrial("repeat-closed-prepared-chart-required");return
            end
            trial.closeIntent=trial.automatic and automaticOpenChart(native) or false
            trial.closeQueued=nil
            repeatTrace(trial,"selection",trial.closeIntent and "radial-close-intent" or "radial-open")
        end
        trial.stage="radial-open"
    elseif event=="WorldMapOnShow" and trial.stage=="radial-open" then
        if trial.direct then
            local frame=WorldMapFrame
            if not mapFrameSafe(frame) or radialCall(frame,"IsShown")~=true then
                self:StopControllerRadialTrial("direct-panel-owner-refused");return
            end
            trial.map=frame
        end
        trial.stage="map-open"
    elseif event=="Gamepad.HideMainMenu" and trial.stage=="west-dispatched" then
        if trial.direct then
            trial.stage="direct-close-deferred"
            pcall(trial.emit,"Radial direct trial: native radial dismissed; checking registered panel closure.")
            self:QueueControllerRadialTrial(trial)
        else
            trial.stage="awaiting-native-map-close"
            pcall(trial.emit,"Radial trial: native radial closed. Close the stock map normally with the controller.")
        end
    elseif event=="Gamepad.HideMainMenu" and trial.stage=="radial-open" and trial.automatic and trial.closeIntent then
        trial.stage="radial-cancel-deferred"
        self:QueueControllerRadialTrial(trial)
    elseif event=="WorldMapOnHide" and trial.stage=="direct-close-in-flight" and trial.direct then
        trial.stage="direct-close-observed"
    elseif event=="WorldMapOnHide" and trial.stage=="awaiting-native-map-close" then
        trial.stage="native-close-deferred"
        -- P0621 user-driven native closure: wait for synchronous teardown.
        self:QueueControllerRadialTrial(trial)
    else
        -- Includes other wedges, cancellation, preexisting/unrelated maps,
        -- reopened radial, duplicate edges and callbacks out of order.
        self:StopControllerRadialTrial("sequence-refused")
        return
    end
    if self.controllerRadialTrial==trial then self.controllerRadialTrialReason=trial.stage end
end
function RadialTrial:ArmControllerRadialTrial(native,emit,direct,repeatDirect,automatic)
    if type(emit)~="function" then return false,"report-unavailable" end
    self:StopControllerRadialTrial("superseded")
    automatic=automatic==true
    repeatDirect=direct==true and repeatDirect==true
    if repeatDirect and not automatic then self.controllerRadialRepeatSuccesses=0 end
    local function refuse(reason)
        self.controllerRadialTrialReason=reason
        pcall(emit,"Radial trial refused: "..reason)
        return false,reason
    end
    if not radialContext(native) or not Logres:NativeControllerActionsReady() then return refuse("native-context-unavailable") end
    if not native.worldMapPriorityRegistered or native.worldMapPriorityOpen or native.worldMapResume
        or ((native.liveMapRequested or native.liveMapVisible) and not (automatic and automaticOpenChart(native)))
        or not native.liveMapPrepared or native.liveMapPreparedInvalid or not native:CanUsePreparedMap() then return refuse("closed-prepared-chart-required") end
    local root,segment=radialOwners()
    if not root then return refuse("native-radial-owner-unavailable") end
    if direct==true and (not mapOrdinary(HideUIPanel) or type(HideUIPanel)~="function"
        or not mapOrdinary(GetUIPanel) or type(GetUIPanel)~="function"
        or radialCall(root,"IsShown")~=automatic) then return refuse("direct-panel-api-unavailable") end
    if automatic and (not self.autoObserver or self.autoSuspended or self.autoBlocked
        or not repeatDirect or native.worldMapPriorityPending
        or (Logres.ControllerChartBack and Logres.ControllerChartBack.pending)) then return refuse("auto-context-unavailable") end
    local registry=EventRegistry
    if type(radialField(registry,"RegisterCallback"))~="function"
        or type(radialField(registry,"UnregisterCallback"))~="function" then return refuse("native-events-unavailable") end
    if self.controllerRadialHookOwner and self.controllerRadialHookOwner~=segment then return refuse("native-radial-owner-changed") end
    if not self.controllerRadialHookOwner then
        if self.controllerRadialHookAttempted then return refuse("posthook-refused") end
        if type(hooksecurefunc)~="function" then return refuse("posthook-unavailable") end
        self.controllerRadialHookAttempted=true
        local ok,result=pcall(hooksecurefunc,segment,"Trigger",function(current)
            self:ObserveControllerRadialTrigger(current)
        end)
        if not ok or not mapOrdinary(result) or result==false then return refuse("posthook-refused") end
        -- Secure posthook cannot be removed; inert without a current trial.
        self.controllerRadialHookOwner=segment
    end
    -- Optional exact-build post-teardown observation; refusal leaves the
    -- already validated deferred route unchanged. No native handler writes.
    if automatic then self:InstallRadialEndObservation(root) end
    local trial={native=native,root=root,segment=segment,stage="armed",emit=emit,registry=registry,direct=direct==true,repeatDirect=repeatDirect,automatic=automatic,completed=automatic and (self.controllerRadialAutoSuccesses or 0) or 0}
    self.controllerRadialTrial=trial
    local ok=pcall(function()
        for _,event in ipairs(RADIAL_TRIAL_EVENTS) do
            local name=event
            -- The persistent observer owns ShowMainMenu for automatic trials.
            -- Never register a duplicate callback during that event's dispatch.
            if not automatic or name~="Gamepad.ShowMainMenu" then
                local result=registry:RegisterCallback(name,function() self:ObserveControllerRadialEvent(trial,name) end,trial)
                if not mapOrdinary(result) or result==false then error("radial registration refused") end
            end
        end
        if automatic then
            for _,event in ipairs(BAG_BACK_EVENTS) do
                local name=event
                local result=registry:RegisterCallback(name,function() self:ObserveAutomaticBagEvent(trial,name) end,trial)
                if not mapOrdinary(result) or result==false then error("bag event registration refused") end
            end
        end
        trial.events=automatic and self.autoEvents or CreateFrame("Frame")
        if automatic then self.autoEvents=trial.events end
        trial.events:SetScript("OnEvent",function(_,event)
            if self.controllerRadialTrial==trial then self:StopControllerRadialTrial(event) end
        end)
        for _,event in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_LOGOUT","PLAYER_ENTERING_WORLD",
            "INPUT_DEVICE_INTERFACE_TRANSITION","GAME_PAD_DISCONNECTED"}) do
            local result=trial.events:RegisterEvent(event)
            if not mapOrdinary(result) or result==false then error("radial lifecycle registration refused") end
        end
        if trial.direct then
            -- Cancel on any protected-action event during this opt-in trial.
            -- Never inspect the addon name, function name or event arguments.
            for _,event in ipairs({"ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN"}) do
                local result=trial.events:RegisterEvent(event)
                if not mapOrdinary(result) or result==false then error("radial protected-action registration refused") end
            end
        end
        trial.unsubscribe=Logres:SubscribePreferences(function(current)
            if self.controllerRadialTrial==trial and current.immersionEnabled~=true then self:StopControllerRadialTrial("immersion-off") end
        end)
        if type(trial.unsubscribe)~="function" then error("radial preference registration refused") end
    end)
    if not ok then self:StopControllerRadialTrial("setup-failed");return false,"setup-failed" end
    self.controllerRadialTrialReason="armed"
    if trial.repeatDirect then
        repeatTrace(trial,"armed",automatic and "automatic-radial" or "explicit-repeat")
        pcall(emit,"Radial repeat trial armed. Close the panel; choose Quest & Maps, close Logres, and repeat. Toggle Radial Repeat Trial to stop.")
    elseif trial.direct then
        pcall(emit,"Radial direct trial armed. Close the panel and choose Quest & Maps once. Do not close the stock map manually.")
    else pcall(emit,"Radial trial armed. Close the panel, choose Quest & Maps, then close the native map normally.") end
    return true,"armed"
end

-- P0625: automatic eligibility is sampled only on the native radial's real
-- show event. No timer, preference persistence, or native handler replacement.
function RadialTrial:ObserveAutomaticRadial(observer)
    if self.autoObserver~=observer or self.autoSuspended or self.autoBlocked then return end
    local trial=self.controllerRadialTrial
    if trial then
        if trial.automatic then self:ObserveControllerRadialEvent(trial,"Gamepad.ShowMainMenu") end
        return -- explicit trial owns its own ShowMainMenu callback
    end
    local native=Logres:GetModule("NativeAccess")
    if not radialContext(native) or not Logres:NativeControllerActionsReady()
        or native.worldMapPriorityPending or native.worldMapPriorityOpen or native.worldMapResume
        or ((native.liveMapRequested or native.liveMapVisible) and not automaticOpenChart(native)) or not native.liveMapPrepared
        or native.liveMapPreparedInvalid or not native:CanUsePreparedMap()
        or (Logres.ControllerChartBack and Logres.ControllerChartBack.pending) then return end
    local root=radialOwners()
    if not root or radialCall(root,"IsShown")~=true then return end
    local ok,reason=self:ArmControllerRadialTrial(native,function() end,true,true,true)
    if not ok then
        -- Once qualified, a failed setup must not be retried each menu open.
        self.autoBlocked=reason
        return
    end
    self:ObserveControllerRadialEvent(self.controllerRadialTrial,"Gamepad.ShowMainMenu")
end
function RadialTrial:StartAutomaticRadial()
    if self.autoObserver then return true end
    local registry=EventRegistry
    if type(radialField(registry,"RegisterCallback"))~="function"
        or type(radialField(registry,"UnregisterCallback"))~="function" then return false end
    local observer={registry=registry}
    local ok,result=pcall(registry.RegisterCallback,registry,"Gamepad.ShowMainMenu",function()
        local observed=pcall(self.ObserveAutomaticRadial,self,observer)
        if not observed and self.autoObserver==observer then
            self.autoBlocked="auto-observer-error"
            self:StopControllerRadialTrial("auto-observer-error")
        end
    end,observer)
    if not ok or not mapOrdinary(result) or result==false then
        pcall(registry.UnregisterCallback,registry,"Gamepad.ShowMainMenu",observer)
        return false
    end
    self.autoObserver=observer
    return true
end
function RadialTrial:StopAutomaticRadial()
    local observer=self.autoObserver
    self.autoObserver=nil
    if observer then pcall(observer.registry.UnregisterCallback,observer.registry,"Gamepad.ShowMainMenu",observer) end
end
function RadialTrial:ToggleAutomaticRadial()
    if self.autoBlocked then return false,"blocked-until-reload:"..self.autoBlocked end
    if self.autoSuspended or not self.autoObserver then
        self:StopControllerRadialTrial("superseded")
        self.autoSuspended=false
        return self:StartAutomaticRadial(),"automatic-enabled"
    end
    self.autoSuspended=true
    self:StopControllerRadialTrial("auto-user-stopped")
    return true,"automatic-suspended"
end
-- End P0621 radial trial.

local Panel = Logres:RegisterModule("DevPanel", {
    OnInitialize = function(self)
        ensureDiagnosticsDB()

        local frame = CreateFrame("Frame", "LogresDevPanel", UIParent)
        frame:Hide() -- Panel is opened explicitly from the on-screen debug control.
        frame:SetSize(PANEL_WIDTH, PANEL_HEIGHT)
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
        frame:SetFrameStrata("DIALOG")
        frame:SetClampedToScreen(true)
        frame:EnableMouse(true)
        frame:SetMovable(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", function(current)
            current:StartMoving()
        end)
        frame:SetScript("OnDragStop", function(current)
            current:StopMovingOrSizing()
        end)

        local background = frame:CreateTexture(nil, "BACKGROUND")
        background:SetAllPoints(frame)
        background:SetColorTexture(0.035, 0.03, 0.025, 0.96)

        local topBorder = frame:CreateTexture(nil, "BORDER")
        topBorder:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        topBorder:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
        topBorder:SetHeight(1)
        topBorder:SetColorTexture(0.45, 0.36, 0.22, 0.95)

        local bottomBorder = frame:CreateTexture(nil, "BORDER")
        bottomBorder:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
        bottomBorder:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
        bottomBorder:SetHeight(1)
        bottomBorder:SetColorTexture(0.22, 0.18, 0.12, 0.95)

        local leftBorder = frame:CreateTexture(nil, "BORDER")
        leftBorder:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        leftBorder:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
        leftBorder:SetWidth(1)
        leftBorder:SetColorTexture(0.32, 0.26, 0.17, 0.95)

        local rightBorder = frame:CreateTexture(nil, "BORDER")
        rightBorder:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
        rightBorder:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
        rightBorder:SetWidth(1)
        rightBorder:SetColorTexture(0.32, 0.26, 0.17, 0.95)

        local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        title:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -16)
        title:SetText("Logres Control / Diagnostics")

        local version = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        version:SetPoint("LEFT", title, "RIGHT", 10, 0)
        version:SetText(tostring(Logres.VERSION))

        local subtitle = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
        subtitle:SetText("Developer validation surface; organized by roadmap phase.")

        local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
        closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -3)

        local tabHost = CreateFrame("Frame", nil, frame)
        tabHost:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -64)
        tabHost:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -64)
        tabHost:SetHeight(TAB_HEIGHT)

        local phaseTitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        phaseTitle:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -98)

        local buttonHost = CreateFrame("Frame", nil, frame)
        buttonHost:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -124)
        buttonHost:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -18, -124)
        buttonHost:SetHeight(180)

        local emptyLabel = buttonHost:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        emptyLabel:SetPoint("TOPLEFT", buttonHost, "TOPLEFT", 2, -8)
        emptyLabel:SetText("No diagnostics registered for this phase yet.")
        emptyLabel:Hide()

        local resultsBackground = frame:CreateTexture(nil, "ARTWORK")
        resultsBackground:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -320)
        resultsBackground:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 44)
        resultsBackground:SetColorTexture(0.015, 0.012, 0.01, 0.88)

        local results = CreateFrame("ScrollingMessageFrame", nil, frame)
        results:SetPoint("TOPLEFT", resultsBackground, "TOPLEFT", 8, -8)
        results:SetPoint("BOTTOMRIGHT", resultsBackground, "BOTTOMRIGHT", -8, 8)
        results:SetFontObject(GameFontHighlightSmall)
        results:SetJustifyH("LEFT")
        results:SetFading(false)
        results:SetMaxLines(120)
        results:SetInsertMode("BOTTOM")

        local clearButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        clearButton:SetSize(90, 22)
        clearButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -18, 12)
        clearButton:SetText("Clear")
        clearButton:SetScript("OnClick", function()
            results:Clear()
        end)

        local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 18, 17)
        hint:SetText("Panel runs auto-save to LogresDiagnosticsDB on /reload/logout.")

        -- H.2 uses a dedicated panel subview instead of displacing one of the
        -- fifteen existing Phase H actions or requiring a slash-only workflow.
        local h2MapButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        h2MapButton:SetSize(100, 22)
        h2MapButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -264, -96)
        h2MapButton:SetText("H.2 Map")
        h2MapButton:SetScript("OnClick", function()
            self:SetH2MapMode(not self.h2MapMode)
        end)
        h2MapButton:Hide()

        local mapHost = CreateFrame("Frame", nil, frame)
        mapHost:SetPoint("TOPLEFT", frame, "TOPLEFT", 18, -124)
        mapHost:SetSize(PANEL_WIDTH - 36, 424)
        mapHost:EnableMouse(false)
        local canvas = CreateFrame("Frame", nil, mapHost)
        canvas:SetSize(552, 310.5) -- 16:9 miniature UIParent viewport
        canvas:SetPoint("TOP", mapHost, "TOP", 0, -4)
        canvas:EnableMouse(false)
        local canvasBG = canvas:CreateTexture(nil, "BACKGROUND")
        canvasBG:SetAllPoints(canvas)
        canvasBG:SetColorTexture(0.018, 0.022, 0.03, 0.97)
        -- Ten-percent grid helps estimate the viewport proportions in game.
        for index = 1, 9 do
            local vertical = canvas:CreateTexture(nil, "BORDER")
            vertical:SetColorTexture(0.24, 0.29, 0.35, 0.45)
            vertical:SetPoint("TOPLEFT", canvas, "TOPLEFT", 552 * index / 10, 0)
            vertical:SetSize(1, 310.5)
            local horizontal = canvas:CreateTexture(nil, "BORDER")
            horizontal:SetColorTexture(0.24, 0.29, 0.35, 0.45)
            horizontal:SetPoint("TOPLEFT", canvas, "TOPLEFT", 0, -310.5 * index / 10)
            horizontal:SetSize(552, 1)
        end
        local planned, measured = {}, {}
        local approvedPlan = Logres.Layout.GetH2ScreenMapPlan()
        for index = 1, #approvedPlan do
            planned[index] = createH2PanelBox(canvas, 0.30, 0.66, 1.0, 0.07, true)
            measured[index] = createH2PanelBox(canvas, 1.0, 0.72, 0.22, 0.025, false)
        end
        local legend = mapHost:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        legend:SetPoint("TOPLEFT", canvas, "BOTTOMLEFT", 0, -6)
        legend:SetText("BLUE expected at approved anchors    GOLD measured Logres frames")
        local info = mapHost:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        info:SetPoint("TOPLEFT", legend, "BOTTOMLEFT", 0, -4)
        info:SetText("Awaiting geometry measurements")
        local overlayInfo = mapHost:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        overlayInfo:SetPoint("TOPLEFT", info, "BOTTOMLEFT", 0, -4)
        overlayInfo:SetText("Overlay OFF · use Overlay ON, then close panel for screenshot")
        local mapControls = {
            { "Overlay ON", function() self:SetH2OverlayVisible(true) end },
            { "Overlay OFF", function() self:SetH2OverlayVisible(false) end },
            { "Refresh Map", function() self:RefreshH2Map() end },
            { "Layout Check", function()
                self:RunCommand("layoutcheck")
                self:RefreshH2Map()
                self.h2MapOverlayInfo:SetText("Layout Check saved; return to diagnostics for full lines")
            end },
        }
        for index = 1, #mapControls do
            local definition = mapControls[index]
            local button = CreateFrame("Button", nil, mapHost, "UIPanelButtonTemplate")
            button:SetSize(132, 23)
            button:SetPoint("BOTTOMLEFT", mapHost, "BOTTOMLEFT", (index - 1) * 144, 0)
            button:SetText(definition[1])
            button:SetScript("OnClick", definition[2])
        end
        mapHost:Hide()

        self.h2MapButton = h2MapButton
        self.h2MapHost = mapHost
        self.h2MapCanvas = canvas
        self.h2MapPlanned = planned
        self.h2MapMeasured = measured
        self.h2MapInfo = info
        self.h2MapOverlayInfo = overlayInfo
        self.resultsBackground = resultsBackground
        self.clearButton = clearButton
        self.hint = hint
        self.h2MapMode = false

        self.frame = frame
        self.tabHost = tabHost
        self.phaseTitle = phaseTitle
        self.buttonHost = buttonHost
        self.emptyLabel = emptyLabel
        self.results = results
        self.phaseTabs = {}
        self.actionButtons = {}
        self.nativeAccessButtons = nil
        self.activePhase = DEFAULT_PHASE
        self.previewPage = 1
        self:CreatePreviewPager(frame)
        -- M tab owns no Blizzard control; only an independent highlight overlay.
        self.mappingHideButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        self.mappingHideButton:SetSize(120, 22)
        self.mappingHideButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -264, -96)
        self.mappingHideButton:SetText("Hide Highlight")
        self.mappingHideButton:SetScript("OnClick", function()
            local ok, reason = Logres.MappingInspector.Hide()
            local run = self:BeginDiagnosticRun("mapping hide")
            self:AddResult("Logres mapping highlight: " .. (ok and "PASS" or "DEFERRED")
                .. " (" .. tostring(reason) .. ")", run)
        end)
        self.mappingHideButton:Hide()

        self:CreatePhaseTabs()
        self:SetActivePhase(DEFAULT_PHASE)

        -- P0372: explicit screenshot/incident marker during normal gameplay.
        local bugButton = CreateFrame("Button", "LogresBugReportButton", UIParent)
        bugButton:SetSize(116, 27)
        bugButton:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -20, -160)
        Logres.Layout.Bind(bugButton, "reportBug", "CENTER", "CENTER")
        bugButton:SetFrameStrata("LOW")
        -- Match the existing bronze native-access skin without a stock
        -- UIPanel template. The button remains independent of panel visibility.
        local skin = (Logres.Theme and Logres.Theme.nativeAccessDock) or {}
        local colors = skin.fallbackText or {0.96, 0.86, 0.66, 1.00}
        local hoverColors = skin.fallbackHover or {0.68, 0.47, 0.20, 0.25}
        local base = bugButton:CreateTexture(nil, "BACKGROUND")
        base:SetAllPoints(bugButton)
        base:SetColorTexture(0.035, 0.029, 0.020, 0.80)
        local bronze = bugButton:CreateTexture(nil, "BORDER")
        bronze:SetAllPoints(bugButton)
        bronze:SetTexture((skin.assets or {}).fallback)
        local hover = bugButton:CreateTexture(nil, "HIGHLIGHT")
        hover:SetAllPoints(bugButton)
        hover:SetColorTexture(hoverColors[1], hoverColors[2],
            hoverColors[3], hoverColors[4])
        bugButton:SetHighlightTexture(hover)
        local text = bugButton:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        text:SetAllPoints(bugButton)
        text:SetTextColor(colors[1], colors[2], colors[3], colors[4])
        text:SetShadowColor(0, 0, 0, 0.98)
        text:SetShadowOffset(1, -1)
        bugButton:SetFontString(text)
        bugButton:SetText("Report Bug")
        -- Left-click remains the original one-click incident screenshot.
        -- Right-click is the sole ordinary on-screen entrance to DevPanel.
        bugButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        bugButton:SetScript("OnMouseDown", function(_, button)
            if button == "LeftButton" then Logres:TraceEvent("incident", "input-down") end
        end)
        bugButton:SetScript("OnClick", function(_, button)
            if button == "RightButton" then
                Logres:ToggleDevPanel()
                return
            end
            local _, result = Logres:CaptureBugIncident()
            Logres:DevPrint("Incident recorded: " .. result
                .. ". Screenshot image remains in the client Screenshots folder.")
        end)
        bugButton:SetScript("OnEnter", function(current)
            if not GameTooltip then return end
            GameTooltip:SetOwner(current, "ANCHOR_LEFT")
            GameTooltip:SetText("Report Bug / Debug")
            GameTooltip:AddLine("Left-click: capture incident and world-target diagnostics", 1, 1, 1)
            GameTooltip:AddLine("Right-click: open the full developer panel", 1, 1, 1)
            GameTooltip:Show()
        end)
        bugButton:SetScript("OnLeave", function()
            if GameTooltip then GameTooltip:Hide() end
        end)
        self.bugButton = bugButton

        if UISpecialFrames then
            UISpecialFrames[#UISpecialFrames + 1] = frame:GetName()
        end
    end,

    OnEnable = function(self)
        self.frame:Hide() -- Do not open the panel automatically on login.
        self:SetActivePhase(self.activePhase or DEFAULT_PHASE)
        RadialTrial:StartAutomaticRadial()
        self:RunCommand("status")
    end,

    OnDisable = function(self)
        self:StopControllerObservation("module-disabled")
        RadialTrial:StopAutomaticRadial()
        RadialTrial:StopControllerRadialTrial("panel-module-disabled")
        self.frame:Hide()
    end,
})

function Panel:BeginDiagnosticRun(command)
    local db = ensureDiagnosticsDB()
    local run = {
        command = tostring(command),
        time = type(time) == "function" and time() or nil,
        lines = {},
    }

    db.runs[#db.runs + 1] = run

    while #db.runs > MAX_DIAGNOSTIC_RUNS do
        table.remove(db.runs, 1)
    end

    db.lastCommand = run.command
    db.lastTime = run.time
    return run
end

function Panel:AddResult(message, run)
    local text = tostring(message)
    self.results:AddMessage(text)

    if not run then
        return
    end

    run.lines[#run.lines + 1] = text

    while #run.lines > MAX_DIAGNOSTIC_LINES do
        table.remove(run.lines, 1)
    end
end

function Panel:RunCommand(command)
    local run = self:BeginDiagnosticRun(command)
    self:AddResult("> /logres " .. tostring(command), run)

    if command=="controllercheck" then
        local sample=Logres.ControllerFoundation:Report(function(line) self:AddResult(line,run) end)
        if sample.lockdown==false then self:ArmControllerObservation(run) end
        return
    elseif command=="controllerradialauto" then
        local ok,reason=RadialTrial:ToggleAutomaticRadial()
        self:AddResult("Radial auto route: "..reason,run)
        return
    elseif command=="controllerradialtrial" or command=="controllerradialdirect" or command=="controllerradialrepeat" then
        RadialTrial.autoSuspended=true -- explicit diagnostic controls take precedence
        if RadialTrial.controllerRadialTrial and RadialTrial.controllerRadialTrial.automatic then
            RadialTrial:StopControllerRadialTrial("superseded")
        end
        local repeatDirect=command=="controllerradialrepeat"
        if repeatDirect and RadialTrial.controllerRadialTrial and RadialTrial.controllerRadialTrial.repeatDirect then
            RadialTrial:StopControllerRadialTrial("repeat-user-stopped")
            self:AddResult("Radial repeat trial stopped; native Quest & Maps retained.",run)
            return
        end
        local native=Logres:GetModule("NativeAccess")
        if native then
            RadialTrial:ArmControllerRadialTrial(native,function(line) self:AddResult(line,run) end,command~="controllerradialtrial",repeatDirect)
        else self:AddResult("Radial trial unavailable.",run) end
        return
    elseif command=="controllerhudlive" then
        local ok,reason=Logres.ControllerHUDLive:Toggle()
        self:AddResult("Controller HUD live: "..reason,run)
        return
    elseif command=="controllerhudfade" then
        self:AddResult("Controller HUD fade: "..Logres.ControllerHUDLive:ToggleFade(),run)
        return
    elseif command=="controllerlayoutpreview" then
        local ok,reason=self:OpenControllerLayoutPreview()
        self:AddResult("Controller layout: "..reason,run)
        return
    elseif command=="controllerpreview" then
        local ok,reason=self:OpenControllerPreview(run)
        self:AddResult("Controller preview: "..reason,run)
        return
    end
    Logres:RunDevCommand(command, function(line)
        self:AddResult(line, run)
    end)
end

-- P0614 one-shot read-only transition sample. P0615 keeps the explicitly
-- armed observation independent of panel visibility. At most two native
-- mode edges, with one deferred sample per edge; no polling or input capture.
function Panel:StopControllerObservation(reason)
    local watch=self.controllerObservation
    if not watch or not watch.run then return nil end
    local run=watch.run;watch.run=nil;watch.ticket=nil
    watch:UnregisterAllEvents()
    local unsubscribe=self.controllerObservationUnsubscribe
    self.controllerObservationUnsubscribe=nil
    if unsubscribe then unsubscribe() end
    local controller=Logres.ControllerFoundation
    controller.observationArmed=false;controller.observationReason=reason
    self:AddResult("Controller observation ended: "..reason,run)
    return run
end

function Panel:ObserveControllerTransition(watch,event,newMode,oldMode)
    if not watch.run then return end
    if event~="INPUT_DEVICE_INTERFACE_TRANSITION" then self:StopControllerObservation(event);return end
    local controller=Logres.ControllerFoundation
    if not controller:CanPreview() then self:StopControllerObservation("context-lost");return end
    local label=controller:TransitionLabel(newMode,oldMode)
    local entering=label=="mouse-keyboard -> gamepad"
    local leaving=label=="gamepad -> mouse-keyboard"
    if not entering and not leaving then return end
    if watch.leaving or (entering and watch.entered) or (leaving and not watch.entered) then return end
    if watch.ticket then
        self:AddResult("Deferred sample superseded by next interface edge",watch.run)
    end
    watch.entered=true;watch.leaving=leaving
    if entering then watch.sawEntry=true end
    local ticket={};watch.ticket=ticket
    local transitionRun=self:BeginDiagnosticRun("controllercheck transition")
    controller:Report(function(line) self:AddResult(line,transitionRun) end,label,"same-event sample")
    -- One bounded deferred read after native synchronous transition handlers.
    -- A stale ticket is inert after cancellation/rearm or another edge.
    local function deferred()
        if not watch.run or watch.ticket~=ticket then return end
        watch.ticket=nil
        if not controller:CanPreview() then self:StopControllerObservation("context-lost");return end
        local run=self:BeginDiagnosticRun("controllercheck deferred")
        local sample=controller:Report(function(line) self:AddResult(line,run) end,label,"deferred sample")
        local expected=entering
        local matched=sample.nativeMode==expected and sample.coreContext==expected
        self:AddResult("Native interface/core context: "..(matched and "agree-with-edge" or "unverified-or-mismatch"),run)
        if leaving then self:StopControllerObservation(watch.sawEntry and "roundtrip-observed" or "return-observed") end
    end
    local ok=pcall(function() C_Timer.After(0,deferred) end)
    if not ok then self:StopControllerObservation("deferred-sample-unavailable") end
end

function Panel:ArmControllerObservation(run)
    local controller=Logres.ControllerFoundation
    self:StopControllerObservation("superseded")
    if not self.frame:IsShown() or self.activePhase~="H" or not controller:CanPreview() then return false end
    local ok=pcall(function()
        if not self.controllerObservation then
            local watch=CreateFrame("Frame")
            watch:Hide()
            watch:SetScript("OnEvent",function(_,event,newMode,oldMode)
                self:ObserveControllerTransition(watch,event,newMode,oldMode)
            end)
            self.controllerObservation=watch
        end
        local watch=self.controllerObservation
        watch.run=run
        watch.entered=controller.sample and controller.sample.nativeMode==true or false
        watch.ticket=nil;watch.leaving=false;watch.sawEntry=false
        for _,event in ipairs({"INPUT_DEVICE_INTERFACE_TRANSITION","GAME_PAD_DISCONNECTED",
            "PLAYER_REGEN_DISABLED","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT"}) do watch:RegisterEvent(event) end
        self.controllerObservationUnsubscribe=Logres:SubscribePreferences(function(current)
            if current.immersionEnabled~=true then self:StopControllerObservation("immersion-off") end
        end)
        controller.observationArmed=true;controller.observationReason="awaiting-interface-roundtrip"
    end)
    if not ok then
        self:StopControllerObservation("setup-failed")
        controller.observationReason="setup-failed"
        self:AddResult("Controller transition observation unavailable.",run)
        return false
    end
    self:AddResult("Interface observation armed. Close panel, use controller, then return to mouse/keyboard.",run)
    return true
end

-- P0614 developer-only preview. Direction buttons drive the pure model;
-- they do not bind or consume hardware events, invoke native focus, or act.
function Panel:CloseControllerPreview(reason)
    local controller=Logres.ControllerFoundation
    if not controller.previewOpen then return end
    controller.previewOpen=false;controller.previewReason=reason or "closed"
    local evidence=self.controllerPreviewEvidence
    self.controllerPreviewEvidence=nil
    controller.previewFocus:Cancel()
    local unsubscribe=self.controllerPreviewUnsubscribe
    self.controllerPreviewUnsubscribe=nil
    if unsubscribe then unsubscribe() end
    if self.controllerPreview then
        self.controllerPreview:UnregisterAllEvents()
        self.controllerPreview:Hide()
    end
    if evidence and evidence.run then
        self:AddResult(string.format("Preview closed: %s; moves=%d; changed=%d; confirms=%d; last=%s",
            controller.previewReason,evidence.moves,evidence.changed,evidence.confirms,evidence.last or "none"),evidence.run)
        self:AddResult("Preview steps (first 16): "..table.concat(evidence.steps,", "),evidence.run)
    end
end

function Panel:OpenControllerPreview(run)
    local controller=Logres.ControllerFoundation
    if not controller:CanPreview() then return false,"combat-or-immersion-off" end
    if self.activePhase~="H" or self.h2MapMode or not self.frame:IsShown() then return false,"panel-unavailable" end
    if controller.previewOpen then return true,"already-open" end
    local built,why=pcall(function()
        if not self.controllerPreview then
            local frame=CreateFrame("Frame",nil,self.frame)
            self.controllerPreview=frame
            frame:Hide();frame:SetSize(560,390)
            frame:SetPoint("TOP",self.frame,"TOP",0,-124)
            frame:SetFrameStrata("DIALOG");frame:SetFrameLevel(self.frame:GetFrameLevel()+20)
            frame:EnableMouse(true)
            local bg=frame:CreateTexture(nil,"BACKGROUND")
            bg:SetAllPoints(frame);bg:SetColorTexture(.065,.049,.028,1)
            local title=frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
            title:SetPoint("TOP",frame,"TOP",0,-14);title:SetText("Controller focus — inert preview")
            local description=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            description:SetPoint("TOP",title,"BOTTOM",0,-10);description:SetWidth(510)
            description:SetText("Use the direction controls below. Confirm records a mock selection only. No controller bindings are captured.")
            local recipes={{id="journal",x=0,y=0,enabled=true,label="Quest Journal"},
                {id="craft",x=1,y=0,enabled=true,label="Craft Journal"},
                {id="locked",x=0,y=1,enabled=false,label="Unavailable action"},
                {id="reward",x=1,y=1,enabled=true,label="Reward details"},
                {id="map",x=0,y=2,enabled=true,label="Adventurer's Chart"},
                {id="settings",x=1,y=2,enabled=true,label="Settings"}}
            self.controllerPreviewNodes=recipes;self.controllerPreviewLabels={}
            for _,node in ipairs(recipes) do
                local cell=frame:CreateTexture(nil,"ARTWORK")
                cell:SetSize(240,33);cell:SetPoint("TOPLEFT",frame,"TOPLEFT",34+node.x*252,-75-node.y*44)
                local label=frame:CreateFontString(nil,"OVERLAY","GameFontHighlight")
                label:SetPoint("CENTER",cell,"CENTER");label:SetText(node.label)
                self.controllerPreviewLabels[node.id]={cell=cell,label=label,enabled=node.enabled}
            end
            local message=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            message:SetPoint("TOP",frame,"TOP",0,-212);message:SetWidth(510)
            self.controllerPreviewMessage=message
            local function refresh()
                local selected=controller.previewFocus.selected
                for id,item in pairs(self.controllerPreviewLabels) do
                    if id==selected then item.cell:SetColorTexture(.54,.36,.12,1);item.label:SetTextColor(1,.9,.65)
                    elseif item.enabled then item.cell:SetColorTexture(.16,.12,.07,1);item.label:SetTextColor(.85,.77,.61)
                    else item.cell:SetColorTexture(.09,.08,.07,1);item.label:SetTextColor(.45,.43,.40) end
                end
            end
            self.controllerPreviewRefresh=refresh
            local controls={{"Left","left"},{"Up","up"},{"Down","down"},{"Right","right"},
                {"Confirm","confirm"},{"Back","cancel"}}
            for i,def in ipairs(controls) do
                local b=CreateFrame("Button",nil,frame,"UIPanelButtonTemplate")
                b:SetSize(80,26);b:SetPoint("TOPLEFT",frame,"TOPLEFT",20+(i-1)*87,-280)
                b:SetText(def[1]);b:SetScript("OnClick",function()
                    if not controller.previewOpen then return end
                    if not controller:CanPreview() then self:CloseControllerPreview("context-lost");return end
                    if def[2]=="cancel" then self:CloseControllerPreview("cancelled");return end
                    local focus=controller.previewFocus
                    local evidence=self.controllerPreviewEvidence
                    if def[2]=="confirm" then
                        local id=focus:Confirm(focus.generation,focus.selected)
                        if evidence and id then
                            evidence.confirms=evidence.confirms+1;evidence.last=id
                            if #evidence.steps<16 then evidence.steps[#evidence.steps+1]="confirm:"..id end
                        end
                        message:SetText(id and ("Mock confirmed: "..id) or "No eligible selection")
                    else
                        local prior=focus.selected
                        local id=focus:Move(def[2]);message:SetText("Focus: "..(id or "none"))
                        if evidence then
                            evidence.moves=evidence.moves+1
                            if id~=prior then evidence.changed=evidence.changed+1 end
                            evidence.last=id
                            if #evidence.steps<16 then evidence.steps[#evidence.steps+1]=def[2]..":"..(id or "none") end
                        end
                    end
                    refresh()
                end)
            end
            local note=frame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
            note:SetPoint("BOTTOM",frame,"BOTTOM",0,18);note:SetWidth(510)
            note:SetText("Closes on input-mode transition, combat entry, disconnect, immersion OFF, world transition or panel hide.")
            frame:SetScript("OnHide",function() self:CloseControllerPreview("panel-hidden") end)
            frame:SetScript("OnEvent",function(_,event) self:CloseControllerPreview(event) end)
        end
        local frame=self.controllerPreview
        controller.previewFocus=controller.previewFocus or controller.NewFocus()
        assert(controller.previewFocus:Replace(self.controllerPreviewNodes))
        controller.previewOpen=true;controller.previewReason="inert-preview"
        self.controllerPreviewEvidence={run=run,moves=0,changed=0,confirms=0,last=controller.previewFocus.selected,steps={}}
        for _,event in ipairs({"INPUT_DEVICE_INTERFACE_TRANSITION","GAME_PAD_DISCONNECTED",
            "PLAYER_REGEN_DISABLED","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT"}) do frame:RegisterEvent(event) end
        self.controllerPreviewUnsubscribe=Logres:SubscribePreferences(function(current)
            if current.immersionEnabled~=true then self:CloseControllerPreview("immersion-off") end
        end)
        self.controllerPreviewRefresh();self.controllerPreviewMessage:SetText("Focus: "..(controller.previewFocus.selected or "none"))
        frame:Show()
    end)
    if not built then
        if controller.previewOpen then self:CloseControllerPreview("setup-failed") end
        if self.controllerPreview then
            self.controllerPreview:UnregisterAllEvents();self.controllerPreview:Hide()
            -- A partial construction is never reused.
            self.controllerPreview=nil
        end
        controller.previewReason="setup-failed"
        return false,"setup-failed"
    end
    return true,"inert-preview"
end

-- P0634: inert controller action layout preview. Reuse approved keyboard
-- centres, theme art and safe envelope geometry; no live action owner changes.
local CONTROLLER_LAYOUT_RECIPES = {
    {key="secondary",caption="L2",shape="stack",alpha=.85},
    {key="primary",caption="Primary",shape="pair",alpha=1},
    {key="bar4",caption="R2",shape="pair",alpha=.85},
    {key="utility",caption="L2 + R2",shape="pair",alpha=.75},
    {key="bar5",caption="Other utility",shape="strip",alpha=.75},
    {key="pet",caption="Pet",shape="radial",alpha=.85},
}
-- P0635: the full-screen preview must not inherit the developer panel's
-- P0620 controller scale. Measure only Logres-owned layout anchors in the
-- UIParent coordinate space, including the real keyboard fallback if active.
local CONTROLLER_LAYOUT_ANCHORS={secondary="secondaryActions",primary="primaryActions",
    bar4="bar4Actions",utility="utilityActions",bar5="bar5Actions",pet="classPet"}
local function layoutNumber(v)
    return mapOrdinary(v) and type(v)=="number" and v==v and math.abs(v)<10000000
end
local function controllerLayoutPositions()
    local ok,left,top,scale=pcall(function() return UIParent:GetLeft(),UIParent:GetTop(),UIParent:GetEffectiveScale() end)
    if not ok or not layoutNumber(left) or not layoutNumber(top) or not layoutNumber(scale) or scale<=0 then return nil end
    local positions={}
    for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
        local anchor=Logres.Layout.GetAnchor(CONTROLLER_LAYOUT_ANCHORS[recipe.key])
        if not anchor then return nil end
        local good,x,y,a=pcall(function() local cx,cy=anchor:GetCenter();return cx,cy,anchor:GetEffectiveScale() end)
        if not good or not layoutNumber(x) or not layoutNumber(y) or not layoutNumber(a) or a<=0 then return nil end
        positions[recipe.key]={x=x*a/scale-left,y=top-y*a/scale,anchor=anchor}
    end
    return positions
end
local function controllerLayoutBasePlan(width,height,style,positions)
    if type(width)~="number" or type(height)~="number" or width~=width or height~=height
        or width<640 or height<480 or width>10000 or height>10000 then return nil,"viewport-unavailable" end
    local size,gap,art=style.buttonSize,style.buttonGap,style.artOverscan
    local result,byKey={},{}
    for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
        -- Pet keyboard grid is the established 5x2 PetActionExecutionProbe
        -- footprint; only the mock radial changes shape.
        local spec=recipe.key=="pet" and {columns=5,rows=2} or Logres.Layout.GetActionBarSpec(recipe.key)
        local position=positions and positions[recipe.key]
        if not spec or not position or not layoutNumber(position.x) or not layoutNumber(position.y) then return nil,"anchor-unavailable" end
        local x,y=position.x,position.y
        local keyboardW=spec.columns*size+(spec.columns-1)*gap
        local keyboardH=spec.rows*size+(spec.rows-1)*gap
        local cols,rows=6,3
        if recipe.shape=="stack" then cols,rows=3,6 elseif recipe.shape=="strip" then cols,rows=6,1 elseif recipe.shape=="radial" then cols,rows=3,3 end
        -- Only the preview's primary envelope may widen inward, as far as
        -- the already fitted secondary cluster permits. Centres never move.
        local maxW,maxH=keyboardW+2*art,keyboardH+2*art
        if recipe.key=="primary" then
            local left=byKey.secondary
            maxW=math.min(cols*size+(cols-1)*gap+2*art,2*(x-left.x-left.w/2-6))
        end
        maxW=math.min(maxW,2*(x-3),2*(width-x-3))
        maxH=math.min(maxH,2*(y-3),2*(height-y-3))
        local scale=math.min(1.25,maxW/(cols*size+(cols-1)*gap+2*art),maxH/(rows*size+(rows-1)*gap+2*art))
        if scale*size<16 then return nil,"insufficient-space:"..recipe.key end
        local s,g,a=size*scale,gap*scale,art*scale
        local group={key=recipe.key,caption=recipe.caption,shape=recipe.shape,alpha=recipe.alpha,
            x=x,y=y,anchor=position.anchor,w=cols*s+(cols-1)*g+2*a,h=rows*s+(rows-1)*g+2*a,
            keyboardW=keyboardW,keyboardH=keyboardH,size=s,gap=g,art=a,tiles={},centres={}}
        local function point(col,row)
            return (col-(cols-1)/2)*(s+g),(row-(rows-1)/2)*(s+g)
        end
        if recipe.shape=="strip" then
            for i=0,5 do local px,py=point(i,0);group.tiles[#group.tiles+1]={x=px,y=py,index=i+1} end
        elseif recipe.shape=="radial" then
            -- Exact native PetClassFlyouts.xml layout order: N, NE, E,
            -- S, SW, W; leave the two intentionally vacant slots vacant.
            -- Square tile spacing is a compact mock, not native geometry.
            local ring={{1,0},{2,0},{2,1},{1,2},{0,2},{0,1}}
            group.centres[1]={x=0,y=0}
            for i,cell in ipairs(ring) do
                local px,py=point(cell[1],cell[2]);group.tiles[#group.tiles+1]={x=px,y=py,index=i}
            end
        else
            for side=0,1 do
                local cx,cy=1+(recipe.shape=="pair" and side*3 or 0),1+(recipe.shape=="stack" and side*3 or 0)
                local px,py=point(cx,cy);group.centres[#group.centres+1]={x=px,y=py}
                for index,delta in ipairs({{-1,0},{0,-1},{1,0},{0,1}}) do
                    local dx,dy=point(cx+delta[1],cy+delta[2]);group.tiles[#group.tiles+1]={x=dx,y=dy,index=side*4+index}
                end
            end
        end
        for _,other in ipairs(result) do
            if math.abs(x-other.x)<(group.w+other.w)/2+2 and math.abs(y-other.y)<(group.h+other.h)/2+2 then
                return nil,"preview-overlap:"..recipe.key..":"..other.key
            end
        end
        byKey[recipe.key]=group;result[#result+1]=group
    end
    return result,"ready"
end

-- P0638: all controller tiles must match the approved P0637 utility
-- strip, not a percentage of each independently undersized keyboard fit.
local CONTROLLER_PREVIEW_GROWTH=1.15
local function controllerLayoutUniformPlan(width,height,style,positions)
    local groups,reason=controllerLayoutBasePlan(width,height,style,positions)
    if not groups then return nil,reason end
    local byKey={}
    for _,g in ipairs(groups) do byKey[g.key]=g end
    local reference=byKey.bar5.size*CONTROLLER_PREVIEW_GROWTH
    local placed={}
    local clearance=3
    local function clamp(v,lo,hi) return math.max(lo,math.min(hi,v)) end
    -- Preserve the bottom R2 lane first, then L2 and primary. The pet
    -- radial can use the remaining mid-left space.
    for _,key in ipairs({"bar4","secondary","primary","pet","bar5","utility"}) do
        local g=byKey[key]
        local factor=reference/g.size
        g.w,g.h,g.gap,g.art=g.w*factor,g.h*factor,g.gap*factor,g.art*factor
        g.size=reference
        for _,tile in ipairs(g.tiles) do tile.x,tile.y=tile.x*factor,tile.y*factor end
        for _,centre in ipairs(g.centres) do centre.x,centre.y=centre.x*factor,centre.y*factor end
        local ox,oy=g.x,g.y
        local minX,maxX=3+g.w/2,width-3-g.w/2
        local minY,maxY=3+g.h/2,height-3-g.h/2
        -- Allow controller-only relocation inside the same left/right HUD
        -- lane; never reduce tile size to fit the old keyboard footprint.
        if key=="bar5" or key=="utility" then minX=math.max(minX,width*.65+g.w/2)
        else maxX=math.min(maxX,width*.48-g.w/2) end
        if key=="pet" then minY=math.max(minY,height*.20+g.h/2)
        elseif key=="secondary" then minY=math.max(minY,height*.30+g.h/2)
        else minY=math.max(minY,height*.50+g.h/2) end
        if minX>maxX or minY>maxY then return nil,"uniform-size-no-space:"..g.key end
        local xs={clamp(ox,minX,maxX),minX,maxX}
        local ys={clamp(oy,minY,maxY),minY,maxY}
        for _,q in ipairs(placed) do
            local x=(g.w+q.w)/2+clearance
            local y=(g.h+q.h)/2+clearance
            xs[#xs+1]=clamp(q.x-x,minX,maxX);xs[#xs+1]=clamp(q.x+x,minX,maxX)
            ys[#ys+1]=clamp(q.y-y,minY,maxY);ys[#ys+1]=clamp(q.y+y,minY,maxY)
        end
        local bestX,bestY,bestCost
        for _,x in ipairs(xs) do for _,y in ipairs(ys) do
            local valid=true
            for _,q in ipairs(placed) do
                if math.abs(x-q.x)<(g.w+q.w)/2+2.99 and math.abs(y-q.y)<(g.h+q.h)/2+2.99 then valid=false;break end
            end
            local cost=(x-ox)^2+(y-oy)^2
            if valid and (not bestCost or cost<bestCost) then bestX,bestY,bestCost=x,y,cost end
        end end
        if not bestCost then return nil,"uniform-size-no-local-fit:"..g.key end
        g.x,g.y=bestX,bestY
        g.dx,g.dy=bestX-ox,bestY-oy
        placed[#placed+1]=g
    end
    return groups,"ready"
end

-- P0639: keep the accepted P0638 centres and reduce the common tile,
-- artwork and local spacing by exactly 5%. Keyboard guides stay unchanged.
local CONTROLLER_PREVIEW_REFINEMENT=.95
local function controllerLayoutRefinedPlan(width,height,style,positions)
    local groups,reason=controllerLayoutUniformPlan(width,height,style,positions)
    if not groups then return nil,reason end
    local factor=CONTROLLER_PREVIEW_REFINEMENT
    for _,g in ipairs(groups) do
        g.w,g.h,g.size,g.gap,g.art=g.w*factor,g.h*factor,g.size*factor,g.gap*factor,g.art*factor
        for _,tile in ipairs(g.tiles) do tile.x,tile.y=tile.x*factor,tile.y*factor end
        for _,centre in ipairs(g.centres) do centre.x,centre.y=centre.x*factor,centre.y*factor end
    end
    return groups,"ready"
end

-- P0652: the sketch supersedes P0639 centres, not its common tile size.
-- All coordinates are integer tile pitches, with positive Y down. Each
-- pair keeps the original D-pad then face model indices. Art is bounded
-- by the box at contacts, so neither artwork nor tiles overlap.
local CONTROLLER_TOUCH_CENTRES={secondary={{0,0},{0,3}},bar4={{3,1},{5,3}},
    primary={{1,6},{4,6}},utility={{0,0},{3,0}}}
local function controllerLayoutPlan(width,height,style,positions,securePetRatio)
    local groups,reason=controllerLayoutRefinedPlan(width,height,style,positions)
    if not groups then return nil,reason end
    local byKey={};for _,g in ipairs(groups) do byKey[g.key]=g end
    local size=byKey.primary.size
    local function clamp(v,lo,hi) return math.max(lo,math.min(hi,v)) end
    local function setPosition(g,x,y)
        g.x,g.y=x,y;g.dx,g.dy=x-positions[g.key].x,y-positions[g.key].y
    end
    local function build(g,centres,ox,oy)
        local minX,maxX,minY,maxY=math.huge,-math.huge,math.huge,-math.huge
        local cells={}
        for side,c in ipairs(centres) do
            for i,d in ipairs({{-1,0},{0,-1},{1,0},{0,1}}) do
                local x,y=c[1]+d[1],c[2]+d[2]
                cells[#cells+1]={x=x,y=y,index=(side-1)*4+i}
                minX,maxX=math.min(minX,x),math.max(maxX,x)
                minY,maxY=math.min(minY,y),math.max(maxY,y)
            end
        end
        local cx,cy=(minX+maxX)/2,(minY+maxY)/2
        g.w,g.h=(maxX-minX+1)*size,(maxY-minY+1)*size
        g.gap,g.art=0,0;g.touchLayout=true;g.tiles={};g.centres={}
        for _,t in ipairs(cells) do g.tiles[#g.tiles+1]={x=(t.x-cx)*size,y=(t.y-cy)*size,index=t.index} end
        for _,c in ipairs(centres) do g.centres[#g.centres+1]={x=(c[1]-cx)*size,y=(c[2]-cy)*size} end
        setPosition(g,ox+cx*size,oy+cy*size)
    end
    -- Rigid left assembly: x [-1.5,6.5], y [-1.5,7.5] in tile units.
    -- P0653: prefer the lower-left corner before pet displacement.
    -- Preserve the lattice, tile size and pet clearance.
    local loX,hiX=3+1.5*size,width*.48-6.5*size
    local loY,hiY=3+1.5*size,height-3-7.5*size
    local pet=byKey.pet
    -- P0655: the existing secure pet owner needs a ten-cell perimeter,
    -- not the six-cell inert comparison. Preserve the same action size;
    -- account for its actual owned scale and frame-art overscan.
    if securePetRatio~=nil then
        if not layoutNumber(securePetRatio) or securePetRatio<=0 or securePetRatio>10 then return nil,"pet-radial-scale-unavailable" end
        local over=(style.artOverscan or 2)*securePetRatio
        pet.radialPitch=size+math.max(pet.gap,2*over+2)
        pet.radialRatio=securePetRatio
        pet.w,pet.h=3*pet.radialPitch+size+2*over,2*pet.radialPitch+size+2*over
    end
    local pw,ph=pet.w/2,pet.h/2
    local pl,pr=3+pw,width*.48-pw
    local pt,pb=height*.20+ph,height-3-ph
    if loX>hiX or loY>hiY or pl>pr or pt>pb then return nil,"touch-layout-no-space" end
    local wantX,wantY=loX,hiY
    local xs={clamp(wantX,loX,hiX),loX,hiX,clamp(pet.x-pw-3-6.5*size,loX,hiX),clamp(pet.x+pw+3+1.5*size,loX,hiX)}
    local ys={clamp(wantY,loY,hiY),loY,hiY,clamp(pet.y-ph-3-7.5*size,loY,hiY),clamp(pet.y+ph+3+1.5*size,loY,hiY)}
    local bx,by,bpx,bpy,cost,cornerCost
    for _,x in ipairs(xs) do for _,y in ipairs(ys) do
        local left,right=x-1.5*size,x+6.5*size
        local top,bottom=y-1.5*size,y+7.5*size
        local pxs={clamp(pet.x,pl,pr),pl,pr,clamp(left-pw-3,pl,pr),clamp(right+pw+3,pl,pr)}
        local pys={clamp(pet.y,pt,pb),pt,pb,clamp(top-ph-3,pt,pb),clamp(bottom+ph+3,pt,pb)}
        for _,px in ipairs(pxs) do for _,py in ipairs(pys) do
            if px+pw<=left-2.99 or px-pw>=right+2.99 or py+ph<=top-2.99 or py-ph>=bottom+2.99 then
                local corner=(x-wantX)^2+(y-wantY)^2
                local score=(px-pet.x)^2+(py-pet.y)^2
                if not cost or corner<cornerCost or (corner==cornerCost and score<cost) then
                    bx,by,bpx,bpy,cost,cornerCost=x,y,px,py,score,corner
                end
            end
        end end
    end end
    if not cost then return nil,"touch-layout-pet-no-space" end
    for _,key in ipairs({"secondary","bar4","primary"}) do build(byKey[key],CONTROLLER_TOUCH_CENTRES[key],bx,by) end
    setPosition(pet,bpx,bpy)
    local utility=byKey.utility
    build(utility,CONTROLLER_TOUCH_CENTRES.utility,utility.x-1.5*size,utility.y)
    -- The right utility pair is narrowed in its existing envelope. Keep
    -- the strip, pet radial, original guide anchors and aura clearance.
    return groups,"ready"
end

local CONTROLLER_SAMPLE_ICONS={
    "Spell_Nature_Lightning","Spell_Fire_FlameBolt","Spell_Shadow_ShadowBolt","Spell_Nature_HealingTouch",
    "Ability_Warrior_Charge","Spell_Nature_EarthBind","INV_Potion_54","Spell_Nature_LightningShield",
}
local CONTROLLER_PET_ICONS={"Ability_GhoulFrenzy","Ability_Hunter_BeastCall","Ability_Hunter_Pet_Bear",
    "Ability_Hunter_BeastTaming","Ability_Defend","Ability_Hunter_Pet_Wolf"}
local CONTROLLER_CORE_LABELS={"Use","Inspect","Back","Jump"}
local CONTROLLER_OTHER_LABELS={"Target","Party","Radial","Page","Focus","Menu"}
local CONTROLLER_SAMPLE_KEYS={"L","U","R","D","X","Y","B","A"}

-- P0640: same view construction, plan application and model painter for
-- accepted preview and live, mouse-disabled controller comparison.
local function controllerBuildGroups(view,style)
    view.groups={};view.guides={}
    for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
        local group=CreateFrame("Frame",nil,view);group:EnableMouse(false);group.tiles={};group.labels={}
        view.groups[recipe.key]=group
        local guide=CreateFrame("Frame",nil,view);guide:EnableMouse(false);guide:SetFrameLevel(view:GetFrameLevel()+1)
        local fill=guide:CreateTexture(nil,"BACKGROUND");fill:SetAllPoints(guide);fill:SetColorTexture(.30,.23,.12,.25)
        view.guides[recipe.key]=guide
        group:SetFrameLevel(view:GetFrameLevel()+2)
        for i=1,((recipe.shape=="strip" or recipe.shape=="radial") and 6 or 8) do
            local tile=CreateFrame("Frame",nil,group);tile:EnableMouse(false)
            local border=tile:CreateTexture(nil,"BACKGROUND");border:SetAllPoints(tile);border:SetColorTexture(.13,.11,.085,.98)
            tile.icon=tile:CreateTexture(nil,"ARTWORK");tile.icon:SetTexCoord(.08,.92,.08,.92)
            tile.art=tile:CreateTexture(nil,"OVERLAY");tile.art:SetTexture(style.assets.frame)
            tile.key=tile:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");tile.key:SetPoint("TOPRIGHT",tile,"TOPRIGHT",-1,-1)
            tile.label=tile:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");tile.label:SetPoint("CENTER",tile,"CENTER",0,0)
            tile.cooldown=CreateFrame("Cooldown",nil,tile,"CooldownFrameTemplate")
            tile.cooldown:SetAllPoints(tile.icon);tile.cooldown:SetDrawBling(false);tile.cooldown:SetDrawEdge(false)
            tile.cooldown:EnableMouse(false);tile.cooldown:Hide()
            tile.count=tile:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
            tile.count:SetPoint("BOTTOMRIGHT",tile,"BOTTOMRIGHT",-2,2);tile.count:SetTextColor(.98,.86,.63,1)
            tile.active=tile:CreateTexture(nil,"OVERLAY");tile.active:SetTexture(style.assets.checked)
            tile.active:SetAllPoints(tile);tile.active:Hide()
            -- Native glyphs sit above the cooldown swipe. Held-layer
            -- aura and individual action feedback are separate surfaces.
            local feedback=CreateFrame("Frame",nil,tile);feedback:SetAllPoints(tile)
            feedback:SetFrameLevel(tile.cooldown:GetFrameLevel()+1);feedback:EnableMouse(false)
            tile.glyph=feedback:CreateTexture(nil,"OVERLAY");tile.glyph:SetPoint("TOPRIGHT",tile,"TOPRIGHT",1,1);tile.glyph:Hide()
            -- P0643: restore the accepted P0641 held-layer outline.
            tile.layerFocus={}
            for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
                local line=feedback:CreateTexture(nil,"OVERLAY");line:SetColorTexture(1,.79,.32,.96)
                if edge=="TOP" or edge=="BOTTOM" then
                    line:SetPoint(edge.."LEFT",tile,edge.."LEFT",0,0);line:SetPoint(edge.."RIGHT",tile,edge.."RIGHT",0,0);line:SetHeight(2)
                else
                    line:SetPoint("TOP"..edge,tile,"TOP"..edge,0,0);line:SetPoint("BOTTOM"..edge,tile,"BOTTOM"..edge,0,0);line:SetWidth(2)
                end
                line:Hide();tile.layerFocus[#tile.layerFocus+1]=line
            end
            -- A separate, pale inner press wash and edge sit above the
            -- cooldown but below the device glyph. No layer-wide press art.
            tile.pressFeedback={}
            local wash=feedback:CreateTexture(nil,"ARTWORK")
            wash:SetAllPoints(tile.icon);wash:SetColorTexture(1,.96,.78,.30)
            wash:Hide();tile.pressFeedback[1]=wash
            for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
                local line=feedback:CreateTexture(nil,"ARTWORK",nil,1);line:SetColorTexture(1,.96,.78,.95)
                if edge=="TOP" or edge=="BOTTOM" then
                    local y=edge=="TOP" and -4 or 4
                    line:SetPoint(edge.."LEFT",tile,edge.."LEFT",4,y);line:SetPoint(edge.."RIGHT",tile,edge.."RIGHT",-4,y);line:SetHeight(3)
                else
                    local x=edge=="LEFT" and 4 or -4
                    line:SetPoint("TOP"..edge,tile,"TOP"..edge,x,-4);line:SetPoint("BOTTOM"..edge,tile,"BOTTOM"..edge,x,4);line:SetWidth(3)
                end
                line:Hide();tile.pressFeedback[#tile.pressFeedback+1]=line
            end
            group.tiles[i]=tile
        end
        for i=1,2 do
            local label=group:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
            label:SetTextColor(.98,.80,.49,1);group.labels[i]=label
        end
    end
end
local function controllerApplyPlan(view,plan,style)
    for _,item in ipairs(plan) do
        local group=view.groups[item.key];group:SetSize(item.w,item.h);group:ClearAllPoints()
        group:SetPoint("CENTER",item.anchor,"CENTER",item.dx,-item.dy)
        local guide=view.guides[item.key];guide:SetSize(item.keyboardW,item.keyboardH);guide:ClearAllPoints()
        guide:SetPoint("CENTER",item.anchor,"CENTER",0,0);guide:Hide()
        for i,node in ipairs(item.tiles) do
            local tile=group.tiles[i];tile:SetSize(item.size,item.size);tile:ClearAllPoints();tile:SetPoint("CENTER",group,"CENTER",node.x,-node.y)
            local inset=style.iconInset*item.size/style.buttonSize
            tile.icon:ClearAllPoints();tile.icon:SetPoint("TOPLEFT",tile,"TOPLEFT",inset,-inset);tile.icon:SetPoint("BOTTOMRIGHT",tile,"BOTTOMRIGHT",-inset,inset)
            tile.art:ClearAllPoints();tile.art:SetPoint("TOPLEFT",tile,"TOPLEFT",-item.art,item.art);tile.art:SetPoint("BOTTOMRIGHT",tile,"BOTTOMRIGHT",item.art,-item.art)
            tile.label:SetWidth(item.size-2);tile.label:SetWordWrap(false)
            tile.count:SetWidth(item.size-2);tile.count:SetWordWrap(false)
            tile.glyph:SetSize(item.size*.68,item.size*.68)
            -- Font size scales with the compact visual tile, not native UI.
            local font=tile.label:GetFont();tile.label:SetFont(font,math.max(6,math.min(11,item.size*.27)),"")
            local keyFont=tile.key:GetFont();tile.key:SetFont(keyFont,math.max(7,math.min(11,item.size*.3)),"OUTLINE")
            tile.count:SetFont(keyFont,math.max(7,math.min(11,item.size*.3)),"OUTLINE")
        end
        for i,label in ipairs(group.labels) do
            label:ClearAllPoints()
            if item.centres[i] and not item.touchLayout then
                label:SetPoint("CENTER",group,"CENTER",item.centres[i].x,-item.centres[i].y)
                label:SetText(item.key=="primary" and (i==1 and "D-pad" or "Face") or (item.key=="utility" and (i==1 and "L2" or "R2") or item.caption));label:Show()
                local font=label:GetFont();label:SetFont(font,math.max(7,math.min(12,item.size*.32)),"OUTLINE")
            elseif item.centres[i] and item.touchLayout and item.key~="primary" then
                -- P0654: label the two empty centres of each modifier layer.
                label:SetPoint("CENTER",group,"CENTER",item.centres[i].x,-item.centres[i].y)
                label:SetText(item.key=="utility" and "R2+L2" or item.caption)
                label:SetWidth(item.size-2);label:SetWordWrap(false)
                local font=label:GetFont();label:SetFont(font,math.max(7,math.min(11,item.size*.24)),"OUTLINE")
                label:Show()
            else label:Hide() end
        end
    end
end
local function controllerPaintModel(view,model)
    local glyphRequests=0
    for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
        local group=view.groups[recipe.key]
        local rows=model[recipe.key]
        group:SetShown(rows~=nil)
        for i,tile in ipairs(group.tiles) do
            if view.paintAbort then return glyphRequests end
            local row=rows and rows[i]
            tile:SetShown(row~=nil)
            if row then
                tile.key:SetText(row.glyph and "" or (row.key or ""));tile.label:SetText(row.label or "")
                if row.glyph then
                    local ok=pcall(tile.glyph.SetAtlas,tile.glyph,row.glyph,false)
                    tile.glyph:SetShown(ok)
                    if ok then glyphRequests=glyphRequests+1 end
                else tile.glyph:Hide() end
                if row.texture then tile.icon:SetTexture(row.texture)
                else tile.icon:SetColorTexture(.05,.037,.025,1) end
                local color=row.color
                if color then tile.icon:SetVertexColor(color[1],color[2],color[3],1)
                else tile.icon:SetVertexColor(1,1,1,1) end
                tile.count:SetText(row.count or "")
                tile.active:SetShown(row.active==true)
                -- Duration object is not inspected; use the engine's existing
                -- duration display setter only on the owned cooldown widget.
                local ok,combat=pcall(InCombatLockdown)
                if row.duration and ok and mapOrdinary(combat) and combat==false then
                    view.paintOperation="cooldown-duration"
                    tile.cooldown:SetCooldownFromDurationObject(row.duration,true)
                    view.paintOperation=nil
                    if view.paintAbort then return glyphRequests end
                    tile.cooldown:Show()
                elseif row.combatCooldown==true and ok and mapOrdinary(combat) and combat==true then
                    -- P0664: slot is adapter-owned ordinary identity. Pass
                    -- duration directly to the engine; do not inspect it.
                    view.paintOperation="combat-cooldown-query"
                    local duration=C_ActionBar.GetActionCooldownDuration(row.slot)
                    if view.paintAbort then return glyphRequests end
                    view.paintOperation="combat-cooldown-transfer"
                    tile.cooldown:SetCooldownFromDurationObject(duration,true)
                    if view.paintAbort then return glyphRequests end
                    view.paintOperation=nil
                    tile.cooldown:Show()
                    view.combatCooldownTransfers=(view.combatCooldownTransfers or 0)+1
                else tile.cooldown:Hide() end
            else
                tile.cooldown:Hide();tile.active:Hide();tile.count:SetText("");tile.glyph:Hide()
                for _,region in ipairs(tile.pressFeedback) do region:Hide() end
            end
        end
    end
    return glyphRequests
end
local function controllerHighlightLayer(view,selected)
    for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
        local group=view.groups[recipe.key]
        for _,tile in ipairs(group.tiles) do
            for _,line in ipairs(tile.layerFocus) do line:SetShown(selected==recipe.key) end
        end
        for _,label in ipairs(group.labels) do
            if selected==recipe.key then label:SetTextColor(1,.85,.52,1) else label:SetTextColor(.98,.80,.49,1) end
        end
    end
end
local function controllerPressed(view,layer,index,pressed)
    local group=view.groups and view.groups[layer]
    local tile=group and group.tiles and group.tiles[index]
    if not tile or not tile.pressFeedback then return end
    for _,region in ipairs(tile.pressFeedback) do region:SetShown(pressed==true) end
end
local function controllerClearPressed(view)
    for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
        local group=view.groups and view.groups[recipe.key]
        for i in ipairs(group and group.tiles or {}) do controllerPressed(view,recipe.key,i,false) end
    end
end
local function controllerFixture()
    local model={}
    for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
        local rows={};model[recipe.key]=rows
        for i=1,((recipe.shape=="strip" or recipe.shape=="radial") and 6 or 8) do
            local core=recipe.key=="primary" and i>4
            local row={key=(recipe.shape~="strip" and recipe.shape~="radial") and CONTROLLER_SAMPLE_KEYS[i] or ""}
            if core or recipe.shape=="strip" then row.label=core and CONTROLLER_CORE_LABELS[i-4] or CONTROLLER_OTHER_LABELS[i]
            else row.texture="Interface\\Icons\\"..(recipe.shape=="radial" and CONTROLLER_PET_ICONS[i] or CONTROLLER_SAMPLE_ICONS[i]) end
            rows[i]=row
        end
    end
    return model
end
Logres.ControllerHUDVisual={Build=controllerBuildGroups,ApplyPlan=controllerApplyPlan,Paint=controllerPaintModel,
    Plan=function(securePetRatio)
        local ok,w,h=pcall(function() return UIParent:GetWidth(),UIParent:GetHeight() end)
        if not ok or not mapOrdinary(w) or not mapOrdinary(h) then return nil,"viewport-unavailable" end
        local positions=controllerLayoutPositions()
        if not positions then return nil,"anchor-geometry-unavailable" end
        if securePetRatio then return controllerLayoutPlan(w,h,Logres.Theme.action,positions,securePetRatio) end
        return controllerLayoutPlan(w,h,Logres.Theme.action,positions)
    end,
    Recipes=CONTROLLER_LAYOUT_RECIPES,Highlight=controllerHighlightLayer,
    Pressed=controllerPressed,ClearPressed=controllerClearPressed}

function Panel:CloseControllerLayoutPreview()
    local view=self.controllerLayoutPreview
    if not view then return end
    local unsubscribe=self.controllerLayoutUnsubscribe;self.controllerLayoutUnsubscribe=nil
    if unsubscribe then pcall(unsubscribe) end
    view:UnregisterAllEvents();view:Hide()
end

function Panel:OpenControllerLayoutPreview()
    if not Logres.ControllerFoundation:CanPreview() or self.activePhase~="H" or self.h2MapMode
        or not self.frame:IsShown() then return false,"preview-context-refused" end
    if self.controllerLayoutBlocked then return false,"preview-setup-refused-until-reload" end
    local style=Logres.Theme.action
    local ok,w,h=pcall(function() return UIParent:GetWidth(),UIParent:GetHeight() end)
    if not ok or not mapOrdinary(w) or not mapOrdinary(h) then return false,"viewport-unavailable" end
    local positions=controllerLayoutPositions()
    if not positions then return false,"anchor-geometry-unavailable" end
    local plan,reason=controllerLayoutPlan(w,h,style,positions)
    if not plan then return false,reason end
    if Logres.ControllerHUDLive then Logres.ControllerHUDLive:Stop("preview-opened") end
    self:CloseControllerPreview("layout-preview")
    self:CloseControllerLayoutPreview()
    local built=pcall(function()
        if not self.controllerLayoutPreview then
            -- This canvas is intentionally UIParent-owned, not a scaled
            -- child of LogresDevPanel. Preserve panel lifecycle explicitly.
            local view=CreateFrame("Frame",nil,UIParent)
            self.controllerLayoutPreview=view;view:Hide();view:SetAllPoints(UIParent)
            self.frame:HookScript("OnHide",function() self:CloseControllerLayoutPreview() end)
            view:SetFrameStrata("FULLSCREEN_DIALOG");view:EnableMouse(true)
            local bg=view:CreateTexture(nil,"BACKGROUND");bg:SetAllPoints(view);bg:SetColorTexture(.055,.043,.028,1)
            local title=view:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
            title:SetPoint("TOP",view,"TOP",0,-22);title:SetText("Logres — controller action layout")
            local note=view:CreateFontString(nil,"OVERLAY","GameFontHighlight")
            note:SetPoint("TOP",title,"BOTTOM",0,-10)
            note:SetText("Inert preview • Live keyboard anchors • Mock icons and prompts")
            local compass=view:CreateFontString(nil,"OVERLAY","GameFontDisable")
            compass:SetPoint("TOP",note,"BOTTOM",0,-84);compass:SetText("N     •     NE     •     E")
            local centre=view:CreateFontString(nil,"OVERLAY","GameFontDisable")
            centre:SetPoint("CENTER",view,"CENTER",0,0);centre:SetText("World view — unchanged")
            local status=view:CreateFontString(nil,"OVERLAY","GameFontDisable")
            status:SetText("Player status — unchanged");view.status=status
            controllerBuildGroups(view,style)
            local controls=CreateFrame("Frame",nil,view);controls:SetSize(600,50);controls:SetPoint("TOP",note,"BOTTOM",0,-12)
            local stateText=controls:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall");stateText:SetPoint("TOP",controls,"TOP",0,0)
            local function showState(state)
                stateText:SetText(state=="rest" and "Rest sample — actions faded" or ("Combat sample — "..state))
                for _,recipe in ipairs(CONTROLLER_LAYOUT_RECIPES) do
                    local active=(state=="L2" and recipe.key=="secondary") or (state=="R2" and recipe.key=="bar4")
                        or (state=="Both" and recipe.key=="utility")
                    view.groups[recipe.key]:SetAlpha(state=="rest" and 0 or (active and 1 or recipe.alpha))
                end
                controllerHighlightLayer(view,({Combat="primary",L2="secondary",R2="bar4",Both="utility"})[state])
            end
            view.showState=showState
            local choices={"Combat","L2","R2","Both","Rest","Boxes","Close"}
            for i,text in ipairs(choices) do
                local button=CreateFrame("Button",nil,controls,"UIPanelButtonTemplate");button:SetSize(80,22)
                button:SetPoint("BOTTOMLEFT",controls,"BOTTOMLEFT",(i-1)*85,0);button:SetText(text)
                button:SetScript("OnClick",function()
                    if text=="Close" then self:CloseControllerLayoutPreview()
                    elseif text=="Boxes" then
                        view.guidesVisible=not view.guidesVisible
                        for _,guide in pairs(view.guides) do guide:SetShown(view.guidesVisible) end
                    else showState(text=="Rest" and "rest" or text) end
                end)
            end
            view:SetScript("OnHide",function() self:CloseControllerLayoutPreview() end)
            view:SetScript("OnEvent",function() self:CloseControllerLayoutPreview() end)
        end
        local view=self.controllerLayoutPreview
        view.status:ClearAllPoints();view.status:SetPoint("CENTER",view,"BOTTOM",0,h*.10)
        controllerApplyPlan(view,plan,style)
        controllerPaintModel(view,controllerFixture())
        view.guidesVisible=false;view.showState("Combat")
        for _,event in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","GAME_PAD_DISCONNECTED"}) do view:RegisterEvent(event) end
        self.controllerLayoutUnsubscribe=Logres:SubscribePreferences(function(current)
            if current.immersionEnabled~=true then self:CloseControllerLayoutPreview() end
        end)
        view:Show()
    end)
    if not built then
        self.controllerLayoutBlocked=true;self:CloseControllerLayoutPreview();return false,"preview-setup-refused"
    end
    return true,"inert-layout-preview"
end
-- End P0634 controller action layout preview.

-- Native-control labels report only addon-owned manual intent, never
-- Blizzard frame presentation or secret-capable native state.
function Panel:UpdateNativeAccessLabels()
    if not self.nativeAccessButtons then return end
    local native = Logres:GetModule("NativeAccess")
    local surfaces = Logres:GetModule("NativeSurfaceReplacement")
    local domains = {"navigation", "objectives", "progress", "menu", "casts"}
    local allOpen = true
    for _, domain in ipairs(domains) do
        if not native.manualOpen[domain] then allOpen = false end
    end
    for index, button in ipairs(self.nativeAccessButtons) do
        local entry = NATIVE_ACCESS_ACTIONS[index]
        local open
        if entry.domain == "chat" then
            local quiet = Logres:GetModule("QuietMode")
            button:SetText("Chat [" .. (quiet.manualOpen and "SHOW" or "AUTO") .. "]")
        elseif entry.domain == "all" then
            open = allOpen
        elseif index <= 6 then
            open = native.manualOpen[entry.domain] == true
        elseif entry.domain ~= "pet" then
            open = surfaces.manual[entry.domain] == true
        end
        if entry.domain ~= "chat" then
            button:SetText(entry.label .. (open and " [OPEN]" or ""))
        end
    end
end

-- The preview collection intentionally lives in a single tab, but more than
-- 18 visual states require paging instead of offscreen, unreachable buttons.
function Panel:CreatePreviewPager(frame)
    self.previewPrevious = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    self.previewPrevious:SetSize(66, 22)
    self.previewPrevious:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -176, -94)
    self.previewPrevious:SetText("Previous")
    self.previewPrevious:SetScript("OnClick", function()
        self.previewPage = math.max(1, self.previewPage - 1)
        self:RefreshActionButtons()
    end)
    self.previewNext = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    self.previewNext:SetSize(66, 22)
    self.previewNext:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -20, -94)
    self.previewNext:SetText("Next")
    self.previewNext:SetScript("OnClick", function()
        self.previewPage = self.previewPage + 1
        self:RefreshActionButtons()
    end)
    self.previewPageLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    self.previewPageLabel:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -93, -98)
    self.previewPageLabel:SetWidth(74)
    self.previewPageLabel:SetJustifyH("CENTER")
    self.previewPrevious:Hide()
    self.previewNext:Hide()
    self.previewPageLabel:Hide()
end

function Panel:UpdatePreviewPager(total)
    local show = self.activePhase == "P" or self.activePhase == "H"
    show = show or self.activePhase == "M"
    self.previewPrevious:SetShown(show)
    self.previewNext:SetShown(show)
    self.previewPageLabel:SetShown(show)
    if not show then return end
    local pages = math.max(1, math.ceil(total / PREVIEW_PAGE_SIZE))
    self.previewPage = math.max(1, math.min(self.previewPage, pages))
    self.previewPageLabel:SetText(tostring(self.previewPage) .. " / " .. tostring(pages))
    self.previewPrevious:SetEnabled(self.previewPage > 1)
    self.previewNext:SetEnabled(self.previewPage < pages)
end

function Panel:CreatePhaseTabs()
    for index = 1, #PHASES do
        local definition = PHASES[index]
        local button = CreateFrame("Button", nil, self.tabHost, "UIPanelButtonTemplate")
        button:SetSize(TAB_WIDTH, TAB_HEIGHT)
        button:SetPoint(
            "TOPLEFT",
            self.tabHost,
            "TOPLEFT",
            (index - 1) * (TAB_WIDTH + TAB_GAP),
            0
        )
        button:SetText(definition.id)
        button:SetScript("OnClick", function()
            self:SetActivePhase(definition.id)
        end)
        self.phaseTabs[index] = {
            definition = definition,
            button = button,
        }
    end
end

function Panel:RefreshPhaseTabs()
    for index = 1, #self.phaseTabs do
        local tab = self.phaseTabs[index]
        if tab.definition.id == self.activePhase then
            tab.button:LockHighlight()
        else
            tab.button:UnlockHighlight()
        end
    end
end

function Panel:SetActivePhase(phase)
    if self.controllerPreview and phase~="H" then self:CloseControllerPreview("phase-change") end
    if not PHASE_BY_ID[phase] then
        phase = DEFAULT_PHASE
    end

    if self.h2MapMode and phase ~= "H" then
        self:SetH2MapMode(false)
    end
    if (phase == "P" or phase == "H") and self.activePhase ~= phase then
        self.previewPage = 1
    end
    if phase == "M" and self.activePhase ~= "M" then
        self.previewPage = 1
    end
    self.activePhase = phase
    self.h2MapButton:SetShown(phase == "H")
    self.mappingHideButton:SetShown(phase == "M")
    self.phaseTitle:SetText(PHASE_BY_ID[phase].title)
    self:RefreshPhaseTabs()
    self:RefreshActionButtons()
end

-- P0279 M tab: independently paginated, read-only verification overlay.
function Panel:RunMappingSelection(entry)
    local run = self:BeginDiagnosticRun("mapping " .. entry.id)
    self:AddResult("Logres mapping: " .. entry.id .. " | service=" .. entry.service
        .. " role=" .. entry.role .. " | source=" .. entry.evidence
        .. " | " .. entry.state .. " | path=" .. (entry.nativePath or "UNMAPPED"), run)
    local ok, why = Logres.MappingInspector.Highlight(entry.id)
    local result = ok and "HIGHLIGHTED" or (why == "UNMAPPED" and "UNMAPPED" or "DEFERRED")
    self:AddResult("Logres mapping highlight: " .. result
        .. " (reason=" .. tostring(why) .. ")", run)
end

function Panel:RefreshMappingButtons()
    local entries = Logres.MappingInspector.Entries()
    self:UpdatePreviewPager(#entries)
    self.emptyLabel:SetShown(#entries == 0)
    local first = (self.previewPage - 1) * PREVIEW_PAGE_SIZE + 1
    local last = math.min(#entries, first + PREVIEW_PAGE_SIZE - 1)
    for index = first, last do
        local entry = entries[index]
        local button = CreateFrame("Button", nil, self.buttonHost, "UIPanelButtonTemplate")
        local offset = index - first
        button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
        button:SetPoint("TOPLEFT", self.buttonHost, "TOPLEFT",
            (offset % BUTTON_COLUMNS) * (BUTTON_WIDTH + BUTTON_GAP_X),
            -math.floor(offset / BUTTON_COLUMNS) * (BUTTON_HEIGHT + BUTTON_GAP_Y))
        button:SetText(entry.service .. ": " .. entry.label)
        button:SetScript("OnClick", function() self:RunMappingSelection(entry) end)
        self.actionButtons[#self.actionButtons + 1] = button
    end
end

function Panel:RefreshActionButtons()
    self:CloseControllerLayoutPreview()
    if self.controllerPreview then self:CloseControllerPreview("panel-refresh") end
    local actions = Logres:GetDevPanelActions()
    local visible = {}
    for index = 1, #actions do
        local action = actions[index]
        if action.phase == self.activePhase then
            visible[#visible + 1] = action
        end
    end

    for index = 1, #self.actionButtons do
        self.actionButtons[index]:Hide()
        self.actionButtons[index] = nil
    end
    self.nativeAccessButtons = nil

    if self.activePhase == "N" then
        -- Nine existing stock controls plus the Quiet Mode chat override.
        -- All buttons are children of the closable panel, not the HUD.
        self.nativeAccessButtons = {}
        self:UpdatePreviewPager(0)
        self.emptyLabel:Hide()
        for index, entry in ipairs(NATIVE_ACCESS_ACTIONS) do
            local button = CreateFrame("Button", nil, self.buttonHost, "UIPanelButtonTemplate")
            local offset = index - 1
            button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
            button:SetPoint("TOPLEFT", self.buttonHost, "TOPLEFT",
                (offset % BUTTON_COLUMNS) * (BUTTON_WIDTH + BUTTON_GAP_X),
                -math.floor(offset / BUTTON_COLUMNS) * (BUTTON_HEIGHT + BUTTON_GAP_Y))
            button:SetText(entry.label)
            button:SetScript("OnClick", function()
                self:RunCommand(entry.command)
                self:UpdateNativeAccessLabels()
            end)
            self.actionButtons[#self.actionButtons + 1] = button
            self.nativeAccessButtons[index] = button
        end
        self:UpdateNativeAccessLabels()
        return
    end

    if self.activePhase == "M" then
        self:RefreshMappingButtons()
        return
    end
    if self.activePhase == "P" then
        -- Stable alphabetical order keeps previews searchable across pages.
        table.sort(visible, function(a, b) return a.label < b.label end)
    end
    if self.activePhase == "H" then
        -- Both live read-only and native skin ON/OFF remain on the first H page.
        -- Keep the rest of H in its original registration order.
        local leading, remainder = {}, {}
        for i = 1, #visible do
            local item = visible[i]
            if item.id == "nativeTrainerLiveOn" or item.id == "nativeTrainerLiveOff"
                or item.id == "nativeTrainerSkinOn" or item.id == "nativeTrainerSkinOff" then
                leading[#leading + 1] = item
            else
                remainder[#remainder + 1] = item
            end
        end
        visible = {}
        for i = 1, #leading do visible[#visible + 1] = leading[i] end
        -- Keep the trial immediately visible on H page one, rather than
        -- asking the player to read or type slash commands in chat.
        for i = 1, #WORLD_TRIAL_PANEL_ACTIONS do
            visible[#visible + 1] = WORLD_TRIAL_PANEL_ACTIONS[i]
        end
        visible[#visible + 1] = {label="Controller Check",command="controllercheck"}
        visible[#visible + 1] = {label="Controller Preview",command="controllerpreview"}
        visible[#visible + 1] = {label="Controller HUD Preview",command="controllerlayoutpreview"}
        visible[#visible + 1] = {label="Controller HUD Live",command="controllerhudlive"}
        visible[#visible + 1] = {label="Controller HUD Fade",command="controllerhudfade"}
        visible[#visible + 1] = {label="Radial Map Trial",command="controllerradialtrial"}
        visible[#visible + 1] = {label="Radial Direct Trial",command="controllerradialdirect"}
        visible[#visible + 1] = {label="Radial Repeat Trial",command="controllerradialrepeat"}
        visible[#visible + 1] = {label="Radial Auto Route",command="controllerradialauto"}
        for i = 1, #remainder do visible[#visible + 1] = remainder[i] end
    end
    if self.activePhase == "P" or self.activePhase == "H" then
        self:UpdatePreviewPager(#visible)
    else
        self:UpdatePreviewPager(0)
        if #visible > MAX_ACTIONS_PER_PHASE then
            self:AddResult(string.format(
                "Panel phase %s has %s actions; static contract allows %s.",
                tostring(self.activePhase), tostring(#visible),
                tostring(MAX_ACTIONS_PER_PHASE)
            ))
        end
    end

    self.emptyLabel:SetShown(#visible == 0)
    if #visible == 0 then return end
    local first = 1
    local last = #visible
    if self.activePhase == "P" or self.activePhase == "H" then
        local first = (self.previewPage - 1) * PREVIEW_PAGE_SIZE + 1
        local last = math.min(#visible, first + PREVIEW_PAGE_SIZE - 1)
        -- Keep both indices scoped to the same page, never draw beyond row 6.
        for index = first, last do
            local action = visible[index]
            local button = CreateFrame("Button", nil, self.buttonHost, "UIPanelButtonTemplate")
            local zeroIndex = index - first
            local column = zeroIndex % BUTTON_COLUMNS
            local row = math.floor(zeroIndex / BUTTON_COLUMNS)
            button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
            button:SetPoint("TOPLEFT", self.buttonHost, "TOPLEFT",
                column * (BUTTON_WIDTH + BUTTON_GAP_X),
                -(row * (BUTTON_HEIGHT + BUTTON_GAP_Y)))
            button:SetText(action.label)
            button:SetScript("OnClick", function()
                self:RunCommand(action.command)
            end)
            self.actionButtons[#self.actionButtons + 1] = button
        end
        return
    end
    for index = first, last do
        local action = visible[index]
        local button = CreateFrame("Button", nil, self.buttonHost, "UIPanelButtonTemplate")
        local zeroIndex = index - 1
        local column = zeroIndex % BUTTON_COLUMNS
        local row = math.floor(zeroIndex / BUTTON_COLUMNS)
        button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
        button:SetPoint("TOPLEFT", self.buttonHost, "TOPLEFT",
            column * (BUTTON_WIDTH + BUTTON_GAP_X),
            -(row * (BUTTON_HEIGHT + BUTTON_GAP_Y)))
        button:SetText(action.label)
        button:SetScript("OnClick", function()
            self:RunCommand(action.command)
        end)
        self.actionButtons[#self.actionButtons + 1] = button
    end
end

-- P0194 R3: dedicated H.2 panel screen-map view. This is a read-only
-- calibration aid; drawn box bounds do not resize any gameplay controls.
createH2PanelBox = function(canvas, r, g, b, alpha, labeled)
    local box = CreateFrame("Frame", nil, canvas)
    box:EnableMouse(false)
    local fill = box:CreateTexture(nil, "BACKGROUND")
    fill:SetAllPoints(box)
    fill:SetColorTexture(r, g, b, alpha)
    local function line(first, second, isHorizontal)
        local texture = box:CreateTexture(nil, "BORDER")
        texture:SetColorTexture(r, g, b, 0.95)
        texture:SetPoint(first, box, first, 0, 0)
        texture:SetPoint(second, box, second, 0, 0)
        if isHorizontal then texture:SetHeight(1) else texture:SetWidth(1) end
    end
    line("TOPLEFT", "TOPRIGHT", true)
    line("BOTTOMLEFT", "BOTTOMRIGHT", true)
    line("TOPLEFT", "BOTTOMLEFT", false)
    line("TOPRIGHT", "BOTTOMRIGHT", false)
    if labeled then
        local label = box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        label:SetPoint("TOPLEFT", box, "TOPLEFT", 2, -1)
        label:SetJustifyH("LEFT")
        label:SetTextColor(r, g, b, 1)
        box.label = label
    end
    box:Hide()
    return box
end

local function putH2PanelBox(box, canvas, x, y, width, height, label)
    box:ClearAllPoints()
    box:SetPoint("TOPLEFT", canvas, "TOPLEFT",
        canvas:GetWidth() * x / 100, -canvas:GetHeight() * y / 100)
    box:SetSize(canvas:GetWidth() * width / 100,
        canvas:GetHeight() * height / 100)
    if box.label then box.label:SetText(label) end
    box:Show()
end

function Panel:RefreshH2Map()
    if not self.h2MapCanvas then return end
    local plan = Logres.Layout.GetH2ScreenMapPlan()
    -- Blue projects the approved anchor using the source-owned grid or
    -- intrinsic frame dimensions. Historical envelopes are fallback only.
    -- Gold remains independent read-only addon-frame measurement.
    local report = Logres.Layout.GetH2ScreenMapAudit()
    for index = 1, #plan do
        local entry = plan[index]
        putH2PanelBox(self.h2MapPlanned[index], self.h2MapCanvas,
            entry.x, entry.y, entry.w, entry.h, entry.id)
        local row = report.rows[index]
        if row and row.state == "MEASURED" then
            putH2PanelBox(self.h2MapMeasured[index], self.h2MapCanvas,
                row.x, row.y, row.w, row.h, nil)
        else
            self.h2MapMeasured[index]:Hide()
        end
    end
    self.h2MapInfo:SetText(string.format(
        "Actual: %d/%d measured | %d missing | %d deferred | %s",
        report.measured, report.total, report.missing, report.deferred,
        report.reason))
end

function Panel:SetH2MapMode(visible)
    if visible then self:CloseControllerLayoutPreview() end
    if visible and self.controllerPreview then self:CloseControllerPreview("mapping-opened") end
    self.h2MapMode = visible == true and self.activePhase == "H"
    local view = self.h2MapMode
    self.buttonHost:SetShown(not view)
    self.emptyLabel:SetShown(false)
    self.resultsBackground:SetShown(not view)
    self.results:SetShown(not view)
    self.clearButton:SetShown(not view)
    self.hint:SetShown(not view)
    self.h2MapHost:SetShown(view)
    self.h2MapButton:SetText(view and "Back to H" or "H.2 Map")
    if view then self:RefreshH2Map() end
end

function Panel:SetH2OverlayVisible(visible)
    local ok, reason = Logres.Layout.SetH2MapVisible(visible)
    self.h2MapOverlayInfo:SetText((ok and "Overlay: " or "Overlay deferred: ")
        .. tostring(reason))
    self:RefreshH2Map()
end

function Logres:ShowDevPanel()
    local panel = self:GetModule("DevPanel")
    self:InitializeModule("DevPanel")
    panel:SetActivePhase(panel.activePhase or DEFAULT_PHASE)
    panel.frame:Show()
end

function Logres:HideDevPanel()
    local panel = self:GetModule("DevPanel")
    self:InitializeModule("DevPanel")
    panel.frame:Hide()
end

function Logres:ToggleDevPanel()
    local panel = self:GetModule("DevPanel")
    self:InitializeModule("DevPanel")
    panel:SetActivePhase(panel.activePhase or DEFAULT_PHASE)

    if panel.frame:IsShown() then
        panel.frame:Hide()
    else
        panel.frame:Show()
    end
end
