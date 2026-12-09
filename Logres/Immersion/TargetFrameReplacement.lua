local _, Logres = ...

local TargetFrameReplacement =
    Logres:RegisterModule("TargetFrameReplacement", {
        OnInitialize = function(self)
            self.requestedEnabled = false
            self.appliedEnabled = false
            self.pending = false
            self.snapshot = nil
            self.unitWatchRegistered = false
            self.interactionConfigured = false
            self.interactionMouseOwnedByLogres = false
            self.stockPresentationSuppressed = false
            self.stockMouseSuppressed = false
            self.contextualSuppressedCount = 0
            self.lastError = nil
            self.lastReason = "not-yet-requested"
            self.playerMenuReason = "not-built"
            self.playerMenuReady = false
            self.playerMenuEventsReady = false

            local interaction = CreateFrame(
                "Button",
                "LogresTargetUnitInteraction",
                UIParent,
                "SecureUnitButtonTemplate"
            )

            interaction:SetSize(260, 54)
            interaction:SetPoint("CENTER", UIParent, "CENTER", 0, -54)
            interaction:SetFrameStrata("HIGH")
            interaction:SetFrameLevel(101)
            interaction:RegisterForClicks("AnyUp")
            interaction:SetAttribute("unit", "target")
            interaction:SetAttribute("*type1", "target")
            interaction:SetAttribute("*type2", "togglemenu")
            interaction:EnableMouse(false)
            interaction:Hide()

            self.interaction = interaction
            self.interactionConfigured = true

            local eventFrame = CreateFrame("Frame")
            eventFrame:SetScript("OnEvent", function(_, event)
                self:HandleEvent(event)
            end)
            self.eventFrame = eventFrame
        end,

        OnEnable = function(self)
            self.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
            self.playerMenuEventsReady = self:RegisterPlayerMenuEvents()

            self:SubscribePreferences(function(_, _, changes)
                if changes.screenSpaceEnemyFrameEnabled and self.appliedEnabled then
                    self:RequestEnabled(true, "screen-enemy-preference")
                    self:RefreshScreenPresentation()
                end
            end)

            self:OwnCleanup(function()
                self.eventFrame:UnregisterAllEvents()
            end)
        end,

        OnDisable = function(self)
            if not self.appliedEnabled then
                return
            end

            if InCombatLockdown() then
                Logres:DevPrint(
                    "TargetFrameReplacement disabled during combat while "
                    .. "selective replacement was active; stock restoration "
                    .. "was not attempted."
                )
                return
            end

            self.requestedEnabled = false
            self:ApplyRequestedState("module-disable")
        end,
    })

local PRESERVED_CONTEXT_KEYS = {
    "Auras",
    "RaidTargetIcon",
    "QuestIcon",
    "PingIconFrame",
}

local SUPPRESSED_CONTEXT_KEYS = {
    "HighLevelTexture",
    "LeaderIcon",
    "GuideIcon",
    "BossIcon",
    "PvpIcon",
    "PvpBackgroundIcon", -- P0471: independently rendered native faction crest
    "PrestigePortrait",
    "PrestigeBadge",
    "PetBattleIcon",
    "NumericalThreat",
}

-- Values returned by these protected/secret-capable frame queries are treated
-- as opaque restoration tokens. Do not branch, compare, format, or inspect them.
local function captureMouseState(frame)
    local state = {
        enabled = nil,
        clickEnabled = nil,
        motionEnabled = nil,
    }

    if type(frame.IsMouseEnabled) == "function" then
        state.enabled = frame:IsMouseEnabled()
    end

    if type(frame.IsMouseClickEnabled) == "function" then
        state.clickEnabled = frame:IsMouseClickEnabled()
    end

    if type(frame.IsMouseMotionEnabled) == "function" then
        state.motionEnabled = frame:IsMouseMotionEnabled()
    end

    return state
end

local function suppressMouse(frame)
    if type(frame.EnableMouse) == "function" then
        frame:EnableMouse(false)
    end

    if type(frame.SetMouseClickEnabled) == "function" then
        frame:SetMouseClickEnabled(false)
    end

    if type(frame.SetMouseMotionEnabled) == "function" then
        frame:SetMouseMotionEnabled(false)
    end
end

local function restoreMouse(frame, state)
    if state.enabled ~= nil
        and type(frame.EnableMouse) == "function"
    then
        frame:EnableMouse(state.enabled)
    end

    if state.clickEnabled ~= nil
        and type(frame.SetMouseClickEnabled) == "function"
    then
        frame:SetMouseClickEnabled(state.clickEnabled)
    end

    if state.motionEnabled ~= nil
        and type(frame.SetMouseMotionEnabled) == "function"
    then
        frame:SetMouseMotionEnabled(state.motionEnabled)
    end
end

function TargetFrameReplacement:GetStockFrames()
    local targetFrame = _G.TargetFrame

    if not targetFrame then
        return nil, "missing TargetFrame"
    end

    local container = targetFrame.TargetFrameContainer
    if not container then
        return nil, "missing TargetFrame.TargetFrameContainer"
    end

    local content = targetFrame.TargetFrameContent
    if not content then
        return nil, "missing TargetFrame.TargetFrameContent"
    end

    local main = content.TargetFrameContentMain
    if not main then
        return nil,
            "missing TargetFrame.TargetFrameContent.TargetFrameContentMain"
    end

    local contextual = content.TargetFrameContentContextual
    if not contextual then
        return nil,
            "missing TargetFrame.TargetFrameContent.TargetFrameContentContextual"
    end

    local preserved = {}

    for index = 1, #PRESERVED_CONTEXT_KEYS do
        local key = PRESERVED_CONTEXT_KEYS[index]
        local region = contextual[key]

        if not region then
            return nil,
                "missing preserved TargetFrame contextual child: "
                .. tostring(key)
        end

        preserved[#preserved + 1] = {
            key = key,
            region = region,
        }
    end

    local suppressed = {}

    for index = 1, #SUPPRESSED_CONTEXT_KEYS do
        local key = SUPPRESSED_CONTEXT_KEYS[index]
        local region = contextual[key]

        if not region then
            return nil,
                "missing suppressed TargetFrame contextual child: "
                .. tostring(key)
        end

        if type(region.GetAlpha) ~= "function"
            or type(region.SetAlpha) ~= "function"
        then
            return nil,
                "TargetFrame contextual child lacks alpha API: "
                .. tostring(key)
        end

        suppressed[#suppressed + 1] = {
            key = key,
            region = region,
        }
    end

    return {
        targetFrame = targetFrame,
        container = container,
        contentMain = main,
        contextual = contextual,
        preserved = preserved,
        suppressed = suppressed,
        targetOfTarget =
            targetFrame.totFrame or _G.TargetFrameToT,
    }
end

function TargetFrameReplacement:IsInteractionReady()
    return self.interaction ~= nil
        and self.interactionConfigured == true
        and type(RegisterUnitWatch) == "function"
        and type(UnregisterUnitWatch) == "function"
end

function TargetFrameReplacement:CaptureStock()
    local frames, frameError = self:GetStockFrames()

    if not frames then
        return nil, frameError
    end

    if not self:IsInteractionReady() then
        return nil,
            "Logres secure target interaction is not configured"
    end

    local suppressed = {}

    for index = 1, #frames.suppressed do
        local entry = frames.suppressed[index]

        suppressed[index] = {
            key = entry.key,
            region = entry.region,

            -- Opaque secret-capable alpha restoration token.
            -- Transport only; never inspect.
            alpha = entry.region:GetAlpha(),
        }
    end

    return {
        targetFrame = frames.targetFrame,
        container = frames.container,
        contentMain = frames.contentMain,
        preserved = frames.preserved,
        suppressed = suppressed,

        -- Alpha values are restoration tokens here; do not inspect them.
        containerAlpha = frames.container:GetAlpha(),
        contentMainAlpha = frames.contentMain:GetAlpha(),

        mouse = captureMouseState(frames.targetFrame),
    }
end

function TargetFrameReplacement:RefreshScreenPresentation()
    local ok, hud = pcall(Logres.GetModule, Logres, "HUD")
    if ok and hud and type(hud.UpdateTarget) == "function" then hud:UpdateTarget() end
end

-- P0609: selected-player menu is a separate, visibly labelled secure control.
-- It never borrows a hidden world plate or the opt-out enemy hit rectangle.
local function playerMenuRead(fn, ...)
    if type(fn) ~= "function" or type(issecretvalue) ~= "function" then return nil, false end
    local ok, value = pcall(fn, ...)
    if not ok then return nil, false end
    local checked, secret = pcall(issecretvalue, value)
    if not checked or secret ~= false then return nil, false end
    return value, true
end

local function playerMenuUnlocked()
    local value, ok = playerMenuRead(InCombatLockdown)
    return ok and value == false
end

function TargetFrameReplacement:RegisterPlayerMenuEvents()
    local function register(fn, ...)
        local result, ok = playerMenuRead(fn, self.eventFrame, ...)
        return ok and result ~= false
    end
    return register(self.eventFrame.RegisterEvent, "PLAYER_TARGET_CHANGED")
        and register(self.eventFrame.RegisterEvent, "PLAYER_ENTERING_WORLD")
        and register(self.eventFrame.RegisterEvent, "PLAYER_REGEN_DISABLED")
        and register(self.eventFrame.RegisterUnitEvent, "UNIT_NAME_UPDATE", "target")
end

function TargetFrameReplacement:BuildPlayerMenu()
    if self.playerMenuReady then return true end
    if self.playerMenuBuildFailed or not playerMenuUnlocked()
        or not self.playerMenuEventsReady or type(RegisterStateDriver) ~= "function" then
        self.playerMenuReason = "secure-menu-capability-unavailable"
        return false
    end
    local ok = pcall(function()
        local button = CreateFrame("Button", "LogresSelectedPlayerMenu", UIParent,
            "SecureUnitButtonTemplate,SecureHandlerStateTemplate")
        self.playerMenu = button
        button:Hide()
        button:SetSize(198, 34)
        assert(Logres.Layout.Bind(button, "targetFallback", "CENTER", "CENTER") == true)
        -- P0619: the chart has a mouse-enabled MEDIUM shell and independent
        -- HIGH markers. Keep our secure menu below both; no invisible
        -- foreground hit region is installed.
        button:SetFrameStrata("LOW")
        button:SetFrameLevel(102)
        button:RegisterForClicks("AnyUp")
        button:SetAttribute("unit", "target")
        button:SetAttribute("*type1", "target")
        button:SetAttribute("*type2", "togglemenu")
        -- The native driver may hide on combat/no target; it never shows.
        -- Only an ordinary fresh target classification below may show it.
        button:SetAttribute("_onstate-logresplayermenu", [[
            if newstate == "hide" then self:Hide() end
        ]])
        local name = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        name:SetPoint("TOP", button, "TOP", 0, 0)
        name:SetWidth(190)
        name:SetJustifyH("CENTER")
        local color = Logres.Theme.hudTypography.targetName
        name:SetTextColor(color[1], color[2], color[3], color[4])
        name:SetShadowColor(0, 0, 0, .96)
        name:SetShadowOffset(1, -1)
        local cue = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        cue:SetPoint("TOP", name, "BOTTOM", 0, -3)
        cue:SetTextColor(.85, .75, .56, 1)
        cue:SetText("Player actions  ·  Right-click")
        self.playerMenuName = name
        local result, registered = playerMenuRead(RegisterStateDriver, button,
            "logresplayermenu", "[combat] hide; [@target,noexists] hide; ready")
        assert(registered and result ~= false)
        button:EnableMouse(true)
    end)
    if not ok then
        if self.playerMenu then pcall(self.playerMenu.Hide, self.playerMenu) end
        self.playerMenuBuildFailed = true
        self.playerMenuReason = "secure-menu-build-refused"
        return false
    end
    self.playerMenuReady = true
    self.playerMenuReason = "ready-hidden"
    if Logres.Layout and Logres.Layout.ReconcileControllerScale then Logres.Layout.ReconcileControllerScale() end
    return true
end

function TargetFrameReplacement:HidePlayerMenu(reason)
    self.playerMenuRequestedVisible = false
    if not playerMenuUnlocked() then
        self.playerMenuReason = "secure-driver-hide-deferred"
        return true -- native driver owns combat hide, no protected write here
    end
    if self.playerMenu then self.playerMenu:Hide() end
    self.playerMenuChartYielded = reason == "controller-chart-native-menu"
    self.playerMenuReason = reason or "hidden"
    return true
end

function TargetFrameReplacement:PlayerMenuFailOpen(reason)
    -- Preserve stock information/interaction before retiring our own surface.
    local restored = true
    if self.appliedEnabled then
        local ok, result = pcall(self.DisableReplacement, self, "player-menu-fail-open")
        restored = ok and result == true
    end
    if restored then
        self.requestedEnabled = false
        self.pending = false
        self.lastReason = "player-menu-fail-open"
        self.lastError = reason
    else
        -- If restoration itself refused, do not pretend the old identity
        -- still owns the menu. Keep any surviving visible control generic.
        if self.playerMenuName then pcall(self.playerMenuName.SetText, self.playerMenuName, "Target") end
        self.lastReason = "player-menu-restore-refused"
        self.lastError = "player-menu-stock-restore-refused"
    end
    self.playerMenuReason = reason
    return false
end

function TargetFrameReplacement:RefreshPlayerMenu()
    if not playerMenuUnlocked() then
        self.playerMenuRequestedVisible = false
        self.playerMenuReason = "combat-driver-hide"
        return true
    end
    if not self.appliedEnabled or Logres:GetPreference("immersionEnabled") ~= true
        or Logres:GetPreference("screenSpaceEnemyFrameEnabled") == true then
        return self:HidePlayerMenu("native-or-screen-menu")
    end
    local exists, known = playerMenuRead(UnitExists, "target")
    if not known or (exists ~= nil and type(exists) ~= "boolean") then
        return self:PlayerMenuFailOpen("target-existence-unverified")
    end
    if exists ~= true then return self:HidePlayerMenu("no-target") end
    local player, playerKnown = playerMenuRead(UnitIsPlayer, "target")
    if not playerKnown or type(player) ~= "boolean" then
        return self:PlayerMenuFailOpen("target-player-unverified")
    end
    if not player then return self:HidePlayerMenu("not-player") end
    local own, ownKnown = playerMenuRead(UnitIsUnit, "target", "player")
    if not ownKnown or type(own) ~= "boolean" then
        return self:PlayerMenuFailOpen("target-self-unverified")
    end
    if own then return self:HidePlayerMenu("self-menu-retained") end
    if Logres.ControllerChartTargetMenuReady and Logres:ControllerChartTargetMenuReady() then
        return self:HidePlayerMenu("controller-chart-native-menu")
    end
    if not self:BuildPlayerMenu() then return self:PlayerMenuFailOpen(self.playerMenuReason) end
    local shown = pcall(function()
        -- The name is secret-capable: direct native forwarding only. The
        -- static action caption remains visible even if the name is absent.
        self.playerMenuName:SetText(UnitName("target"))
        self.playerMenu:Show()
    end)
    if not shown then return self:PlayerMenuFailOpen("player-menu-consumer-refused") end
    self.playerMenuRequestedVisible = true
    self.playerMenuChartYielded = false
    self.playerMenuReason = "selected-player-menu"
    return true
end

-- Explicit chart visibility or controller ownership edge, no polling.
-- Combat uses the existing hide-only secure driver and regen reconciliation.
function Logres:RefreshControllerChartPlayerMenu()
    if not playerMenuUnlocked() then return end
    local found, target = pcall(self.GetModule,self,"TargetFrameReplacement")
    if not found or not target or not target.appliedEnabled then return end
    if not target.playerMenuChartYielded and not (self.MinimapLiveActive == true and self.controllerKeyboardYielded == true) then return end
    local ok = pcall(target.RefreshPlayerMenu,target)
    if not ok then target.playerMenuReason = "controller-chart-menu-refused" end
end

function TargetFrameReplacement:GetPlayerMenuIncidentStatus()
    return {ready=self.playerMenuReady==true, eventsReady=self.playerMenuEventsReady==true,
        requestedVisible=self.playerMenuRequestedVisible==true,
        reason=self.playerMenuReason or "not-built", applied=self.appliedEnabled==true,
        pending=self.pending==true}
end

function TargetFrameReplacement:EnableInteraction()
    if Logres:GetPreference("screenSpaceEnemyFrameEnabled") ~= true then
        self:DisableInteraction()
        return
    end
    if self.unitWatchRegistered then
        self.interaction:EnableMouse(true)
        self.interactionMouseOwnedByLogres = true
        return
    end

    self.interaction:EnableMouse(true)
    self.interactionMouseOwnedByLogres = true

    RegisterUnitWatch(self.interaction)
    self.unitWatchRegistered = true
end

function TargetFrameReplacement:DisableInteraction()
    if self.unitWatchRegistered then
        UnregisterUnitWatch(self.interaction)
        self.unitWatchRegistered = false
    end

    self.interaction:EnableMouse(false)
    self.interactionMouseOwnedByLogres = false
    self.interaction:Hide()
end

function TargetFrameReplacement:SuppressStock(snapshot)
    self.contextualSuppressedCount = 0

    for index = 1, #snapshot.suppressed do
        local entry = snapshot.suppressed[index]

        entry.region:SetAlpha(0)
        self.contextualSuppressedCount =
            self.contextualSuppressedCount + 1
    end

    snapshot.container:SetAlpha(0)
    snapshot.contentMain:SetAlpha(0)
    self.stockPresentationSuppressed = true

    suppressMouse(snapshot.targetFrame)
    self.stockMouseSuppressed = true
end

function TargetFrameReplacement:RestoreStock(snapshot)
    snapshot.container:SetAlpha(snapshot.containerAlpha)
    snapshot.contentMain:SetAlpha(snapshot.contentMainAlpha)

    for index = 1, #snapshot.suppressed do
        local entry = snapshot.suppressed[index]

        -- Feed the opaque captured alpha token directly back.
        entry.region:SetAlpha(entry.alpha)
    end

    restoreMouse(snapshot.targetFrame, snapshot.mouse)

    self.contextualSuppressedCount = 0
    self.stockPresentationSuppressed = false
    self.stockMouseSuppressed = false
end

function TargetFrameReplacement:EnableReplacement(reason)
    if not playerMenuUnlocked() then
        self.pending = true
        self.lastReason = reason or "deferred-enable"
        return false
    end
    -- If the ordinary player menu cannot be built, do not suppress the
    -- only remaining native target action surface when screen fallback is off.
    if Logres:GetPreference("screenSpaceEnemyFrameEnabled") ~= true
        and not self:BuildPlayerMenu() then
        return self:PlayerMenuFailOpen(self.playerMenuReason)
    end
    if self.appliedEnabled then
        local ok = pcall(self.EnableInteraction, self)
        self.pending = not ok
        self.lastError = not ok and "screen interaction update refused" or nil
        self.lastReason = reason or "already-applied"
        return ok and self:RefreshPlayerMenu()
    end

    local snapshot, captureError = self:CaptureStock()

    if not snapshot then
        self.requestedEnabled = false
        self.pending = false
        self.lastError = captureError
        self.lastReason = reason or "capture-failed"
        return false
    end

    local interactionOK, interactionError =
        pcall(function()
            self:EnableInteraction()
        end)

    if not interactionOK then
        pcall(function()
            self:DisableInteraction()
        end)

        self.requestedEnabled = false
        self.pending = false
        self.lastError =
            "secure target interaction enable failed: "
            .. tostring(interactionError)
        self.lastReason = reason or "interaction-failed"
        return false
    end

    local suppressed, suppressError =
        pcall(function()
            self:SuppressStock(snapshot)
        end)

    if not suppressed then
        local restoreOK, restoreError =
            pcall(function()
                self:RestoreStock(snapshot)
            end)

        pcall(function()
            self:DisableInteraction()
        end)

        self.requestedEnabled = false
        self.pending = false
        self.appliedEnabled = false
        self.snapshot = nil

        if restoreOK then
            self.lastError =
                "TargetFrame selective suppression failed and "
                .. "stock state was restored: "
                .. tostring(suppressError)
        else
            self.lastError =
                "TargetFrame selective suppression failed; "
                .. "restoration also failed: "
                .. tostring(suppressError)
                .. " | "
                .. tostring(restoreError)
        end

        self.lastReason = reason or "suppression-failed"
        return false
    end

    self.snapshot = snapshot
    self.appliedEnabled = true
    self.pending = false
    self.lastError = nil
    self.lastReason = reason or "enabled"

    return self:RefreshPlayerMenu()
end

function TargetFrameReplacement:DisableReplacement(reason)
    if not self.appliedEnabled then
        self.requestedEnabled = false
        self.pending = false
        self.lastError = nil
        self.lastReason = reason or "already-disabled"

        pcall(function()
            self:DisableInteraction()
            self:HidePlayerMenu("stock-retained")
        end)

        self.contextualSuppressedCount = 0
        self.stockPresentationSuppressed = false
        self.stockMouseSuppressed = false

        return true
    end

    if InCombatLockdown() then
        self.pending = true
        self.lastReason = reason or "deferred-disable"
        return false
    end

    local snapshot = self.snapshot

    if not snapshot then
        self.requestedEnabled = false
        self.appliedEnabled = false
        self.pending = false
        self.lastError =
            "TargetFrame replacement active without restoration snapshot"
        self.lastReason = reason or "missing-snapshot"
        return false
    end

    local restored, restoreError =
        pcall(function()
            self:RestoreStock(snapshot)
        end)

    if not restored then
        self.lastError =
            "TargetFrame stock restoration failed: "
            .. tostring(restoreError)
        self.lastReason = reason or "restore-failed"
        return false
    end

    local interactionDisabled, interactionError =
        pcall(function()
            self:DisableInteraction()
            self:HidePlayerMenu("stock-restored")
        end)

    self.appliedEnabled = false
    self.requestedEnabled = false
    self.pending = false
    self.snapshot = nil

    if not interactionDisabled then
        self.lastError =
            "TargetFrame stock restored but Logres target "
            .. "interaction did not disable: "
            .. tostring(interactionError)
        self.lastReason = reason or "interaction-disable-failed"
        return false
    end

    self.lastError = nil
    self.lastReason = reason or "disabled"

    return true
end

function TargetFrameReplacement:ApplyRequestedState(reason)
    if self.requestedEnabled then
        return self:EnableReplacement(reason)
    end

    return self:DisableReplacement(reason)
end

function TargetFrameReplacement:RequestEnabled(enabled, reason)
    self.requestedEnabled = enabled == true
    self.lastReason = reason or "request"

    if InCombatLockdown() then
        self.pending = true
        return false, "deferred"
    end

    local applied = self:ApplyRequestedState(reason)

    if applied then
        return true, "applied"
    end

    return false, "failed"
end

function TargetFrameReplacement:HandleEvent(event)
    if event == "PLAYER_REGEN_ENABLED"
        and self.pending
    then
        self:ApplyRequestedState("PLAYER_REGEN_ENABLED")
        self:RefreshScreenPresentation()
    end
    if self.appliedEnabled then self:RefreshPlayerMenu() end
end

function TargetFrameReplacement:GetRecoveryStatus()
    return {
        moduleEnabled = self:IsEnabled(),
        requestedEnabled = self.requestedEnabled == true,
        appliedEnabled = self.appliedEnabled == true,
        pending = self.pending == true,
        snapshotReady = self.snapshot ~= nil,

        interactionConfigured =
            self.interactionConfigured == true,
        unitWatchRegistered =
            self.unitWatchRegistered == true,
        interactionMouseOwnedByLogres =
            self.interactionMouseOwnedByLogres == true,

        stockPresentationSuppressed =
            self.stockPresentationSuppressed == true,
        stockMouseSuppressed =
            self.stockMouseSuppressed == true,
        contextualSuppressedCount =
            self.contextualSuppressedCount,

        lastReason = self.lastReason,
        lastError = self.lastError,
    }
end

function TargetFrameReplacement:GetDebugStatus()
    local frames, frameError = self:GetStockFrames()

    return {
        moduleEnabled = self:IsEnabled(),

        requestedEnabled = self.requestedEnabled == true,
        appliedEnabled = self.appliedEnabled == true,
        pending = self.pending == true,
        snapshotReady = self.snapshot ~= nil,

        lastReason = self.lastReason,
        lastError = self.lastError or frameError,

        targetFrameFound =
            frames and frames.targetFrame ~= nil or false,
        containerFound =
            frames and frames.container ~= nil or false,
        contentMainFound =
            frames and frames.contentMain ~= nil or false,
        contextualFound =
            frames and frames.contextual ~= nil or false,

        preservedCount =
            frames and #frames.preserved or 0,
        suppressedContextCount =
            frames and #frames.suppressed or 0,
        contextualSuppressedCount =
            self.contextualSuppressedCount,

        stockPresentationSuppressed =
            self.stockPresentationSuppressed == true,
        stockMouseSuppressed =
            self.stockMouseSuppressed == true,

        interactionReady =
            self:IsInteractionReady(),
        interactionConfigured =
            self.interactionConfigured == true,
        unitWatchRegistered =
            self.unitWatchRegistered == true,
        interactionMouseOwnedByLogres =
            self.interactionMouseOwnedByLogres == true,

        interactionUnit = "target",
        interactionLeftType = "target",
        interactionRightType = "togglemenu",

        targetOfTargetFound =
            frames and frames.targetOfTarget ~= nil or false,

        wholeTargetFrameSuppressedByLogres = false,
        targetOfTargetSuppressedByLogres = false,
        focusFrameSuppressedByLogres = false,
        bossFramesSuppressedByLogres = false,
        partyFramesSuppressedByLogres = false,
    }
end

-- P0360: read-only D-026 TargetFrame structural diagnostic.
function TargetFrameReplacement:RunDevTargetFrameCheck(emit, boolText)
    local status =
        Logres:GetModuleStatus("TargetFrameReplacement")
    local replacement =
        Logres:GetModule("TargetFrameReplacement")
    local debugStatus =
        replacement:GetDebugStatus()

    local expected =
        Logres:GetPreference("immersionEnabled") == true

    local stateMatches =
        debugStatus.requestedEnabled == expected
        and (
            debugStatus.appliedEnabled == expected
            or (
                debugStatus.pending
                and InCombatLockdown()
            )
        )

    local presentationMatches = true

    if not debugStatus.pending and expected then
        presentationMatches =
            debugStatus.targetFrameFound == true
            and debugStatus.containerFound == true
            and debugStatus.contentMainFound == true
            and debugStatus.contextualFound == true
            and debugStatus.stockPresentationSuppressed == true
            and debugStatus.stockMouseSuppressed == true
            and debugStatus.preservedCount == 4
            and debugStatus.suppressedContextCount == 10
            and debugStatus.contextualSuppressedCount == 10
            and debugStatus.interactionReady == true
            and debugStatus.interactionConfigured == true
            and (
                (Logres:GetPreference("screenSpaceEnemyFrameEnabled") == true
                    and debugStatus.unitWatchRegistered == true
                    and debugStatus.interactionMouseOwnedByLogres == true)
                or (Logres:GetPreference("screenSpaceEnemyFrameEnabled") ~= true
                    and debugStatus.unitWatchRegistered == false
                    and debugStatus.interactionMouseOwnedByLogres == false)
            )
            and debugStatus.interactionUnit == "target"
            and debugStatus.interactionLeftType == "target"
            and debugStatus.interactionRightType == "togglemenu"
            and debugStatus.snapshotReady == true
    elseif not debugStatus.pending then
        presentationMatches =
            debugStatus.appliedEnabled == false
            and debugStatus.snapshotReady == false
            and debugStatus.unitWatchRegistered == false
            and debugStatus.interactionMouseOwnedByLogres == false
            and debugStatus.stockPresentationSuppressed == false
            and debugStatus.stockMouseSuppressed == false
            and debugStatus.contextualSuppressedCount == 0
    end

    local preservationSafe =
        debugStatus.wholeTargetFrameSuppressedByLogres == false
        and debugStatus.targetOfTargetSuppressedByLogres == false
        and debugStatus.focusFrameSuppressedByLogres == false
        and debugStatus.bossFramesSuppressedByLogres == false
        and debugStatus.partyFramesSuppressedByLogres == false

    local passed =
        status.initialized == true
        and status.enabled == true
        and debugStatus.moduleEnabled == true
        and stateMatches
        and presentationMatches
        and preservationSafe
        and debugStatus.lastError == nil

    if passed then
        emit(string.format(
            "Logres targetframecheck: PASS (expected=%s applied=%s pending=%s frame=%s container=%s main=%s contextual=%s stockPresentation=%s stockMouseSuppressed=%s contextualSuppressed=%s preserved=%s interactionReady=%s configured=%s watch=%s mouseOwned=%s unit=%s types=%s/%s wholeFrame=false tot=false focus=false boss=false party=false reason=%s)",
            boolText(expected),
            boolText(debugStatus.appliedEnabled),
            boolText(debugStatus.pending),
            boolText(debugStatus.targetFrameFound),
            boolText(debugStatus.containerFound),
            boolText(debugStatus.contentMainFound),
            boolText(debugStatus.contextualFound),
            boolText(debugStatus.stockPresentationSuppressed),
            boolText(debugStatus.stockMouseSuppressed),
            tostring(debugStatus.contextualSuppressedCount),
            tostring(debugStatus.preservedCount),
            boolText(debugStatus.interactionReady),
            boolText(debugStatus.interactionConfigured),
            boolText(debugStatus.unitWatchRegistered),
            boolText(debugStatus.interactionMouseOwnedByLogres),
            tostring(debugStatus.interactionUnit),
            tostring(debugStatus.interactionLeftType),
            tostring(debugStatus.interactionRightType),
            tostring(debugStatus.lastReason)
        ))
        return
    end

    emit(string.format(
        "Logres targetframecheck: FAIL (initialized=%s enabled=%s moduleEnabled=%s expected=%s requested=%s applied=%s pending=%s stateMatches=%s presentationMatches=%s preservationSafe=%s frame=%s container=%s main=%s contextual=%s stockPresentation=%s stockMouseSuppressed=%s contextualSuppressed=%s preserved=%s interactionReady=%s configured=%s watch=%s mouseOwned=%s unit=%s types=%s/%s snapshot=%s wholeFrame=%s tot=%s focus=%s boss=%s party=%s reason=%s error=%s)",
        tostring(status.initialized),
        tostring(status.enabled),
        tostring(debugStatus.moduleEnabled),
        tostring(expected),
        tostring(debugStatus.requestedEnabled),
        tostring(debugStatus.appliedEnabled),
        tostring(debugStatus.pending),
        tostring(stateMatches),
        tostring(presentationMatches),
        tostring(preservationSafe),
        tostring(debugStatus.targetFrameFound),
        tostring(debugStatus.containerFound),
        tostring(debugStatus.contentMainFound),
        tostring(debugStatus.contextualFound),
        tostring(debugStatus.stockPresentationSuppressed),
        tostring(debugStatus.stockMouseSuppressed),
        tostring(debugStatus.contextualSuppressedCount),
        tostring(debugStatus.preservedCount),
        tostring(debugStatus.interactionReady),
        tostring(debugStatus.interactionConfigured),
        tostring(debugStatus.unitWatchRegistered),
        tostring(debugStatus.interactionMouseOwnedByLogres),
        tostring(debugStatus.interactionUnit),
        tostring(debugStatus.interactionLeftType),
        tostring(debugStatus.interactionRightType),
        tostring(debugStatus.snapshotReady),
        tostring(debugStatus.wholeTargetFrameSuppressedByLogres),
        tostring(debugStatus.targetOfTargetSuppressedByLogres),
        tostring(debugStatus.focusFrameSuppressedByLogres),
        tostring(debugStatus.bossFramesSuppressedByLogres),
        tostring(debugStatus.partyFramesSuppressedByLogres),
        tostring(debugStatus.lastReason),
        tostring(debugStatus.lastError)
    ))
end
