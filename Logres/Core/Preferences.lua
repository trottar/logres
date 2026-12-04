local _, Logres = ...

local preferenceRevision = 0
local preferenceListeners = {}
local preferenceDispatchDepth = 0
local preferenceListenersDirty = false

local function compactPreferenceListeners()
    if not preferenceListenersDirty then return end
    local write = 1
    for read = 1, #preferenceListeners do
        local subscription = preferenceListeners[read]
        if subscription.active then
            preferenceListeners[write] = subscription
            write = write + 1
        end
    end
    for index = write, #preferenceListeners do
        preferenceListeners[index] = nil
    end
    preferenceListenersDirty = false
end

local PREFERENCE_SPECS = {
    immersionEnabled = {
        valueType = "boolean",
    },
    activeQuestEnabled = {
        valueType = "boolean",
    },
    worldEnemyEnabled = {
        valueType = "boolean",
    },
    screenSpaceEnemyFrameEnabled = {
        valueType = "boolean",
    },
}

-- P0522: flat scalar settings preserve existing schema-3 saves and snapshot isolation.
local AMBIENT_NPC_CATEGORIES = {"quest", "flight", "inn", "repair", "vendor", "trainer", "banker", "auction", "stable", "battle", "healer", "guide", "tabard", "petition", "barber", "reforge", "transmog"}
-- P0575: chart-only categories do not change the compass's 17-category policy.
local CHART_TRACKING_KEYS = {"chartMailbox", "chartClassTrainer", "chartProfessionTrainer", "chartOtherServices", "chartLowLevelQuests"}
local CHART_SHARED_ROLES = {"auction", "banker", "battle", "inn", "repair", "stable", "flight"}
local CHART_TRACKING_SET = {}
for _, key in ipairs(CHART_TRACKING_KEYS) do
    CHART_TRACKING_SET[key] = true
    PREFERENCE_SPECS[key] = {valueType = "boolean"}
end
local AMBIENT_RADIUS_DEFAULT, AMBIENT_RADIUS_MIN, AMBIENT_RADIUS_MAX = 50, 10, 200
PREFERENCE_SPECS.ambientNPCRadius = {valueType = "number"}
for _, kind in ipairs(AMBIENT_NPC_CATEGORIES) do
    PREFERENCE_SPECS["ambientNPC_" .. kind] = {valueType = "boolean"}
end

local function validAmbientRadius(value)
    return type(value) == "number" and value >= AMBIENT_RADIUS_MIN
        and value <= AMBIENT_RADIUS_MAX and value == math.floor(value)
end

local function isAmbientPreference(name)
    return name == "ambientNPCRadius" or name:sub(1, 11) == "ambientNPC_"
end

local function readPreferenceValue(name)
    local value = Logres.db.settings[name]
    if name == "ambientNPCRadius" then
        return validAmbientRadius(value) and value or AMBIENT_RADIUS_DEFAULT
    elseif name:sub(1, 11) == "ambientNPC_" then
        return value ~= false
    elseif CHART_TRACKING_SET[name] then
        if type(value) == "boolean" then return value end
        if name == "chartClassTrainer" or name == "chartProfessionTrainer" then
            return Logres.db.settings.ambientNPC_trainer ~= false
        end
        return name ~= "chartLowLevelQuests"
    end
    return value
end

local function requireDatabase()
    if not Logres.db or not Logres.db.settings then
        error("Logres preferences require an initialized database")
    end
end

local function requirePreference(name)
    local spec = PREFERENCE_SPECS[name]
    if not spec then
        error("Unknown Logres preference: " .. tostring(name))
    end
    return spec
end

local function copyPreferences()
    requireDatabase()

    local result = {
        revision = preferenceRevision,
        immersionEnabled = Logres.db.settings.immersionEnabled and true or false,
        activeQuestEnabled = Logres.db.settings.activeQuestEnabled and true or false,
        worldEnemyEnabled = Logres.db.settings.worldEnemyEnabled == true,
        screenSpaceEnemyFrameEnabled = Logres.db.settings.screenSpaceEnemyFrameEnabled == true,
    }
    result.ambientNPCRadius = readPreferenceValue("ambientNPCRadius")
    for _, kind in ipairs(AMBIENT_NPC_CATEGORIES) do
        local key = "ambientNPC_" .. kind
        result[key] = readPreferenceValue(key)
    end
    for _, key in ipairs(CHART_TRACKING_KEYS) do result[key] = readPreferenceValue(key) end
    return result
end

function Logres:GetChartTrackingPolicy()
    requireDatabase()
    local policy = {enabled = {}, includeTrivial = readPreferenceValue("chartLowLevelQuests")}
    for _, kind in ipairs(CHART_SHARED_ROLES) do
        policy.enabled[kind] = readPreferenceValue("ambientNPC_" .. kind)
    end
    policy.enabled.mailbox = readPreferenceValue("chartMailbox")
    policy.enabled.classTrainer = readPreferenceValue("chartClassTrainer")
    policy.enabled.professionTrainer = readPreferenceValue("chartProfessionTrainer")
    local other = readPreferenceValue("chartOtherServices")
    -- Retain the old supplementary categories as an explicit optional layer.
    for _, kind in ipairs({"vendor", "healer", "guide", "tabard", "petition", "barber", "reforge", "transmog", "trainer"}) do
        policy.enabled[kind] = other and readPreferenceValue("ambientNPC_" .. kind)
    end
    return policy
end

function Logres:GetAmbientNPCPolicy()
    requireDatabase()
    local policy = {radius = readPreferenceValue("ambientNPCRadius"), enabled = {}}
    for _, kind in ipairs(AMBIENT_NPC_CATEGORIES) do
        policy.enabled[kind] = readPreferenceValue("ambientNPC_" .. kind)
    end
    return policy
end

function Logres:GetAmbientNPCCategories()
    local result = {}
    for i, kind in ipairs(AMBIENT_NPC_CATEGORIES) do result[i] = kind end
    return result
end

-- P0523: the settings UI reads the same limits/default as the policy.
function Logres:GetAmbientNPCRadiusBounds()
    return AMBIENT_RADIUS_MIN, AMBIENT_RADIUS_MAX, AMBIENT_RADIUS_DEFAULT
end

local function copySnapshot(previous)
    local result = {
        revision = previous.revision,
        immersionEnabled = previous.immersionEnabled,
        activeQuestEnabled = previous.activeQuestEnabled,
        worldEnemyEnabled = previous.worldEnemyEnabled,
        screenSpaceEnemyFrameEnabled = previous.screenSpaceEnemyFrameEnabled,
        ambientNPCRadius = previous.ambientNPCRadius,
    }
    for _, kind in ipairs(AMBIENT_NPC_CATEGORIES) do
        local key = "ambientNPC_" .. kind
        result[key] = previous[key]
    end
    for _, key in ipairs(CHART_TRACKING_KEYS) do result[key] = previous[key] end
    return result
end

local function copyChanges(source)
    local result = {}

    for key, change in pairs(source) do
        result[key] = {
            old = change.old,
            new = change.new,
        }
    end

    return result
end

local function publishPreferenceChange(previous, changes, reason, domain)
    local current = copyPreferences()

    preferenceDispatchDepth = preferenceDispatchDepth + 1
    local ok, failure = pcall(function()
        for index = 1, #preferenceListeners do
            local subscription = preferenceListeners[index]

            if subscription.active then
                if subscription.domain == domain then
                    subscription.handler(
                        copyPreferences(),
                        copySnapshot(previous),
                        copyChanges(changes),
                        reason
                    )
                end
            end
        end
    end)
    preferenceDispatchDepth = preferenceDispatchDepth - 1
    if preferenceDispatchDepth == 0 then
        compactPreferenceListeners()
    end
    if not ok then
        error(failure, 0)
    end

    return current
end

function Logres:GetPreferences()
    return copyPreferences()
end

function Logres:GetPreference(name)
    requireDatabase()
    requirePreference(name)
    return readPreferenceValue(name)
end

local function subscribePreferenceDomain(handler, domain)
    if type(handler) ~= "function" then
        error("Logres:SubscribePreferences requires a function handler")
    end

    local subscription = {
        active = true,
        handler = handler,
        domain = domain,
    }

    preferenceListeners[#preferenceListeners + 1] = subscription

    local function unsubscribe()
        if not subscription.active then
            return
        end
        subscription.active = false
        subscription.handler = nil
        preferenceListenersDirty = true
        -- Keep callback iteration stable; release tombstones afterward.
        if preferenceDispatchDepth == 0 then
            compactPreferenceListeners()
        end
    end

    return unsubscribe
end

-- The existing preference channel continues to notify the existing owners.
-- Ambient changes are local to navigation: no quest/HUD/native UI reconcile.
function Logres:SubscribePreferences(handler)
    return subscribePreferenceDomain(handler, "general")
end

function Logres:SubscribeAmbientNPCPreferences(handler)
    return subscribePreferenceDomain(handler, "ambient")
end

function Logres:SetPreference(name, value, reason)
    requireDatabase()

    local spec = requirePreference(name)

    if type(value) ~= spec.valueType then
        error(string.format(
            "Preference %s requires %s, got %s",
            tostring(name),
            tostring(spec.valueType),
            type(value)
        ))
    end

    if name == "ambientNPCRadius" and not validAmbientRadius(value) then
        error("Ambient NPC radius must be an integer from 10 to 200 yards")
    end
    local oldValue = readPreferenceValue(name)

    if oldValue == value then
        -- An explicit subtype selection freezes its inherited default.
        if CHART_TRACKING_SET[name] and self.db.settings[name] == nil then self.db.settings[name] = value end
        return false
    end

    local previous = copyPreferences()

    self.db.settings[name] = value
    preferenceRevision = preferenceRevision + 1

    local changes = {
        [name] = {
            old = oldValue,
            new = value,
        },
    }

    publishPreferenceChange(previous, changes, reason or "manual",
        isAmbientPreference(name) and "ambient" or (CHART_TRACKING_SET[name] and "chart" or "general"))
    return true
end

-- Exactly the displayed chart controls; a single shared preference dispatch.
function Logres:UncheckChartTracking(reason)
    requireDatabase()
    local previous = copyPreferences()
    local changes, shared = {}, false
    local function disable(key, ambient)
        if previous[key] == true then
            changes[key] = {old = true, new = false}
            shared = shared or ambient
        end
        self.db.settings[key] = false
    end
    for _, kind in ipairs(CHART_SHARED_ROLES) do disable("ambientNPC_" .. kind, true) end
    for _, key in ipairs(CHART_TRACKING_KEYS) do disable(key, false) end
    if next(changes) == nil then return false end
    preferenceRevision = preferenceRevision + 1
    publishPreferenceChange(previous, changes, reason or "minimap-tracking-all-off", shared and "ambient" or "chart")
    return true
end

-- Bulk changes are a single ambient transaction, never 17 compass refreshes.
-- Reset is deliberately scoped to ambient NPC preferences, not gameplay settings.
function Logres:SetAmbientNPCAll(enabled, resetRadius, reason)
    requireDatabase()
    if type(enabled) ~= "boolean" or type(resetRadius) ~= "boolean" then
        error("Ambient NPC bulk settings require booleans")
    end
    local previous = copyPreferences()
    local changes = {}
    for _, kind in ipairs(AMBIENT_NPC_CATEGORIES) do
        local key = "ambientNPC_" .. kind
        if previous[key] ~= enabled then
            changes[key] = {old = previous[key], new = enabled}
            self.db.settings[key] = enabled
        end
    end
    if resetRadius and previous.ambientNPCRadius ~= AMBIENT_RADIUS_DEFAULT then
        changes.ambientNPCRadius = {old = previous.ambientNPCRadius, new = AMBIENT_RADIUS_DEFAULT}
        self.db.settings.ambientNPCRadius = AMBIENT_RADIUS_DEFAULT
    end
    if next(changes) == nil then return false end
    preferenceRevision = preferenceRevision + 1
    publishPreferenceChange(previous, changes, reason or "ambient-bulk", "ambient")
    return true
end

function Logres:RunDevPreferenceCheck(emit, boolText)
    local original = Logres:GetPreferences()
    local originalValue = original.immersionEnabled

    original.immersionEnabled = not originalValue
    local afterMutation = Logres:GetPreferences()
    local snapshotIsolation = afterMutation.immersionEnabled == originalValue

    local callbackCount = 0
    local unsubscribe = Logres:SubscribePreferences(function()
        callbackCount = callbackCount + 1
    end)

    local noopChanged = Logres:SetPreference(
        "immersionEnabled",
        originalValue,
        "DEV_PREFERENCECHECK_NOOP"
    )

    local afterNoop = Logres:GetPreferences()
    local noopStable =
        noopChanged == false
        and afterNoop.revision == afterMutation.revision
        and callbackCount == 0

    local changedAway = Logres:SetPreference(
        "immersionEnabled",
        not originalValue,
        "DEV_PREFERENCECHECK_CHANGE"
    )
    local changedBack = Logres:SetPreference(
        "immersionEnabled",
        originalValue,
        "DEV_PREFERENCECHECK_RESTORE"
    )

    unsubscribe()

    local final = Logres:GetPreferences()

    local changeSemantics =
        changedAway == true
        and changedBack == true
        and callbackCount == 2
        and final.immersionEnabled == originalValue
        and final.revision == afterNoop.revision + 2

    if snapshotIsolation and noopStable and changeSemantics then
        emit(string.format(
            "Logres preferencecheck: PASS (snapshot isolation=true, callbacks=2, revision=%s, immersionEnabled=%s)",
            tostring(final.revision),
            boolText(final.immersionEnabled)
        ))
        return
    end

    emit(string.format(
        "Logres preferencecheck: FAIL (snapshotIsolation=%s noopStable=%s changeSemantics=%s callbacks=%s revision=%s immersionEnabled=%s)",
        tostring(snapshotIsolation),
        tostring(noopStable),
        tostring(changeSemantics),
        tostring(callbackCount),
        tostring(final.revision),
        boolText(final.immersionEnabled)
    ))
end
