local _, Logres = ...

local ERROR_TEXT_LIMIT = 96

local Probe = Logres:RegisterModule("WorldTargetProbe", {
    autoEnable = true,
})

-- P0440: separate event-time unit-token observation from the existing
-- current-target hidden attachment probe. No Blizzard frame is retained.
local LIFECYCLE_EVENTS = {
    "NAME_PLATE_UNIT_ADDED",
    "NAME_PLATE_UNIT_REMOVED",
    "UNIT_TARGET",
    "UNIT_FLAGS",
    "UNIT_THREAT_LIST_UPDATE",
    "UNIT_THREAT_SITUATION_UPDATE",
}

local EVENTS = {
    "PLAYER_TARGET_CHANGED",
    "NAME_PLATE_UNIT_ADDED",
    "NAME_PLATE_UNIT_REMOVED",
    "NAME_PLATE_UNIT_BEHIND_CAMERA_CHANGED",
    "PLAYER_ENTERING_WORLD",
}

local function hasSecretChecker()
    return type(issecretvalue) == "function"
end

local function isSecret(value)
    if not hasSecretChecker() then
        return true
    end

    local ok, result = pcall(issecretvalue, value)

    if not ok then
        return true
    end

    return result == true
end

local function truncateText(value)
    if #value <= ERROR_TEXT_LIMIT then
        return value
    end

    return value:sub(1, ERROR_TEXT_LIMIT - 3) .. "..."
end

local function safeErrorText(value)
    if isSecret(value) then
        return "secret-error"
    end

    if value == nil then
        return "unknown-error"
    end

    local valueType = type(value)

    if valueType ~= "string" then
        return valueType .. "-error"
    end

    return truncateText(value)
end

local function callOrdinary(api, ...)
    local result = {
        available = type(api) == "function",
        ok = false,
        secret = false,
        present = false,
        failure = false,
    }

    if not result.available then
        result.deferred = "api-unavailable"
        return result, nil
    end

    local ok, value = pcall(api, ...)
    result.ok = ok == true

    if not result.ok then
        result.failure = true
        result.error = safeErrorText(value)
        return result, nil
    end

    local secret = isSecret(value)
    result.secret = secret

    if secret then
        result.deferred = "secret-result"
        return result, nil
    end

    if value == nil then
        return result, nil
    end

    result.present = true
    return result, value
end

local function readBoolean(api, ...)
    local result, value = callOrdinary(api, ...)

    if not result.ok
        or result.secret
        or not result.present
    then
        return result
    end

    local valueType = type(value)

    if valueType ~= "boolean" then
        result.failure = true
        result.error = "unexpected-" .. valueType
        return result
    end

    result.value = value
    return result
end

local function readReaction()
    local result, value = callOrdinary(
        UnitReaction,
        "player",
        "target"
    )

    if not result.ok
        or result.secret
        or not result.present
    then
        return result
    end

    local valueType = type(value)

    if valueType ~= "number" then
        result.failure = true
        result.error = "unexpected-" .. valueType
        return result
    end

    if value <= 3 then
        result.category = "hostile"
    elseif value == 4 then
        result.category = "neutral"
    else
        result.category = "friendly"
    end

    return result
end

local function apiPresence()
    return {
        secretChecker = hasSecretChecker(),
        nameplate =
            C_NamePlate
            and type(C_NamePlate.GetNamePlateForUnit)
                == "function"
            or false,
        behindCamera =
            C_NamePlateManager
            and type(
                C_NamePlateManager.IsNamePlateUnitBehindCamera
            ) == "function"
            or false,
        reaction = type(UnitReaction) == "function",
        canAttack = type(UnitCanAttack) == "function",
        isFriend = type(UnitIsFriend) == "function",
        isTrivial = type(UnitIsTrivial) == "function",
        combatLockdown = type(InCombatLockdown) == "function",
    }
end

local function readNameplate()
    local api =
        C_NamePlate
        and C_NamePlate.GetNamePlateForUnit
        or nil

    return callOrdinary(
        api,
        "target",
        false
    )
end

local function readBehindCamera()
    local api =
        C_NamePlateManager
        and C_NamePlateManager.IsNamePlateUnitBehindCamera
        or nil

    return readBoolean(api, "target")
end

local function readReactionSources()
    return {
        reaction = readReaction(),
        canAttack = readBoolean(
            UnitCanAttack,
            "player",
            "target"
        ),
        isFriend = readBoolean(
            UnitIsFriend,
            "player",
            "target"
        ),
        isTrivial = readBoolean(
            UnitIsTrivial,
            "target"
        ),
    }
end

local function sourceFailureCount(source)
    if source and source.failure == true then
        return 1
    end

    return 0
end

local function sourceSecretCount(source)
    if source and source.secret == true then
        return 1
    end

    return 0
end

local function sanitizedBoolean(source)
    if source
        and source.ok
        and not source.secret
        and source.present
        and type(source.value) == "boolean"
    then
        return source.value
    end

    return nil
end

function Probe:TestAttachment(anchorFrame)
    local result = {
        attempted = false,
        passed = false,
        detached = false,
        failure = false,
    }

    local combat = readBoolean(InCombatLockdown)
    result.combat = combat

    if combat.failure then
        result.failure = true
        result.error = combat.error
        return result
    end

    if not combat.available
        or not combat.ok
        or combat.secret
        or not combat.present
    then
        result.deferred = "combat-state-unavailable"
        return result
    end

    if combat.value == true then
        result.deferred = "combat-lockdown"
        return result
    end

    local clearBeforeOK, clearBeforeError = pcall(
        self.anchorProxy.ClearAllPoints,
        self.anchorProxy
    )

    if not clearBeforeOK then
        result.failure = true
        result.error = safeErrorText(clearBeforeError)
        return result
    end

    result.attempted = true

    local setOK, setError = pcall(
        self.anchorProxy.SetPoint,
        self.anchorProxy,
        "BOTTOM",
        anchorFrame,
        "TOP",
        0,
        4
    )

    local clearOK, clearError = pcall(
        self.anchorProxy.ClearAllPoints,
        self.anchorProxy
    )

    result.detached = clearOK == true

    if not setOK then
        result.failure = true
        result.error = safeErrorText(setError)
        return result
    end

    if not clearOK then
        result.failure = true
        result.error = safeErrorText(clearError)
        return result
    end

    result.passed = true
    return result
end

local function attachmentState(attachment)
    if attachment == nil then
        return "not-attempted"
    end

    if attachment.failure then
        return "failed"
    end

    if attachment.passed then
        return "passed"
    end

    if attachment.deferred then
        return attachment.deferred
    end

    return "not-attempted"
end

function Probe:Capture(reason)
    self.captureCount = self.captureCount + 1

    local anchor, anchorFrame = readNameplate()
    local behind
    local attachment
    local worldCandidate = false
    local fallback = "no-accessible-nameplate"

    if anchor.failure then
        fallback = "anchor-query-failed"
    elseif anchor.secret then
        fallback = "secret-anchor-result"
    elseif anchor.present then
        behind = readBehindCamera()

        if behind.failure then
            fallback = "behind-camera-query-failed"
        elseif behind.secret then
            fallback = "secret-behind-camera-result"
        elseif not behind.present then
            fallback = "behind-camera-unavailable"
        elseif behind.value == true then
            fallback = "behind-camera"
        else
            attachment = self:TestAttachment(anchorFrame)

            if attachment.passed then
                worldCandidate = true
                fallback = "world-anchor-candidate"
            elseif attachment.failure then
                fallback = "attachment-failed"
            elseif attachment.deferred == "combat-lockdown" then
                fallback = "attachment-deferred-combat"
            else
                fallback = "attachment-deferred"
            end
        end
    end

    local reaction = readReactionSources()

    local failureCount =
        sourceFailureCount(anchor)
        + sourceFailureCount(behind)
        + sourceFailureCount(reaction.reaction)
        + sourceFailureCount(reaction.canAttack)
        + sourceFailureCount(reaction.isFriend)
        + sourceFailureCount(reaction.isTrivial)
        + (attachment and attachment.failure and 1 or 0)

    local secretSkipCount =
        sourceSecretCount(anchor)
        + sourceSecretCount(behind)
        + sourceSecretCount(reaction.reaction)
        + sourceSecretCount(reaction.canAttack)
        + sourceSecretCount(reaction.isFriend)
        + sourceSecretCount(reaction.isTrivial)
        + (
            attachment
            and attachment.combat
            and attachment.combat.secret
            and 1
            or 0
        )

    local capture = {
        reason = reason,
        anchor = anchor,
        behind = behind,
        attachment = attachment,
        reaction = reaction,
        fallback = fallback,
        worldCandidate = worldCandidate,
        failureCount = failureCount,
        secretSkipCount = secretSkipCount,
    }

    self.lastCapture = capture
    self.lastReason = reason
    -- The frame remains an ephemeral local value, never saved in the capture.
    -- An explicit developer trial may use it only after this hidden test passes.
    if worldCandidate == true
        and reaction.reaction.category == "hostile"
    then
        return capture, anchorFrame
    end
    return capture, nil
end

function Probe:AcquireWorldTrialAnchor()
    local capture, anchorFrame = self:Capture("world-trial")
    if capture.worldCandidate ~= true then
        return nil, capture.fallback
    end
    if capture.reaction.reaction.category ~= "hostile" or not anchorFrame then
        return nil, "not-hostile"
    end
    -- The nameplate is an ordinary anchor token, never an object to mutate.
    -- Fail closed if its forbidden state cannot be positively established.
    local forbidden = readBoolean(anchorFrame.IsForbidden, anchorFrame)
    if forbidden.failure or not forbidden.ok or forbidden.secret
        or not forbidden.present or forbidden.value ~= false
    then
        return nil, "forbidden-state-unavailable"
    end
    return anchorFrame, "hidden-attachment-passed"
end

-- P0440: consume a nameplate event's unit token only after proving it ordinary.
-- The token is never written to SavedVariables or retained on the module.
local function ordinaryNameplateToken(unit)
    if isSecret(unit) then return nil, "secret-token" end
    if type(unit) ~= "string" then return nil, "missing-token" end
    if #unit > 24 or not unit:match("^nameplate%d+$") then
        return nil, "non-nameplate-token"
    end
    return unit
end

-- P0458: identities are ordinary only after the secret/type gates. A GUID
-- is optional; a NAME_PLATE_UNIT_ADDED epoch supplies a lifecycle boundary
-- when the client restricts GUIDs. Never inspect a secret GUID or persist it.
function Probe:OrdinarySecondaryIdentity(unit)
    local token, reason = ordinaryNameplateToken(unit)
    if not token then return nil, reason end
    local source, guid = callOrdinary(UnitGUID, token)
    if source.ok and not source.secret and source.present
        and type(guid) == "string" and #guid > 0 and #guid <= 128 then
        return guid, "ordinary-guid"
    end
    return nil, source.secret and "guid-restricted" or "guid-unavailable"
end

function Probe:OrdinarySecondaryRole(unit)
    local token, reason = ordinaryNameplateToken(unit)
    if not token then return nil, reason end
    local source = readBoolean(UnitIsUnit, token, "target")
    if source.ok and not source.secret and source.present then
        return source.value == true, "ordinary-role"
    end
    return nil, "role-unknown"
end

local function readEventNameplate(unit)
    local api = C_NamePlate and C_NamePlate.GetNamePlateForUnit or nil
    return callOrdinary(api, unit, false)
end

local function readEventReaction(unit)
    local source, value = callOrdinary(UnitReaction, "player", unit)
    if source.ok and source.present and not source.secret then
        if type(value) ~= "number" then
            source.failure = true
            source.error = "unexpected-reaction-type"
        elseif value <= 3 then
            source.category = "hostile"
        elseif value == 4 then
            source.category = "neutral"
        else
            source.category = "friendly"
        end
    end
    return source
end

-- Event-time read-only proof: no frame creation, native mutations,
-- native enumeration, console-variable changes or polling.
-- A hostile, in-combat unit targeting the player is evidence of targeting;
-- it is not yet a verified threat/aggro contract for production 50% frames.
function Probe:ObserveNameplateLifecycle(event, eventUnit)
    self.lifecycleRawEvents = self.lifecycleRawEvents + 1
    self.lifecycleLastEvent = event
    local unit, reject = ordinaryNameplateToken(eventUnit)
    if not unit then
        self.lifecycleRejectedEvents = self.lifecycleRejectedEvents + 1
        if reject == "secret-token" then
            self.lifecycleSecretTokens = self.lifecycleSecretTokens + 1
        end
        self.lifecycleLastRole = "unknown"
        self.lifecycleLastAnchor = "not-read"
        self.lifecycleLastPlayerTargeting = "unknown"
        self.lifecycleLastResult = reject
        return
    end

    self.lifecycleAcceptedEvents = self.lifecycleAcceptedEvents + 1
    if event == "NAME_PLATE_UNIT_REMOVED" then
        self.lifecycleRemovedEvents = self.lifecycleRemovedEvents + 1
        self.lifecycleLastRole = "removed"
        self.lifecycleLastAnchor = "removed"
        self.lifecycleLastPlayerTargeting = "unknown"
        self.lifecycleLastResult = "unit-removed"
        return
    end
    if event == "NAME_PLATE_UNIT_ADDED" then
        self.lifecycleAddedEvents = self.lifecycleAddedEvents + 1
    elseif event == "UNIT_TARGET" then
        self.lifecycleUnitTargetEvents = self.lifecycleUnitTargetEvents + 1
    end

    local combat = readBoolean(InCombatLockdown)
    local role = readBoolean(UnitIsUnit, unit, "target")
    local reaction = readEventReaction(unit)
    local canAttack = readBoolean(UnitCanAttack, "player", unit)
    local enemyCombat = readBoolean(UnitAffectingCombat, unit)
    local playerTargeted = readBoolean(UnitIsUnit, unit .. "target", "player")
    local anchor, frame = readEventNameplate(unit)
    local forbidden, behind
    if anchor.ok and anchor.present and not anchor.secret and frame then
        -- Read only. A forbidden/secret/unknown anchor never qualifies.
        forbidden = readBoolean(frame.IsForbidden, frame)
        local api = C_NamePlateManager
            and C_NamePlateManager.IsNamePlateUnitBehindCamera or nil
        behind = readBoolean(api, unit)
    end

    local inCombat = sanitizedBoolean(combat)
    local currentTarget = sanitizedBoolean(role)
    local targetingPlayer = sanitizedBoolean(playerTargeted)
    local enemyInCombat = sanitizedBoolean(enemyCombat)
    local attackable = sanitizedBoolean(canAttack)
    local permitted = anchor.ok and not anchor.secret and anchor.present
        and sanitizedBoolean(forbidden) == false
        and sanitizedBoolean(behind) == false
        and not (forbidden and forbidden.failure)
        and not (behind and behind.failure)

    self.lifecycleLastRole = currentTarget == true and "target"
        or currentTarget == false and "secondary" or "unknown"
    self.lifecycleLastReaction = reaction.category or "unknown"
    self.lifecycleLastAnchor = permitted and "accessible-safe"
        or anchor.secret and "secret-anchor"
        or anchor.failure and "anchor-query-failed"
        or not anchor.present and "absent"
        or "anchor-unqualified"
    self.lifecycleLastPlayerTargeting = targetingPlayer == true and "yes"
        or targetingPlayer == false and "no" or "unknown"
    self.lifecycleLastResult = "observed"

    if permitted then
        if inCombat == true then
            self.lifecycleCombatAnchorsSeen = self.lifecycleCombatAnchorsSeen + 1
        elseif inCombat == false then
            self.lifecycleOutOfCombatAnchorsSeen =
                self.lifecycleOutOfCombatAnchorsSeen + 1
        end
        if currentTarget == true then
            self.lifecycleTargetAnchorsSeen = self.lifecycleTargetAnchorsSeen + 1
        elseif currentTarget == false then
            self.lifecycleSecondaryAnchorsSeen =
                self.lifecycleSecondaryAnchorsSeen + 1
        end
    end

    if currentTarget == false and targetingPlayer == true then
        self.lifecycleSecondaryTargetingPlayer =
            self.lifecycleSecondaryTargetingPlayer + 1
        -- Strictly positive candidate; not enough alone to prove aggro.
        if inCombat == true and enemyInCombat == true
            and reaction.category == "hostile" and attackable == true
        then
            self.lifecycleCombatHostileTargetingPlayer =
                self.lifecycleCombatHostileTargetingPlayer + 1
            self.lifecycleLastResult = "hostile-combat-targeting-player"
        end
    end

    local sources = {combat, role, reaction, canAttack, enemyCombat,
        playerTargeted, anchor, forbidden, behind}
    for i = 1, #sources do
        local source = sources[i]
        if source and source.secret == true then
            self.lifecycleSecretResults = self.lifecycleSecretResults + 1
        end
        if source and source.failure == true then
            self.lifecycleFailures = self.lifecycleFailures + 1
        end
    end
    -- P0451: same-event ordinary facts only; never persist the unit token,
    -- nameplate frame, GUID, or restricted value for later use.
    return {
        secondary = currentTarget == false,
        currentTarget = currentTarget,
        anchorSafe = permitted == true,
        inCombat = inCombat == true,
        inCombatObserved = inCombat,
        enemyInCombat = enemyInCombat == true,
        enemyCombatObserved = enemyInCombat,
        attackable = attackable == true,
        attackableObserved = attackable,
        targetingPlayer = targetingPlayer == true,
        targetingObserved = targetingPlayer,
        reaction = reaction.category or "unknown",
    }
end

function Probe:GetNameplateLifecycleLines()
    return {
        string.format(
            "Nameplate lifecycle (READ ONLY): raw=%s accepted=%s rejected=%s secretTokens=%s add=%s remove=%s unitTarget=%s",
            tostring(self.lifecycleRawEvents), tostring(self.lifecycleAcceptedEvents),
            tostring(self.lifecycleRejectedEvents), tostring(self.lifecycleSecretTokens),
            tostring(self.lifecycleAddedEvents), tostring(self.lifecycleRemovedEvents),
            tostring(self.lifecycleUnitTargetEvents)),
        string.format(
            "Nameplate anchors: target=%s secondary=%s combat=%s OOC=%s; lastEvent=%s role=%s reaction=%s anchor=%s",
            tostring(self.lifecycleTargetAnchorsSeen), tostring(self.lifecycleSecondaryAnchorsSeen),
            tostring(self.lifecycleCombatAnchorsSeen), tostring(self.lifecycleOutOfCombatAnchorsSeen),
            tostring(self.lifecycleLastEvent), tostring(self.lifecycleLastRole),
            tostring(self.lifecycleLastReaction), tostring(self.lifecycleLastAnchor)),
        string.format(
            "Enemy targeting player: secondary=%s hostileInCombat=%s last=%s result=%s secretResults=%s failures=%s; aggro NOT YET PROVEN",
            tostring(self.lifecycleSecondaryTargetingPlayer),
            tostring(self.lifecycleCombatHostileTargetingPlayer),
            tostring(self.lifecycleLastPlayerTargeting), tostring(self.lifecycleLastResult),
            tostring(self.lifecycleSecretResults), tostring(self.lifecycleFailures)),
        string.format(
            "Secondary THREAT (event samples, not unique enemies): samples=%s primary=%s qualified=%s nonprimary=%s noTable=%s disagree=%s secret=%s error=%s unknown=%s last=%s; threat diagnostic (visual ownership independent)",
            tostring(self.secondaryThreatEvents), tostring(self.secondaryThreatPrimaryEvents),
            tostring(self.secondaryThreatQualifiedEvents), tostring(self.secondaryThreatNonprimaryEvents),
            tostring(self.secondaryThreatNoTableEvents), tostring(self.secondaryThreatDisagreementEvents),
            tostring(self.secondaryThreatSecretEvents), tostring(self.secondaryThreatFailureEvents),
            tostring(self.secondaryThreatUnknownEvents), tostring(self.secondaryThreatLastResult)),
        string.format(
            "Secondary sources (event samples): basic ordinary=%s primary=%s nonprimary=%s secret=%s missing=%s failures=%s eligible=%s eligibleDetailSecret=%s last=%s; detailed ordinary=%s tanking=%s secret=%s missing=%s failures=%s last=%s; threat diagnostic (visual ownership independent)",
            tostring(self.secondaryThreatBasicOrdinaryEvents), tostring(self.secondaryThreatBasicPrimaryEvents),
            tostring(self.secondaryThreatBasicNonprimaryEvents), tostring(self.secondaryThreatBasicSecretEvents),
            tostring(self.secondaryThreatBasicMissingEvents), tostring(self.secondaryThreatBasicFailureEvents),
            tostring(self.secondaryThreatBasicEligibleEvents), tostring(self.secondaryThreatBasicEligibleDetailSecretEvents),
            tostring(self.secondaryThreatLastBasic), tostring(self.secondaryThreatDetailOrdinaryEvents),
            tostring(self.secondaryThreatDetailTankingEvents), tostring(self.secondaryThreatDetailSecretEvents),
            tostring(self.secondaryThreatDetailMissingEvents), tostring(self.secondaryThreatDetailFailureEvents),
            tostring(self.secondaryThreatLastDetail)),
    }
end

-- P0451: secondary aggro is not inferred from mere nameplate visibility
-- or from the enemy selecting the player. Query independent ordinary threat
-- sources only on the same nameplate event, and expose aggregate observations.
-- No secondary renderer is promoted by these results.
function Probe:ObserveSecondaryThreat(event, eventUnit, observation)
    if event == "NAME_PLATE_UNIT_REMOVED" then return "removed" end
    if not observation then return "unrelated" end
    if observation.currentTarget == true then return "promoted" end
    if observation.secondary ~= true then return "unsafe" end
    local unit = ordinaryNameplateToken(eventUnit)
    if not unit then return "unrelated" end
    self.secondaryThreatEvents = self.secondaryThreatEvents + 1
    self.secondaryThreatLastEvent = event
    local trialDecision = "inconclusive"
    -- These ordinary, same-event observations independently authorize
    -- immediate withdrawal. An unknown threat *table* alone never does.
    local unsafe = not observation.anchorSafe or not observation.inCombat
        or observation.attackableObserved == false
        or observation.reaction == "friendly"
    local confirmedLoss = observation.enemyCombatObserved == false
        or observation.targetingObserved == false
        or observation.reaction == "neutral"

    local source, status = callOrdinary(UnitThreatSituation, "player", unit)
    local detail = readBoolean(UnitDetailedThreatSituation, "player", unit)

    -- P0453: independent source provenance. Never infer status from a
    -- secret value or from the enemy's target. The paired P0451 rule below
    -- remains unchanged and cannot authorize secondary rendering.
    if source.secret then
        self.secondaryThreatBasicSecretEvents =
            self.secondaryThreatBasicSecretEvents + 1
        self.secondaryThreatLastBasic = "secret"
    elseif source.failure then
        self.secondaryThreatBasicFailureEvents =
            self.secondaryThreatBasicFailureEvents + 1
        self.secondaryThreatLastBasic = "failure"
    elseif not source.available or not source.ok then
        self.secondaryThreatLastBasic = "unavailable"
    elseif not source.present then
        self.secondaryThreatBasicMissingEvents =
            self.secondaryThreatBasicMissingEvents + 1
        self.secondaryThreatLastBasic = "no-table"
    elseif type(status) ~= "number" or status < 0 or status > 3
        or status ~= math.floor(status) then
        self.secondaryThreatBasicFailureEvents =
            self.secondaryThreatBasicFailureEvents + 1
        self.secondaryThreatLastBasic = "invalid-ordinary-status"
    else
        self.secondaryThreatBasicOrdinaryEvents =
            self.secondaryThreatBasicOrdinaryEvents + 1
        if status >= 2 then
            self.secondaryThreatBasicPrimaryEvents =
                self.secondaryThreatBasicPrimaryEvents + 1
            self.secondaryThreatLastBasic = "ordinary-primary-2-or-3"
            if observation.anchorSafe and observation.inCombat
                and observation.enemyInCombat and observation.attackable
                and observation.targetingPlayer
                and observation.reaction == "hostile" then
                self.secondaryThreatBasicEligibleEvents =
                    self.secondaryThreatBasicEligibleEvents + 1
                trialDecision = "eligible"
                if detail.secret then
                    self.secondaryThreatBasicEligibleDetailSecretEvents =
                        self.secondaryThreatBasicEligibleDetailSecretEvents + 1
                end
            else
                trialDecision = "inconclusive"
            end
        else
            trialDecision = "confirmed-loss"
            self.secondaryThreatBasicNonprimaryEvents =
                self.secondaryThreatBasicNonprimaryEvents + 1
            self.secondaryThreatLastBasic = "ordinary-nonprimary-0-or-1"
        end
    end

    if unsafe then
        trialDecision = "unsafe"
    elseif confirmedLoss then
        trialDecision = "confirmed-loss"
    end

    if detail.secret then
        self.secondaryThreatDetailSecretEvents =
            self.secondaryThreatDetailSecretEvents + 1
        self.secondaryThreatLastDetail = "secret"
    elseif detail.failure then
        self.secondaryThreatDetailFailureEvents =
            self.secondaryThreatDetailFailureEvents + 1
        self.secondaryThreatLastDetail = "failure"
    elseif not detail.available or not detail.ok then
        self.secondaryThreatLastDetail = "unavailable"
    elseif not detail.present then
        self.secondaryThreatDetailMissingEvents =
            self.secondaryThreatDetailMissingEvents + 1
        self.secondaryThreatLastDetail = "no-table"
    else
        self.secondaryThreatDetailOrdinaryEvents =
            self.secondaryThreatDetailOrdinaryEvents + 1
        if detail.value == true then
            self.secondaryThreatDetailTankingEvents =
                self.secondaryThreatDetailTankingEvents + 1
            self.secondaryThreatLastDetail = "ordinary-tanking"
        else
            self.secondaryThreatLastDetail = "ordinary-not-tanking"
        end
    end

    if source.secret or detail.secret then
        self.secondaryThreatSecretEvents = self.secondaryThreatSecretEvents + 1
        self.secondaryThreatLastResult = "secret-threat-deferred"
        return trialDecision
    end
    if source.failure or detail.failure then
        self.secondaryThreatFailureEvents = self.secondaryThreatFailureEvents + 1
        self.secondaryThreatLastResult = "threat-query-failed"
        return trialDecision
    end
    if not source.available or not detail.available
        or not source.ok or not detail.ok then
        self.secondaryThreatUnknownEvents = self.secondaryThreatUnknownEvents + 1
        self.secondaryThreatLastResult = "threat-api-unavailable"
        return trialDecision
    end
    if not source.present or not detail.present then
        self.secondaryThreatNoTableEvents = self.secondaryThreatNoTableEvents + 1
        self.secondaryThreatLastResult = "no-ordinary-threat-pair"
        return trialDecision
    end
    if type(status) ~= "number" or status < 0 or status > 3
        or status ~= math.floor(status) then
        self.secondaryThreatFailureEvents = self.secondaryThreatFailureEvents + 1
        self.secondaryThreatLastResult = "invalid-ordinary-threat-state"
        return trialDecision
    end
    local primary = status >= 2
    if primary ~= (detail.value == true) then
        self.secondaryThreatDisagreementEvents =
            self.secondaryThreatDisagreementEvents + 1
        self.secondaryThreatLastResult = "ordinary-threat-disagrees"
        return trialDecision
    end
    if not primary then
        self.secondaryThreatNonprimaryEvents =
            self.secondaryThreatNonprimaryEvents + 1
        self.secondaryThreatLastResult = "not-player-primary-threat"
        return trialDecision
    end
    self.secondaryThreatPrimaryEvents = self.secondaryThreatPrimaryEvents + 1
    if not observation.anchorSafe or not observation.inCombat
        or not observation.enemyInCombat or not observation.attackable
        or not observation.targetingPlayer
        or observation.reaction ~= "hostile" then
        self.secondaryThreatLastResult = "primary-threat-anchor-or-combat-unqualified"
        return trialDecision
    end
    self.secondaryThreatQualifiedEvents =
        self.secondaryThreatQualifiedEvents + 1
    self.secondaryThreatLastResult = "same-event-primary-threat-candidate"
    return trialDecision
end

-- P0459: Enemy nameplate VISUAL eligibility is independent of threat.
-- ElvUI-style presentation owns each safely observed hostile/attackable
-- nameplate, while threat classification remains a separate read-only signal.
-- This gate never reads secret-capable source values or mutates native UI.
function Probe:ObserveSecondaryVisualEligibility(event, eventUnit, observation)
    if event == "NAME_PLATE_UNIT_REMOVED" then return "removed" end
    if not observation then return "unrelated" end
    if observation.currentTarget == true then return "promoted" end
    if observation.currentTarget ~= false or not observation.anchorSafe then
        return "unsafe"
    end
    -- A known non-attackable/friendly unit is not an enemy nameplate.
    if observation.attackableObserved == false
        or observation.reaction == "friendly" then
        return "ineligible"
    end
    if observation.attackableObserved ~= true then return "unsafe" end
    if observation.reaction == "hostile" or observation.reaction == "neutral" then
        return "eligible"
    end
    return "inconclusive"
end

-- P0609: bounded group-anchor evidence. No friendly CVar change, native
-- frame enumeration, stored anchor, protected mutation or renderer claim.
local function groupMember(unit)
    if sanitizedBoolean(readBoolean(UnitIsPlayer, unit)) ~= true
        or sanitizedBoolean(readBoolean(UnitIsUnit, unit, "player")) ~= false then return false end
    if sanitizedBoolean(readBoolean(UnitInParty, unit)) == true then return true end
    local source, index = callOrdinary(UnitInRaid, unit)
    return source.ok and not source.secret and source.present and type(index) == "number"
        and index >= 1 and index <= 40 and index % 1 == 0
end

function Probe:ObserveGroupAnchorEvent(event, eventUnit, observation)
    if event ~= "NAME_PLATE_UNIT_ADDED" or not observation then return end
    local unit = ordinaryNameplateToken(eventUnit)
    if not unit or not groupMember(unit) then return end
    self.groupAnchorAdded = (self.groupAnchorAdded or 0) + 1
    if observation.anchorSafe == true then
        self.groupAnchorAddedAccessible = (self.groupAnchorAddedAccessible or 0) + 1
    end
end

function Probe:SampleGroupAnchors()
    local sample = {members=0, visible=0, accessible=0, absent=0, unsafe=0, refused=0,
        unknown=0, reason="group-state-unverified"}
    self.groupAnchorSample = sample
    local raid = sanitizedBoolean(readBoolean(IsInRaid))
    local group = sanitizedBoolean(readBoolean(IsInGroup))
    if raid == nil or group == nil then return sample end
    if not group and not raid then sample.reason="not-grouped";return sample end
    sample.reason="roster-sampled"
    local prefix, limit = raid and "raid" or "party", raid and 40 or 4
    for i=1,limit do
        local unit=prefix..i
        local exists = readBoolean(UnitExists, unit)
        if exists.secret or exists.failure or not exists.ok then
            sample.unknown=sample.unknown+1
        elseif exists.value==true then
            local selfUnit=sanitizedBoolean(readBoolean(UnitIsUnit,unit,"player"))
            if selfUnit==nil then sample.unknown=sample.unknown+1
            elseif not selfUnit then
                if not groupMember(unit) then sample.unknown=sample.unknown+1
                else
                    sample.members=sample.members+1
                    if sanitizedBoolean(readBoolean(UnitIsVisible,unit))==true then sample.visible=sample.visible+1 end
                    local source, anchor=readEventNameplate(unit)
                    if not source.ok or source.secret then sample.refused=sample.refused+1
                    elseif not source.present then sample.absent=sample.absent+1
                    elseif sanitizedBoolean(readBoolean(anchor.IsForbidden,anchor))~=false then sample.unsafe=sample.unsafe+1
                    else
                        local protected=sanitizedBoolean(readBoolean(anchor.IsProtected,anchor))
                        if protected~=false then sample.unsafe=sample.unsafe+1
                        else
                            local shown=sanitizedBoolean(readBoolean(anchor.IsShown,anchor))
                            local behind=sanitizedBoolean(readBoolean(C_NamePlateManager and C_NamePlateManager.IsNamePlateUnitBehindCamera,unit))
                            if shown==true and behind==false then sample.accessible=sample.accessible+1
                            else sample.unsafe=sample.unsafe+1 end
                        end
                    end
                end
            end
        end
    end
    return sample
end

function Probe:GetGroupAnchorIncidentStatus()
    local s=self.groupAnchorSample or {}
    return {reason=s.reason or "not-sampled",members=s.members,visible=s.visible,
        accessible=s.accessible,absent=s.absent,unsafe=s.unsafe,refused=s.refused,
        unknown=s.unknown,added=self.groupAnchorAdded or 0,
        addedAccessible=self.groupAnchorAddedAccessible or 0}
end

function Probe:RunDevNameplateLifecycleStatus(emit)
    local lines = self:GetNameplateLifecycleLines()
    for i = 1, #lines do emit(lines[i]) end
    local s=self:SampleGroupAnchors()
    emit(string.format("Group anchor probe: %s; members=%d visible=%d accessible=%d absent=%d unsafe=%d refused=%d unknown=%d; ADD=%d accessible ADD=%d",
        s.reason,s.members,s.visible,s.accessible,s.absent,s.unsafe,s.refused,s.unknown,
        self.groupAnchorAdded or 0,self.groupAnchorAddedAccessible or 0))
end
-- P0441: opt-in world display may request a short-lived, ordinary anchor
-- during nameplate events. It never writes to the Blizzard frame.
-- P0440's read-only lifecycle observations remain independent.
function Probe:AcquireLiveEnemyTargetAnchor(eventUnit, fromEvent)
    local unit = "target"
    if fromEvent == true then
        local token, reason = ordinaryNameplateToken(eventUnit)
        if not token then return nil, reason end
        unit = token
        local target = readBoolean(UnitIsUnit, unit, "target")
        if not target.ok or target.secret or target.value ~= true then
            return nil, "not-current-target"
        end
    end

    -- P0447: a selected enemy can remain reaction-neutral after engagement.
    -- Attackability alone is insufficient: ordinary combat, a non-friend
    -- result and a non-friendly reaction must corroborate this fallback.
    local attack = readBoolean(UnitCanAttack, "player", unit)
    if not attack.ok or attack.secret or attack.value ~= true then
        self.liveEnemyLastEligibility = "not-attackable"
        return nil, "not-attackable"
    end
    local reaction = readEventReaction(unit)
    if reaction.category == "hostile" then
        self.liveEnemyLastEligibility = "reaction-hostile"
    elseif reaction.category == "neutral" then
        -- P0470: known attackable neutrals share secondary appearance policy.
        -- Combat/threat is not a prerequisite for skinning a selected plate.
        local friend = readBoolean(UnitIsFriend, "player", unit)
        if not friend.ok or friend.secret or friend.value ~= false then
            self.liveEnemyLastEligibility = "neutral-friend-unavailable"
            return nil, self.liveEnemyLastEligibility
        end
        self.liveEnemyLastEligibility = "reaction-neutral-attackable-nonfriend"
    else
        local friend = readBoolean(UnitIsFriend, "player", unit)
        local playerCombat = readBoolean(UnitAffectingCombat, "player")
        local unitCombat = readBoolean(UnitAffectingCombat, unit)
        if reaction.category == "friendly" then
            self.liveEnemyLastEligibility = "reaction-friendly"
            return nil, "not-hostile"
        end
        if not friend.ok or friend.secret or friend.value ~= false
            or not playerCombat.ok or playerCombat.secret
            or playerCombat.value ~= true
            or not unitCombat.ok or unitCombat.secret
            or unitCombat.value ~= true
        then
            self.liveEnemyLastEligibility = reaction.category == "neutral"
                and "neutral-not-engaged" or "reaction-unavailable"
            return nil, self.liveEnemyLastEligibility
        end
        self.liveEnemyCombatFallbacks = (self.liveEnemyCombatFallbacks or 0) + 1
        self.liveEnemyLastEligibility = "combat-attackable-nonfriend"
    end
    local source, anchor = readEventNameplate(unit)
    if not source.ok or source.secret or not source.present or not anchor then
        return nil, "no-accessible-nameplate"
    end
    local forbidden = readBoolean(anchor.IsForbidden, anchor)
    if not forbidden.ok or forbidden.secret or forbidden.value ~= false then
        return nil, "forbidden-or-unknown"
    end
    local api = C_NamePlateManager
        and C_NamePlateManager.IsNamePlateUnitBehindCamera
    local behind = readBoolean(api, unit)
    if not behind.ok or behind.secret or behind.value ~= false then
        return nil, "behind-camera-or-unknown"
    end
    return anchor, "accessible-hostile-target", fromEvent == true and unit or nil
end

-- P0454: short-lived secondary nameplate acquisition for an already
-- qualified ordinary basic-threat event. No native frame is mutated here.
function Probe:OrdinaryEventNameplateToken(eventUnit)
    return ordinaryNameplateToken(eventUnit)
end

function Probe:AcquireLiveEnemySecondaryAnchor(eventUnit)
    local unit, reason = ordinaryNameplateToken(eventUnit)
    if not unit then return nil, reason end
    local role = readBoolean(UnitIsUnit, unit, "target")
    if not role.ok or role.secret or role.value ~= false then
        return nil, "no-longer-secondary"
    end
    local source, anchor = readEventNameplate(unit)
    if not source.ok or source.secret or not source.present or not anchor then
        return nil, "secondary-anchor-unavailable"
    end
    local forbidden = readBoolean(anchor.IsForbidden, anchor)
    local manager = C_NamePlateManager
        and C_NamePlateManager.IsNamePlateUnitBehindCamera or nil
    local behind = readBoolean(manager, unit)
    if not forbidden.ok or forbidden.secret or forbidden.value ~= false
        or not behind.ok or behind.secret or behind.value ~= false then
        return nil, "secondary-anchor-unsafe"
    end
    return anchor, "secondary-safe-anchor", unit
end

-- Removal events must never reacquire a potentially stale native anchor.
-- Comparing two ordinary event tokens is allowed; unknown identity fails
-- open by hiding the owned overlay, never native interaction or fallback.
function Probe:IsLiveEnemyRemovalRelevant(eventUnit, attachedUnit)
    local unit, reason = ordinaryNameplateToken(eventUnit)
    if not unit then return true, reason end
    if attachedUnit == nil then return true, "unknown-attached-unit" end
    if unit == attachedUnit then return true, "attached-unit-removed" end
    return false, "other-unit-removed"
end

-- Preserve bounded event-time evidence instead of allowing a later Report Bug
-- (or target loss) to overwrite the only in-combat nameplate observation.
-- This observes the current target only; secondary anchors and aggro are NOT
-- inferred from nameplate event counts or unexamined event unit tokens.
function Probe:RecordEventAnchor(reason, capture)
    local combat = readBoolean(InCombatLockdown)
    local active = sanitizedBoolean(combat)
    if active == nil then
        self.combatStateUnknownSamples = self.combatStateUnknownSamples + 1
        return
    end

    local ordinaryAnchor = capture.anchor
        and capture.anchor.ok == true
        and capture.anchor.secret ~= true
        and capture.anchor.present == true
        or false

    if active == true then
        self.combatEventSamples = self.combatEventSamples + 1
        self.lastCombatEvent = reason
        self.lastCombatAnchorPresent = ordinaryAnchor
        self.lastCombatFallback = capture.fallback
        self.lastCombatAttachmentState = attachmentState(capture.attachment)
        if ordinaryAnchor then
            self.targetAnchorEverSeenInCombat = true
            self.lastCombatPositiveEvent = reason
        end
    else
        self.outOfCombatEventSamples = self.outOfCombatEventSamples + 1
        self.lastOutOfCombatEvent = reason
        if ordinaryAnchor then
            self.targetAnchorEverSeenOutOfCombat = true
        end
        if capture.worldCandidate == true then
            self.worldCandidateEverSeenOutOfCombat = true
        end
    end
end

function Probe:CaptureManual()
    self.manualCount = self.manualCount + 1
    return self:Capture("manual")
end

local function boolText(value)
    if value == nil then
        return "-"
    end

    return value and "true" or "false"
end

local function sourceState(source)
    if source == nil then
        return "not-read"
    end

    if source.failure then
        return "FAIL(" .. tostring(source.error) .. ")"
    end

    if not source.available then
        return "DEFERRED(api-unavailable)"
    end

    if source.secret then
        return "DEFERRED(secret-result)"
    end

    if not source.ok then
        return "DEFERRED(call-unproven)"
    end

    if not source.present then
        return "absent"
    end

    return "ordinary"
end

function Probe:GetDiagnosticLines()
    local capture = self.lastCapture

    if not capture then
        return {
            "no capture available",
        }
    end

    local reaction = capture.reaction

    return {
        string.format(
            "anchor=%s present=%s behind=%s attachment=%s candidate=%s fallback=%s",
            sourceState(capture.anchor),
            boolText(capture.anchor.present),
            capture.behind
                and boolText(sanitizedBoolean(capture.behind))
                or "-",
            attachmentState(capture.attachment),
            boolText(capture.worldCandidate),
            tostring(capture.fallback)
        ),
        string.format(
            "reaction=%s category=%s canAttack=%s friend=%s trivial=%s secretSkips=%s failures=%s",
            sourceState(reaction.reaction),
            tostring(reaction.reaction.category or "-"),
            boolText(sanitizedBoolean(reaction.canAttack)),
            boolText(sanitizedBoolean(reaction.isFriend)),
            boolText(sanitizedBoolean(reaction.isTrivial)),
            tostring(capture.secretSkipCount),
            tostring(capture.failureCount)
        ),
    }
end

function Probe:GetDebugStatus()
    local api = apiPresence()
    local capture = self.lastCapture
    local anchor = capture and capture.anchor or {}
    local reaction = capture and capture.reaction or {}

    return {
        -- Event-time, unit-token evidence; never a stored Blizzard frame.
        lifecycleEventFrameReady = self.lifecycleFrame ~= nil,
        lifecycleNameplateAddedRegistered =
            self.lifecycleRegistration.NAME_PLATE_UNIT_ADDED == true,
        lifecycleNameplateRemovedRegistered =
            self.lifecycleRegistration.NAME_PLATE_UNIT_REMOVED == true,
        lifecycleUnitTargetRegistered =
            self.lifecycleRegistration.UNIT_TARGET == true,
        lifecycleRawEvents = self.lifecycleRawEvents,
        lifecycleAcceptedEvents = self.lifecycleAcceptedEvents,
        lifecycleRejectedEvents = self.lifecycleRejectedEvents,
        lifecycleSecretTokens = self.lifecycleSecretTokens,
        lifecycleAddedEvents = self.lifecycleAddedEvents,
        lifecycleRemovedEvents = self.lifecycleRemovedEvents,
        lifecycleUnitTargetEvents = self.lifecycleUnitTargetEvents,
        lifecycleTargetAnchorsSeen = self.lifecycleTargetAnchorsSeen,
        lifecycleSecondaryAnchorsSeen = self.lifecycleSecondaryAnchorsSeen,
        lifecycleCombatAnchorsSeen = self.lifecycleCombatAnchorsSeen,
        lifecycleOutOfCombatAnchorsSeen = self.lifecycleOutOfCombatAnchorsSeen,
        lifecycleSecondaryTargetingPlayer = self.lifecycleSecondaryTargetingPlayer,
        lifecycleCombatHostileTargetingPlayer =
            self.lifecycleCombatHostileTargetingPlayer,
        lifecycleLastEvent = self.lifecycleLastEvent,
        lifecycleLastRole = self.lifecycleLastRole,
        lifecycleLastReaction = self.lifecycleLastReaction,
        lifecycleLastAnchor = self.lifecycleLastAnchor,
        lifecycleLastPlayerTargeting = self.lifecycleLastPlayerTargeting,
        lifecycleLastResult = self.lifecycleLastResult,
        lifecycleSecretResults = self.lifecycleSecretResults,
        lifecycleFailures = self.lifecycleFailures,
        secondaryThreatEvents = self.secondaryThreatEvents,
        secondaryThreatPrimaryEvents = self.secondaryThreatPrimaryEvents,
        secondaryThreatQualifiedEvents = self.secondaryThreatQualifiedEvents,
        secondaryThreatNonprimaryEvents = self.secondaryThreatNonprimaryEvents,
        secondaryThreatNoTableEvents = self.secondaryThreatNoTableEvents,
        secondaryThreatDisagreementEvents = self.secondaryThreatDisagreementEvents,
        secondaryThreatSecretEvents = self.secondaryThreatSecretEvents,
        secondaryThreatFailureEvents = self.secondaryThreatFailureEvents,
        secondaryThreatUnknownEvents = self.secondaryThreatUnknownEvents,
        secondaryThreatLastEvent = self.secondaryThreatLastEvent,
        secondaryThreatLastResult = self.secondaryThreatLastResult,
        secondaryThreatBasicOrdinaryEvents = self.secondaryThreatBasicOrdinaryEvents,
        secondaryThreatBasicPrimaryEvents = self.secondaryThreatBasicPrimaryEvents,
        secondaryThreatBasicNonprimaryEvents = self.secondaryThreatBasicNonprimaryEvents,
        secondaryThreatBasicSecretEvents = self.secondaryThreatBasicSecretEvents,
        secondaryThreatBasicMissingEvents = self.secondaryThreatBasicMissingEvents,
        secondaryThreatBasicFailureEvents = self.secondaryThreatBasicFailureEvents,
        secondaryThreatBasicEligibleEvents = self.secondaryThreatBasicEligibleEvents,
        secondaryThreatBasicEligibleDetailSecretEvents = self.secondaryThreatBasicEligibleDetailSecretEvents,
        secondaryThreatDetailOrdinaryEvents = self.secondaryThreatDetailOrdinaryEvents,
        secondaryThreatDetailTankingEvents = self.secondaryThreatDetailTankingEvents,
        secondaryThreatDetailSecretEvents = self.secondaryThreatDetailSecretEvents,
        secondaryThreatDetailMissingEvents = self.secondaryThreatDetailMissingEvents,
        secondaryThreatDetailFailureEvents = self.secondaryThreatDetailFailureEvents,
        secondaryThreatLastBasic = self.secondaryThreatLastBasic,
        secondaryThreatLastDetail = self.secondaryThreatLastDetail,
        moduleEnabled = self.moduleEnabled == true,
        eventFrameReady = self.eventFrame ~= nil,
        proxyReady = self.anchorProxy ~= nil,
        captureCount = self.captureCount,
        manualCount = self.manualCount,
        combatEventSamples = self.combatEventSamples,
        outOfCombatEventSamples = self.outOfCombatEventSamples,
        combatStateUnknownSamples = self.combatStateUnknownSamples,
        targetAnchorEverSeenInCombat = self.targetAnchorEverSeenInCombat,
        targetAnchorEverSeenOutOfCombat = self.targetAnchorEverSeenOutOfCombat,
        worldCandidateEverSeenOutOfCombat = self.worldCandidateEverSeenOutOfCombat,
        lastCombatEvent = self.lastCombatEvent,
        lastCombatPositiveEvent = self.lastCombatPositiveEvent,
        lastCombatAnchorPresent = self.lastCombatAnchorPresent,
        lastCombatFallback = self.lastCombatFallback,
        lastCombatAttachmentState = self.lastCombatAttachmentState,
        lastOutOfCombatEvent = self.lastOutOfCombatEvent,
        lastReason = self.lastReason,
        secretCheckerAvailable = api.secretChecker,
        nameplateAPIAvailable = api.nameplate,
        behindCameraAPIAvailable = api.behindCamera,
        reactionAPIAvailable = api.reaction,
        canAttackAPIAvailable = api.canAttack,
        isFriendAPIAvailable = api.isFriend,
        isTrivialAPIAvailable = api.isTrivial,
        combatLockdownAPIAvailable = api.combatLockdown,
        targetChangedRegistered =
            self.eventRegistration.PLAYER_TARGET_CHANGED
                == true,
        nameplateAddedRegistered =
            self.eventRegistration.NAME_PLATE_UNIT_ADDED
                == true,
        nameplateRemovedRegistered =
            self.eventRegistration.NAME_PLATE_UNIT_REMOVED
                == true,
        behindCameraChangedRegistered =
            self.eventRegistration.NAME_PLATE_UNIT_BEHIND_CAMERA_CHANGED
                == true,
        enteringWorldRegistered =
            self.eventRegistration.PLAYER_ENTERING_WORLD
                == true,
        targetChangedEvents =
            self.eventCounts.PLAYER_TARGET_CHANGED or 0,
        nameplateAddedEvents =
            self.eventCounts.NAME_PLATE_UNIT_ADDED or 0,
        nameplateRemovedEvents =
            self.eventCounts.NAME_PLATE_UNIT_REMOVED or 0,
        behindCameraChangedEvents =
            self.eventCounts.NAME_PLATE_UNIT_BEHIND_CAMERA_CHANGED or 0,
        enteringWorldEvents =
            self.eventCounts.PLAYER_ENTERING_WORLD or 0,
        failureCount = capture and capture.failureCount or 0,
        secretSkipCount = capture and capture.secretSkipCount or 0,
        anchorPresent = anchor.present == true,
        worldCandidate = capture and capture.worldCandidate == true or false,
        fallback = capture and capture.fallback or "uncaptured",
        behindCamera =
            capture
            and capture.behind
            and sanitizedBoolean(capture.behind)
            or nil,
        attachmentState =
            capture
            and attachmentState(capture.attachment)
            or "uncaptured",
        reactionCategory =
            reaction.reaction
            and reaction.reaction.category
            or nil,
        canAttack = sanitizedBoolean(reaction.canAttack),
        liveEnemyLastEligibility = self.liveEnemyLastEligibility or "not-tested",
        liveEnemyCombatFallbacks = self.liveEnemyCombatFallbacks or 0,
        isFriend = sanitizedBoolean(reaction.isFriend),
        isTrivial = sanitizedBoolean(reaction.isTrivial),
    }
end

function Probe:OnInitialize()
    -- Bounded scalar counters; never retain nameplate tokens or frame objects.
    self.lifecycleRawEvents = 0
    self.lifecycleAcceptedEvents = 0
    self.lifecycleRejectedEvents = 0
    self.lifecycleSecretTokens = 0
    self.lifecycleAddedEvents = 0
    self.lifecycleRemovedEvents = 0
    self.lifecycleUnitTargetEvents = 0
    self.lifecycleTargetAnchorsSeen = 0
    self.lifecycleSecondaryAnchorsSeen = 0
    self.lifecycleCombatAnchorsSeen = 0
    self.lifecycleOutOfCombatAnchorsSeen = 0
    self.lifecycleSecondaryTargetingPlayer = 0
    self.lifecycleCombatHostileTargetingPlayer = 0
    self.lifecycleSecretResults = 0
    self.lifecycleFailures = 0
    self.lifecycleLastEvent = "none"
    self.lifecycleLastRole = "unknown"
    self.lifecycleLastReaction = "unknown"
    self.lifecycleLastAnchor = "uncaptured"
    self.lifecycleLastPlayerTargeting = "unknown"
    self.lifecycleLastResult = "uncaptured"
    self.secondaryThreatEvents = 0
    self.secondaryThreatPrimaryEvents = 0
    self.secondaryThreatQualifiedEvents = 0
    self.secondaryThreatNonprimaryEvents = 0
    self.secondaryThreatNoTableEvents = 0
    self.secondaryThreatDisagreementEvents = 0
    self.secondaryThreatSecretEvents = 0
    self.secondaryThreatFailureEvents = 0
    self.secondaryThreatUnknownEvents = 0
    self.secondaryThreatLastEvent = "none"
    self.secondaryThreatLastResult = "unobserved"
    self.secondaryThreatBasicOrdinaryEvents = 0
    self.secondaryThreatBasicPrimaryEvents = 0
    self.secondaryThreatBasicNonprimaryEvents = 0
    self.secondaryThreatBasicSecretEvents = 0
    self.secondaryThreatBasicMissingEvents = 0
    self.secondaryThreatBasicFailureEvents = 0
    self.secondaryThreatBasicEligibleEvents = 0
    self.secondaryThreatBasicEligibleDetailSecretEvents = 0
    self.secondaryThreatDetailOrdinaryEvents = 0
    self.secondaryThreatDetailTankingEvents = 0
    self.secondaryThreatDetailSecretEvents = 0
    self.secondaryThreatDetailMissingEvents = 0
    self.secondaryThreatDetailFailureEvents = 0
    self.secondaryThreatLastBasic = "unobserved"
    self.secondaryThreatLastDetail = "unobserved"
    self.lifecycleRegistration = {}
    self.moduleEnabled = false
    self.captureCount = 0
    self.manualCount = 0
    -- Session-scoped scalar observations; no Blizzard frame/token retained.
    self.combatEventSamples = 0
    self.outOfCombatEventSamples = 0
    self.combatStateUnknownSamples = 0
    self.targetAnchorEverSeenInCombat = false
    self.targetAnchorEverSeenOutOfCombat = false
    self.worldCandidateEverSeenOutOfCombat = false
    self.lastCombatEvent = "none"
    self.lastCombatPositiveEvent = "none"
    self.lastCombatAnchorPresent = false
    self.lastCombatFallback = "uncaptured"
    self.lastCombatAttachmentState = "uncaptured"
    self.lastOutOfCombatEvent = "none"
    self.lastCapture = nil
    self.lastReason = nil
    self.eventCounts = {}
    self.eventRegistration = {}

    for index = 1, #EVENTS do
        local event = EVENTS[index]
        self.eventCounts[event] = 0
        self.eventRegistration[event] = false
    end

    local proxy = CreateFrame("Frame", nil, UIParent)
    proxy:SetSize(1, 1)
    proxy:Hide()
    self.anchorProxy = proxy

    local eventFrame = CreateFrame("Frame")

    for index = 1, #EVENTS do
        local event = EVENTS[index]
        self.eventRegistration[event] = pcall(
            eventFrame.RegisterEvent,
            eventFrame,
            event
        )
    end

    eventFrame:SetScript("OnEvent", function(_, event)
        if self.moduleEnabled ~= true then
            return
        end

        self.eventCounts[event] =
            (self.eventCounts[event] or 0) + 1

        local capture = self:Capture(event)
        self:RecordEventAnchor(event, capture)
    end)

    self.eventFrame = eventFrame

    -- Independent event channel preserves P0432's historical target-only
    -- capture lifecycle, including its exact payload-discard contract.
    local lifecycleFrame = CreateFrame("Frame")
    for index = 1, #LIFECYCLE_EVENTS do
        local event = LIFECYCLE_EVENTS[index]
        self.lifecycleRegistration[event] = pcall(
            lifecycleFrame.RegisterEvent, lifecycleFrame, event)
    end
    lifecycleFrame:SetScript("OnEvent", function(_, event, unit)
        if self.moduleEnabled ~= true then return end
        local observation = self:ObserveNameplateLifecycle(event, unit)
        self:ObserveGroupAnchorEvent(event, unit, observation)
        -- Preserve independent threat provenance; its 0/1/2/3 status
        -- must NOT determine whether Blizzard or Logres draws a nameplate.
        self:ObserveSecondaryThreat(event, unit, observation)
        local visual = self:ObserveSecondaryVisualEligibility(
            event, unit, observation)
        -- Rendering policy stays in HUD; probe never owns a native frame.
        local hud = Logres:GetModule("HUD")
        if hud and type(hud.ObserveSecondaryAggroTrial) == "function" then
            hud:ObserveSecondaryAggroTrial(event, unit, visual)
        end
    end)
    self.lifecycleFrame = lifecycleFrame
end

function Probe:OnEnable()
    self.moduleEnabled = true
    self:Capture("enable")
    self:RecordEventAnchor("enable", self.lastCapture)
end

function Probe:OnDisable()
    self.moduleEnabled = false

    if self.anchorProxy then
        pcall(
            self.anchorProxy.ClearAllPoints,
            self.anchorProxy
        )
    end
end

function Probe:RunDevWorldTargetProbe(emit)
    local status =
        Logres:GetModuleStatus("WorldTargetProbe")
    local probe =
        Logres:GetModule("WorldTargetProbe")
    local capture = probe:CaptureManual()
    local debugStatus = probe:GetDebugStatus()
    local captureOK = type(capture) == "table"

    local passed =
        captureOK
        and status.initialized == true
        and status.enabled == true
        and debugStatus.moduleEnabled == true
        and debugStatus.eventFrameReady == true
        and debugStatus.proxyReady == true
        and debugStatus.secretCheckerAvailable == true
        and debugStatus.nameplateAPIAvailable == true
        and debugStatus.behindCameraAPIAvailable == true
        and debugStatus.reactionAPIAvailable == true
        and debugStatus.canAttackAPIAvailable == true
        and debugStatus.isFriendAPIAvailable == true
        and debugStatus.isTrivialAPIAvailable == true
        and debugStatus.combatLockdownAPIAvailable == true
        and debugStatus.targetChangedRegistered == true
        and debugStatus.nameplateAddedRegistered == true
        and debugStatus.nameplateRemovedRegistered == true
        and debugStatus.behindCameraChangedRegistered == true
        and debugStatus.enteringWorldRegistered == true
        and debugStatus.failureCount == 0

    emit(string.format(
        "Logres worldtargetprobe: %s (capture=%s captures=%s manual=%s last=%s events=target:%s add:%s remove:%s behind:%s world:%s api=secret:%s plate:%s behind:%s reaction:%s attack:%s friend:%s trivial:%s combat:%s anchor=%s candidate=%s attachment=%s fallback=%s reactionCategory=%s canAttack=%s friend=%s trivial=%s secretSkips=%s failures=%s)",
        passed and "PASS" or "FAIL",
        tostring(captureOK),
        tostring(debugStatus.captureCount),
        tostring(debugStatus.manualCount),
        tostring(debugStatus.lastReason),
        tostring(debugStatus.targetChangedEvents),
        tostring(debugStatus.nameplateAddedEvents),
        tostring(debugStatus.nameplateRemovedEvents),
        tostring(debugStatus.behindCameraChangedEvents),
        tostring(debugStatus.enteringWorldEvents),
        tostring(debugStatus.secretCheckerAvailable),
        tostring(debugStatus.nameplateAPIAvailable),
        tostring(debugStatus.behindCameraAPIAvailable),
        tostring(debugStatus.reactionAPIAvailable),
        tostring(debugStatus.canAttackAPIAvailable),
        tostring(debugStatus.isFriendAPIAvailable),
        tostring(debugStatus.isTrivialAPIAvailable),
        tostring(debugStatus.combatLockdownAPIAvailable),
        tostring(debugStatus.anchorPresent),
        tostring(debugStatus.worldCandidate),
        tostring(debugStatus.attachmentState),
        tostring(debugStatus.fallback),
        tostring(debugStatus.reactionCategory),
        tostring(debugStatus.canAttack),
        tostring(debugStatus.isFriend),
        tostring(debugStatus.isTrivial),
        tostring(debugStatus.secretSkipCount),
        tostring(debugStatus.failureCount)
    ))

    local lines = probe:GetDiagnosticLines()

    for index = 1, #lines do
        emit(
            "Logres worldtargetprobe: "
            .. tostring(lines[index])
        )
    end
end
