local _, Logres = ...

local SOURCE_COMMIT = "15666a6e67938a1ab5caf041406464251db111ca"

local RESTORE_EVENTS = {
    QUEST_ACCEPTED = true,
    QUEST_FINISHED = true,
    QUEST_PROGRESS = true,
    QUEST_COMPLETE = true,
    PLAYER_ENTERING_WORLD = true,
}

local Suppression =
    Logres:RegisterModule("QuestOfferStockSuppression", {
        autoEnable = true,
    })

local function isSecret(value)
    if type(issecretvalue) ~= "function" then
        return true
    end

    local ok, secret = pcall(issecretvalue, value)
    if not ok then
        return true
    end

    return secret == true
end

local function safeBoolean(label, func, ...)
    if type(func) ~= "function" then
        return nil, label .. "-api-unavailable", false
    end

    local ok, value = pcall(func, ...)
    if not ok then
        return nil, label .. "-call-failed", false
    end

    if isSecret(value) then
        return nil, label .. "-secret", true
    end

    if type(value) ~= "boolean" then
        return nil, label .. "-invalid", false
    end

    return value, nil, false
end

local function readShown(frame, label)
    if not frame or type(frame.IsShown) ~= "function" then
        return nil, label .. "-shown-unavailable", false
    end

    return safeBoolean(label .. "-shown", frame.IsShown, frame)
end

local function readMouse(frame, label)
    if not frame or type(frame.IsMouseEnabled) ~= "function" then
        return nil, label .. "-mouse-unavailable", false
    end

    return safeBoolean(label .. "-mouse", frame.IsMouseEnabled, frame)
end

local function protectedInCombat(frame)
    local inCombat, combatError, combatSecret =
        safeBoolean("combat", InCombatLockdown)

    if inCombat == nil then
        return nil, combatError, combatSecret
    end

    if not inCombat then
        return false, nil, false
    end

    if not frame or type(frame.IsProtected) ~= "function" then
        return nil, "protected-api-unavailable", false
    end

    local protected, protectedError, protectedSecret =
        safeBoolean("protected", frame.IsProtected, frame)

    if protected == nil then
        return nil, protectedError, protectedSecret
    end

    return protected, nil, false
end

function Suppression:GetFrames()
    return _G.QuestFrameDetailPanel,
        _G.QuestFrameAcceptButton,
        _G.QuestFrameDeclineButton
end

function Suppression:RecordUnsupported(reason, secretObserved)
    self.requestedEnabled = false
    self.pending = false
    self.lastSupportReason = reason
    self.lastReason = reason
    self.unsupportedCount = self.unsupportedCount + 1
    Logres:TraceEvent("quest", "suppression-unsupported", {reason = reason})

    if secretObserved then
        self.secretBlockCount = self.secretBlockCount + 1
    end
end

function Suppression:CheckSupportedOffer()
    local detailPanel, acceptButton, declineButton = self:GetFrames()

    local combat, combatError, combatSecret =
        safeBoolean("combat", InCombatLockdown)
    if combat == nil then
        return false, combatError, combatSecret, false
    end
    if combat then
        return false, "combat-fail-open", false, true
    end

    if not detailPanel or not acceptButton or not declineButton then
        return false, "stock-controls-unavailable", false, false
    end

    local panelShown, panelError, panelSecret =
        readShown(detailPanel, "detail-panel")

    if panelShown == nil then
        return false, panelError, panelSecret, false
    end

    if not panelShown then
        return false, "detail-panel-not-shown", false, true
    end

    local autoAccept, autoError, autoSecret =
        safeBoolean("auto-accept", QuestGetAutoAccept)

    if autoAccept == nil then
        return false, autoError, autoSecret, false
    end

    if autoAccept then
        return false, "auto-accept-offer", false, false
    end

    local pvp, pvpError, pvpSecret =
        safeBoolean("pvp-offer", QuestFlagsPVP)

    if pvp == nil then
        return false, pvpError, pvpSecret, false
    end

    if pvp then
        return false, "pvp-confirmation-required", false, false
    end

    local acceptShown, acceptShownError, acceptShownSecret =
        readShown(acceptButton, "accept")
    if acceptShown == nil then
        return false, acceptShownError, acceptShownSecret, false
    end

    local declineShown, declineShownError, declineShownSecret =
        readShown(declineButton, "decline")
    if declineShown == nil then
        return false, declineShownError, declineShownSecret, false
    end

    if not acceptShown or not declineShown then
        -- Forever 71427 Init hides BOTH mouse controls. Detail text fade
        -- independently Disable()s Accept until its animation finishes;
        -- that is not quest acceptance readiness for our fully rendered
        -- narrative. Retain the SAME ordinary autoaccept/PvP, stage and
        -- identity restrictions used by the established mouse path.
        local dialogue=Logres:GetModule("QuestDialogue")
        if acceptShown~=false or declineShown~=false or not dialogue
            or type(dialogue.QuestControllerMode)~="function" or not dialogue:QuestControllerMode() then
            return false, "stock-buttons-not-shown", false, false
        end
        -- Do not read mouse-button enabled state here: it is presentation
        -- timing, not the native controller prompt's IsQuestAcceptValid.
        -- Progress/reward are DIFFERENT stages and keep their own gates.
    end

    local acceptProtected, acceptProtectedError, acceptProtectedSecret =
        protectedInCombat(acceptButton)
    if acceptProtected == nil then
        return false, acceptProtectedError, acceptProtectedSecret, false
    end

    local declineProtected, declineProtectedError, declineProtectedSecret =
        protectedInCombat(declineButton)
    if declineProtected == nil then
        return false, declineProtectedError, declineProtectedSecret, false
    end

    if acceptProtected or declineProtected then
        return false, "combat-protected", false, true
    end

    return true, "supported", false, false
end

function Suppression:CaptureButton(frame, label)
    if not frame
        or type(frame.GetAlpha) ~= "function"
        or type(frame.SetAlpha) ~= "function"
        or type(frame.EnableMouse) ~= "function"
    then
        return nil, label .. "-mutation-api-unavailable"
    end

    local mouseEnabled, mouseError, mouseSecret =
        readMouse(frame, label)

    if mouseEnabled == nil then
        if mouseSecret then
            self.secretBlockCount = self.secretBlockCount + 1
        end
        return nil, mouseError
    end

    local alphaOK, alpha = pcall(frame.GetAlpha, frame)
    if not alphaOK then
        return nil, label .. "-alpha-read-failed"
    end

    -- Alpha may be secret-capable. It is captured only as an opaque restoration
    -- token and is never inspected, compared, formatted, counted, or persisted.
    return {
        frame = frame,
        alpha = alpha,
        mouseEnabled = mouseEnabled,
        label = label,
    }, nil
end

function Suppression:CaptureSnapshot()
    local _, acceptButton, declineButton = self:GetFrames()

    local acceptSnapshot, acceptError =
        self:CaptureButton(acceptButton, "accept")
    if not acceptSnapshot then
        return nil, acceptError
    end

    local declineSnapshot, declineError =
        self:CaptureButton(declineButton, "decline")
    if not declineSnapshot then
        return nil, declineError
    end

    local visualSnapshot, visualError = self:CaptureOfferPresentation()
    if not visualSnapshot then
        return nil, visualError
    end

    return {
        accept = acceptSnapshot,
        decline = declineSnapshot,
        visual = visualSnapshot,
    }, nil
end

function Suppression:SuppressButton(snapshot)
    snapshot.frame:SetAlpha(0)
    snapshot.frame:EnableMouse(false)
end

function Suppression:RestoreButton(snapshot)
    snapshot.frame:SetAlpha(snapshot.alpha)
    snapshot.frame:EnableMouse(snapshot.mouseEnabled)
end

function Suppression:EmergencyRestoreButton(snapshot)
    local frame = snapshot and snapshot.frame
    if not frame then
        return false
    end

    local ok = pcall(function()
        frame:SetAlpha(1)
        frame:EnableMouse(true)
    end)

    return ok == true
end

function Suppression:EmergencyRestore(snapshot)
    if not snapshot then
        return false
    end

    local acceptOK = self:EmergencyRestoreButton(snapshot.accept)
    local declineOK = self:EmergencyRestoreButton(snapshot.decline)
    local visualOK = self:EmergencyRestoreOfferPresentation(snapshot.visual)

    if acceptOK and declineOK and visualOK then
        self.emergencyRestoreCount = self.emergencyRestoreCount + 1
        return true
    end

    return false
end

-- P0168: quest offer presentation is a complete Logres-owned visual only when
-- P0165 has already established ordinary offer + usable action controls.
-- Blizzard's QuestFrame remains SHOWN for quest lifecycle/escape handling.
-- We never Hide(), reparent, or suppress other quest states.
function Suppression:CaptureOfferPresentation()
    local questFrame = _G.QuestFrame
    if not questFrame then
        return nil, "quest-frame-unavailable"
    end

    local shown, shownError, shownSecret =
        readShown(questFrame, "quest-frame")
    if shown ~= true then
        if shownSecret then
            self.secretBlockCount = self.secretBlockCount + 1
        end
        return nil, shownError or "quest-frame-not-shown"
    end

    if type(questFrame.GetChildren) ~= "function"
        or type(questFrame.GetAlpha) ~= "function"
        or type(questFrame.SetAlpha) ~= "function"
    then
        return nil, "quest-frame-visual-api-unavailable"
    end

    local alphaOK, originalAlpha = pcall(questFrame.GetAlpha, questFrame)
    if not alphaOK then
        return nil, "quest-frame-alpha-capture-failed"
    end
    -- originalAlpha is an OPAQUE restoration token; do not inspect it.

    local queue = { questFrame }
    local captured = {}
    local index = 1
    while index <= #queue do
        local frame = queue[index]
        if isSecret(frame) then
            self.secretBlockCount = self.secretBlockCount + 1
            return nil, "quest-frame-child-secret"
        end
        if type(frame.EnableMouse) ~= "function"
            or type(frame.GetChildren) ~= "function"
        then
            return nil, "quest-frame-child-mutation-api-unavailable"
        end
        local mouse, mouseError, mouseSecret =
            readMouse(frame, "quest-frame-child")
        if mouse == nil then
            if mouseSecret then
                self.secretBlockCount = self.secretBlockCount + 1
            end
            return nil, mouseError
        end
        captured[#captured + 1] = {
            frame = frame,
            mouseEnabled = mouse,
        }
        local childrenOK, children = pcall(function()
            return { frame:GetChildren() }
        end)
        if not childrenOK then
            return nil, "quest-frame-children-read-failed"
        end
        for childIndex = 1, #children do
            local child = children[childIndex]
            if isSecret(child) then
                self.secretBlockCount = self.secretBlockCount + 1
                return nil, "quest-frame-child-secret"
            end
            queue[#queue + 1] = child
            if #queue > 512 then
                return nil, "quest-frame-subtree-too-large"
            end
        end
        index = index + 1
    end

    return {
        frame = questFrame,
        alpha = originalAlpha,
        mouseFrames = captured,
    }, nil
end

function Suppression:SuppressOfferPresentation(snapshot)
    -- Invisibility without input removal would leave invisible Blizzard clicks.
    for index = 1, #snapshot.mouseFrames do
        snapshot.mouseFrames[index].frame:EnableMouse(false)
    end
    snapshot.frame:SetAlpha(0)
end

function Suppression:RestoreOfferPresentation(snapshot)
    -- Restore captured mouse ownership and then the opaque original alpha.
    -- Never restore a blanket 'true' or assume the user's stock defaults.
    for index = 1, #snapshot.mouseFrames do
        local entry = snapshot.mouseFrames[index]
        entry.frame:EnableMouse(entry.mouseEnabled)
    end
    snapshot.frame:SetAlpha(snapshot.alpha)
end

function Suppression:EmergencyRestoreOfferPresentation(snapshot)
    if not snapshot then
        return false
    end
    local ok = pcall(function()
        for index = 1, #snapshot.mouseFrames do
            local entry = snapshot.mouseFrames[index]
            entry.frame:EnableMouse(entry.mouseEnabled)
        end
        -- Emergency fail-open uses visible stock alpha if opaque restore fails.
        snapshot.frame:SetAlpha(1)
    end)
    return ok == true
end

function Suppression:ApplySuppression(reason)
    if self.appliedEnabled then
        self.pending = false
        self.lastReason = reason or "already-applied"
        self.lastError = nil
        return true, "applied"
    end

    local supported, supportReason, secretObserved, retryable =
        self:CheckSupportedOffer()

    self.lastSupportReason = supportReason

    if not supported then
        if retryable then
            self.pending = true
            self.lastReason = supportReason
            if secretObserved then
                self.secretBlockCount = self.secretBlockCount + 1
            end
            return false, supportReason
        end

        self:RecordUnsupported(supportReason, secretObserved)
        return false, supportReason
    end

    local snapshot, snapshotError = self:CaptureSnapshot()
    if not snapshot then
        self.requestedEnabled = false
        self.pending = false
        self.failureCount = self.failureCount + 1
        self.lastReason = "capture-failed"
        self.lastError = snapshotError
        Logres:TraceEvent("quest", "suppression-failed", {reason = "capture-failed"})
        return false, "capture-failed"
    end

    local dialogue=Logres:GetModule("QuestDialogue")
    if dialogue and type(dialogue.QuestControllerMode)=="function" and dialogue:QuestControllerMode()
        and not self:CanBridgeVisual(snapshot.visual) then
        self:RecordUnsupported("controller-offer-subtree-unqualified",false)
        return false,"controller-offer-subtree-unqualified"
    end
    local ok, suppressError = pcall(function()
        self:SuppressButton(snapshot.accept)
        self:SuppressButton(snapshot.decline)
        self:SuppressOfferPresentation(snapshot.visual)
    end)

    if not ok then
        local restored = pcall(function()
            self:RestoreButton(snapshot.accept)
            self:RestoreButton(snapshot.decline)
            self:RestoreOfferPresentation(snapshot.visual)
        end)

        if not restored then
            self:EmergencyRestore(snapshot)
        end

        self.requestedEnabled = false
        self.pending = false
        self.failureCount = self.failureCount + 1
        self.lastReason = "suppression-failed"
        self.lastError = tostring(suppressError)
        Logres:TraceEvent("quest", "suppression-failed", {reason = "suppression-failed"})
        return false, "suppression-failed"
    end

    self.snapshot = snapshot
    self.appliedEnabled = true
    self.pending = false
    self.applyCount = self.applyCount + 1
    self.lastReason = reason or "applied"
    self.lastError = nil
    Logres:TraceEvent("quest", "suppression-applied", {result = self.lastReason,
        applied = true})
    return true, "applied"
end

function Suppression:Restore(reason)
    self.requestedEnabled = false
    self.pending = false

    if not self.appliedEnabled then
        self.snapshot = nil
        self.lastReason = reason or "already-restored"
        self.lastError = nil
        return true, "restored"
    end

    local snapshot = self.snapshot
    if not snapshot then
        self.appliedEnabled = false
        self.failureCount = self.failureCount + 1
        self.lastReason = "restore-missing-snapshot"
        self.lastError = "active suppression had no restoration snapshot"
        return false, "restore-missing-snapshot"
    end

    local ok, restoreError = pcall(function()
        self:RestoreButton(snapshot.accept)
        self:RestoreButton(snapshot.decline)
        self:RestoreOfferPresentation(snapshot.visual)
    end)

    if not ok then
        local emergency = self:EmergencyRestore(snapshot)
        self.appliedEnabled = not emergency
        self.snapshot = emergency and nil or snapshot
        self.failureCount = self.failureCount + 1
        self.lastReason = emergency
            and "restore-emergency-fail-open"
            or "restore-failed"
        self.lastError = tostring(restoreError)
        return emergency, self.lastReason
    end

    self.appliedEnabled = false
    self.snapshot = nil
    self.restoreCount = self.restoreCount + 1
    self.lastReason = reason or "restored"
    self.lastError = nil
    Logres:TraceEvent("quest", "suppression-restored", {
        reason = self.lastReason, applied = false})
    return true, "restored"
end

function Suppression:RequestEnabled(enabled, reason)
    if enabled ~= true then
        return self:Restore(reason or "request-off")
    end

    self.requestedEnabled = true
    return self:ApplySuppression(reason or "request-on")
end

function Suppression:CanHoldOfferForTransition()
    if not self.appliedEnabled or not self.snapshot then return false end
    return self:CanBridgeVisual(self.snapshot.visual)
end

function Suppression:CanBridgeVisual(snapshot)
    local combat = safeBoolean("combat", InCombatLockdown)
    if combat ~= false then return false end
    -- A delayed restoration can cross combat. Hold only a captured
    -- subtree whose frames all establish ordinary nonprotected capability.
    for _, entry in ipairs(snapshot.mouseFrames) do
        local frame = entry.frame
        local protected = safeBoolean("protected", frame.IsProtected, frame)
        if protected ~= false then return false end
    end
    return true
end

function Suppression:NotifyDialogue()
    local ok, dialogue = pcall(
        Logres.GetModule,
        Logres,
        "QuestDialogue"
    )

    if not ok
        or not dialogue
        or type(dialogue.UpdateOfferControls) ~= "function"
    then
        return
    end

    pcall(dialogue.UpdateOfferControls, dialogue)
    if type(dialogue.MaybeBeginOfferControllerFocus)=="function" then
        pcall(dialogue.MaybeBeginOfferControllerFocus,dialogue)
    end
end

function Suppression:Reconcile(reason)
    if not self.requestedEnabled then
        return false, "not-requested"
    end

    local applied, result = self:ApplySuppression(reason)
    if applied then
        self:NotifyDialogue()
    end

    return applied, result
end

function Suppression:GetDebugStatus()
    local _, acceptButton, declineButton = self:GetFrames()

    return {
        moduleEnabled = self:IsEnabled(),
        sourceCommit = SOURCE_COMMIT,
        requestedEnabled = self.requestedEnabled == true,
        appliedEnabled = self.appliedEnabled == true,
        pending = self.pending == true,
        snapshotReady = self.snapshot ~= nil,
        visualOwned = self.appliedEnabled == true,
        visualFrameCount = self.snapshot and self.snapshot.visual
            and #self.snapshot.visual.mouseFrames or 0,
        detailHooked = self.detailHooked == true,
        eventFrameReady = self.eventFrame ~= nil,
        acceptFound = acceptButton ~= nil,
        declineFound = declineButton ~= nil,
        applyCount = self.applyCount,
        restoreCount = self.restoreCount,
        unsupportedCount = self.unsupportedCount,
        secretBlockCount = self.secretBlockCount,
        failureCount = self.failureCount,
        emergencyRestoreCount = self.emergencyRestoreCount,
        lastSupportReason = self.lastSupportReason,
        lastReason = self.lastReason,
        lastError = self.lastError,
    }
end

function Suppression:OnInitialize()
    self.requestedEnabled = false
    self.appliedEnabled = false
    self.pending = false
    self.snapshot = nil
    self.detailHooked = false

    self.applyCount = 0
    self.restoreCount = 0
    self.unsupportedCount = 0
    self.secretBlockCount = 0
    self.failureCount = 0
    self.emergencyRestoreCount = 0

    self.lastSupportReason = "initialize"
    self.lastReason = "initialize"
    self.lastError = nil

    local detailPanel = _G.QuestFrameDetailPanel
    if detailPanel
        and type(detailPanel.HookScript) == "function"
    then
        detailPanel:HookScript("OnShow", function()
            self:Reconcile("detail-panel-onshow")
        end)

        detailPanel:HookScript("OnHide", function()
            if self.appliedEnabled or self.requestedEnabled then
                self:Restore("detail-panel-onhide")
            end
        end)

        self.detailHooked = true
    end

    local eventFrame = CreateFrame("Frame")
    eventFrame:SetScript("OnEvent", function(_, event, ...)
        if event == "PLAYER_REGEN_ENABLED" then
            if self.pending and self.requestedEnabled then
                self:Reconcile("combat-ended")
            end
            return
        end

        if RESTORE_EVENTS[event]
            and (self.appliedEnabled or self.requestedEnabled)
        then
            -- P0387: QUEST_ACCEPTED for the previously accepted quest may
            -- arrive after a new QUEST_DETAIL already gained Logres ownership.
            -- Use only addon-owned identity and fully guarded event payload.
            if event == "QUEST_ACCEPTED" and self.appliedEnabled
                and self.requestedEnabled then
                local found, dialogue = pcall(Logres.GetModule,
                    Logres, "QuestDialogue")
                if found and dialogue and
                    type(dialogue.ShouldPreserveNewOfferOnAccepted) == "function" then
                    local ok, preserve = pcall(
                        dialogue.ShouldPreserveNewOfferOnAccepted,
                        dialogue, ...)
                    if ok and preserve == true then
                        Logres:TraceEvent("quest", "late-accepted-stock-preserved",
                            {result = "new-offer-stock-retained"})
                        return
                    end
                end
            end
            self:Restore("event:" .. event)
        end
    end)
    self.eventFrame = eventFrame
end

function Suppression:OnEnable()
    self.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    self.eventFrame:RegisterEvent("QUEST_ACCEPTED")
    self.eventFrame:RegisterEvent("QUEST_FINISHED")
    self.eventFrame:RegisterEvent("QUEST_PROGRESS")
    self.eventFrame:RegisterEvent("QUEST_COMPLETE")
    self.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

    self:OwnCleanup(function()
        self.eventFrame:UnregisterAllEvents()
    end)
end

function Suppression:OnDisable()
    local restored, result = self:Restore("module-disabled")
    if not restored then
        Logres:DevPrint(
            "QuestOfferStockSuppression restore failed: "
            .. tostring(self.lastError or result)
        )
    end
end

function Suppression:RunDevQuestOfferStockSuppressionCheck(emit)
    local status =
        Logres:GetModuleStatus("QuestOfferStockSuppression")
    local suppression =
        Logres:GetModule("QuestOfferStockSuppression")
    local debugStatus =
        suppression:GetDebugStatus()
    local dialogue =
        Logres:GetModule("QuestDialogue")
    local dialogueDebug =
        dialogue:GetDebugStatus()

    local productionEligible =
        dialogueDebug.presentationShown == true
        and dialogueDebug.offerActionsEnabled == true
        and dialogueDebug.offerActionPreview ~= true

    local supportedOwnershipExpected =
        productionEligible
        and debugStatus.lastSupportReason == "supported"

    local ownershipCoherent =
        (debugStatus.appliedEnabled ~= true
            and debugStatus.snapshotReady ~= true)
        or (
            debugStatus.appliedEnabled == true
            and debugStatus.requestedEnabled == true
            and debugStatus.snapshotReady == true
        )

    local passed =
        status.initialized == true
        and status.enabled == true
        and debugStatus.moduleEnabled == true
        and debugStatus.sourceCommit
            == "15666a6e67938a1ab5caf041406464251db111ca"
        and debugStatus.failureCount == 0
        and debugStatus.lastError == nil
        and ownershipCoherent
        and (
            not supportedOwnershipExpected
            or debugStatus.appliedEnabled == true
        )

    emit(string.format(
        "Logres questofferstocksuppressioncheck: %s (source=%s requested=%s applied=%s pending=%s snapshot=%s detailHooked=%s accept=%s decline=%s support=%s apply=%s restore=%s unsupported=%s secrets=%s failures=%s emergency=%s reason=%s error=%s)",
        passed and "PASS" or "FAIL",
        tostring(debugStatus.sourceCommit),
        tostring(debugStatus.requestedEnabled),
        tostring(debugStatus.appliedEnabled),
        tostring(debugStatus.pending),
        tostring(debugStatus.snapshotReady),
        tostring(debugStatus.detailHooked),
        tostring(debugStatus.acceptFound),
        tostring(debugStatus.declineFound),
        tostring(debugStatus.lastSupportReason),
        tostring(debugStatus.applyCount),
        tostring(debugStatus.restoreCount),
        tostring(debugStatus.unsupportedCount),
        tostring(debugStatus.secretBlockCount),
        tostring(debugStatus.failureCount),
        tostring(debugStatus.emergencyRestoreCount),
        tostring(debugStatus.lastReason),
        tostring(debugStatus.lastError)
    ))
    emit(string.format(
        "Logres quest offer presentation: owned=%s capturedFrames=%s (QuestFrame remains shown; stock mouse subtree disabled only for supported ordinary offers)",
        tostring(debugStatus.visualOwned),
        tostring(debugStatus.visualFrameCount)
    ))
end
