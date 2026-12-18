local _, Logres = ...

-- P0616: Forever has a separate, native gamepad action owner. Only
-- classify ordinary capability values; never inspect native frame state.
local function controllerOrdinary(value)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, value)
    return ok and secret == false
end

local function controllerRead(fn, ...)
    if not controllerOrdinary(fn) or type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok and controllerOrdinary(value) then return value end
end

function Logres:NativeControllerActionsReady()
    -- Capability read only. Do not inspect raw sticks, modifiers, frame
    -- visibility, action storage, attributes, or protected presentation.
    if controllerRead(InCombatLockdown) ~= false then return false, "combat-or-unverified" end
    local mode = InputUtil and controllerRead(InputUtil.IsGamepadUIEnabled)
    if mode ~= true then return false, "not-native-interface" end
    local owner = _G.GamepadMainActionBarFrame
    if not controllerOrdinary(owner) or (type(owner) ~= "table" and type(owner) ~= "userdata") then
        return false, "native-owner-unavailable"
    end
    local context = Enum and Enum.BindingContext and Enum.BindingContext.GamepadModeInGameCore
    if not controllerOrdinary(context) or type(context) ~= "number" then return false, "native-context-unverified" end
    if not C_KeyBindings or controllerRead(C_KeyBindings.IsBindingContextActive, context) ~= true then
        return false, "native-context-unverified"
    end
    return true, "native-controller-capability"
end

function Logres:ControllerActionYield()
    -- A released keyboard cluster must be shown before any normal action
    -- owner can reacquire its stock surface. The hold survives lockdown.
    return self.controllerKeyboardYielded == true or self:NativeControllerActionsReady()
end

local CONTROLLER_SIDE_KEYS = {"secondary", "utility", "bar4", "bar5"}

local function keyboardRouteClear(owner)
    return owner and owner.bindingRoutingEnabled == false
        and owner.bindingsApplied == false and owner.pendingBindingRefresh == false
end

local ALPHA_POLICY = {
    world = {
        primary = 0.00,
        secondary = 0.00,
        utility = 0.00,
    },
    pvp = {
        primary = 0.00,
        secondary = 0.00,
        utility = 0.00,
    },
    instance = {
        primary = 0.00,
        secondary = 0.00,
        utility = 0.00,
    },
    combat = {
        primary = 1.00,
        secondary = 0.85,
        utility = 0.75,
        bar4 = 1.00,
    },
}

local Context = Logres:RegisterModule("ActionContext", {
    OnInitialize = function(self)
        self.policyName = "world"
        self.primaryAlpha = 1
        self.secondaryAlpha = 0.00
        self.utilityAlpha = 0.00
        self.petAlpha = 0.00
        self.feedbackFramesUpdated = 0
        self.hovered = {}
        self.hoverHooksInstalled = false
        self.hoverHookCount = 0
        self.hoverEnterCount = 0
        self.hoverLeaveCount = 0
        self.hoverEffectsEnabled = false
        self.secureDriverReady = false
        self.secureDriverLastResult = "not-attempted"
        self.protectedRootSkips = 0
        self.secureFeedbackRefs = 0
        self.secureRootDriverFrames = {}
        self.secureRootDriversByKey = {}
        self.secureRootDriverCount = 0
        self.secureRootDriverLastResult = "not-attempted"
        self.pendingDisableReconcile = false
        self.postCombatReconciles = 0
        self.postCombatHoverRepairs = 0
        self.postCombatHoverUnknown = 0
        self.postCombatLastResult = "not-attempted"
        -- Read-only transition evidence; no protected frame attributes,
        -- native state, or secure snippets are inspected or modified.
        self.combatEnteredEvents = 0
        self.combatLeftEvents = 0
        self.combatEventLastPolicy = "none"
        self.combatEventLastDriver = "none"
        self.disableEventFrame = CreateFrame("Frame")
        self.disableEventFrame:SetScript("OnEvent", function(_, event, name)
            if event == "INPUT_DEVICE_INTERFACE_TRANSITION" or event == "PLAYER_ENTERING_WORLD"
                or event == "BINDINGS_LOADED" or event == "VARIABLES_LOADED"
                or (event == "UPDATE_BINDINGS" and self.controllerActionWaitingForCore)
                or (event == "ADDON_LOADED" and (name == "Blizzard_GamepadActionBars" or name == "Blizzard_Gamepad")) then
                if self:IsEnabled() then
                    self:BindControllerStartupPageOwner()
                    self:ReconcileControllerActions(event)
                    -- Native Core.lua can activate its binding context AFTER
                    -- our immediate callback. Settle the ownership itself,
                    -- not merely HUD startup after a successful first read.
                    self:ScheduleControllerHUDStart(event,true)
                end
                return
            end
            if event == "ADDON_LOADED" or event == "UPDATE_BINDINGS" then return end
            if event == "PLAYER_REGEN_DISABLED" then
                if not self:IsEnabled() then return end
                -- P0499: Player combat entry is authoritative before the
                -- eventual shared-state UNIT_AURA snapshot. The restricted
                -- driver still owns protected cluster alpha in lockdown.
                self:ApplyPolicy("combat")
                self.combatEnteredEvents = self.combatEnteredEvents + 1
                self.combatEventLastPolicy = self.policyName or "none"
                self.combatEventLastDriver = self.secureDriverLastResult or "none"
                if type(Logres.TraceEvent) == "function" then
                    Logres:TraceEvent("action", "combat-enter-observed", {
                        result = self.combatEventLastPolicy,
                        reason = self.combatEventLastDriver,
                    })
                end
                return
            end
            if event ~= "PLAYER_REGEN_ENABLED"
                or (InCombatLockdown and InCombatLockdown()) then return end
            self.combatLeftEvents = self.combatLeftEvents + 1
            self.combatEventLastPolicy = self.policyName or "none"
            self.combatEventLastDriver = self.secureDriverLastResult or "none"
            if type(Logres.TraceEvent) == "function" then
                Logres:TraceEvent("action", "combat-exit-observed", {
                    result = self.combatEventLastPolicy,
                    reason = self.combatEventLastDriver,
                })
            end
            if self.pendingDisableReconcile == true then
                self:FinishPendingDisable()
            elseif self.hoverEffectsEnabled == true and self:IsEnabled() then
                self:ReconcileAfterCombat()
                self:ReconcileControllerActions(event)
            end
        end)
    end,

    OnEnable = function(self)
        self.pendingDisableReconcile = false
        if Logres.Layout and Logres.Layout.SetControllerScaleSuspended then Logres.Layout.SetControllerScaleSuspended(false) end
        -- Active modules also need an OOC recovery event. A state callback
        -- can run before secure combat lockdown actually lifts.
        self.disableEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        self.disableEventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
        for _, event in ipairs({"INPUT_DEVICE_INTERFACE_TRANSITION", "PLAYER_ENTERING_WORLD", "ADDON_LOADED", "UPDATE_BINDINGS", "BINDINGS_LOADED", "VARIABLES_LOADED"}) do
            pcall(self.disableEventFrame.RegisterEvent, self.disableEventFrame, event)
        end
        if self.SubscribePreferences then
            self:SubscribePreferences(function()
                self:ReconcileControllerActions("preferences")
            end)
        end
        self.hoverEffectsEnabled = true
        self:InstallHoverHooks()
        self:InstallCombatDriver()
        self:SubscribeState(function(current)
            self:ApplyState(current)
        end)

        self:ApplyState(Logres:GetState())
        self:BindControllerStartupCallbacks()
        self:BindControllerStartupPageOwner()
        self:ReconcileControllerActions("module-enable")
        self:ScheduleControllerHUDStart("module-enable",true)
    end,

    OnDisable = function(self)
        if Logres.ControllerHUDLive then Logres.ControllerHUDLive:Stop("action-context-disabled") end
        -- Installed secure-button hover hooks remain, but cannot reapply
        -- dimming after the action context module is disabled.
        self.hoverEffectsEnabled = false
        self.hovered = {}
        -- Protected-state teardown is deferred if the module is disabled
        -- during combat. Keep the secure driver live until its safe release.
        if InCombatLockdown and InCombatLockdown() then
            self.pendingDisableReconcile = true
            self.disableEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        else
            self:FinishPendingDisable()
        end
    end,
})

-- P0617: a narrow native decorative palette lease. Never change the
-- crossbar's layout, masks, control visibility, bindings or gameplay art.
-- Native shape changes keep owning atlases; do not reassert over them.
local PALETTE_ANCHORS = {"TopCenteredAnchor", "LeftCenteredAnchor", "RightCenteredAnchor", "BottomCenteredAnchor"}
local NORMAL_ATLASES = {
    ["gamepad-actionbar-squareslot-border-normal"] = true,
    ["gamepad-actionbar-circleslot-border-normal"] = true,
}
local CIRCLE_SHADOW_ATLASES = { ["gamepad-actionbar-circleslot-dropshadow"] = true }
local SQUARE_SHADOW_ATLASES = { ["gamepad-actionbar-squareslot-dropshadow"] = true }

local function paletteField(object, key)
    if not controllerOrdinary(object) or (type(object) ~= "table" and type(object) ~= "userdata") then return nil end
    local ok, value = pcall(function() return object[key] end)
    if ok and controllerOrdinary(value) then return value end
end

local function paletteBuildReady()
    if not controllerOrdinary(GetBuildInfo) or type(GetBuildInfo) ~= "function" then return false end
    local ok, _, build = pcall(GetBuildInfo)
    return ok and controllerOrdinary(build) and (build == "71309" or build == "71346" or build == "71427" or build == "71542")
end

local function paletteUnitColor(value)
    -- Secret or unclassified components are refused before inspection.
    return controllerOrdinary(value) and type(value) == "number" and value >= 0 and value <= 1
end

local function paletteCapture(parent, key, atlases, kind)
    local region = paletteField(parent, key)
    if not region then return nil end
    local owner = controllerRead(paletteField(region, "GetParent"), region)
    local objectType = controllerRead(paletteField(region, "GetObjectType"), region)
    local atlas = controllerRead(paletteField(region, "GetAtlas"), region)
    if owner ~= parent or objectType ~= "Texture" or type(atlas) ~= "string" or not atlases[atlas:lower()] then return nil end
    local getter, setter = paletteField(region, "GetVertexColor"), paletteField(region, "SetVertexColor")
    if type(getter) ~= "function" or type(setter) ~= "function" then return nil end
    -- Capture original color solely for reversible presentation. Never read
    -- a post-mutation value to prove that a native texture changed.
    local ok, r,g,b,a = pcall(getter, region)
    if not ok or not paletteUnitColor(r) or not paletteUnitColor(g)
        or not paletteUnitColor(b) or not paletteUnitColor(a) then return nil end
    return {region=region, parent=parent, setter=setter, r=r,g=g,b=b,a=a, kind=kind}
end

local function paletteCaptureAll(owner)
    local page = paletteField(owner, "PageUnit")
    local tokens, seen = {}, {}
    for _, anchorKey in ipairs(PALETTE_ANCHORS) do
        local bar = paletteField(paletteField(page, anchorKey), "Bar")
        for _, groupKey in ipairs({"Left", "Right"}) do
            -- Top/right slots 5..8 are the four reserved native controls.
            -- Never modify their artwork, targeting/interaction or prompts.
            if anchorKey ~= "TopCenteredAnchor" or groupKey ~= "Right" then
                local group = paletteField(bar, groupKey)
                for index=1,4 do
                    local button = paletteField(group, "ActionButton"..index)
                    if not button then return nil, "button-unavailable", #tokens end
                    for _, spec in ipairs({
                        {"NormalTexture", NORMAL_ATLASES, "border"},
                        {"CircleShadow", CIRCLE_SHADOW_ATLASES, "shadow"},
                        {"SquareShadow", SQUARE_SHADOW_ATLASES, "shadow"},
                    }) do
                        local token = paletteCapture(button, spec[1], spec[2], spec[3])
                        if not token or seen[token.region] then return nil, "texture-unavailable", #tokens end
                        seen[token.region] = true
                        tokens[#tokens+1] = token
                    end
                end
            end
        end
    end
    return tokens, "captured", #tokens
end

function Context:ReleaseControllerPalette()
    local tokens = self.controllerPaletteTokens
    if not tokens or #tokens == 0 then return true end
    if controllerRead(InCombatLockdown) ~= false then
        self.controllerPaletteReason = "restore-combat-deferred"
        return false
    end
    local failed = {}
    for index=#tokens,1,-1 do
        local token = tokens[index]
        -- Identity guard; an unexpected reparent is not permission to write.
        local owner = controllerRead(paletteField(token.region, "GetParent"), token.region)
        if owner ~= token.parent or not pcall(token.setter, token.region, token.r, token.g, token.b, token.a) then
            failed[#failed+1] = token
        end
    end
    self.controllerPaletteTokens = failed
    self.controllerPaletteLeased = #failed
    self.controllerPaletteReason = #failed == 0 and "restored" or "restore-refused"
    return #failed == 0
end

function Context:ReconcileControllerPalette(eligible)
    if controllerRead(InCombatLockdown) ~= false then return end
    if eligible ~= true or Logres.controllerKeyboardYielded ~= true then
        self:ReleaseControllerPalette()
        self.controllerPaletteAttempted = false
        self.controllerPaletteOwner = nil
        return
    end
    if not paletteBuildReady() then
        if not self.controllerPaletteTokens or #self.controllerPaletteTokens == 0 then
            self.controllerPaletteReason = "build-unverified"
        end
        return
    end
    local owner = _G.GamepadMainActionBarFrame
    if not controllerOrdinary(owner) or not owner then return end
    if self.controllerPaletteAttempted and self.controllerPaletteOwner == owner then return end
    if not self:ReleaseControllerPalette() then return end
    self.controllerPaletteAttempted = true
    self.controllerPaletteOwner = owner
    local tokens, reason, count = paletteCaptureAll(owner)
    self.controllerPaletteCaptured = count
    if not tokens then self.controllerPaletteReason = reason; return end
    self.controllerPaletteTokens = {}
    for _, token in ipairs(tokens) do
        -- Log before the setter: a setter can mutate and then raise.
        self.controllerPaletteTokens[#self.controllerPaletteTokens+1] = token
        local ok
        if token.kind == "border" then
            ok = pcall(token.setter, token.region, 1, 0.80, 0.54, token.a)
        else
            ok = pcall(token.setter, token.region, token.r, token.g, token.b, token.a * 0.55)
        end
        if not ok then
            local restored = self:ReleaseControllerPalette()
            self.controllerPaletteReason = restored and "apply-refused-restored" or "apply-refused-restore-pending"
            return
        end
    end
    self.controllerPaletteLeased = #self.controllerPaletteTokens
    self.controllerPaletteReason = "palette-requested"
end

function Context:FinishPendingDisable()
    if InCombatLockdown and InCombatLockdown() then
        return false
    end
    self:ReconcileControllerPalette(false)
    if not self:RestoreControllerKeyboardPresentation() then
        self.pendingDisableReconcile = true
        self.disableEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return false
    end
    self:ReconcileControllerPresentation(false)
    if Logres.Layout and Logres.Layout.SetControllerScaleSuspended then Logres.Layout.SetControllerScaleSuspended(true) end
    self.pendingDisableReconcile = false
    self.disableEventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
    self.disableEventFrame:UnregisterEvent("PLAYER_REGEN_DISABLED")
    for _, event in ipairs({"INPUT_DEVICE_INTERFACE_TRANSITION", "PLAYER_ENTERING_WORLD", "ADDON_LOADED", "UPDATE_BINDINGS", "BINDINGS_LOADED", "VARIABLES_LOADED"}) do
        pcall(self.disableEventFrame.UnregisterEvent, self.disableEventFrame, event)
    end
    -- Releasing the per-cluster handlers is OOC-only, before the shared
    -- feedback driver. No protected teardown occurs in lockdown.
    for _, root in ipairs(self.secureRootDriverFrames or {}) do
        UnregisterStateDriver(root, "logresbar")
    end
    self.secureRootDriverFrames = {}
    self.secureRootDriverCount = 0
    if self.secureDriverReady and self.combatDriver then
        UnregisterStateDriver(self.combatDriver, "logrescombat")
        self.secureDriverReady = false
    end
    -- Always leave action and pet controls usable when fading is disabled.
    self:ApplyPolicy("combat")
    return true
end

-- P0616: release existing normal ownership before removing its replacement.
-- Native gamepad controls, page selection, glyphs and radial menus are untouched.
function Context:RestoreControllerKeyboardPresentation()
    if not Logres.controllerKeyboardYielded then return true end
    if controllerRead(InCombatLockdown) ~= false then return false end
    local primary = Logres:GetModule("PrimaryActions")
    local sides = Logres:GetModule("SecondaryUtilityActions")
    local ok = pcall(function()
        primary.cluster:Show()
        for _, key in ipairs(CONTROLLER_SIDE_KEYS) do
            local cluster = sides.clusters[key]
            if key == "secondary" or key == "utility" or sides.extraSourceVisibility[key] == true then
                cluster.frame:Show()
            else
                cluster.frame:Hide()
            end
        end
        local function restoreFeedback(buttons)
            for _, button in ipairs(buttons) do
                if button.activationFeedbackFrame then button.activationFeedbackFrame:Show() end
            end
        end
        restoreFeedback(primary.buttons)
        for _, key in ipairs(CONTROLLER_SIDE_KEYS) do restoreFeedback(sides.clusters[key].buttons) end
    end)
    if not ok then self.controllerActionReason = "keyboard-restore-failed"; return false end
    Logres.controllerKeyboardYielded = false
    sides:RefreshExtraVisibility()
    return true
end

function Context:ReconcileControllerActions(reason,settled)
    if self.controllerActionReconciling then return end
    if Logres.Layout and Logres.Layout.ReconcileControllerScale then Logres.Layout.ReconcileControllerScale() end
    if not InputUtil and not Logres.controllerKeyboardYielded and not self.controllerActionNative
        and not self.controllerPaletteAttempted and not self.controllerPaletteTokens
        and not self.controllerLegendToken then return end
    -- No capability or protected ownership queries while locked.
    if controllerRead(InCombatLockdown) ~= false then
        self.controllerActionReason = "combat-deferred"
        self.controllerActionPending = true
        return
    end
    if Logres.ControllerCrossbar and not (Logres.ControllerHUDLive and Logres.ControllerHUDLive.armed) then
        local stock=Logres.ControllerCrossbar
        if stock.token and stock.pending then stock:Release() end
        if stock.shoulderTokens then stock:ReleaseShoulders() end
        if stock.modifierTokens then stock:ReleaseModifierPrompts() end
    end
    local native, capability = Logres:NativeControllerActionsReady()
    self.controllerCapability=capability
    self.controllerActionWaitingForCore = capability == "native-context-unverified"
    local hadNative = self.controllerActionNative == true
    self.controllerActionNative = native
    if not native and not hadNative and not Logres.controllerKeyboardYielded
        and not self.controllerActionPending then
        self:ReconcileControllerPalette(false)
        self:ReconcileControllerPresentation(false)
        self.controllerActionReason = capability
        return
    end
    local immersion = Logres:GetPreference("immersionEnabled") == true
    self.controllerActionReconciling = true
    local ok, result = pcall(function()
        local primary = Logres:GetModule("PrimaryActions")
        local sides = Logres:GetModule("SecondaryUtilityActions")
        local main = Logres:GetModule("MainActionReplacement")
        local stock = Logres:GetModule("StockActionReplacement")
        if native and immersion then
            if Logres.controllerKeyboardYielded then return "native-controller-owned" end
            -- Existing release paths restore native surfaces before clearing
            -- owned routing; keep all replacement controls on a failure.
            if not main:Release() or not stock:RequestEnabled(false) then
                return "native-restore-deferred-or-failed"
            end
            if main.appliedEnabled or main.pending or stock.appliedEnabled or stock.pending
                or main.lastError or stock.lastError or not keyboardRouteClear(primary) then
                return "keyboard-route-retained"
            end
            for _, key in ipairs(CONTROLLER_SIDE_KEYS) do
                if not keyboardRouteClear(sides.clusters[key]) then return "keyboard-route-retained" end
            end
            -- Only owned roots; Hide removes the mouse hit region as well.
            -- The feedback siblings are likewise owned and noninteractive.
            Logres.controllerKeyboardYielded = true
            local hidden = pcall(function()
                primary.cluster:Hide()
                for _, key in ipairs(CONTROLLER_SIDE_KEYS) do sides.clusters[key].frame:Hide() end
                local function hideFeedback(buttons)
                    for _, button in ipairs(buttons) do
                        if button.activationFeedbackFrame then
                            if button.activationAnimation then button.activationAnimation:Stop() end
                            if button.activationPressedOverlay then button.activationPressedOverlay:Hide() end
                            button.activationFeedbackFrame:Hide()
                        end
                    end
                end
                hideFeedback(primary.buttons)
                for _, key in ipairs(CONTROLLER_SIDE_KEYS) do hideFeedback(sides.clusters[key].buttons) end
            end)
            if not hidden then
                self:RestoreControllerKeyboardPresentation()
                return "keyboard-hide-failed"
            end
            return "native-controller-owned"
        end
        if not self:RestoreControllerKeyboardPresentation() then return "keyboard-restore-failed" end
        -- Rebuild normal ownership only after the owned controls are visible.
        -- Native mode with Immersion OFF still preserves native action routing.
        if not native then
            local mainOK = not main:IsEnabled() or main:Reconcile(reason)
            local controller = Logres:GetModule("ImmersionController")
            local stockOK = true
            if stock:IsEnabled() and controller:IsEnabled() then
                stockOK = stock:RequestEnabled(immersion)
            end
            if not mainOK or not stockOK then return "keyboard-reacquire-deferred-or-failed" end
        end
        return native and "immersion-off" or "keyboard-presentation-restored"
    end)
    self.controllerActionReconciling = false
    self.controllerActionReason = ok and result or "controller-reconcile-failed"
    self.controllerActionPending = not ok or (result ~= "native-controller-owned"
        and result ~= "keyboard-presentation-restored" and result ~= "immersion-off")
    self:ReconcileControllerPalette(ok and result == "native-controller-owned" and Logres.controllerKeyboardYielded == true)
    self:ReconcileControllerPresentation(ok and result == "native-controller-owned" and Logres.controllerKeyboardYielded == true)
    if not settled and ok and result=="native-controller-owned" and Logres.controllerKeyboardYielded==true then
        self:ScheduleControllerHUDStart(reason)
    end
end

-- One coalesced event-derived edge for both native handoff and renderer
-- startup. Read the core context AFTER the native lifecycle dispatch, even
-- when the immediate read failed. No polling, native writes or retries on
-- actual renderer failure. The same seam handles a temporary modal refusal.
function Context:ScheduleControllerHUDStart(reason,reconcile)
    local hud=Logres.ControllerHUDLive
    local lifecycle=reason=="PLAYER_ENTERING_WORLD" or reason=="INPUT_DEVICE_INTERFACE_TRANSITION"
    if not reconcile and (not hud or type(hud.StartAutomatic)~="function" or hud.blocked or hud.autoSuppressed
        or (hud.armed and not lifecycle) or (hud.autoAttempted and not lifecycle)) then return false end
    local ticket=self.controllerHUDStartTicket
    if ticket then
        if reconcile then ticket.reconcile=true;ticket.reason=reason end
        return true
    end
    if type(Logres.DeferControllerEvent)~="function" then return false end
    ticket={reconcile=reconcile,reason=reason}
    self.controllerHUDStartTicket=ticket
    local ok=Logres:DeferControllerEvent(function()
        if self.controllerHUDStartTicket~=ticket then return end
        self.controllerHUDStartTicket=nil
        if not self:IsEnabled() then return end
        self.controllerStartupReason=ticket.reason
        if ticket.reconcile then
            self.controllerStartupReconciles=(self.controllerStartupReconciles or 0)+1
            self:ReconcileControllerActions(ticket.reason,true)
        end
        if hud and not hud.armed and not hud.blocked and not hud.autoSuppressed and not hud.autoAttempted
            and self.controllerActionReason=="native-controller-owned"
            and Logres.controllerKeyboardYielded==true and Logres:GetPreference("immersionEnabled")==true
            and Logres:NativeControllerActionsReady() then hud:StartAutomatic() end
    end)
    if not ok then self.controllerHUDStartTicket=nil end
    return ok==true
end

function Context:WakeControllerStartup(reason)
    local hud=Logres.ControllerHUDLive
    if not self:IsEnabled() or not hud or hud.armed or hud.blocked or hud.autoSuppressed or hud.autoAttempted
        or not InputUtil or controllerRead(InputUtil.IsGamepadUIEnabled)~=true then return end
    self:ScheduleControllerHUDStart(reason,true)
end

-- The same source-established PageUnit event used by the active HUD is
-- available before HUD admission. This also handles a native context that
-- becomes available later than the login edge. Never query native visuals.
function Context:BindControllerStartupPageOwner()
    if type(self.OwnCleanup)~="function" then return end
    local unit=controllerRead(function() return _G.GamepadMainActionBarFrame.PageUnit end)
    if not unit or self.controllerStartupUnit==unit then return end
    local register=controllerRead(function() return unit.RegisterCallback end)
    local unregister=controllerRead(function() return unit.UnregisterCallback end)
    if type(register)~="function" or type(unregister)~="function" then return end
    local old=self.controllerStartupUnit
    if old then
        local ok,result=pcall(self.controllerStartupUnregister,old,"ACTIVE_ACTION_BAR_UPDATED_EVENT",self)
        if not ok or not controllerOrdinary(result) or result==false then return end
        self.controllerStartupUnit=nil
    end
    local ok,result=pcall(register,unit,"ACTIVE_ACTION_BAR_UPDATED_EVENT",function()
        self:WakeControllerStartup("native-layer-ready")
    end,self)
    if ok and controllerOrdinary(result) and result~=false then
        self.controllerStartupUnit=unit;self.controllerStartupUnregister=unregister
    end
end

function Context:BindControllerStartupCallbacks()
    -- Do not acquire callback ownership without a corresponding cleanup seam.
    if type(self.OwnCleanup)~="function" then return end
    local registry=EventRegistry
    local register=controllerRead(function() return registry.RegisterCallback end)
    local unregister=controllerRead(function() return registry.UnregisterCallback end)
    local events={"Gamepad.HideMainMenu","UIParentPanelManager.HideUIPanel","UIParentPanelManager.ForcePanelHide",
        "ContainerFrame.CloseBag","MenuProxy.OnClose","WorldMapOnHide"}
    local owners={};local token={}
    if type(register)=="function" and type(unregister)=="function" then
        for _,event in ipairs(events) do
            local name=event
            local ok,result=pcall(register,registry,name,function() self:WakeControllerStartup(name) end,token)
            if ok and controllerOrdinary(result) and result~=false then owners[#owners+1]=name end
        end
    end
    self.controllerStartupCallbacks=#owners
    self:OwnCleanup(function()
        self.controllerHUDStartTicket=nil
        for _,name in ipairs(owners) do pcall(unregister,registry,name,token) end
        local unit=self.controllerStartupUnit
        if unit then pcall(self.controllerStartupUnregister,unit,"ACTIVE_ACTION_BAR_UPDATED_EVENT",self) end
        self.controllerStartupUnit=nil;self.controllerStartupUnregister=nil;self.controllerStartupCallbacks=0
    end)
end

function Context:ResolvePolicyName(state)
    if state.combat then
        return "combat"
    end

    if state.pvpFlagged then
        return "pvp"
    end

    if state.context == "instance" then
        return "instance"
    end

    return "world"
end

-- P0619: source-identified passive persistent legend, not native action
-- geometry. The native template has a single TOPLEFT UIParent anchor and
-- independent children; qualify an ordinary nonprotected frame before any
-- anchor observation. Keep foreign positions and all native input intact.
local function legendSafe(frame)
    if not controllerOrdinary(frame) or (type(frame) ~= "table" and type(frame) ~= "userdata") then return false end
    if controllerRead(paletteField(frame,"IsForbidden"),frame) ~= false then return false end
    if controllerRead(paletteField(frame,"IsProtected"),frame) ~= false then return false end
    return controllerRead(paletteField(frame,"GetObjectType"),frame) == "Frame"
        and controllerRead(paletteField(frame,"GetParent"),frame) == UIParent
end

local function legendAnchor(frame)
    if not legendSafe(frame) or controllerRead(paletteField(frame,"GetNumPoints"),frame) ~= 1 then return nil end
    local fn = paletteField(frame,"GetPoint")
    if type(fn) ~= "function" then return nil end
    local ok, p, relative, rp, x, y = pcall(fn,frame,1)
    if not ok or not controllerOrdinary(p) or not controllerOrdinary(relative)
        or not controllerOrdinary(rp) or not controllerOrdinary(x) or not controllerOrdinary(y)
        or relative ~= UIParent or type(p) ~= "string" or type(rp) ~= "string"
        or type(x) ~= "number" or type(y) ~= "number" then return nil end
    return {p,relative,rp,x,y}
end

local function legendSame(a,b)
    if not a or not b then return false end
    for i=1,5 do if a[i] ~= b[i] then return false end end
    return true
end

local function legendWrite(frame,point)
    if not legendSafe(frame) then return false end
    local clear,set = paletteField(frame,"ClearAllPoints"),paletteField(frame,"SetPoint")
    if type(clear) ~= "function" or type(set) ~= "function" then return false end
    local ok,result = pcall(clear,frame)
    if not ok or not controllerOrdinary(result) or result == false then return false end
    ok,result = pcall(set,frame,point[1],point[2],point[3],point[4],point[5])
    return ok and controllerOrdinary(result) and result ~= false
end

function Context:ReleaseControllerLegend()
    local token = self.controllerLegendToken
    if not token then return true end
    if controllerRead(InCombatLockdown) ~= false then self.controllerLegendReason = "legend-restore-deferred"; return false end
    if not token.partial then
        local current = legendAnchor(token.frame)
        if not current then self.controllerLegendReason = "legend-restore-refused"; return false end
        if not legendSame(current,token.moved) then
            -- A later foreign layout wins; do not overwrite it.
            self.controllerLegendToken = nil
            self.controllerLegendReason = "legend-external-anchor"
            return true
        end
    end
    token.partial = true
    if not legendWrite(token.frame,token.original) then self.controllerLegendReason = "legend-restore-refused"; return false end
    self.controllerLegendToken = nil
    self.controllerLegendReason = "legend-restored"
    return true
end

function Context:ReconcileControllerLegend(wanted)
    if controllerRead(InCombatLockdown) ~= false then return end
    if not wanted then
        self:ReleaseControllerLegend()
        self.controllerLegendAttempted = nil
        return
    end
    if not paletteBuildReady() then self.controllerLegendReason = "legend-build-unverified"; return end
    local frame = _G.GamepadPersistentInputLegend
    if not controllerOrdinary(frame) or not frame then self.controllerLegendReason = "legend-unavailable"; return end
    if self.controllerLegendAttempted == frame then return end
    if not self:ReleaseControllerLegend() then return end
    self.controllerLegendAttempted = frame
    local original = legendAnchor(frame)
    if not original then self.controllerLegendReason = "legend-anchor-unavailable"; return end
    if not legendSame(original,{"TOPLEFT",UIParent,"TOPLEFT",5,-5}) then
        self.controllerLegendReason = "legend-custom-anchor"; return
    end
    local w,h = controllerRead(paletteField(UIParent,"GetWidth"),UIParent),controllerRead(paletteField(UIParent,"GetHeight"),UIParent)
    if type(w) ~= "number" or type(h) ~= "number" or w < 1100 or h < 900 then
        self.controllerLegendReason = "legend-viewport-unverified"; return
    end
    -- Default chat is upper-left. The source legend has at most five
    -- rows plus header (188 units); leave the default ally lane clear.
    local token = {frame=frame, original=original, moved={"TOPLEFT",UIParent,"TOPLEFT",5,-230},partial=true}
    self.controllerLegendToken = token
    if not legendWrite(frame,token.moved) then
        local restored = self:ReleaseControllerLegend()
        self.controllerLegendReason = restored and "legend-move-refused-restored" or "legend-restore-refused"
        return
    end
    token.partial = false
    self.controllerLegendReason = "legend-position-requested"
end

-- The exact native reserved Inspect slot invokes TargetFrame_OpenMenu.
-- No click, binding or protected state is inspected or called by Logres.
-- Use this only as a chart-open controller fallback, never in keyboard mode.
function Logres:ControllerChartTargetMenuReady()
    if self.controllerKeyboardYielded ~= true or self.MinimapLiveActive ~= true or not paletteBuildReady() then return false end
    if not self:NativeControllerActionsReady() then return false end
    if not controllerOrdinary(TargetFrame_OpenMenu) or type(TargetFrame_OpenMenu) ~= "function"
        or not controllerOrdinary(_G.TargetFrame) or not _G.TargetFrame then return false end
    local button = _G.GamepadMainActionBarFrame
    for _, key in ipairs({"PageUnit","TopCenteredAnchor","Bar","Right","ActionButton2"}) do
        button = paletteField(button,key)
    end
    return type(button) == "table" or type(button) == "userdata"
end

function Context:ReconcileControllerPresentation(wanted)
    if controllerRead(InCombatLockdown) ~= false then return end
    if Logres.Layout and type(Logres.Layout.SetControllerResourceLane) == "function" then
        Logres.Layout.SetControllerResourceLane(wanted)
    end
    self:ReconcileControllerLegend(wanted)
    if Logres.RefreshControllerChartPlayerMenu then Logres:RefreshControllerChartPlayerMenu() end
end

-- A normal UNIT_AURA/PLAYER_REGEN callback is tainted Lua, so it must
-- not be responsible for restoring alpha on parents of secure action
-- buttons during combat. The preconfigured driver restores only combat
-- alpha in secure code; ordinary OOC state/hover owns all resting alpha.
-- Deliberately leave driver "rest" inert so it cannot overwrite a
-- still-hovered button when combat exit events arrive in either order.
local COMBAT_ALPHA_SNIPPET = [[
    if newstate == "combat" then
        local primary = self:GetFrameRef("primary")
        local secondary = self:GetFrameRef("secondary")
        local utility = self:GetFrameRef("utility")
        local bar4 = self:GetFrameRef("bar4")
        local bar5 = self:GetFrameRef("bar5")
        local pet = self:GetFrameRef("pet")
        if primary then primary:SetAlpha(1) end
        if secondary then secondary:SetAlpha(0.85) end
        if utility then utility:SetAlpha(0.75) end
        if bar4 then bar4:SetAlpha(1) end
        if bar5 then bar5:SetAlpha(0.75) end
        if pet then pet:SetAlpha(0.85) end
        -- Only activation feedback remains on UIParent siblings. Keybind
        -- regions now inherit secure action-button visibility directly.
        -- Mirror activation feedback in the same secure transition.
        for index = 1, 12 do
            local a = self:GetFrameRef("primaryFeedback" .. index)
            if a then a:SetAlpha(1) end
            local b = self:GetFrameRef("secondaryFeedback" .. index)
            if b then b:SetAlpha(0.85) end
            local c = self:GetFrameRef("utilityFeedback" .. index)
            if c then c:SetAlpha(0.75) end
            local d = self:GetFrameRef("bar4Feedback" .. index)
            if d then d:SetAlpha(1) end
            local e = self:GetFrameRef("bar5Feedback" .. index)
            if e then e:SetAlpha(0.75) end
        end
        for index = 1, 10 do
            local feedback = self:GetFrameRef("petFeedback" .. index)
            if feedback then feedback:SetAlpha(0.85) end
        end
    end
]]

function Context:InstallCombatDriver()
    if self.secureDriverReady then
        return true
    end
    if (InCombatLockdown and InCombatLockdown())
        or type(RegisterStateDriver) ~= "function"
        or type(UnregisterStateDriver) ~= "function"
    then
        self.secureDriverLastResult = "unavailable-or-lockdown"
        return false
    end

    local primary = Logres:GetModule("PrimaryActions")
    local sides = Logres:GetModule("SecondaryUtilityActions")
    local pet = Logres:GetModule("PetActionExecutionProbe")
    if not primary or not primary.cluster
        or not sides or not sides.clusters
        or not pet or not pet.cluster
    then
        self.secureDriverLastResult = "missing-owned-root"
        return false
    end

    local ok, err = pcall(function()
        local driver = self.combatDriver
        if not driver then
            driver = CreateFrame(
                "Frame", "LogresActionAlphaCombatDriver", UIParent,
                "SecureHandlerStateTemplate"
            )
            self.combatDriver = driver
        end
        driver:SetFrameRef("primary", primary.cluster)
        for _, source in ipairs({"secondary", "utility", "bar4", "bar5"}) do
            driver:SetFrameRef(source, sides.clusters[source].frame)
        end
        driver:SetFrameRef("pet", pet.cluster)
        -- P0499: six separate secure owners, each with one addon-owned
        -- cluster reference. The original cluster constructor, action
        -- buttons, geometry and hover ownership remain unchanged.
        -- Each restricted callback is independent of the 70-feedback loop.
        local roots = {
            {"primary", primary.cluster, "1"},
            {"secondary", sides.clusters.secondary.frame, "0.85"},
            {"utility", sides.clusters.utility.frame, "0.75"},
            {"bar4", sides.clusters.bar4.frame, "1"},
            {"bar5", sides.clusters.bar5.frame, "0.75"},
            {"pet", pet.cluster, "0.85"},
        }
        self.secureRootDriverFrames = {}
        for _, entry in ipairs(roots) do
            local key, root, alpha = entry[1], entry[2], entry[3]
            -- Reuse the named driver after module disable/re-enable.
            local rootDriver = self.secureRootDriversByKey[key]
            if not rootDriver then
                rootDriver = CreateFrame("Frame",
                    "LogresActionAlphaRootDriver" .. key, UIParent,
                    "SecureHandlerStateTemplate")
                self.secureRootDriversByKey[key] = rootDriver
            end
            rootDriver:SetFrameRef("cluster", root)
            -- This marker covers only the current driver registration.
            rootDriver:SetAttribute("logresCombatAck", false)
            rootDriver:SetAttribute("_onstate-logresbar",
                'if newstate == "combat" then ' ..
                'local cluster = self:GetFrameRef("cluster"); ' ..
                'if cluster then cluster:SetAlpha(' .. alpha ..
                '); self:SetAttribute("logresCombatAck", true) end end')
            -- Retain every attempted driver for transactional rollback.
            self.secureRootDriverFrames[#self.secureRootDriverFrames + 1] = rootDriver
            RegisterStateDriver(rootDriver, "logresbar", "[combat] combat; rest")
        end
        self.secureRootDriverCount = #self.secureRootDriverFrames
        local feedbackCount = 0
        -- Pre-register only Logres-owned feedback siblings while OOC.
        -- The restricted combat script never creates or queries UI frames.
        local function bindFeedback(source, buttons)
            for index, button in ipairs(buttons or {}) do
                local feedback = button and button.activationFeedbackFrame
                if feedback then
                    driver:SetFrameRef(source .. "Feedback" .. index, feedback)
                    feedbackCount = feedbackCount + 1
                end
            end
        end
        bindFeedback("primary", primary.buttons)
        for _, source in ipairs({"secondary", "utility", "bar4", "bar5"}) do
            bindFeedback(source, sides.clusters[source].buttons)
        end
        bindFeedback("pet", pet.buttons)
        self.secureFeedbackRefs = feedbackCount
        driver:SetAttribute("_onstate-logrescombat", COMBAT_ALPHA_SNIPPET)
        RegisterStateDriver(driver, "logrescombat", "[combat] combat; rest")
    end)
    if not ok then
        -- A partial secure setup must not strand some bars faded.
        -- The ordinary fail-open policy leaves all action roots visible.
        for _, root in ipairs(self.secureRootDriverFrames or {}) do
            pcall(UnregisterStateDriver, root, "logresbar")
        end
        self.secureRootDriverFrames = {}
        self.secureRootDriverCount = 0
        if self.combatDriver then
            pcall(UnregisterStateDriver, self.combatDriver, "logrescombat")
        end
    end
    self.secureRootDriverLastResult = ok and "six-registered"
        or ("registration-failed:" .. tostring(err))
    self.secureDriverReady = ok
    self.secureDriverLastResult = ok and "registered" or ("registration-failed:" .. tostring(err))
    return ok
end

-- Hover is captured exclusively from the existing addon-owned action
-- buttons. No transparent hit region is added above secure clicks, and
-- the native Blizzard bars are never sampled or mutated.
function Context:InstallHoverHooks()
    if self.hoverHooksInstalled then
        return true
    end
    -- HookScript on secure buttons is a setup operation, not combat work.
    -- Refuse rather than mutate script ownership during lockdown.
    if InCombatLockdown and InCombatLockdown() then
        return false
    end

    local primary = Logres:GetModule("PrimaryActions")
    local sides = Logres:GetModule("SecondaryUtilityActions")
    local pet = Logres:GetModule("PetActionExecutionProbe")
    local sources = {
        { source = "primary", buttons = primary.buttons },
        { source = "secondary", buttons = sides.clusters.secondary.buttons },
        { source = "utility", buttons = sides.clusters.utility.buttons },
        { source = "bar4", buttons = sides.clusters.bar4.buttons },
        { source = "bar5", buttons = sides.clusters.bar5.buttons },
        { source = "pet", buttons = pet and pet.buttons or nil },
    }
    local count = 0
    for _, entry in ipairs(sources) do
        for _, button in ipairs(entry.buttons or {}) do
            local source = entry.source
            -- Existing tooltip/drag/click scripts remain authoritative.
            button:HookScript("OnEnter", function()
                self:SetHovered(source, true)
            end)
            button:HookScript("OnLeave", function()
                self:SetHovered(source, false)
            end)
            count = count + 1
        end
    end
    self.hoverHookCount = count
    self.hoverHooksInstalled = true
    return true
end

function Context:SetHovered(source, hovered)
    if self.hoverEffectsEnabled ~= true then
        return
    end
    hovered = hovered == true
    if self.hovered[source] == hovered then
        return
    end
    self.hovered[source] = hovered
    if hovered then
        self.hoverEnterCount = self.hoverEnterCount + 1
    else
        self.hoverLeaveCount = self.hoverLeaveCount + 1
    end
    -- Combat already uses the full combat policy. Do not repeatedly mutate
    -- secure-button ancestor alpha on every combat-time mouse transition.
    -- Button hit-testing and all secure bindings remain unchanged.
    if self.policyName ~= "combat" then
        self:ApplyPolicy(self.policyName)
    end
end

-- Only run this read on Logres-owned button objects after lockdown ends.
-- IsMouseOver can be unavailable or secret-capable; never branch on the
-- returned value unless issecretvalue has explicitly cleared it.
local function ReadOwnedMouseOver(button)
    if not button or type(button.IsMouseOver) ~= "function" then return nil end
    local ok, value = pcall(button.IsMouseOver, button)
    if not ok or type(issecretvalue) ~= "function" then return nil end
    local classified, secret = pcall(issecretvalue, value)
    if not classified or secret ~= false then return nil end
    if type(value) ~= "boolean" then return nil end
    return value
end

-- Existing button hooks are the primary hover source. One time at combat
-- exit, independently reconcile missed OnLeave events without polling or
-- consulting Blizzard mouse-focus/visual state. Unknown inputs are kept.
function Context:ReconcileOwnedHover()
    local primary = Logres:GetModule("PrimaryActions")
    local sides = Logres:GetModule("SecondaryUtilityActions")
    local pet = Logres:GetModule("PetActionExecutionProbe")
    local sources = {
        { key = "primary", buttons = primary and primary.buttons },
        { key = "secondary", buttons = sides and sides.clusters.secondary.buttons },
        { key = "utility", buttons = sides and sides.clusters.utility.buttons },
        { key = "bar4", buttons = sides and sides.clusters.bar4.buttons },
        { key = "bar5", buttons = sides and sides.clusters.bar5.buttons },
        { key = "pet", buttons = pet and pet.buttons },
    }
    for _, group in ipairs(sources) do
        local count, known, over = 0, 0, false
        for _, button in ipairs(group.buttons or {}) do
            count = count + 1
            local value = ReadOwnedMouseOver(button)
            if value ~= nil then
                known = known + 1
                if value == true then over = true end
            end
        end
        if over or (count > 0 and known == count) then
            if self.hovered[group.key] ~= over then
                self.hovered[group.key] = over
                self.postCombatHoverRepairs = self.postCombatHoverRepairs + 1
            end
        else
            self.postCombatHoverUnknown = self.postCombatHoverUnknown + 1
        end
    end
end

-- PLAYER_REGEN_ENABLED explicitly supplies the missing post-lockdown owner.
-- Treat this event as out-of-combat even if the state publisher has not
-- delivered its matching snapshot yet. The secure driver rest branch stays
-- inert, preserving a genuinely held hover in either delivery order.
function Context:ReconcileAfterCombat()
    if InCombatLockdown and InCombatLockdown() then
        self.postCombatLastResult = "lockdown-deferred"
        return false
    end
    self:ReconcileOwnedHover()
    local state = Logres:GetState()
    local policy = state.pvpFlagged and "pvp"
        or (state.context == "instance" and "instance") or "world"
    self:ApplyPolicy(policy)
    self.postCombatReconciles = self.postCombatReconciles + 1
    self.postCombatLastResult = self.secureDriverReady and "rest-applied"
        or "visible-fail-open"
    return true
end

-- GetAlpha is read-only and only queries addon-created roots OOC. Do not
-- read native Blizzard frames or inspect a secret-capable return value.
local function ReadOwnedAlpha(frame)
    if (InCombatLockdown and InCombatLockdown())
        or not frame or type(frame.GetAlpha) ~= "function" then return nil end
    local ok, value = pcall(frame.GetAlpha, frame)
    if not ok or type(issecretvalue) ~= "function" then return nil end
    local classified, secret = pcall(issecretvalue, value)
    if not classified or secret ~= false then return nil end
    if type(value) ~= "number" or value < 0 or value > 1 then return nil end
    return value
end

function Context:ResolvedAlpha(policyName, role, source)
    local policy = ALPHA_POLICY[policyName] or ALPHA_POLICY.world
    -- Bar 4 still inherits the secondary *rest* role, but keeps its
    -- separate full-bright combat/hover opacity.
    local alphaRole = source == "bar4" and "bar4" or role
    if policyName ~= "combat" and self.hoverEffectsEnabled == true
        and self.hovered[source] == true
    then
        return ALPHA_POLICY.combat[alphaRole]
    end
    return policy[alphaRole] or policy[role]
end

function Context:ApplyPolicy(policyName)
    self.policyAuditStage = "policy-admission"
    -- An unsupported driver must never leave user input invisible.
    if self.secureDriverReady ~= true then
        policyName = "combat"
    end
    local locked = InCombatLockdown and InCombatLockdown()
    -- In lockdown, the secure driver owns combat alpha; a late/stale
    -- noncombat state callback must not re-dim activation feedback.
    -- If driver setup failed, retain the existing visible fail-open path.
    if locked and self.secureDriverReady == true then
        policyName = "combat"
    end
    local primary = Logres:GetModule("PrimaryActions")
    local sides = Logres:GetModule("SecondaryUtilityActions")
    local primaryAlpha = self:ResolvedAlpha(policyName, "primary", "primary")

    self.policyAuditStage = "primary-root"
    if not locked then
        primary.cluster:SetAlpha(primaryAlpha)
    else
        self.protectedRootSkips = self.protectedRootSkips + 1
    end
    local feedbackUpdated = 0
    -- Primary activation feedback is an unprotected UIParent sibling and
    -- follows its role while button-owned keybinds inherit root alpha.
    self.policyAuditStage = "primary-feedback"
    for _, button in ipairs(primary.buttons or {}) do
        local feedback = button.activationFeedbackFrame
        if feedback then
            feedback:SetAlpha(primaryAlpha)
            feedbackUpdated = feedbackUpdated + 1
        end
    end

    local roleAlpha = {}
    for _, source in ipairs({"secondary", "utility", "bar4", "bar5"}) do
        local role = Logres.Layout.GetActionBarSpec(source).role
        local alpha = self:ResolvedAlpha(policyName, role, source)
        -- Presentation only: preserve secure button attributes and clicks.
        self.policyAuditStage = source .. "-root"
        if not locked then
            sides.clusters[source].frame:SetAlpha(alpha)
        else
            self.protectedRootSkips = self.protectedRootSkips + 1
        end
        -- Activation-feedback siblings live under UIParent, not clusters.
        self.policyAuditStage = source .. "-feedback"
        for _, button in ipairs(sides.clusters[source].buttons) do
            local feedback = button.activationFeedbackFrame
            if feedback then
                feedback:SetAlpha(alpha)
                feedbackUpdated = feedbackUpdated + 1
            end
        end
        roleAlpha[source] = alpha
    end

    self.policyAuditStage = "pet-opacity"
    local petAlpha = self:ResolvedAlpha(policyName, "secondary", "pet")
    local pet = Logres:GetModule("PetActionExecutionProbe")
    if pet and type(pet.ApplyContextOpacity) == "function" then
        pet:ApplyContextOpacity(petAlpha, locked == true)
    end

    self.feedbackFramesUpdated = feedbackUpdated
    self.petAlpha = petAlpha
    self.policyName = policyName
    self.primaryAlpha = primaryAlpha
    self.secondaryAlpha = roleAlpha.secondary
    self.utilityAlpha = roleAlpha.utility
    self.bar4Alpha = roleAlpha.bar4
    self.bar5Alpha = roleAlpha.bar5
    self.policyAuditStage = nil
end

function Context:ApplyState(state)
    if self.hoverHooksInstalled ~= true then
        self:InstallHoverHooks()
    end
    if self.secureDriverReady ~= true then
        self:InstallCombatDriver()
    end
    self:ApplyPolicy(self:ResolvePolicyName(state))
end

-- Read only addon-owned completion tokens, never native presentation state.
-- The token is sampled only outside lockdown, with explicit secret rejection.
local function ReadOwnedCombatAck(root)
    if (InCombatLockdown and InCombatLockdown())
        or not root or type(root.GetAttribute) ~= "function"
        or type(issecretvalue) ~= "function" then return nil end
    local ok, value = pcall(root.GetAttribute, root, "logresCombatAck")
    if not ok then return nil end
    local classified, secret = pcall(issecretvalue, value)
    if not classified or secret ~= false then return nil end
    return value == true
end

function Context:GetDebugStatus()
    local primary = Logres:GetModule("PrimaryActions")
    local sides = Logres:GetModule("SecondaryUtilityActions")
    local pet = Logres:GetModule("PetActionExecutionProbe")
    local clusters = sides and sides.clusters or {}
    local secureRootAckCount = 0
    for _, root in ipairs(self.secureRootDriverFrames or {}) do
        if ReadOwnedCombatAck(root) == true then
            secureRootAckCount = secureRootAckCount + 1
        end
    end
    return {
        moduleEnabled = self:IsEnabled(),
        controllerActionNative = self.controllerActionNative,
        controllerKeyboardYielded = Logres.controllerKeyboardYielded == true,
        controllerActionPending = self.controllerActionPending == true,
        controllerActionReason = self.controllerActionReason or "not-attempted",
        controllerCapability=self.controllerCapability or "not-attempted",
        controllerStartupReason=self.controllerStartupReason or "not-attempted",
        controllerStartupReconciles=self.controllerStartupReconciles or 0,
        controllerStartupPending=self.controllerHUDStartTicket~=nil,
        controllerStartupCallbacks=self.controllerStartupCallbacks or 0,
        controllerStartupPageOwner=self.controllerStartupUnit~=nil,
        controllerPaletteReason = self.controllerPaletteReason or "not-attempted",
        controllerPaletteCaptured = self.controllerPaletteCaptured or 0,
        controllerPaletteLeased = self.controllerPaletteLeased or 0,
        controllerResourceReason = Logres.Layout and Logres.Layout.GetControllerResourceStatus and Logres.Layout.GetControllerResourceStatus() or "not-attempted",
        controllerLegendReason = self.controllerLegendReason or "not-attempted",
        controllerLegendLeased = self.controllerLegendToken ~= nil,
        policyName = self.policyName,
        primaryAlpha = self.primaryAlpha,
        secondaryAlpha = self.secondaryAlpha,
        utilityAlpha = self.utilityAlpha,
        petAlpha = self.petAlpha,
        bar4Alpha = self.bar4Alpha,
        bar5Alpha = self.bar5Alpha,
        hoveredPrimary = self.hovered.primary == true,
        hoveredSecondary = self.hovered.secondary == true,
        hoveredUtility = self.hovered.utility == true,
        hoveredBar4 = self.hovered.bar4 == true,
        hoveredBar5 = self.hovered.bar5 == true,
        hoveredPet = self.hovered.pet == true,
        hoverHooksInstalled = self.hoverHooksInstalled,
        hoverHookCount = self.hoverHookCount,
        hoverEnterCount = self.hoverEnterCount,
        hoverLeaveCount = self.hoverLeaveCount,
        secureDriverReady = self.secureDriverReady == true,
        secureFeedbackRefs = self.secureFeedbackRefs,
        secureRootDriverCount = self.secureRootDriverCount,
        secureRootDriverLastResult = self.secureRootDriverLastResult,
        secureRootAckCount = secureRootAckCount,
        secureDriverLastResult = self.secureDriverLastResult,
        combatEnteredEvents = self.combatEnteredEvents,
        combatLeftEvents = self.combatLeftEvents,
        combatEventLastPolicy = self.combatEventLastPolicy,
        combatEventLastDriver = self.combatEventLastDriver,
        protectedRootSkips = self.protectedRootSkips,
        postCombatReconciles = self.postCombatReconciles,
        postCombatHoverRepairs = self.postCombatHoverRepairs,
        postCombatHoverUnknown = self.postCombatHoverUnknown,
        postCombatLastResult = self.postCombatLastResult,
        ownedPrimaryActualAlpha = ReadOwnedAlpha(primary and primary.cluster),
        ownedSecondaryActualAlpha = ReadOwnedAlpha(clusters.secondary and clusters.secondary.frame),
        ownedUtilityActualAlpha = ReadOwnedAlpha(clusters.utility and clusters.utility.frame),
        ownedBar4ActualAlpha = ReadOwnedAlpha(clusters.bar4 and clusters.bar4.frame),
        ownedBar5ActualAlpha = ReadOwnedAlpha(clusters.bar5 and clusters.bar5.frame),
        ownedPetActualAlpha = ReadOwnedAlpha(pet and pet.cluster),
        pendingDisableReconcile = self.pendingDisableReconcile,
        feedbackFramesUpdated = self.feedbackFramesUpdated,
        alphaZeroUsed =
            self.primaryAlpha == 0
            or self.secondaryAlpha == 0
            or self.utilityAlpha == 0
            or self.bar4Alpha == 0
            or self.bar5Alpha == 0
            or self.petAlpha == 0,
    }
end

-- Begin P0624 chart Back owner.
do
-- P0624: one independently owned Back binding per successful repeat handoff.
-- Never join Blizzard's UIParent binding stack or modify its radial handlers.
local Back={reason="not-attempted",requests=0,closes=0,failures=0}
Logres.ControllerChartBack=Back
local BUTTON="LogresControllerChartBackButton"
local NATIVE_EVENTS={"Gamepad.ShowMainMenu","WorldMapOnShow",
    "UIParentPanelManager.ShowUIPanel","ContainerFrame.OpenBag","MenuProxy.OnShow"}
local CANCEL_EVENTS={"PLAYER_REGEN_DISABLED","PLAYER_LOGOUT","PLAYER_ENTERING_WORLD",
    "INPUT_DEVICE_INTERFACE_TRANSITION","GAME_PAD_DISCONNECTED","PLAYER_INTERACTION_MANAGER_FRAME_SHOW",
    "ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN"}
local function ordinary(v)
    if type(issecretvalue)~="function" then return false end
    local ok,secret=pcall(issecretvalue,v)
    return ok and secret==false
end
local function read(fn,...)
    if not ordinary(fn) or type(fn)~="function" then return nil end
    local ok,v=pcall(fn,...)
    if ok and ordinary(v) then return v end
end
local function write(fn,...)
    if not ordinary(fn) or type(fn)~="function" then return false end
    local ok,v=pcall(fn,...)
    return ok and ordinary(v) and v~=false
end
local function unlocked() return read(InCombatLockdown)==false end
local function coreOnly()
    -- Exact-build ordinary read, not a native binding-group mutation.
    local ok,manager=pcall(function() return GamepadSharedUtility.InputBindingManager end)
    if not ok or not ordinary(manager) or manager==nil then return false end
    local methodOK,method=pcall(function() return manager.IsOnlyCoreBindingSetActive end)
    return methodOK and read(method,manager)==true
end
local function automaticNativeClear()
    if read(IsAnyBagOpen)~=false then return false end
    local ok,manager=pcall(function() return GamepadMode.FrameControlsManager end)
    if not ok or not ordinary(manager) or manager==nil then return false end
    local methodOK,method=pcall(function() return manager.GetShownFrameCount end)
    return methodOK and read(method,manager)==0
end
local function eligible(native,trial)
    if not unlocked() or not native or not trial or trial.repeatDirect~=true
        or not Logres.ControllerRadialTrial or Logres.ControllerRadialTrial.controllerRadialTrial~=trial
        or not Logres.ControllerRadialTrial:IsChartBackContext(trial)
        or trial.native~=native or trial.stage~="armed" or not native:IsEnabled()
        or Logres:GetPreference("immersionEnabled")~=true or not Logres:NativeControllerActionsReady()
        or not coreOnly() or (trial.automatic and not automaticNativeClear())
        or native.worldMapPriorityOpen or native.worldMapPriorityPending
        or native.worldMapResume or native.liveMapPrepared~=true or native.liveMapPreparedInvalid
        or native.liveMapVisible~=true or native.liveMapRequested~=true or native.liveMapClosePending
        or not native.liveMapShell or not native:CanUsePreparedMap() then return false end
    return true -- exact build already checked by the authoritative radial context
end
function Back:Trace(reason)
    self.reason=reason
    if type(Logres.TraceEvent)=="function" then
        pcall(Logres.TraceEvent,Logres,"controller-chart-back","state",{reason=reason,result=self.closes})
    end
end
function Back:EnsureOwner()
    if self.ownerReady then return true end
    if self.setupAttempted or not unlocked() or not ordinary(GAMEPAD_FACE_RIGHT)
        or type(GAMEPAD_FACE_RIGHT)~="string" or GAMEPAD_FACE_RIGHT==""
        or not ordinary(_G[BUTTON]) or _G[BUTTON]~=nil then return false end
    self.setupAttempted=true
    local ok=pcall(function()
        -- Independent UIParent children, no protection propagated to chart.
        local owner=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
        self.owner=owner
        owner:SetAttribute("_onstate-logreschartback",[[
            if newstate=="combat" then self:ClearBindings() end
        ]])
        if not write(RegisterStateDriver,owner,"logreschartback","[combat] combat; rest") then error("driver-refused") end
        local button=CreateFrame("Button",BUTTON,UIParent)
        self.button=button
        button:EnableMouse(false) -- no geometry or invisible pointer hit region
        button:RegisterForClicks("LeftButtonDown")
        button:SetScript("OnClick",function() self:Close() end)
        local events=CreateFrame("Frame")
        self.events=events
        events:SetScript("OnEvent",function(_,event)
            if event=="PLAYER_REGEN_ENABLED" then
                if self.pending then self:Release("combat-cleanup") end
            elseif self.lease then self:Release(event) end
        end)
        -- Retain this owned event frame for a deferred cleanup after combat.
        for _,event in ipairs(CANCEL_EVENTS) do
            if not write(events.RegisterEvent,events,event) then error("event-refused") end
        end
        if not write(events.RegisterEvent,events,"PLAYER_REGEN_ENABLED") then error("regen-refused") end
    end)
    if not ok then
        if self.events then pcall(self.events.UnregisterAllEvents,self.events) end
        self.failures=self.failures+1;self:Trace("owner-setup-refused");return false
    end
    self.ownerReady=true
    return true
end
function Back:Release(reason)
    local lease=self.lease
    if not lease and not self.pending then return true end
    if lease and lease.inFlight then lease.cancelled=true;return false end
    self.lease=nil
    if lease and lease.registry then
        for _,event in ipairs(NATIVE_EVENTS) do pcall(lease.registry.UnregisterCallback,lease.registry,event,lease) end
    end
    if not unlocked() then
        -- Secure combat state clears only our owner's overrides; the normal
        -- regen path completes the explicit cleanup without rearming.
        self.pending=true;self:Trace("release-deferred");return false
    end
    if not write(ClearOverrideBindings,self.owner) then
        self.pending=true;self.failures=self.failures+1;self:Trace("release-refused");return false
    end
    self.pending=false
    self:Trace(reason)
    return true
end
function Back:ReleaseFor(native,reason)
    if Logres.ControllerChartFocus then Logres.ControllerChartFocus:EndFor(native,reason) end
    local radial=Logres.ControllerRadialTrial
    if radial and type(radial.CancelAutomaticBagBack)=="function" then
        radial:CancelAutomaticBagBack(native)
    end
    if self.lease and self.lease.native==native then return self:Release(reason) end
    return true
end
function Back:ReleaseShell(root)
    if Logres.ControllerChartFocus then Logres.ControllerChartFocus:EndShell(root) end
    local radial=Logres.ControllerRadialTrial
    if radial and type(radial.CancelAutomaticBagBack)=="function" then
        radial:CancelAutomaticBagBack(nil,root)
    end
    if self.lease and self.lease.root==root then return self:Release("shell-hidden") end
    return true
end
function Back:Arm(native,trial,backOnly)
    if self.pending or self.lease or not eligible(native,trial) then self:Trace("context-refused");return false end
    -- P0630: full chart focus and the old Back lease are mutually exclusive.
    local chart=Logres.ControllerChartFocus
    if trial.automatic and chart and not backOnly and chart:Begin(native,trial) then return true end
    local focus=Logres.ControllerPanelFocus
    if focus and (focus.token or focus.pending) then return false end
    if not self:EnsureOwner() then return false end
    -- The exact addon-owned shell has already passed CanUsePreparedMap.
    -- Install only once; the hook is inert without the matching live lease.
    local root=native.liveMapShell.root
    if self.hookedRoot~=root then
        if self.hookedRoot or not write(root.HookScript,root,"OnHide",function() self:ReleaseShell(root) end) then
            self:Trace("shell-hook-refused");return false
        end
        self.hookedRoot=root
    end
    local registry=EventRegistry
    if not ordinary(registry) or not registry or not ordinary(GAMEPAD_FACE_RIGHT)
        or type(GAMEPAD_FACE_RIGHT)~="string" or GAMEPAD_FACE_RIGHT=="" then self:Trace("capability-refused");return false end
    local lease={native=native,trial=trial,root=native.liveMapShell.root,registry=registry,inFlight=true}
    self.lease=lease
    local ok=pcall(function()
        for _,event in ipairs(NATIVE_EVENTS) do
            local name=event
            if not write(registry.RegisterCallback,registry,name,function()
                if self.lease==lease then self:Release(name) end
            end,lease) then error("native-event-refused") end
        end
        if lease.cancelled or not eligible(native,trial) then error("context-changed") end
        if not write(SetOverrideBindingClick,self.owner,true,GAMEPAD_FACE_RIGHT,BUTTON,"LeftButton") then error("override-refused") end
    end)
    lease.inFlight=false
    if not ok or lease.cancelled then
        self.failures=self.failures+1;self:Release("arm-refused");return false
    end
    self.requests=self.requests+1;self:Trace("back-binding-requested")
    return true
end
function Back:Close()
    local lease=self.lease
    if not lease or lease.inFlight then return end
    local native=lease.native
    if not eligible(native,lease.trial) or native.liveMapShell.root~=lease.root then self:Release("back-context-refused");return end
    if not self:Release("back-pressed") then return end
    local ok,result=pcall(native.RequestLiveMinimap,native,false,"close-button")
    if ok and ordinary(result) and result==true and native.liveMapVisible==false then
        self.closes=self.closes+1;self:Trace("back-chart-closed")
    else self.failures=self.failures+1;self:Trace("back-close-refused") end
end
end
-- End P0624 chart Back owner.

-- Begin P0628 shared panel focus owner.
-- Production controller input for addon-owned controls. The adapter supplies
-- validated current targets and stock restoration; no native transaction is
-- implemented here. Separate owner from the chart Back lease.
do
local Focus={reason="not-attempted",moves=0,confirms=0,backs=0,failures=0,visuals={}}
Logres.ControllerPanelFocus=Focus
local function ordinary(v)
    if type(issecretvalue)~="function" then return false end
    local ok,secret=pcall(issecretvalue,v)
    return ok and secret==false
end
local function read(fn,...)
    if not ordinary(fn) or type(fn)~="function" then return nil end
    local ok,v=pcall(fn,...)
    if ok and ordinary(v) then return v end
end
local function field(owner,key)
    if not ordinary(owner) or owner==nil then return nil end
    return read(function() return owner[key] end)
end
local function call(owner,key,...)
    return read(field(owner,key),owner,...)
end
local function write(fn,...)
    if not ordinary(fn) or type(fn)~="function" then return false end
    local ok,v=pcall(fn,...)
    return ok and ordinary(v) and v~=false
end
-- Share the existing guarded, one-shot native event edge between adapters.
function Logres:DeferControllerEvent(callback)
    return write(field(C_Timer,"After"),0,callback)
end
-- A passive visual must not dismiss another surface's subsequent tooltip.
-- Only an ordinary affirmative ownership result authorizes cleanup.
function Logres:HideOwnedTooltip(button)
    if button and call(GameTooltip,"IsOwned",button)==true then
        return write(field(GameTooltip,"Hide"),GameTooltip)
    end
    return false
end
local function unlocked() return read(InCombatLockdown)==false end
function Focus:Mode()
    return read(field(InputUtil,"IsGamepadUIEnabled"))
end
-- An exact native focus owner (the parked source for the first adapter) is
-- required; a merely shown native panel is not proof of exclusive focus.
local function eligible(token)
    if not unlocked() or Focus:Mode()~=true
        or Logres:GetPreference("immersionEnabled")~=true
        or not token or not token.spec or read(token.spec.buildReady)~=true
        or call(token.spec.root,"IsVisible")~=true
        or read(token.spec.ready)~=true or read(IsAnyBagOpen)~=false then return false end
    local back=Logres.ControllerChartBack
    if back and (back.lease or back.pending) then return false end
    local manager=field(GamepadMode,"FrameControlsManager")
    if token.spec.kind=="chart" then
        -- An owned chart is not a parked Blizzard panel. Require no managed
        -- native panel and the adapter's independent native core-only proof.
        return token.spec.nativeRoot==nil and call(manager,"GetShownFrameCount")==0
            and call(GamepadRadial,"IsShown")==false
    end
    local active=call(manager,"GetActiveFrame")
    return ordinary(token.spec.nativeRoot) and token.spec.nativeRoot~=nil
        and active==token.spec.nativeRoot and field(manager,"isUIFocused")==true
        and call(manager,"GetShownFrameCount")==1
        and call(GamepadRadial,"IsShown")==false
end
-- Native and addon priority overrides may compete. Never advertise owned
-- selection until ordinary effective bindings identify all six owned buttons.
local function bindingsOwned(self)
    if not self.defs then return false end
    for _,d in ipairs(self.defs) do
        if read(GetBindingAction,d[2],true)~=("CLICK "..d[3]..":LeftButton") then return false end
    end
    return true
end
local EVENTS={"Gamepad.ShowMainMenu","WorldMapOnShow","UIParentPanelManager.ShowUIPanel",
    "ContainerFrame.OpenBag","MenuProxy.OnShow"}
local CANCEL={"PLAYER_REGEN_DISABLED","PLAYER_LOGOUT","PLAYER_ENTERING_WORLD",
    "INPUT_DEVICE_INTERFACE_TRANSITION","GAME_PAD_DISCONNECTED",
    "PLAYER_INTERACTION_MANAGER_FRAME_SHOW","PLAYER_INTERACTION_MANAGER_FRAME_HIDE",
    "ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN"}
function Focus:Trace(reason)
    self.reason=reason
    if type(Logres.TraceEvent)=="function" then
        local t=self.token
        pcall(Logres.TraceEvent,Logres,"controller-panel-focus","state",{reason=reason,result=self.confirms,
            kind=t and t.selected or self.lastTarget,source=self.lastCommand,phase=t and t.spec.kind or "none"})
    end
end

-- P0670: normalized screen geometry is common to every controller panel.
-- Never mix raw logical coordinates from differently-scaled sibling frames.
function Focus:TargetCenter(button)
    if call(button,"IsVisible")~=true then return nil end
    local fn=field(button,"GetCenter")
    if type(fn)~="function" then return nil end
    local ok,x,y=pcall(fn,button)
    local scale=call(button,"GetEffectiveScale")
    local function finite(n)
        return ordinary(n) and type(n)=="number" and n==n and math.abs(n)<10000000
    end
    if ok and finite(x) and finite(y) and finite(scale) and scale>0 then return x*scale,-y*scale end
end

-- Real owner, not just a visible Logres frame. The native core/page model
-- must still qualify independently before the standard HUD is painted.
function Focus:PresentationOwned()
    local t=self.token
    return t~=nil and t.bound==true and not self.pending and eligible(t) and bindingsOwned(self)
end
function Focus:NotifyHUD()
    local hud=Logres.ControllerHUDLive
    if hud and hud.armed and type(hud.Refresh)=="function" then
        pcall(hud.Refresh,hud,"owned-panel-focus-changed")
    elseif hud and not self.token and not self.pending and Context then
        Context:WakeControllerStartup("owned-panel-return")
    end
end

-- Forever SmartNavigation's root alpha is STATE (IsCursorHidden). Do not
-- touch it, its focus, animations or stack. The exact independent Cursor
-- texture is decorative; its ordinary alpha can be restored by captured
-- SetAlpha even if a combat event interrupts the unlocked acquisition.
function Focus:RestoreNativeCursor()
    local lease=self.cursorLease
    if not lease then return true end
    if not write(lease.setter,lease.texture,lease.alpha) then
        self.cursorReason="restore-refused";return false
    end
    self.cursorLease=nil;self.cursorReason="restored";return true
end
function Focus:ConcealNativeCursor(token)
    if self.token~=token or not token.bound or token.spec.nativeRoot==nil or not unlocked()
        or self.cursorLease or not self:PresentationOwned() then return end
    local ok,version,build,_,interface=pcall(GetBuildInfo)
    if not ok or not ordinary(version) or version~="1.60.1" or not ordinary(build) or (build~="71427" and build~="71542")
        or not ordinary(interface) or interface~=16001 then self.cursorReason="build-unqualified";return end
    local pointer=field(SmartNavigation,"Pointer")
    local icon=field(pointer,"Icon")
    local texture=field(icon,"Cursor")
    local alpha=call(texture,"GetAlpha")
    local setter=field(texture,"SetAlpha")
    if not texture or call(texture,"GetParent")~=icon or call(texture,"GetObjectType")~="Texture"
        or call(texture,"IsForbidden")~=false or type(alpha)~="number" or alpha~=alpha or alpha<0 or alpha>1
        or type(setter)~="function" then self.cursorReason="cursor-unqualified";return end
    self.cursorLease={texture=texture,setter=setter,alpha=alpha}
    if not write(setter,texture,0) then
        self:RestoreNativeCursor();self.cursorReason="conceal-refused";return
    end
    if self.token==token then self.cursorReason="owned-decoration-concealed" else self:RestoreNativeCursor() end
end
function Focus:GetAudit()
    local t=self.token
    return {active=t~=nil and t.bound==true,pending=(t~=nil and not t.bound) or self.pending==true,
        owner=t and t.spec.kind or "none",selected=t and t.selected or "none",reason=self.reason,
        moves=self.moves,confirms=self.confirms,backs=self.backs,failures=self.failures,
        blocked=self.blocked or "none",lastCommand=self.lastCommand or "none",lastTarget=self.lastTarget or "none",
        advances=self.advances or 0,cursorReason=self.cursorReason or "not-attempted",cursorLeased=self.cursorLease~=nil,
        inspectionIssued=t~=nil and t.inspectionIssued==true}
end
function Focus:ClearVisual(token)
    if token and type(token.spec.clearInspection)=="function" then
        pcall(token.spec.clearInspection);token.inspectionIssued=false
    end
    local visual=token and self.visuals[token.spec.root]
    if visual then
        for _,name in ipairs({"mark","nav","actions"}) do
            local region=visual[name]
            if region then pcall(region.Hide,region) end
        end
        for _,edge in ipairs(visual.edges) do pcall(edge.Hide,edge) end
        for _,edge in ipairs(visual.selectionEdges or {}) do pcall(edge.Hide,edge) end
    end
end
function Focus:End(reason)
    local t=self.token
    self.token=nil -- invalidate old callbacks before any native restoration
    self:RestoreNativeCursor()
    if t then
        self:ClearVisual(t)
        if t.registry then
            for _,event in ipairs(EVENTS) do
                pcall(t.registry.UnregisterCallback,t.registry,event,t)
            end
        end
    end
    if self.bindingAttempted or self.pending then
        if t and t.inFlight then t.cancelled=true;self.pending=true;return false end
        if not unlocked() then self.pending=true;self:Trace("release-deferred");return false end
        if not write(ClearOverrideBindings,self.owner) then
            self.pending=true;self.blocked="binding-release-refused";self.failures=self.failures+1
            self:Trace(self.blocked);return false
        end
        self.bindingAttempted=false;self.pending=false
    end
    if t then self:Trace(reason or "released");self:NotifyHUD() end
    return true
end
function Focus:EndFor(root,reason)
    if self.token and self.token.spec.root==root then return self:End(reason) end
    return not self.pending
end
function Focus:Abort(token,reason)
    if self.token~=token or token.aborting then return end
    token.aborting=true
    -- Restore the source via the adapter before dismissing owned interaction.
    -- Combat restoration can defer via the existing native parking owner.
    local ok,result=pcall(token.spec.fallback,reason)
    if not ok or result~=true then self.failures=self.failures+1 end
    local released=self.token~=token and not self.pending
    if self.token==token then released=self:End(reason) end
    self:Trace(reason)
    if released and token.spec.afterRelease then pcall(token.spec.afterRelease,reason) end
end
function Focus:EnsureOwner()
    if self.ownerReady then return true end
    if self.setupAttempted or not unlocked() then return false end
    self.setupAttempted=true
    local defs={{"up",GAMEPAD_DPAD_TOP},{"down",GAMEPAD_DPAD_BOTTOM},
        {"left",GAMEPAD_DPAD_LEFT},{"right",GAMEPAD_DPAD_RIGHT},
        {"confirm",GAMEPAD_FACE_BOTTOM},{"back",GAMEPAD_FACE_RIGHT}}
    local seen={}
    for _,d in ipairs(defs) do
        local name="LogresControllerPanelFocus_"..d[1]
        if not ordinary(d[2]) or type(d[2])~="string" or d[2]=="" or seen[d[2]]
            or not ordinary(_G[name]) or _G[name]~=nil then return false end
        seen[d[2]]=true;d[3]=name
    end
    self.defs=defs
    local ok=pcall(function()
        local owner=CreateFrame("Frame",nil,UIParent,"SecureHandlerStateTemplate")
        self.owner=owner
        owner:SetAttribute("_onstate-logrespanelfocus",[[
            if newstate=="combat" then self:ClearBindings() end
        ]])
        if not write(RegisterStateDriver,owner,"logrespanelfocus","[combat] combat; rest") then error("driver") end
        for _,d in ipairs(defs) do
            local button=CreateFrame("Button",d[3],UIParent)
            local command=d[1]
            button:EnableMouse(false) -- no geometry or pointer hit region
            button:RegisterForClicks("LeftButtonDown")
            button:SetScript("OnClick",function() self:Dispatch(command) end)
        end
        local events=CreateFrame("Frame")
        self.events=events
        events:SetScript("OnEvent",function(_,event,kind)
            if event=="PLAYER_REGEN_ENABLED" then
                if self.pending then self:End("regen-cleanup")
                elseif self.cursorLease and not self.token then self:RestoreNativeCursor() end
                return
            end
            local t=self.token
            if t then
                if event=="UPDATE_BINDINGS" then
                    if t.bound and not t.inFlight and not bindingsOwned(self) then self:Abort(t,"effective-binding-lost") end
                    return
                end
                if event=="PLAYER_INTERACTION_MANAGER_FRAME_SHOW" and ordinary(kind)
                    and kind==t.spec.interactionType then return end
                if event=="ADDON_ACTION_BLOCKED" or event=="ADDON_ACTION_FORBIDDEN" then
                    self.blocked=event;self.failures=self.failures+1
                end
                self:Abort(t,event)
            end
        end)
        for _,event in ipairs(CANCEL) do
            if not write(events.RegisterEvent,events,event) then error("event") end
        end
        if not write(events.RegisterEvent,events,"PLAYER_REGEN_ENABLED") then error("regen") end
        if not write(events.RegisterEvent,events,"UPDATE_BINDINGS") then error("binding-event") end
    end)
    if not ok then
        if self.events then pcall(self.events.UnregisterAllEvents,self.events) end
        self.blocked="owner-setup-refused";self.failures=self.failures+1;return false
    end
    self.ownerReady=true;return true
end
local function bindingLabel(key,fallback)
    local label=read(GetBindingText,key,1)
    if type(label)=="string" and label~="" then return label end
    return fallback
end
function Focus:EnsureVisual(root,chart)
    if self.visuals[root] then return self.visuals[root] end
    local visual={edges={}}
    self.visuals[root]=visual -- partial allocation is never used after failure
    local ok=pcall(function()
        local host=root
        if chart then
            host=CreateFrame("Frame",nil,root)
            host:SetAllPoints(root);host:SetFrameStrata("DIALOG")
            host:EnableMouse(false);host:EnableMouseWheel(false)
            -- P0631: selection ink remains legible on translucent parchment.
            if type(host.SetIgnoreParentAlpha)=="function" then host:SetIgnoreParentAlpha(true) end
        end
        visual.mark=host:CreateTexture(nil,"OVERLAY",nil,7)
        local chevron=Logres.Theme and Logres.Theme.questDialogue
            and Logres.Theme.questDialogue.assets.pageChevron
        if type(chevron)=="string" and chevron~="" then
            visual.mark:SetTexture(chevron);visual.mark:SetSize(10,18)
        else
            visual.mark:SetTexture("Interface\\Buttons\\WHITE8x8")
            visual.mark:SetSize(7,7);visual.mark:SetRotation(math.pi/4)
        end
        visual.mark:SetVertexColor(1,0.78,0.26,1);visual.mark:Hide()
        if chart then
            -- Gold selector plus dark-backed outline around the actual target.
            -- The outline is decorative only, even for tiny map pins.
            if type(chevron)=="string" and chevron~="" then visual.mark:SetSize(16,26)
            else visual.mark:SetSize(11,11) end
            visual.selectionEdges={}
            for layer=1,2 do
                for i=1,4 do
                    local edge=host:CreateTexture(nil,"OVERLAY",nil,layer==1 and 5 or 6)
                    visual.selectionEdges[#visual.selectionEdges+1]=edge
                    edge:Hide();edge:SetTexture("Interface\\Buttons\\WHITE8x8")
                    if layer==1 then edge:SetVertexColor(.09,.055,.025,1)
                    else edge:SetVertexColor(1,.82,.32,1) end
                    if i<=2 then edge:SetHeight(layer==1 and 5 or 2.5)
                    else edge:SetWidth(layer==1 and 5 or 2.5) end
                end
            end
        end
        for i=1,4 do
            local edge=host:CreateTexture(nil,"OVERLAY",nil,6)
            visual.edges[i]=edge;edge:SetTexture("Interface\\Buttons\\WHITE8x8")
            edge:SetVertexColor(0.95,0.72,0.26,0.85);edge:Hide()
            if i<=2 then
                local y=i==1 and "TOP" or "BOTTOM"
                edge:SetHeight(1.5);edge:SetPoint(y.."LEFT",root,y.."LEFT",3,0)
                edge:SetPoint(y.."RIGHT",root,y.."RIGHT",-3,0)
            else
                local x=i==3 and "LEFT" or "RIGHT"
                edge:SetWidth(1.5);edge:SetPoint("TOP"..x,root,"TOP"..x,0,-3)
                edge:SetPoint("BOTTOM"..x,root,"BOTTOM"..x,0,3)
            end
        end
        visual.nav=host:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        if chart then visual.nav:SetPoint("BOTTOMRIGHT",root,"BOTTOMRIGHT",-13,51)
        else visual.nav:SetPoint("BOTTOMLEFT",root,"BOTTOMLEFT",46,17) end
        visual.nav:SetTextColor(0.97,0.78,0.44,1);visual.nav:SetText("D-pad  Navigate");visual.nav:Hide()
        visual.actions=host:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        if chart then visual.actions:SetPoint("BOTTOMRIGHT",root,"BOTTOMRIGHT",-13,37)
        else visual.actions:SetPoint("BOTTOMRIGHT",root,"BOTTOMRIGHT",-46,17) end
        visual.actions:SetTextColor(0.97,0.78,0.44,1);visual.actions:Hide()
        root:HookScript("OnHide",function()
            local t=self.token
            if t and t.spec.root==root then self:Abort(t,"owned-root-hidden") end
        end)
    end)
    if not ok then
        self.blocked="visual-setup-refused";self.failures=self.failures+1
        -- All partially created regions were hidden immediately after setup.
        for _,region in pairs(visual) do if region~=visual.edges then pcall(function() region:Hide() end) end end
        for _,edge in ipairs(visual.edges) do pcall(edge.Hide,edge) end
        for _,edge in ipairs(visual.selectionEdges or {}) do pcall(edge.Hide,edge) end
        return nil
    end
    return visual
end
function Focus:Refresh(token)
    if self.token~=token or not token.bound then return false end
    local ok,nodes=pcall(token.spec.targets)
    if not ok or type(nodes)~="table" or #nodes>(token.spec.kind=="chart" and 288 or 32) then return false end
    local chosen,clean,seen=nil,{},{}
    for _,node in ipairs(nodes) do
        if type(node.id)~="string" or seen[node.id] or type(node.x)~="number"
            or type(node.y)~="number" or type(node.run)~="function" then return false end
        seen[node.id]=true
        -- Only addon-owned, visible targets supplied by the adapter.
        if call(node.button,"IsVisible")==true then
            clean[#clean+1]=node
            if node.id==token.selected then chosen=node end
        end
    end
    if not chosen and token.spec.kind=="chart" then
        for _,node in ipairs(clean) do if not node.transient then chosen=node;break end end
    elseif not chosen then chosen=clean[1] end
    if not chosen then return false end
    token.nodes=clean;token.selected=chosen.id;token.current=chosen
    local v=self.visuals[token.spec.root]
    if not v then return false end
    local painted=pcall(function()
        v.mark:ClearAllPoints();v.mark:SetPoint("RIGHT",chosen.button,"LEFT",-4,0);v.mark:Show()
        for i,edge in ipairs(v.selectionEdges or {}) do
            local side=(i-1)%4+1
            edge:ClearAllPoints()
            if side<=2 then
                local y=side==1 and "TOP" or "BOTTOM"
                local offset=side==1 and 3 or -3
                edge:SetPoint(y.."LEFT",chosen.button,y.."LEFT",-3,offset)
                edge:SetPoint(y.."RIGHT",chosen.button,y.."RIGHT",3,offset)
            else
                local x=side==3 and "LEFT" or "RIGHT"
                local offset=side==3 and -3 or 3
                edge:SetPoint("TOP"..x,chosen.button,"TOP"..x,offset,3)
                edge:SetPoint("BOTTOM"..x,chosen.button,"BOTTOM"..x,offset,-3)
            end
            edge:Show()
        end
        v.nav:Show();v.actions:Show()
        for _,edge in ipairs(v.edges) do edge:Show() end
    end)
    if painted and type(token.spec.onFocus)=="function" then
        -- Adapter visual inspection is optional and never an input gate.
        local ok,issued=pcall(token.spec.onFocus,chosen)
        token.inspectionIssued=ok and issued==true
    end
    return painted
end
function Focus:RefreshFor(root)
    local token=self.token
    if token and token.spec.root==root and token.bound then
        if not eligible(token) or not self:Refresh(token) then self:ClearVisual(token) end
    end
end
-- Deliberate focus advancement after a successful authored action. This
-- never executes the next action and refuses an absent/recycled target.
function Focus:SelectFor(root,id)
    local t=self.token
    if not t or t.spec.root~=root or not t.bound or type(id)~="string"
        or not eligible(t) or not bindingsOwned(self) or not self:Refresh(t) then return false end
    for _,node in ipairs(t.nodes) do
        if node.id==id then
            t.selected=id;t.invalidated=nil
            if not self:Refresh(t) then return false end
            self.advances=(self.advances or 0)+1;self:Trace("advanced-to-next-action")
            return true
        end
    end
    return false
end
function Focus:Dispatch(command)
    local t=self.token
    if not t or not t.bound or t.dispatching then return end
    local selected,button=t.selected,t.current and t.current.button
    self.lastCommand=command;self.lastTarget=selected
    local invalidated=t.invalidated;t.invalidated=nil
    if not eligible(t) or not self:Refresh(t) then self:Abort(t,"input-context-refused");return end
    if not bindingsOwned(self) then self:Abort(t,"effective-binding-lost");return end
    -- Never confirm a replacement row when the visible selection went stale.
    if command=="confirm" and (invalidated or t.selected~=selected or t.current.button~=button) then
        self:Trace("stale-selection-refused");return
    end
    if command=="confirm" or command=="back" then
        local fn=command=="confirm" and t.current.run or t.spec.back
        t.dispatching=true
        local ok,result=pcall(fn)
        t.dispatching=false
        if ok and result==true then
            if command=="confirm" then self.confirms=self.confirms+1 else self.backs=self.backs+1 end
            self:Trace(command=="confirm" and "confirmed" or "back-requested")
            if self.token==t and not self:Refresh(t) then self:Abort(t,"target-refresh-refused") end
        elseif self.token==t then self:Abort(t,"action-refused") end
        return
    end
    if t.spec.onMove then pcall(t.spec.onMove) end
    local dx,dy=0,0
    if command=="left" then dx=-1 elseif command=="right" then dx=1
    elseif command=="up" then dy=-1 elseif command=="down" then dy=1 else return end
    local origin=t.current
    if t.spec.edge then
        local ok,id=pcall(t.spec.edge,command,origin)
        if ok and type(id)=="string" then
            t.selected=id;t.invalidated=nil;self.moves=self.moves+1
            if self:Refresh(t) then self:Trace("moved-page") else self:Abort(t,"target-refresh-refused") end
            return
        end
    end
    local best,cost
    for _,node in ipairs(t.nodes) do
        local x,y=node.x-origin.x,node.y-origin.y
        local forward=x*dx+y*dy
        if forward>0 then
            local score=forward+2*math.abs(x*dy-y*dx)
            if not cost or score<cost then best,cost=node,score end
        end
    end
    if best then
        t.selected=best.id;self.moves=self.moves+1
        if self:Refresh(t) then self:Trace("moved") else self:Abort(t,"target-refresh-refused") end
    end
end
function Focus:Acquire(token)
    if self.token~=token then return end
    if self.blocked or self.pending or not eligible(token) then self:Abort(token,"focus-context-refused");return end
    local v=self:EnsureVisual(token.spec.root,token.spec.kind=="chart")
    if not v then self:Abort(token,"focus-visual-refused");return end
    local ok=pcall(function()
        v.actions:SetText(bindingLabel(GAMEPAD_FACE_BOTTOM,"A / Cross").."  Select   "..
            bindingLabel(GAMEPAD_FACE_RIGHT,"B / Circle").."  Back")
        self.bindingAttempted=true;token.inFlight=true
        for _,d in ipairs(self.defs) do
            if self.token~=token or not eligible(token)
                or not write(SetOverrideBindingClick,self.owner,true,d[2],d[3],"LeftButton") then error("binding") end
        end
        token.inFlight=false
        if token.cancelled or self.token~=token then error("cancelled") end
        if not bindingsOwned(self) then error("effective-binding") end
        token.bound=true
        if not self:Refresh(token) then error("targets") end
    end)
    token.inFlight=false
    if not ok then
        self.blocked="focus-acquire-refused";self.failures=self.failures+1
        if self.token==token then self:Abort(token,self.blocked) else self:End(self.blocked) end
        return
    end
    self:ConcealNativeCursor(token)
    if self.token~=token then return end
    self:Trace("focus-acquired")
    self:NotifyHUD()
end
function Focus:Begin(spec)
    if self:Mode()==false then return true,"keyboard" end
    if self:Mode()~=true or not unlocked() or read(spec.buildReady)~=true or self.blocked or self.pending
        or self.cursorLease or not self:EnsureOwner() then self:Trace("focus-capability-refused");return false end
    if self.token then self:Trace("focus-owner-already-active");return false end
    local registry=EventRegistry
    local token={spec=spec,registry=registry,bound=false}
    self.token=token
    local ok=pcall(function()
        for _,event in ipairs(EVENTS) do
            local name=event
            if not write(field(registry,"RegisterCallback"),registry,name,function(_,frame)
                if self.token~=token then return end
                if name=="UIParentPanelManager.ShowUIPanel" and ordinary(frame) and frame==spec.nativeRoot then return end
                self:Abort(token,name)
            end,token) then error("registry") end
        end
        -- One event-derived, generation-owned check after native show/focus
        -- ordering has settled. No polling, retry loop or native stack writes.
        if not Logres:DeferControllerEvent(function() self:Acquire(token) end) then error("scheduler") end
    end)
    if not ok then self.failures=self.failures+1;self:Abort(token,"focus-schedule-refused");return false end
    self:Trace("focus-requested");return true
end
end
-- End P0628 shared panel focus owner.

-- Begin P0630 chart focus adapter.
-- One shared focus owner; no native focus-stack mutations. Only the confirmed
-- automatic chart handoff (or a matching controller-initiated modal return)
-- can enter this adapter. Native controls remain native and mouse paths intact.
do
local Chart={reason="not-attempted"}
Logres.ControllerChartFocus=Chart
local function ordinary(v)
    if type(issecretvalue)~="function" then return false end
    local ok,secret=pcall(issecretvalue,v)
    return ok and secret==false
end
local function read(fn,...)
    if not ordinary(fn) or type(fn)~="function" then return nil end
    local ok,v=pcall(fn,...)
    if ok and ordinary(v) then return v end
end
local function field(o,k)
    if not ordinary(o) or o==nil then return nil end
    return read(function() return o[k] end)
end
local function call(o,k,...) return read(field(o,k),o,...) end
local function visible(f) return call(f,"IsVisible")==true end
local function finite(v) return ordinary(v) and type(v)=="number" and v==v and math.abs(v)<10000000 end
local function buildReady(native)
    local radial=Logres.ControllerRadialTrial
    return radial and read(radial.IsChartFocusContext,radial,native)==true
end
function Chart:Ready(native,root,trial)
    local shell=native and native.liveMapShell
    if not shell or shell.root~=root or not visible(root) or not buildReady(native)
        or not Logres:NativeControllerActionsReady() or not native.worldMapPriorityRegistered or native.worldMapPriorityOpen
        or native.worldMapPriorityPending or native.worldMapResume or native.liveMapClosePending
        or native.liveMapCombatStock or native.liveMapPrepared~=true or native.liveMapPreparedInvalid
        or native.liveMapVisible~=true or native.liveMapRequested~=true or shell.dragging
        or (shell.moveOverlay and visible(shell.moveOverlay)) or not native:CanUsePreparedMap() then return false end
    if trial and (Logres.ControllerRadialTrial.controllerRadialTrial~=trial or trial.stage~="armed") then return false end
    local input=field(GamepadSharedUtility,"InputBindingManager")
    local manager=field(GamepadMode,"FrameControlsManager")
    return call(input,"IsOnlyCoreBindingSetActive")==true and call(manager,"GetShownFrameCount")==0
        and read(IsAnyBagOpen)==false and call(GamepadRadial,"IsShown")==false
end
function Chart:ClearTip()
    local f=self.tip;self.tip=nil
    if f and call(GameTooltip,"IsOwned",f)==true then
        pcall(function() GameTooltip:Hide() end)
    end
end
function Chart:Hover(f)
    self:ClearTip()
    if not visible(f) then return false end
    local enter=call(f,"GetScript","OnEnter")
    if type(enter)~="function" then return false end
    local ok=pcall(enter,f)
    if ok and call(GameTooltip,"IsOwned",f)==true then self.tip=f end
    return ok
end
function Chart:TextTip(f,title,lines)
    self:ClearTip()
    if not visible(f) or not GameTooltip then return false end
    local ok=pcall(function()
        GameTooltip:SetOwner(f,"ANCHOR_TOP");GameTooltip:SetText(title)
        for _,line in ipairs(lines) do GameTooltip:AddLine(line,.94,.84,.62,true) end
        GameTooltip:Show()
    end)
    if ok and call(GameTooltip,"IsOwned",f)==true then self.tip=f end
    return ok
end
local function click(f)
    if not visible(f) or call(f,"IsEnabled")==false then return false end
    local fn=call(f,"GetScript","OnClick") -- authored Logres handlers only
    if type(fn)~="function" then return false end
    return pcall(fn,f,"LeftButton",false)
end
local function center(f)
    return Logres.ControllerPanelFocus:TargetCenter(f)
end
local function pinIdentity(f)
    if not f.choices or #f.choices==0 then return nil end
    local parts={}
    for _,choice in ipairs(f.choices) do parts[#parts+1]=tostring(choice.questID) end
    return table.concat(parts,":")
end
local function detailIdentity(f)
    local row=f.detailRow
    if not row then return nil end
    local id=row.kind..":"..row.label..":"..(row.name or "")..":"..tostring(row.mapID)
    if row.kind=="service" or row.kind=="waypoint" then id=id..":"..tostring(row.sourceX)..":"..tostring(row.sourceY) end
    return id
end
function Chart:Targets(native)
    local shell=native.liveMapShell
    local nodes={}
    local function add(id,f,run,valid)
        if not f or not visible(f) or (valid and not valid()) then return end
        local x,y=center(f)
        if not x then return end
        nodes[#nodes+1]={id=id,button=f,x=x,y=y,run=function()
            self:ClearTip()
            if not visible(f) or (valid and not valid()) then return false end
            return run()
        end,valid=function() return visible(f) and (not valid or valid()) end}
    end
    local function button(id,f,valid) add(id,f,function() return click(f) end,valid) end
    local function hover(id,f,valid) add(id,f,function() return self:Hover(f) end,valid) end
    local menu=shell.chartTrackingMenu
    local craft,quest=shell.craftJournal,shell.questJournal
    -- Nested surface is exclusive; no chart activation through its submenu.
    if visible(menu) then
        for i,f in ipairs(shell.chartTrackingRows or {}) do button("tracking:"..i,f) end
        return nodes
    end
    if quest and quest.open and visible(quest.panel) then
        button("quest:auto",quest.auto,function() return Logres.QuestFocus and Logres.QuestFocus.eventsReady==true and Logres.QuestFocus:Active() end)
        for _,row in ipairs(quest.rows) do
            local id=row.id
            if id then
                add("quest:"..id,row.frame,function() return Logres.QuestJournal:ControllerChoose(shell,row,id) end,
                    function() return quest.open and row.id==id and Logres.QuestFocus and Logres.QuestFocus:Active() end)
            end
        end
        if #nodes==0 then button("quests",quest.button) end
        return nodes
    end
    if craft and craft.open and visible(craft.panel) then
        for i,row in ipairs(craft.rows) do
            local model=craft.model and craft.model.rows[i]
            if model then
                local title,action=model.title,model.action
                add("craft:"..i..":"..title,row.frame,function() return self:TextTip(row.frame,title,{action}) end,
                    function() local v=craft.model and craft.model.rows[i];return craft.open and v and v.title==title and v.action==action end)
            end
        end
        if #nodes==0 then button("professions",craft.button) end
        return nodes
    end
    -- P0631: a new chart lease (or lost marker) begins at the fixed left
    -- tracking control, then the location header if tracking is unavailable.
    -- All fixed controls precede transient map targets.
    button("tracking",shell.chartTrackingButton)
    add("location",shell.locationHeader,function() return self:NativeModal(native,"world-map",function() shell:OpenWorldMap() end) end)
    hover("experience",shell.progressionXPPlate)
    hover("camp",shell.progressionHearthPlate)
    if craft and craft.running then button("professions",craft.button) end
    if quest and quest.running then button("quests",quest.button) end
    local calendar=native:ChartControllerUtility("calendar")
    add("calendar",calendar,function()
        return self:NativeModal(native,"calendar",function()
            local fn=field(calendar,"Click");if type(fn)~="function" then error("calendar-click-unavailable") end
            fn(calendar,"LeftButton")
        end)
    end,function() return native:ChartControllerUtility("calendar")==calendar end)
    local mail=native:ChartControllerUtility("mail")
    add("mail",mail,function()
        local pending=read(HasNewMail)
        return self:TextTip(mail,"Mail",{pending==true and "New mail awaits at a mailbox." or "Mail notification"})
    end,function() return native:ChartControllerUtility("mail")==mail end)
    button("zoom-out",shell.minus,function() return call(shell.minus,"IsEnabled")==true end)
    for i,f in ipairs(shell.zoomStops or {}) do button("zoom:"..i,f) end
    button("zoom-in",shell.plus,function() return call(shell.plus,"IsEnabled")==true end)
    button("close",shell.close)
    local fixedCount=#nodes
    hover("player",shell.cleanBlipCue,function() return shell.cleanBlipCue.chartHoverReady==true end)
    local overlay=Logres.LiveMinimapQuests
    if overlay and overlay.shellRoot==shell.root and overlay.presented then
        for i,f in ipairs(overlay.buttons or {}) do
            local id=pinIdentity(f)
            if id then hover("pin:"..i..":"..id,f,function() return pinIdentity(f)==id end) end
        end
        for i,f in ipairs(overlay.detailPins or {}) do
            local id=detailIdentity(f)
            if id and f.chartHoverReady then hover("detail:"..i..":"..id,f,function() return detailIdentity(f)==id end) end
        end
        -- One navigable representation of each identical objective region;
        -- all distinct displayed semantic descriptions remain available.
        local seen={}
        for i,f in ipairs(overlay.territoryHoverFrames or {}) do
            local id=f.hatchSignature
            if id and not seen[id] and visible(f) and f.chartHoverReady then
                seen[id]=true;hover("territory:"..i..":"..id,f,function() return f.hatchSignature==id end)
            end
        end
    end
    for i=fixedCount+1,#nodes do nodes[i].transient=true end
    return nodes
end
function Chart:ValidateSelection()
    local focus=Logres.ControllerPanelFocus
    local t=focus and focus.token
    if not t or t.spec.kind~="chart" or not t.bound or t.dispatching or not t.current then return end
    if t.current.valid and read(t.current.valid)~=true then
        -- A recycled or withdrawn pin must not strand an invisible selection.
        -- Recover once on the existing render/clear notification, not by polling.
        -- The first confirm after invalidation remains refused, even though the
        -- fallback is now visible. Directional input may move normally.
        t.invalidated=true;t.selected=nil;self:ClearTip()
        if not self.native or not self:Ready(self.native,t.spec.root,nil) or not focus:Refresh(t) then
            focus:ClearVisual(t)
        else focus:Trace("chart-selection-recovered") end
    end
end
function Chart:Edge(native,command,node)
    local shell=native.liveMapShell
    local q=shell.questJournal
    if not q or not q.open or not q.visibleRows then return nil end
    local row=command=="down" and q.rows[q.visibleRows] or command=="up" and q.rows[1]
    if not row or not row.id or node.button~=row.frame then return nil end
    local id=Logres.QuestJournal:ControllerScroll(shell,command=="down" and 1 or -1)
    return id and ("quest:"..id) or nil
end
function Chart:Back(native)
    local focus=Logres.ControllerPanelFocus
    local shell=native.liveMapShell
    if self.tip then
        local shown=call(GameTooltip,"IsOwned",self.tip)==true and call(GameTooltip,"IsShown")==true
        self:ClearTip();if shown then return true end
    end
    if visible(shell.chartTrackingMenu) then shell.chartTrackingMenu:Hide();return true end
    if shell.questJournal and shell.questJournal.open then Logres.QuestJournal:Close(shell);return true end
    if shell.craftJournal and shell.craftJournal.open then Logres.CraftJournal:Close(shell);return true end
    if not focus:EndFor(shell.root,"chart-back") then return false end
    self.native=nil
    local ok,result=pcall(native.RequestLiveMinimap,native,false,"close-button")
    return ok and result==true and native.liveMapVisible==false
end
function Chart:EndFor(native,reason)
    if self.native~=native then return end
    self:ClearTip();self.native=nil
    local root=native.liveMapShell and native.liveMapShell.root
    if root then Logres.ControllerPanelFocus:EndFor(root,reason) end
end
function Chart:EndShell(root)
    local native=self.native
    if native and native.liveMapShell and native.liveMapShell.root==root then self:EndFor(native,"chart-shell-hidden") end
end
function Chart:Begin(native,trial)
    local focus,back=Logres.ControllerPanelFocus,Logres.ControllerChartBack
    local root=native.liveMapShell and native.liveMapShell.root
    if not root or not buildReady(native) or not visible(root) or back.lease or back.pending then return false end
    if focus.token then return self.native==native and focus.token.spec.kind=="chart" and focus.token.spec.root==root end
    if focus.pending or focus.blocked then return false end
    self.native=native
    local ok=focus:Begin({kind="chart",root=root,
        buildReady=function() return buildReady(native)==true end,
        ready=function() return self.native==native and self:Ready(native,root,trial) end,
        targets=function() return self:Targets(native) end,
        back=function() return self:Back(native) end,
        onMove=function() self:ClearTip() end,
        edge=function(command,node) return self:Edge(native,command,node) end,
        fallback=function(reason) self:ClearTip();self.native=nil;self.reason=reason;return true end,
        afterRelease=function(reason)
            -- Only an initial admission/setup failure may fall back to the
            -- established Back-only route. Never reacquire after a modal,
            -- combat event, binding loss, or an already-active input failure.
            if trial and (reason=="focus-context-refused" or reason=="focus-visual-refused" or reason=="focus-acquire-refused")
                and not focus.pending and self:Ready(native,root,trial) then back:Arm(native,trial,true) end
        end})
    if not ok then self.native=nil;return false end
    self.reason="requested";return true
end
-- Controller-initiated native modals get an exact, single-use return ticket.
-- The native calendar owns its ordinary click action; world map uses the
-- existing chart header and existing native priority/resume path.
local MODAL_EVENTS={"WorldMapOnShow","UIParentPanelManager.ShowUIPanel","UIParentPanelManager.HideUIPanel",
    "UIParentPanelManager.ForcePanelHide","Gamepad.ShowMainMenu","ContainerFrame.OpenBag","MenuProxy.OnShow"}
local MODAL_CANCEL={"PLAYER_REGEN_DISABLED","PLAYER_LOGOUT","PLAYER_ENTERING_WORLD","INPUT_DEVICE_INTERFACE_TRANSITION",
    "GAME_PAD_DISCONNECTED","PLAYER_INTERACTION_MANAGER_FRAME_SHOW","ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN"}
function Chart:CancelReturn(native)
    local t=self.returnTicket
    if not t or (native and t.native~=native) then return end
    self.returnTicket=nil
    for _,event in ipairs(MODAL_EVENTS) do pcall(t.registry.UnregisterCallback,t.registry,event,t) end
    if self.returnEvents then pcall(self.returnEvents.UnregisterAllEvents,self.returnEvents) end
end
function Chart:ReturnWorldMap(native)
    local t=self.returnTicket
    if not t or t.native~=native or t.kind~="world-map" or not t.seen then return end
    self:CancelReturn(native)
    if native.liveMapShell and native.liveMapShell.root==t.root then self:Begin(native,nil) end
end
function Chart:NativeModal(native,kind,action)
    local root=native.liveMapShell.root
    local focus=Logres.ControllerPanelFocus
    if self.native~=native or not self:Ready(native,root,nil) or not focus:EndFor(root,"chart-native-handoff") then return false end
    self.native=nil;self:CancelReturn()
    local registry=EventRegistry
    local t={kind=kind,native=native,root=root,registry=registry}
    self.returnTicket=t
    local ok=pcall(function()
        if not self.returnEvents then
            self.returnEvents=CreateFrame("Frame")
            self.returnEvents:SetScript("OnEvent",function() self:CancelReturn() end)
        end
        for _,event in ipairs(MODAL_CANCEL) do
            local v=self.returnEvents:RegisterEvent(event)
            if not ordinary(v) or v==false then error("modal-event") end
        end
        for _,event in ipairs(MODAL_EVENTS) do
            local name=event
            local registered=registry:RegisterCallback(name,function(_,frame)
                if self.returnTicket~=t then return end
                if name=="WorldMapOnShow" and kind=="world-map" then t.seen=true;return end
                if name=="UIParentPanelManager.ShowUIPanel" and ordinary(frame) then
                    if kind=="calendar" and ordinary(CalendarFrame) and CalendarFrame~=nil and frame==CalendarFrame then t.seen=true;return end
                    if kind=="world-map" and ordinary(WorldMapFrame) and WorldMapFrame~=nil and frame==WorldMapFrame then return end
                end
                if (name=="UIParentPanelManager.HideUIPanel" or name=="UIParentPanelManager.ForcePanelHide") then
                    if kind=="calendar" and t.seen and ordinary(frame) and ordinary(CalendarFrame) and frame==CalendarFrame then
                        self:CancelReturn(native)
                        if native.liveMapShell and native.liveMapShell.root==root then self:Begin(native,nil) end
                    end
                    return
                end
                self:CancelReturn(native)
            end,t)
            if not ordinary(registered) or registered==false then error("modal-callback") end
        end
    end)
    if not ok then self:CancelReturn(native);self:Begin(native,nil);return false end
    local invoked=pcall(action)
    if self.returnTicket==t and (not invoked or not t.seen) then
        self:CancelReturn(native)
        -- Refused synchronous native open: one explicit return, no polling.
        self:Begin(native,nil)
    end
    return invoked
end
end
-- End P0630 chart focus adapter.

-- Begin P0657 normal crossbar presentation owner.
do
-- P0657: bounded native NORMAL-bar presentation lease. Native secure
-- execution, contextual/targeting/class buttons and flyouts remain stock.
-- P0668: exact Logres presentation in both ordinary world and combat.
-- Native physical clicks and all execution/page bindings remain stock.
-- Mouse admission is unlocked only; captured alpha is a separate cosmetic
-- lease (71427 SimpleFrameAPI.SetAlpha and SimpleRegionAPI.SetAlpha are
-- not protected functions; SimpleScriptRegionAPI.EnableMouse is).
local Crossbar={reason="stock",refused=false,preferNativePet=true,shoulderReason="stock"}
Logres.ControllerCrossbar=Crossbar
local BAR_KEYS={"TopCenteredAnchor","LeftCenteredAnchor","RightCenteredAnchor","BottomCenteredAnchor"}
local function ordinary(v)
    if type(issecretvalue)~="function" then return false end
    local ok,secret=pcall(issecretvalue,v)
    return ok and secret==false
end
local function read(fn,...)
    if not ordinary(fn) or type(fn)~="function" then return nil end
    local ok,value=pcall(fn,...)
    if ok and ordinary(value) then return value end
end
local function field(o,k)
    if not ordinary(o) or (type(o)~="table" and type(o)~="userdata") then return nil end
    return read(function() return o[k] end)
end
local function call(o,k,...) return read(field(o,k),o,...) end
local function unlocked() return read(InCombatLockdown)==false end
local function number(v) return type(v)=="number" and v==v and v>=0 and v<=1 end
local function safe(o)
    return ordinary(o) and o~=nil and call(o,"IsForbidden")==false and call(o,"IsProtected")==true
end
local function write(o,k,value)
    if not unlocked() or not safe(o) then return false end
    local fn=field(o,k);if type(fn)~="function" then return false end
    local ok,result=pcall(fn,o,value)
    return ok and ordinary(result) and result~=false
end
-- P0660: native TargetActionBars/Shared.lua owns the normal bar root
-- alpha (delayed fade and restore). Lease the stable Left/Right child
-- containers instead; let native root alpha change without contention.
-- Root-level normal bar decoration is separate and noninteractive.
local BAR_ART={"LeftButtonFrame","RightButtonFrame","BackgroundFocus","IdentifierIcon","BackgroundWatermark"}
-- Capture native setters only with their exact ordinary owner OOC. Combat
-- restore/handoff passes an already captured ordinary alpha to the engine;
-- there is no protected presentation read or mouse/geometry write in combat.
local function alphaWrite(row,obj,value)
    if type(row.alphaSetter)~="function" or not number(value) then return false end
    local ok,result=pcall(row.alphaSetter,obj,value)
    return ok and ordinary(result) and result~=false
end
local function barArtWrite(row,value)
    return alphaWrite(row,row.region,value)
end
-- GetChildren is used only for bounded structural mouse-owner admission.
-- Never sample action attributes, visibility, native aura or secret data.
-- Unknown interactive descendants are a refusal, not a suppression target.
local function capture(unit,stance)
    local bars,roots,decor,allowed,mouse,seen,artSeen={},{},{},{},{},{},{}
    local targets={}
    for _,key in ipairs(BAR_KEYS) do targets[#targets+1]=field(field(unit,key),"Bar") or false end
    -- StanceBar.lua updates the exact native stance bar from its dedicated
    -- storage and GamepadOverrideBarMixin reparents it to a normal anchor.
    -- Admit the additional actual native owner only with fresh OOC proof.
    if stance then
        local anchor=field(unit,stance.anchor)
        local normal=field(anchor,"Bar")
        if not anchor or not normal or field(field(unit,"actionBars"),"stanceBar")~=stance.bar
            or call(stance.bar,"GetParent")~=anchor
            or call(stance.bar,"IsBarActivelyOverridingActionBar",normal)~=true then
            return nil,"stock-stance-owner-unadmitted"
        end
        targets[#targets+1]=stance.bar
    end
    for _,bar in ipairs(targets) do
        if not safe(bar) or allowed[bar] then return nil,"stock-bar-protection-unadmitted" end
        roots[#roots+1]=bar;allowed[bar]=true
        for _,artKey in ipairs(BAR_ART) do
            local region=field(bar,artKey)
            if not region or artSeen[region] or call(region,"IsForbidden")~=false
                or call(region,"GetParent")~=bar or call(region,"GetObjectType")~="Texture" then return nil,"stock-bar-art-unadmitted" end
            local alpha=call(region,"GetAlpha")
            if not number(alpha) then return nil,"stock-bar-art-alpha-unavailable" end
            local setter=field(region,"SetAlpha");if type(setter)~="function" then return nil,"stock-bar-art-setter-unavailable" end
            artSeen[region]=true;decor[#decor+1]={region=region,parent=bar,alpha=alpha,alphaSetter=setter}
        end
        for _,side in ipairs({"Left","Right"}) do
            local container=field(bar,side)
            if not safe(container) or allowed[container] or call(container,"GetParent")~=bar then return nil,"stock-container-unavailable" end
            local alpha=call(container,"GetAlpha")
            if not number(alpha) then return nil,"stock-container-alpha-unavailable" end
            local setter=field(container,"SetAlpha");if type(setter)~="function" then return nil,"stock-container-setter-unavailable" end
            bars[#bars+1]={frame=container,alpha=alpha};bars[#bars].alphaSetter=setter;allowed[container]=true
            for i=1,4 do
                local button=field(container,"ActionButton"..i)
                if not safe(button) or allowed[button] then return nil,"stock-button-protection-unadmitted" end
                allowed[button]=true
            end
        end
    end
    local count=0;local refusal="stock-structure-unadmitted"
    local function walk(frame,depth)
        if not ordinary(frame) or not frame or seen[frame] or depth>12 then return false end
        seen[frame]=true;count=count+1;if count>1024 then return false end
        if call(frame,"IsForbidden")~=false then refusal="stock-child-forbidden";return false end
        local enabled=call(frame,"IsMouseEnabled")
        local click=call(frame,"IsMouseClickEnabled")
        local motion=call(frame,"IsMouseMotionEnabled")
        if type(enabled)~="boolean" or type(click)~="boolean" or type(motion)~="boolean" then refusal="stock-mouse-flags-unavailable";return false end
        if enabled or click or motion then
            -- EnableMouse restores both channels; mixed prior flags require
            -- a different proven restoration seam. Never overwrite them.
            if not allowed[frame] then refusal="stock-unknown-interactive-child";return false end
            if not safe(frame) then refusal="stock-mouse-protection-unadmitted";return false end
            if not (enabled and click and motion) then refusal="stock-mixed-mouse-flags";return false end
            mouse[#mouse+1]={frame=frame,enabled=true}
        end
        local fn=field(frame,"GetChildren")
        if type(fn)~="function" then return false end
        local function children(ok,...)
            if not ok then return false end
            local n=select("#",...);if n>1024 then return false end
            for i=1,n do
                local child=select(i,...)
                if not ordinary(child) or not walk(child,depth+1) then return false end
            end
            return true
        end
        return children(pcall(fn,frame))
    end
    for _,bar in ipairs(roots) do if not walk(bar,0) then return nil,refusal end end
    for frame in pairs(allowed) do if not seen[frame] then return nil,"stock-structure-unadmitted" end end
    return {bars=bars,mouse=mouse,decor=decor,unit=unit,
        stanceBar=stance and stance.bar,stanceAnchor=stance and stance.anchor}
end
-- P0668: native mouse/alpha are independent. In particular, there is NO
-- combat-entry restoration driver, native geometry relocation, or skin.
-- Native PressActionButton uses IsEnabled/Click, not alpha or mouse flags.
-- Retain the OOC mouse lease across ordinary combat. An actual refusal
-- immediately restores native art for physical controller input; protected
-- mouse restoration is deferred until unlocked and the existing stock
-- keyboard presentation remains independently available on device change.
local function restoreVisual(token)
    local ok=true
    for _,row in ipairs(token.bars) do
        if row.touched then
            if alphaWrite(row,row.frame,row.alpha) then row.touched=false else ok=false end
        end
    end
    for _,row in ipairs(token.decor) do
        if row.touched then
            if barArtWrite(row,row.alpha) then row.touched=false else ok=false end
        end
    end
    token.hidden=false;token.visualRestored=ok
    return ok
end
local function restoreMouse(token)
    if not unlocked() then return false end
    local ok=true
    for _,row in ipairs(token.mouse) do
        if row.touched then
            if write(row.frame,"EnableMouse",row.enabled) then row.touched=false else ok=false end
        end
    end
    if ok then token.mouseHeld=false end
    return ok
end
function Crossbar:VisualRestored()
    return self.token==nil or self.token.visualRestored==true
end
local function finishRetainedView(owner)
    local hud=Logres.ControllerHUDLive
    if owner:VisualRestored() and hud and not hud.armed and hud.shown
        and hud.reason=="stock-visual-restore-refused" and type(hud.FinishHidden)=="function" then
        hud:FinishHidden("stock-restored-after-refusal")
    end
end
function Crossbar:Release()
    self.wanted=false
    if not self.token then self.pending=false;self.reason="stock";return true end
    self.pending=true
    if self.writing then return false,"stock-release-in-progress" end
    self.writing=true
    local token=self.token
    local visible=restoreVisual(token)
    if not visible then
        self.writing=false;self.refused=true;self.reason="stock-alpha-restore-refused";return false
    end
    -- Do not reveal invisible click regions. Only restore native mouse
    -- after all alpha restores succeeded, and only while unlocked.
    if not unlocked() then
        self.writing=false;self.reason="stock-visible-mouse-deferred";finishRetainedView(self);return true
    end
    local ok=restoreMouse(token)
    self.writing=false
    if ok then
        self.token=nil;self.pending=false;self.reason="stock-restored"
        finishRetainedView(self)
        if self.cleanup and self.cleanupRegistered then
            pcall(self.cleanup.UnregisterEvent,self.cleanup,"PLAYER_REGEN_ENABLED")
            self.cleanupRegistered=false
        end
        return true
    end
    self.refused=true;self.reason="stock-mouse-restore-refused";finishRetainedView(self);return false
end
function Crossbar:Suspend()
    self.wanted=false
    if self.pending then return self:Release() end
    if not self.token then return true end
    if self.writing then return false end
    self.writing=true
    local ok=restoreVisual(self.token)
    self.writing=false
    if not ok then self.pending=true;self.refused=true;self.reason="stock-alpha-restore-refused";return false end
    self.reason="stock-visible-mouse-lease-held";return true
end
local function setupCleanup(owner)
    if not unlocked() then return false end
    local ok=pcall(function()
        if not owner.cleanup then
            local frame=CreateFrame("Frame")
            frame:SetScript("OnEvent",function(_,event)
                if event~="PLAYER_REGEN_ENABLED" or not unlocked() then return end
                local token=owner.token
                if token and (owner.pending or not token.hidden) then
                    owner:Release()
                    local hud=Logres.ControllerHUDLive
                    if owner:VisualRestored() and hud and not hud.armed and hud.shown then hud:FinishHidden("stock-restored") end
                end
            end)
            owner.cleanup=frame
        end
        local result=owner.cleanup:RegisterEvent("PLAYER_REGEN_ENABLED")
        if not ordinary(result) or result==false then error("cleanup-event-refused") end
        owner.cleanupRegistered=true
    end)
    return ok and unlocked()
end
local function concealVisual(owner,token)
    token.visualRestored=false
    for _,row in ipairs(token.bars) do
        if not owner.wanted or owner.pending then return false end
        row.touched=true;if not alphaWrite(row,row.frame,0) then return false end
    end
    for _,row in ipairs(token.decor) do
        if not owner.wanted or owner.pending then return false end
        row.touched=true;if not barArtWrite(row,0) then return false end
    end
    if not owner.wanted or owner.pending then return false end
    token.hidden=true
    return true
end
-- P0658: six source-identified decorative shoulder regions. They are
-- textures, not the actual input bindings or targeting action bars.
local SHOULDER_ART={"LeftShoulderBackground","LeftShoulderIcon","LeftShoulderHighlight",
    "RightShoulderBackground","RightShoulderIcon","RightShoulderHighlight"}
local function shoulderWrite(row,value)
    if not unlocked() or call(row.region,"IsForbidden")~=false or call(row.region,"GetParent")~=row.unit
        or call(row.region,"GetObjectType")~="Texture" then return false end
    local fn=field(row.region,"SetAlpha");if type(fn)~="function" then return false end
    local ok,result=pcall(fn,row.region,value)
    return ok and ordinary(result) and result~=false
end
function Crossbar:ReleaseShoulders()
    self.shoulderWanted=false
    if not self.shoulderTokens then return true end
    if self.shoulderWriting or not unlocked() then self.shoulderReason="shoulder-restore-deferred";return false end
    self.shoulderWriting=true
    local failed={}
    for _,row in ipairs(self.shoulderTokens) do
        if row.touched and not shoulderWrite(row,row.alpha) then failed[#failed+1]=row end
    end
    self.shoulderWriting=false;self.shoulderTokens=#failed>0 and failed or nil
    self.shoulderReason=self.shoulderTokens and "shoulder-restore-refused" or "shoulder-stock-restored"
    return self.shoulderTokens==nil
end
function Crossbar:ReconcileShoulders(unit,sourceGate)
    if not unlocked() or self.shoulderWriting then return false end
    if read(sourceGate)~=true or field(field(_G,"GamepadMainActionBarFrame"),"PageUnit")~=unit then return self:ReleaseShoulders() end
    if self.shoulderTokens then return self.shoulderWanted==true end
    if self.shoulderRefused then return false end
    local tokens,seen={},{}
    for _,key in ipairs(SHOULDER_ART) do
        local region=field(unit,key)
        if not region or seen[region] or call(region,"IsForbidden")~=false or call(region,"GetParent")~=unit
            or call(region,"GetObjectType")~="Texture" then self.shoulderRefused=true;self.shoulderReason="shoulder-owner-unadmitted";return false end
        local alpha=call(region,"GetAlpha")
        if not number(alpha) then self.shoulderRefused=true;self.shoulderReason="shoulder-alpha-unavailable";return false end
        seen[region]=true;tokens[#tokens+1]={region=region,unit=unit,alpha=alpha}
    end
    self.shoulderTokens=tokens;self.shoulderWanted=true;self.shoulderWriting=true
    local ok=true
    for _,row in ipairs(tokens) do
        if not self.shoulderWanted then ok=false;break end
        row.touched=true;if not shoulderWrite(row,0) then ok=false;break end
    end
    self.shoulderWriting=false
    if not ok or not self.shoulderWanted then self.shoulderRefused=true;self:ReleaseShoulders();return false end
    self.shoulderReason="shoulder-art-concealed";return true
end
-- P0661: PageUnit's three normal modifier prompts are siblings of the
-- bar containers. Native initialization reparents each to its corresponding
-- normal bar (PageUnit.lua:112-128). Class prompts remain separate.
local MODIFIER_PROMPTS={"LeftIcon","RightIcon","CenteredIcons"}
local MODIFIER_BARS={LeftIcon="LeftCenteredAnchor",RightIcon="RightCenteredAnchor",CenteredIcons="BottomCenteredAnchor"}
local function modifierParent(unit,key,frame,restoring,covered)
    local anchor=field(unit,MODIFIER_BARS[key])
    local bar=field(anchor,"Bar")
    if not bar or field(bar,"modifierIcon")~=frame then return nil end
    local parent=call(frame,"GetParent")
    if parent==bar then return bar end
    -- Native MoveIconToNewBar moves the SAME prompt into a configured
    -- stance override. This is not a generic ancestry relaxation.
    local owners=field(unit,"actionBars")
    local stance=field(owners,"stanceBar")
    local possess=restoring and field(owners,"possessBar")
    if parent and (parent==stance or (restoring and parent==possess))
        and field(parent,"modifierIcon")==frame and call(parent,"GetParent")==anchor
        and (restoring or (parent==covered and call(parent,"IsBarActivelyOverridingActionBar",bar)==true)) then return parent end
end
local function passivePrompt(frame,depth)
    if depth>2 then return false,"depth" end
    if not ordinary(frame) or not frame then return false,"reference" end
    if call(frame,"IsForbidden")~=false then return false,"forbidden" end
    if call(frame,"GetObjectType")~="Frame" then return false,"type" end
    for _,key in ipairs({"IsMouseEnabled","IsMouseClickEnabled","IsMouseMotionEnabled"}) do
        local fn=field(frame,key)
        if type(fn)~="function" then return false,key.."-unavailable" end
        local val=read(fn,frame)
        if val~=false then return false,key..(val==true and "-enabled" or "-unverified") end
    end
    local fn=field(frame,"GetChildren");if type(fn)~="function" then return false,"children-unavailable" end
    local function children(ok,...)
        if not ok then return false,"children-error" end
        local n=select("#",...);if n>8 then return false,"children-bound" end
        for i=1,n do
            local child=select(i,...)
            if not ordinary(child) then return false,"child-reference" end
            local admitted,why=passivePrompt(child,depth+1)
            if not admitted then return false,"child-"..i.."-"..why end
        end
        return true
    end
    return children(pcall(fn,frame))
end
local function modifierWrite(row,value,restoring)
    if not unlocked() or not modifierParent(row.unit,row.key,row.frame,restoring,row.stanceBar)
        or not passivePrompt(row.frame,0) then return false end
    local fn=field(row.frame,"SetAlpha");if type(fn)~="function" then return false end
    local ok,result=pcall(fn,row.frame,value)
    return ok and ordinary(result) and result~=false
end
function Crossbar:ReleaseModifierPrompts()
    self.modifierWanted=false
    if not self.modifierTokens then return true end
    if self.modifierWriting or not unlocked() then self.modifierReason="modifier-restore-deferred";return false end
    self.modifierWriting=true
    local failed={}
    for _,row in ipairs(self.modifierTokens) do if row.touched and not modifierWrite(row,row.alpha,true) then failed[#failed+1]=row end end
    self.modifierWriting=false;self.modifierTokens=#failed>0 and failed or nil
    self.modifierReason=self.modifierTokens and "modifier-restore-refused" or "modifier-stock-restored"
    return self.modifierTokens==nil
end
function Crossbar:ReconcileModifierPrompts(unit,sourceGate)
    if not unlocked() or self.modifierWriting then return false end
    if read(sourceGate)~=true or field(field(_G,"GamepadMainActionBarFrame"),"PageUnit")~=unit then return self:ReleaseModifierPrompts() end
    if self.modifierTokens then return self.modifierWanted==true end
    if self.modifierRefused then return false end
    local tokens,seen={},{}
    for _,key in ipairs(MODIFIER_PROMPTS) do
        local frame=field(unit,key)
        local admitted,why=false,"reference"
        local covered=self.token and self.token.stanceBar
        local parent=frame and modifierParent(unit,key,frame,false,covered)
        if frame then
            if seen[frame] then why="duplicate"
            elseif not parent then why="parent"
            else admitted,why=passivePrompt(frame,0) end
        end
        if not admitted then
            self.modifierRefused=true;self.modifierReason="modifier-owner-unadmitted:"..key..":"..why;return false
        end
        local alpha=call(frame,"GetAlpha")
        if not number(alpha) then self.modifierRefused=true;self.modifierReason="modifier-alpha-unavailable";return false end
        seen[frame]=true;tokens[#tokens+1]={frame=frame,unit=unit,key=key,parent=parent,stanceBar=covered,alpha=alpha}
    end
    self.modifierTokens=tokens;self.modifierWanted=true;self.modifierWriting=true
    local ok=true
    for _,row in ipairs(tokens) do
        if not self.modifierWanted then ok=false;break end
        row.touched=true;if not modifierWrite(row,0) then ok=false;break end
    end
    self.modifierWriting=false
    if not ok or not self.modifierWanted then self.modifierRefused=true;self:ReleaseModifierPrompts();return false end
    self.modifierReason="normal-modifier-prompts-concealed";return true
end
function Crossbar:Begin()
    if not unlocked() or not self:Release() then return false end
    if not self:ReleaseShoulders() then return false end
    if not self:ReleaseModifierPrompts() then return false end
    self.refused=false;self.refusalReason=nil;self.shoulderRefused=false;self.modifierRefused=false;return true
end
function Crossbar:Reconcile(unit,wanted,sourceGate,stance)
    local locked=read(InCombatLockdown)
    if not wanted then
        if locked==true and self.token then self:Suspend() else self:Release() end
        return false
    end
    if locked~=true and locked~=false then self:Suspend();return false end
    if self.writing then return false end
    -- Owner identity and normal context are established by the admitted
    -- model; flyouts remain independently visible. No protected fields
    -- or mouse flags are interrogated in combat to prove the lease.
    local known,flyout=pcall(function() return unit.activeFlyoutButton end)
    if read(sourceGate)~=true or field(field(_G,"GamepadMainActionBarFrame"),"PageUnit")~=unit
        or Logres.controllerKeyboardYielded~=true or not known or not ordinary(flyout) or flyout~=nil then
        if locked and self.token and self.token.unit==unit then self:Suspend() else self:Release() end
        return false
    end
    -- A real class override transition changes the covered native owner.
    -- Restore the previous lease first; protected mouse acquisition still
    -- waits for an unlocked event. No side effect on ordinary combat.
    if self.token and (self.pending or self.token.unit~=unit
        or self.token.stanceBar~=(stance and stance.bar)
        or self.token.stanceAnchor~=(stance and stance.anchor)) then
        if not self:Release() or self.token then return false end
    end
    if self.refused then self.reason=self.refusalReason or "stock-refused-until-rearm";return false end
    local token=self.token
    if token then
        if token.hidden and token.mouseHeld then self.wanted=true;return true end
        if not token.mouseHeld then self:Release();return false end
        -- Re-admit visual data on a legitimate event. The mouse lease is
        -- the same previously admitted lease; only ordinary alpha changes.
        self.wanted=true;self.writing=true
        local ok=concealVisual(self,token)
        self.writing=false
        if not ok then self.refused=true;self:Release();self.refusalReason="stock-alpha-lease-refused";return false end
        self.reason="normal-bars-concealed-session";return true
    end
    -- Never acquire a native mouse lease during or immediately before
    -- lockdown. Until OOC admission succeeds, stock alone remains visible.
    if locked or not unlocked() then self.reason="stock-no-unlocked-lease";return false end
    local why;token,why=capture(unit,stance)
    if not token then self.refused=true;self.refusalReason=why;self.reason=why or "stock-mouse-or-geometry-unadmitted";return false end
    if not setupCleanup(self) then self.refused=true;self.refusalReason="stock-cleanup-unavailable";self.reason=self.refusalReason;return false end
    token.visualRestored=true;self.wanted=true;self.writing=true;self.token=token
    local ok=true
    for _,row in ipairs(token.mouse) do
        if not self.wanted or self.pending then ok=false;break end
        row.touched=true;if not write(row.frame,"EnableMouse",false) then ok=false;break end
    end
    if ok and self.wanted and not self.pending then token.mouseHeld=true;ok=concealVisual(self,token) else ok=false end
    self.writing=false
    if not ok or not self.wanted or self.pending then
        self.refused=true;self:Release();self.refusalReason="stock-lease-refused-restored";return false
    end
    self.reason="normal-bars-concealed-session";return true
end
function Crossbar:GetAudit()
    local token=self.token
    return {reason=self.reason,leased=token~=nil and token.hidden==true and token.mouseHeld==true and not self.pending,
        refused=self.refused,pending=self.pending==true,mouseLease=token~=nil and token.mouseHeld==true,
        visualRestored=self:VisualRestored(),stanceCovered=token~=nil and token.stanceBar~=nil and token.hidden==true,
        shoulderReason=self.shoulderReason,shoulderLeased=self.shoulderTokens~=nil and self.shoulderWanted==true,
        modifierReason=self.modifierReason,modifierLeased=self.modifierTokens~=nil and self.modifierWanted==true}
end
end
-- End P0657 normal crossbar presentation owner.

-- Begin P0640 live controller HUD adapter.
-- Explicit session-only live comparison. Native action bars, special modes,
-- class flyouts, targeting, binding groups and secure execution remain intact.
do
local HUD={reason="not-attempted",refreshes=0,failures=0,compare=true}
Logres.ControllerHUDLive=HUD
local NATIVE_EVENT="ACTIVE_ACTION_BAR_UPDATED_EVENT"
local LAYERS={{key="primary",anchor="TopCenteredAnchor",first=1,count=4},
    {key="secondary",anchor="LeftCenteredAnchor",first=9,count=8},
    {key="bar4",anchor="RightCenteredAnchor",first=17,count=8},
    {key="utility",anchor="BottomCenteredAnchor",first=25,count=8}}
local ACTION_KEYS={"PADDLEFT","PADDUP","PADDRIGHT","PADDDOWN","PAD3","PAD4","PAD2","PAD1"}
local CORE={"Use","Inspect","Back","Jump"}
-- Only source-established core commands. Page remains native-owned until its
-- actual contextual chord can be represented; do not invent a key for it.
local UTILITIES={{"GAMEPADLEFTTARGETMODIFIER","L target"},{"GAMEPADRIGHTTARGETMODIFIER","R target"},
    {"OPENRADIAL","Radial"},{"TOGGLEPINGSYSTEM","Ping"},{"TOGGLEUIFOCUS","Focus"}}
local PET_INDEX={PET_ACTION_ATTACK=1,PET_ACTION_FOLLOW=2,PET_ACTION_MOVE_TO=3,
    PET_MODE_PASSIVE=4,PET_MODE_DEFENSIVEASSIST=5,PET_MODE_ASSIST=6}
local EVENTS={"ACTIONBAR_SLOT_CHANGED","ACTIONBAR_UPDATE_COOLDOWN","ACTIONBAR_UPDATE_USABLE","ACTIONBAR_UPDATE_STATE",
    "ACTION_RANGE_CHECK_UPDATE","PLAYER_TARGET_CHANGED","UNIT_PET","PET_BAR_UPDATE","PET_BAR_UPDATE_COOLDOWN",
    "PET_BAR_UPDATE_USABLE","PET_UI_UPDATE","GAME_PAD_CONNECTED",
    "UPDATE_BINDINGS","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","INPUT_DEVICE_INTERFACE_TRANSITION",
    "DISPLAY_SIZE_CHANGED","UI_SCALE_CHANGED","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT","GAME_PAD_DISCONNECTED",
    "UPDATE_OVERRIDE_ACTIONBAR","UPDATE_VEHICLE_ACTIONBAR","UPDATE_POSSESS_BAR","UPDATE_BONUS_ACTIONBAR",
    "UPDATE_SHAPESHIFT_FORM","UPDATE_EXTRA_ACTIONBAR","ADDON_ACTION_BLOCKED","ADDON_ACTION_FORBIDDEN"}
local MODALS={"Gamepad.ShowMainMenu","Gamepad.HideMainMenu","UIParentPanelManager.ShowUIPanel",
    "UIParentPanelManager.HideUIPanel","UIParentPanelManager.ForcePanelHide","ContainerFrame.OpenBag",
    "ContainerFrame.CloseBag","MenuProxy.OnShow","MenuProxy.OnClose","WorldMapOnShow","WorldMapOnHide"}
local function read(fn,...) return controllerRead(fn,...) end
local function field(o,k) return paletteField(o,k) end
local function call(o,k,...) return read(field(o,k),o,...) end
local function api(o,k,...) return read(field(o,k),...) end
local function bool(v) if controllerOrdinary(v) and type(v)=="boolean" then return v end end
local function integer(v,lo,hi)
    return controllerOrdinary(v) and type(v)=="number" and v>=lo and v<=hi and v==math.floor(v)
end
local function texture(v)
    if not controllerOrdinary(v) then return nil end
    if integer(v,1,2147483647) or (type(v)=="string" and #v>0 and #v<=256) then return v end
end
local function nativeBuild()
    if not controllerOrdinary(GetBuildInfo) or type(GetBuildInfo)~="function" then return false end
    local ok,_,build,_,interface=pcall(GetBuildInfo)
    return ok and controllerOrdinary(build) and controllerOrdinary(interface) and (build=="71427" or build=="71542") and interface==16001
end
local function bindingKeys(command)
    if not controllerOrdinary(GetBindingKey) or type(GetBindingKey)~="function" then return nil end
    local ok,a,b,c,d,extra=pcall(GetBindingKey,command)
    if not ok or not controllerOrdinary(extra) or extra~=nil then return nil end
    local out={}
    local function add(v)
        if not controllerOrdinary(v) then return false end
        if v==nil then return true end
        if type(v)~="string" or #v>64 then return false end
        if v:match("^PAD[%w]+$") then out[v]=true end
        return true
    end
    if not add(a) or not add(b) or not add(c) or not add(d) then return nil end
    return out
end
local function commandKey(command)
    local keys=bindingKeys(command)
    if not keys then return nil end
    local first
    for k in pairs(keys) do if not first or k<first then first=k end end
    return first
end
-- Exact-build device atlas utility: the native icon set tracks Shapes,
-- Letters, Reverse and Generic. No keyboard-letter fallback on live tiles.
local function glyphFor(key)
    if type(key)~="string" then return nil end
    local atlas=api(InputIconTextureSetUtility,"GetNormalActiveInputIconButtonTexture",key)
    if type(atlas)=="string" and #atlas<=128 and atlas:match("^gamepad%-%w[%w%-_]*$") then return atlas end
end
local function expectedBindings()
    -- Capture ordinary physical bindings OOC only. No combat binding
    -- queries or assumption that a remapped layout matches the preview.
    if read(InCombatLockdown)~=false then return nil end
    for i,key in ipairs(ACTION_KEYS) do
        local keys=bindingKeys("GAMEPADACTIONBUTTON"..i)
        if not keys or not keys[key] then return nil end
    end
    for _,entry in ipairs({{"GAMEPADLEFTMOD","PADLTRIGGER"},{"GAMEPADRIGHTMOD","PADRTRIGGER"}}) do
        local keys=bindingKeys(entry[1]);if not keys or not keys[entry[2]] then return nil end
    end
    local rows={}
    for i,entry in ipairs(UTILITIES) do
        local k=commandKey(entry[1]);if k then rows[i]={label=entry[2],physicalKey=k} end
    end
    return rows
end
local function sampleSlot(page,slot,index,stanceID)
    local id=stanceID or api(GamepadActionBarBindingUtil,"GetGamepadStorageSlotIndexFromPageAndPageUnitSlotID",page,slot)
    if not integer(id,1,4096) or api(C_GamepadUI,"IsValidGamepadActionStorageSlotIndex",id)~=true then return nil,"slot-unverified" end
    local present=bool(api(C_ActionBar,"HasAction",id))
    if present==nil then return nil,"slot-presence-unverified" end
    local row={slot=id,present=present}
    if not present then return row end
    row.texture=texture(api(C_ActionBar,"GetActionTexture",id))
    if not row.texture then return nil,"slot-texture-unverified" end
    local fn=field(C_ActionBar,"IsUsableAction")
    if type(fn)~="function" then return nil,"slot-usability-api-unavailable" end
    local ok,usable,lacking=pcall(fn,id)
    usable=ok and bool(usable);lacking=ok and bool(lacking)
    if not ok or usable==nil or lacking==nil then return nil,"slot-usability-unverified" end
    local inRange=api(C_ActionBar,"IsActionInRange",id)
    if inRange==false then row.color={.95,.28,.24}
    elseif usable==false then row.color=lacking and {.38,.54,.90} or {.48,.46,.43} end
    row.active=api(C_ActionBar,"IsCurrentAction",id)==true
    -- Count is restricted in some combat contexts. Only ordinary strings
    -- are copied; absent/secret is omitted, never formatted or inferred.
    local count=api(C_ActionBar,"GetActionDisplayCount",id)
    if type(count)=="string" and #count<=24 then row.count=count end
    -- Only a classified duration object is forwarded to the owned engine
    -- widget. Never inspect its fields or perform cooldown arithmetic.
    -- P0644: native cooldown remains authoritative during lockdown.
    -- No duration-object query/setter path in combat or unknown combat state.
    if read(InCombatLockdown)==false then
        local duration=api(C_ActionBar,"GetActionCooldownDuration",id)
        if type(duration)=="table" or type(duration)=="userdata" then row.duration=duration end
    elseif read(InCombatLockdown)==true then
        -- P0664: only admitted populated rows request the same direct opaque
        -- engine transfer as ActionButton.UpdateCooldown. No native hooks.
        row.combatCooldown=true
    end
    return row
end
-- Native command tokens are the six sectors in Camelot/PetClassFlyouts.xml.
-- Unlike the initial trial, accept ordinary resolved icon paths as well as
-- global texture tokens and distinguish no pet from unreadable pet data.
local PET_ICON_GLOBALS={"PET_ATTACK_TEXTURE","PET_FOLLOW_TEXTURE","PET_MOVE_TO_TEXTURE",
    "PET_PASSIVE_TEXTURE","PET_DEFENSIVEASSIST_TEXTURE","PET_ASSIST_TEXTURE"}
local function petTexture(icon,index)
    local resolved=texture(icon)
    if type(resolved)=="string" then
        local path=resolved
        resolved=texture(field(_G,path))
        if not resolved and path:lower():match("^interface[\\/]icons[\\/]") then resolved=path end
    end
    return resolved or texture(field(_G,PET_ICON_GLOBALS[index]))
end
local function petClass()
    local class=read(UnitClassBase,"player")
    if class=="HUNTER" or class=="WARLOCK" then return class end
    if controllerOrdinary(UnitClass) and type(UnitClass)=="function" then
        local ok,_,token=pcall(UnitClass,"player")
        if ok and controllerOrdinary(token) and (token=="HUNTER" or token=="WARLOCK") then return token end
    end
end
-- P0642: command identity is independent of the spell-ID field. A
-- restricted auxiliary field cannot discard an ordinary command token.
-- Localized names / exact icon tokens are visual-only evidence: they do
-- not prove that the native command flyout can execute the slot.
-- P0150/P0151 observed six numeric isToken values on Forever.
-- Exact 71427 native PetActionFlyout uses Lua truthiness, not == true.
-- Only ordinary boolean/numeric tokens can qualify the exact name map;
-- a numeric token alone is never route evidence.
local function petToken(token)
    return controllerOrdinary(token) and (token==true or type(token)=="number")
end
local function petCommandIndex(name,token,spell,icon)
    local nameKnown=controllerOrdinary(name)
    if nameKnown and type(name)=="string" then
        if PET_INDEX[name] then
            return PET_INDEX[name],petToken(token) and name or nil
        end
        if name=="PET_MODE_DEFENSIVE" and petToken(token) then return 5 end
    end
    -- A readable spell ID is not a command. Do not infer a command from
    -- its localized spell name or a shared spell texture.
    local spellKnown=controllerOrdinary(spell)
    if spellKnown and spell~=nil and spell~=0 then return nil end
    if nameKnown and type(name)=="string" and spellKnown then
        local index
        for canonical,i in pairs(PET_INDEX) do
            local label=field(_G,canonical)
            if type(label)=="string" and name==label then
                if index and index~=i then return nil end
                index=i
            end
        end
        if index then return index end
    end
    -- The native token flag + literal native texture token is independent
    -- presentation evidence even when the name/spell field is restricted.
    -- Do not match arbitrary icon paths or spell texture IDs to commands.
    if petToken(token) and controllerOrdinary(icon) and type(icon)=="string" then
        for i,key in ipairs(PET_ICON_GLOBALS) do if icon==key then return i end end
    end
end
-- Fixed codes only. T/N/F/E/R/X token; C/M/O/E/R/X name (C mapped,
-- M canonical but map absent); I/E/R/X icon; P/Z/E/R/X spell.
-- This distinguishes the remaining U without logging native strings/IDs.
local function petSlotEvidence(name,icon,token,spell,nativeCommands)
    local t,n,i,p="X","X","X","X"
    if not controllerOrdinary(token) then t="R"
    elseif token==true then t="T" elseif type(token)=="number" then t="N"
    elseif token==false then t="F" elseif token==nil then t="E" end
    if not controllerOrdinary(name) then n="R"
    elseif type(name)=="string" and #name>0 then
        if PET_INDEX[name] then n=field(nativeCommands,name) and "C" or "M" else n="O" end
    elseif name==nil or name=="" then n="E" end
    if not controllerOrdinary(icon) then i="R"
    elseif texture(icon) then i="I" elseif icon==nil or icon=="" then i="E" end
    if not controllerOrdinary(spell) then p="R"
    elseif integer(spell,1,2147483647) then p="P"
    elseif spell==0 then p="Z" elseif spell==nil then p="E" end
    return t..n..i..p
end
local function petModel(unit)
    if read(PetHasActionBar)~=true then return nil,0,false,"pet-bar-unavailable","-" end
    local class=petClass()
    local n=read(function() return NUM_PET_ACTION_SLOTS end)
    if not integer(n,1,16) or not controllerOrdinary(GetPetActionInfo) or type(GetPetActionInfo)~="function" then return nil,0,false,"pet-source-unavailable","-" end
    local rows,count,covered,states,evidence={},0,true,{},{}
    -- Class capability determines native execution coverage, not whether
    -- independently readable pet commands may be presented.
    local left,right=field(unit,"LeftClassAction"),field(unit,"RightClassAction")
    local nativeCommands=field(field(_G,"GamepadPetActionFlyout"),"buttonFromAction")
    local nativeSpells=field(_G,"GamepadPetSpellFlyout")
    local owners=class~=nil and type(field(left,"HasAvailablePetActions"))=="function" and type(field(right,"PET_BAR_UPDATE"))=="function"
        and nativeCommands~=nil and nativeSpells~=nil
    covered=owners
    for slot=1,n do
        local ok,name,icon,token,active,_,_,spell=pcall(GetPetActionInfo,slot)
        if not ok then covered=false;states[slot]="F";evidence[slot]="XXXX"
        else
            evidence[slot]=petSlotEvidence(name,icon,token,spell,nativeCommands)
            local i,canonical=petCommandIndex(name,token,spell,icon)
            if i then
                local resolved=petTexture(icon,i)
                if rows[i] or not resolved then covered=false;states[slot]="D"
                else
                    rows[i]={texture=resolved,active=bool(active)==true,petSlot=slot};count=count+1
                    if owners and canonical and field(nativeCommands,canonical) then states[slot]="C"
                    else covered=false;states[slot]="P" end
                end
            elseif not controllerOrdinary(name) or not controllerOrdinary(icon) or not controllerOrdinary(spell) then
                covered=false;states[slot]="R"
            elseif name~=nil or icon~=nil or spell~=nil then
                -- Native spell flyout uses an ordinary positive spell ID.
                -- Unknown commands are not assigned guessed radial sectors.
                if owners and integer(spell,1,2147483647) then states[slot]="S"
                else covered=false;states[slot]="U" end
            else states[slot]="E" end
        end
    end
    local reason=count==0 and "pet-no-readable-commands" or (covered and "pet-native-coverage" or "pet-partial-coverage")
    -- Fixed classification codes only, never raw or restricted payloads.
    return count>0 and rows or nil,count,covered and count>0,reason,table.concat(states),owners,table.concat(evidence)
end
-- Forever 71427 StanceBar.lua: native bonus storage can replace any
-- configured nonreserved group. Map only the exact documented enum.
local function stanceSource(unit,page)
    local bonus=bool(api(C_ActionBar,"HasBonusActionBar"))
    if bonus==nil then return nil,"stance-bonus-unverified" end
    if not bonus then return false,"stance-inactive" end
    local raw=read(GetCVar,"GamepadStanceBarOverride")
    local value=type(raw)=="string" and tonumber(raw) or raw
    local e=field(Enum,"GamepadStanceBarOverride")
    if not integer(value,1,12) or not e then return nil,"stance-mapping-unverified" end
    if value==field(e,"None") then return false,"stance-not-mapped" end
    local nativeNames={"Top","Left","Right","Bottom"}
    local selected,selectedPage
    for p=1,3 do
        for i,spec in ipairs(LAYERS) do
            if not (p==1 and i==1) and value==field(e,"Page"..p..nativeNames[i].."Bar") then
                if selected then return nil,"stance-mapping-ambiguous" end
                selected=spec;selectedPage=p
            end
        end
    end
    if not selected then return nil,"stance-mapping-unverified" end
    if selectedPage~=page then return false,"stance-other-page" end
    local bar=field(field(unit,"actionBars"),"stanceBar")
    local first=api(C_GamepadUI,"GetFirstGamepadActionBarStorageSlotIndexForActiveStance")
    if not bar or not integer(first,1,4089) then return nil,"stance-storage-or-owner-unverified" end
    return {bar=bar,anchor=selected.anchor,key=selected.key,first=first},"stance-mapped"
end
function HUD:Source()
    if not nativeBuild() or Logres:GetPreference("immersionEnabled")~=true
        or Logres.controllerKeyboardYielded~=true or api(InputUtil,"IsGamepadUIEnabled")~=true then return nil,"native-interface-unavailable" end
    local context=field(field(Enum,"BindingContext"),"GamepadModeInGameCore")
    if not integer(context,0,1024) or api(C_KeyBindings,"IsBindingContextActive",context)~=true then return nil,"native-core-inactive" end
    local manager=field(GamepadMode,"FrameControlsManager")
    local focus=Logres.ControllerPanelFocus
    local ownedPanel=focus and read(focus.PresentationOwned,focus)==true
    -- A qualified Logres panel is not a stock interaction surface. Retain
    -- the existing normal renderer (no new input route) while its actual
    -- binding owner is coherent. Other native modal/refusal stays stock.
    if read(IsAnyBagOpen)~=false or self.radial
        or ((call(manager,"GetShownFrameCount")~=0 or self.modalOpen) and not ownedPanel) then return nil,"native-modal" end
    -- P0669: a directly requested prepared combat chart is a view, not a
    -- controller input owner. Keep P0668's identical gameplay presentation
    -- only for that explicit owned visibility intent. All native modal and
    -- panel focus gates remain authoritative, including pending Back release.
    local chartBack=Logres.ControllerChartBack
    local directView=Logres.ControllerDirectCombatChartView==true and read(InCombatLockdown)==true
        and not (chartBack and (chartBack.lease or chartBack.pending))
        and not (Logres.ControllerPanelFocus and Logres.ControllerPanelFocus.pending)
    if not ownedPanel and ((Logres.MinimapLiveActive==true and not directView)
        or (Logres.ControllerPanelFocus and Logres.ControllerPanelFocus.token)) then return nil,"logres-panel-focus" end
    for _,name in ipairs({"IsPossessBarVisible","HasVehicleActionBar","HasOverrideActionBar","HasTempShapeshiftActionBar","HasExtraActionBar"}) do
        if api(C_ActionBar,name)~=false then return nil,"native-special-action" end
    end
    local root=field(_G,"GamepadMainActionBarFrame")
    local unit=field(root,"PageUnit")
    if not unit or (self.unit and self.unit~=unit) then return nil,"page-owner-unavailable" end
    local page=call(unit,"GetCurrentPage")
    local active=call(unit,"GetActiveBar")
    if not integer(page,1,3) or active==nil then return nil,"native-special-or-unknown-page" end
    local stance,stanceReason=stanceSource(unit,page)
    self.stanceReason=stanceReason
    if stance==nil then return nil,stanceReason end
    local layer
    for _,spec in ipairs(LAYERS) do
        local bar=field(field(unit,spec.anchor),"Bar")
        if not bar then return nil,"native-layer-unavailable" end
        if active==bar then layer=spec.key end
    end
    if stance and active==stance.bar then layer=stance.key end
    -- P0659: these two exact static override bars preserve the normal
    -- page; their native targeting controls remain visible and operative.
    -- Do not claim an ability layer is active while either is selected.
    if not layer then
        local friendly,hostile=field(unit,"FriendlyTargetingActionBar"),field(unit,"HostileTargetingActionBar")
        if friendly and active==friendly then layer="targeting-friendly"
        elseif hostile and active==hostile then layer="targeting-hostile"
        else return nil,"native-targeting-or-override-layer" end
    end
    if not self.bindings then self.bindings=expectedBindings() end
    if not self.bindings then return nil,"native-binding-layout-unverified" end
    return {unit=unit,page=page,layer=layer,ownedPanel=ownedPanel==true,stance=stance or nil}
end
function HUD:Model(source)
    local model,slots,populated={},0,0
    local glyphs={};for i,key in ipairs(ACTION_KEYS) do glyphs[i]=glyphFor(key) end
    for _,spec in ipairs(LAYERS) do
        local rows={};model[spec.key]=rows
        local stance=source.stance and source.stance.key==spec.key and source.stance
        local count=stance and 8 or spec.count
        for i=1,count do
            local row,reason=sampleSlot(source.page,spec.first+i-1,i,stance and (stance.first+i-1) or nil)
            if not row then return nil,reason end
            row.glyph=glyphs[i];rows[i]=row;slots=slots+1;if row.present then populated=populated+1 end
        end
        if spec.key=="primary" and not stance then
            for i,label in ipairs(CORE) do rows[4+i]={label=label,glyph=glyphs[4+i]} end
        end
    end
    local utility={};model.bar5=utility
    for i,row in pairs(self.bindings) do utility[i]={label=row.label,glyph=glyphFor(row.physicalKey)} end
    -- Native page cycling uses a contextual chord; display the verified
    -- page number, not an invented binding. Actual chord remains stock.
    utility[6]={label="Page "..source.page}
    local pet,petCount,petCovered,petReason,petSlots,petOwners,petEvidence=petModel(source.unit);model.pet=pet
    return model,nil,slots,populated,petCount,petCovered,petReason,petSlots,petOwners,petEvidence
end
-- Only release the existing owned keyboard pet presentation when the
-- normal native controller class actions cover every populated pet slot.
function HUD:PetYield(wanted)
    local ok,probe=pcall(Logres.GetModule,Logres,"PetActionExecutionProbe")
    if not ok or not probe or type(probe.RequestControllerPresentation)~="function" then self.petYieldReason="pet-probe-unavailable";return end
    -- P0661: the native-only pet lease has already restored the native
    -- stock fallback. Transient action model/core/geometry refusal must
    -- not resurrect the keyboard grid just before combat lockdown.
    if not wanted and self.armed and probe.controllerPetYielded==true
        and Logres.ControllerCrossbar and Logres.ControllerCrossbar.preferNativePet==true
        and Logres.controllerKeyboardYielded==true and Logres:GetPreference("immersionEnabled")==true then
        self.petYieldReason="native-pet-lease-retained";self.petYielded=true;return
    end
    local good,result,reason=pcall(probe.RequestControllerPresentation,probe,wanted)
    self.petYieldReason=good and reason or "pet-yield-refused"
    self.petYielded=probe.controllerPetYielded==true
end
-- P0655: partial native coverage retains every existing secure pet
-- button, repacked as one radial. Only the inert pet comparison yields.
-- P0656: align the established shared ally lane to the actual admitted
-- pet plan; never touch individual pet/party rows or secure attributes.
function HUD:AlignAllies(plan)
    if not Logres.Layout or type(Logres.Layout.SetControllerAlliesTop)~="function" then return end
    local top
    for _,g in ipairs(plan or {}) do if g.key=="pet" then top=g.y-g.h/2 end end
    local ok,_,reason=pcall(Logres.Layout.SetControllerAlliesTop,top)
    self.allyAlignmentReason=ok and reason or "allies-placement-refused"
end
function HUD:ReleasePetRadial()
    local ok,probe=pcall(Logres.GetModule,Logres,"PetActionExecutionProbe")
    if ok and probe and type(probe.RequestControllerRadial)=="function" then
        local good,_,why=pcall(probe.RequestControllerRadial,probe,nil)
        self.petRadialReason=good and why or "pet-radial-release-refused"
        self.petRadialActive=probe.controllerPetRadialActive==true
    end
    self.petRadialSignature=nil;self.petRadialRefusedSignature=nil
end
function HUD:ReconcilePetRadial(model,covered,locked,reflow)
    local ok,probe=pcall(Logres.GetModule,Logres,"PetActionExecutionProbe")
    if not ok or not probe or type(probe.RequestControllerRadial)~="function" then return end
    self.petRadialActive=probe.controllerPetRadialActive==true
    -- Keep the admitted ten-slot geometry through combat, even if a pet
    -- changes. The secure buttons still address their original slots.
    if not locked and (self.petRadialActive or (model.pet and not covered)) then
        local slots,signature={},{}
        for i=1,6 do
            local slot=model.pet and model.pet[i] and model.pet[i].petSlot
            slots[i]=slot;signature[i]=slot or 0
        end
        local ratio=probe:ControllerRadialScale()
        local key=ratio and table.concat(signature,",")..":"..ratio
        if reflow then self.petRadialRefusedSignature=nil end
        if ratio and key~=self.petRadialRefusedSignature and (reflow or not self.petRadialActive or key~=self.petRadialSignature) then
            local plan,why=Logres.ControllerHUDVisual.Plan(ratio)
            local petPlan
            for _,g in ipairs(plan or {}) do if g.key=="pet" then petPlan=g end end
            if petPlan then
                self:PetYield(false)
                if not self.armed then return end
                local good,result,reason=pcall(probe.RequestControllerRadial,probe,petPlan,slots)
                self.petRadialReason=good and reason or "pet-radial-refused"
                self.petRadialActive=probe.controllerPetRadialActive==true
                if good and result and self.armed and self.petRadialActive then
                    Logres.ControllerHUDVisual.ApplyPlan(self.view,plan,Logres.Theme.action)
                    self:AlignAllies(plan)
                    self.petRadialSignature=key
                else
                    if self.armed and self.petRadialActive then self:ReleasePetRadial() end
                    self.petRadialRefusedSignature=key
                end
            else
                self.petRadialReason=why or "pet-radial-plan-refused"
                if self.petRadialActive then self:ReleasePetRadial() end
                self.petRadialRefusedSignature=key
            end
        elseif not ratio and reflow and self.petRadialActive then self:ReleasePetRadial()
        end
    end
    if self.petRadialActive then model.pet=nil end
end
-- P0658: owner-approved native class flyouts supersede the duplicate
-- Logres pet radial. The existing stock-first lease restores the legacy
-- pet bar before hiding any secure Logres buttons, including uncovered
-- slots. Keep the already-approved shared ally placement geometry.
function HUD:PrepareNativePet(model,owners,locked,reflow)
    local policy=Logres.ControllerCrossbar
    if not policy or policy.preferNativePet~=true or owners~=true then self.nativePetAligned=nil;return false end
    local ok,probe=pcall(Logres.GetModule,Logres,"PetActionExecutionProbe")
    if ok and probe then
        self.petRadialActive=probe.controllerPetRadialActive==true
        if self.petRadialActive and not locked then self:ReleasePetRadial() end
        if not locked and (not self.nativePetAligned or reflow) and type(probe.ControllerRadialScale)=="function" then
            local good,ratio=pcall(probe.ControllerRadialScale,probe)
            if good and ratio then
                local nativePlan=Logres.ControllerHUDVisual.Plan(ratio)
                if nativePlan then
                    Logres.ControllerHUDVisual.ApplyPlan(self.view,nativePlan,Logres.Theme.action)
                    self:AlignAllies(nativePlan)
                    self.nativePetAligned=true
                end
            end
        end
    end
    model.pet=nil
    return true
end
-- P0644: withdraw the P0643 native pressed-style observer after the
-- reported combat blocked-action failure. No new native hooks or input
-- interception. Keep owned feedback art dormant until independently qualified.
function HUD:ClearPresses()
    if self.view then pcall(Logres.ControllerHUDVisual.ClearPressed,self.view) end
end
local function blockedIdentifier(value)
    if controllerOrdinary(value) and type(value)=="string" and #value<=128
        and value:match("^[%w_%.:%-]+$") then return value end
    return "unavailable"
end
function HUD:Hide(reason)
    if Logres.ControllerCrossbar then
        local stock=Logres.ControllerCrossbar
        local transient=reason=="combat-state-unverified" or reason=="native-core-inactive"
            or reason=="native-layer-unavailable" or (type(reason)=="string" and reason:match("^slot%-")~=nil)
        local locked=read(InCombatLockdown)
        local mayResume=self.armed and reason~="native-interface-unavailable" and reason~="page-owner-unavailable"
        if mayResume and (locked~=false or transient) then stock:Suspend() else stock:Release() end
        -- Do not withdraw the last usable visual surface on a failed
        -- actual alpha restore. Controller execution still stays native.
        if not stock:VisualRestored() and self.shown then
            if self.view then self.view.paintAbort=true end
            self.reason="stock-visual-restore-refused";self.normalPresentationOwner="logres-last-known"
            return
        end
    end
    self:FinishHidden(reason)
end
function HUD:FinishHidden(reason)
    self.normalPresentationOwner="native"
    self:ClearPresses()
    if self.view then self.view.paintAbort=true;self.view:Hide() end
    self.shown=false;self.reason=reason;self.page=nil;self.layer=nil
    self.slots=0;self.populated=0;self.petCommands=0;self.glyphRequests=0;self.stanceLayer="none"
end
function HUD:Stop(reason)
    -- Developer preview/explicit stop remains a real opt-out for this
    -- session. Actual errors remain latched. Real mode/world/immersion
    -- transitions permit exactly one new admitted automatic start.
    if reason=="user-stopped" or reason=="preview-opened" then self.autoSuppressed=true end
    if reason=="PLAYER_ENTERING_WORLD" or reason=="INPUT_DEVICE_INTERFACE_TRANSITION"
        or reason=="GAME_PAD_DISCONNECTED" or reason=="immersion-off" or reason=="action-context-disabled" then
        self.autoAttempted=false
    end
    self.stopAuditStage="hide"
    self.armed=false;self:Hide(reason or "stopped");self.modalOpen=nil;self.radial=nil;self.bindings=nil
    self.stopAuditStage="pet-release"
    if Logres.ControllerCrossbar then
        Logres.ControllerCrossbar:ReleaseShoulders()
        Logres.ControllerCrossbar:ReleaseModifierPrompts()
    end
    self.nativePetPreferred=false;self.nativePetAligned=nil
    self:AlignAllies(nil)
    self:ReleasePetRadial()
    self:PetYield(false)
    self.stopAuditStage="event-unregister"
    if self.events then self.events:UnregisterAllEvents() end
    self.stopAuditStage="callback-unregister"
    local unit,registry=self.unit,self.registry;self.unit=nil;self.registry=nil
    if unit then pcall(unit.UnregisterCallback,unit,NATIVE_EVENT,self) end
    if registry then for _,event in ipairs(MODALS) do pcall(registry.UnregisterCallback,registry,event,self) end end
    self.stopAuditStage="preference-unsubscribe"
    local unsubscribe=self.unsubscribe;self.unsubscribe=nil;if unsubscribe then pcall(unsubscribe) end
    self.stopAuditStage=nil
end
function HUD:Refresh(reason)
    if not self.armed or self.refreshing then return end
    -- P0650: P0649 removed the observed protected pet-row Show path.
    -- Requalify only the explicitly armed, noninteractive comparison in
    -- combat. Unknown state fails open; no new native execution ownership.
    local locked=read(InCombatLockdown)
    -- PLAYER_REGEN_DISABLED is delivered before actual lockdown on this
    -- API. A healthy existing presentation must not be torn down on that
    -- early edge (nor acquire native ownership while combat is imminent).
    if reason=="PLAYER_REGEN_DISABLED" and locked==false then
        self.earlyCombatRetained=(self.earlyCombatRetained or 0)+1;return
    end
    if locked~=true and locked~=false then
        self:PetYield(false);self:Hide("combat-state-unverified");return
    end
    -- Preserve the prepared geometry during ordinary combat. A real layout
    -- invalidation must wait for the existing unlocked refresh, not reflow.
    if locked and self.geometryDirty then self:PetYield(false);self:Hide("layout-combat-deferred");return end
    self.refreshing=true;self.refreshStage="source"
    local ok,result=pcall(function()
        local source,refused=self:Source();if not self.armed then return true end
        if not source then
            if refused~="native-modal" and refused~="logres-panel-focus" and not self.nativePetPreferred then self:PetYield(false) end
            self:Hide(refused);return true
        end
        local petReflow=self.geometryDirty
        if self.geometryDirty then
            self.refreshStage="geometry"
            if read(InCombatLockdown)~=false then self:PetYield(false);self:Hide("layout-combat-deferred");return true end
            local plan,why=Logres.ControllerHUDVisual.Plan();if not plan then self:PetYield(false);self:Hide(why);return true end
            Logres.ControllerHUDVisual.ApplyPlan(self.view,plan,Logres.Theme.action);self.geometryDirty=false
            self:AlignAllies(plan)
        end
        self.refreshStage="model"
        local model,why,slots,populated,pet,petCovered,petReason,petSlots,petOwners,petEvidence= self:Model(source)
        if not self.armed then return true end
        if not model then self:PetYield(false);self:Hide(why);return true end
        local nativePetPreferred=self:PrepareNativePet(model,petOwners,locked,petReflow)
        self.nativePetPreferred=nativePetPreferred
        if not nativePetPreferred then self:ReconcilePetRadial(model,petCovered,locked,petReflow) end
        if not self.armed then return true end
        if self.page~=source.page or self.layer~=source.layer then self:ClearPresses() end
        self.refreshStage="paint";self.view.paintAbort=false
        self.glyphRequests=Logres.ControllerHUDVisual.Paint(self.view,model) or 0
        if not self.armed then return true end -- blocked event may have cancelled during a setter
        self.refreshStage="highlight"
        Logres.ControllerHUDVisual.Highlight(self.view,source.layer)
        local combat=read(InCombatLockdown)
        if combat==nil then self:PetYield(false);self:Hide("combat-state-unverified");return true end
        if reason=="PLAYER_REGEN_DISABLED" then combat=true elseif reason=="PLAYER_REGEN_ENABLED" then combat=false end
        for _,recipe in ipairs(Logres.ControllerHUDVisual.Recipes) do
            local selected=source.layer==recipe.key and source.layer~="primary"
            local targeting=source.layer=="targeting-friendly" or source.layer=="targeting-hostile"
            self.view.groups[recipe.key]:SetAlpha((self.compare or combat or targeting) and (selected and 1 or recipe.alpha) or (selected and 1 or 0))
        end
        if not self.armed then return true end
        self.view:Show();if not self.armed then self.view:Hide();return true end
        self.shown=true;self.reason=source.ownedPanel and "logres-owned-panel" or "live-comparison";self.page=source.page;self.layer=source.layer
        self.slots=slots;self.populated=populated;self.petCommands=pet;self.refreshes=self.refreshes+1
        self.stanceLayer=source.stance and source.stance.key or "none"
        self.petReason=petReason;self.petSlotClasses=petSlots;self.petNativeOwners=petOwners==true;self.petSlotEvidence=petEvidence
        self.refreshStage="pet-handoff"
        -- P0651: resume the existing stock-first handoff only after full
        -- ordinary route coverage, visible model and positively OOC.
        -- During combat retain a previously admitted lease; a refusal can
        -- request its existing deferred release, never acquire a new one.
        if nativePetPreferred then
            -- Explicit native-only presentation choice, not a claim that
            -- every occupied slot has a native controller flyout route.
            -- Existing lease restores stock legacy action bar first.
            if not locked and combat==false and read(InCombatLockdown)==false and not self.petRadialActive then self:PetYield(true) end
        else
            if not locked and combat==false and read(InCombatLockdown)==false then
                if self.petRadialActive then self:PetYield(false) else self:PetYield(petCovered==true) end
            elseif not petCovered then self:PetYield(false) end
        end
        -- The exact same owned normal presentation remains the default
        -- in combat once admitted. Actual source refusal restores stock;
        -- mere combat is not a reason to switch visual owners.
        if Logres.ControllerCrossbar then
            self.refreshStage="stock-presentation"
            local stock=Logres.ControllerCrossbar
            local expectedSlots=source.stance and source.stance.key=="primary" and 32 or 28
            local admitted=stock:Reconcile(source.unit,self.armed
                and self.compare==true and slots==expectedSlots and self.glyphRequests>=32,nativeBuild,source.stance)
            if not self.armed then return true end
            if self.armed and not locked and combat==false then
                if admitted then
                    stock:ReconcileShoulders(source.unit,nativeBuild)
                    if self.armed then stock:ReconcileModifierPrompts(source.unit,nativeBuild) end
                else
                    stock:ReleaseShoulders();stock:ReleaseModifierPrompts()
                end
            end
            local replicate=admitted==true or not stock:VisualRestored()
            self.normalPresentationOwner=admitted==true and "logres" or (replicate and "logres-restore-refused" or "native")
            for _,key in ipairs({"primary","secondary","bar4","utility"}) do
                self.view.groups[key]:SetShown(replicate and model[key]~=nil)
            end
        end
        return true
    end)
    self.refreshing=false;self.refreshStage=nil
    if self.armed and (not ok or result~=true) then self.blocked=true;self.failures=self.failures+1;self:Stop("live-render-refused") end
end
function HUD:Modal(event,frame)
    if not self.armed then return end
    local focus=Logres.ControllerPanelFocus
    if event=="UIParentPanelManager.ShowUIPanel" and focus and focus.token
        and controllerOrdinary(frame) and frame==focus.token.spec.nativeRoot
        and read(focus.PresentationOwned,focus)==true then
        self.modalOpen=true;self:Refresh("owned-panel-show");return
    end
    if event=="Gamepad.ShowMainMenu" then self.radial=true end
    if event=="Gamepad.HideMainMenu" then self.radial=false end
    if event=="Gamepad.ShowMainMenu" or event=="UIParentPanelManager.ShowUIPanel" or event=="ContainerFrame.OpenBag"
        or event=="MenuProxy.OnShow" or event=="WorldMapOnShow" then self.modalOpen=true;self:Hide("native-modal");return end
    -- Native close may precede core restoration. Re-admit only if the
    -- current context is already valid; otherwise wait for a real native
    -- active-bar/binding/action event. No deferred driver or retry.
    self.modalOpen=nil;self:Refresh("native-modal-return")
end
function HUD:OnEvent(event,...)
    if event=="PLAYER_LOGOUT" or event=="PLAYER_ENTERING_WORLD" or event=="GAME_PAD_DISCONNECTED"
        or event=="INPUT_DEVICE_INTERFACE_TRANSITION" or event=="ADDON_ACTION_BLOCKED" or event=="ADDON_ACTION_FORBIDDEN" then
        if event=="ADDON_ACTION_BLOCKED" or event=="ADDON_ACTION_FORBIDDEN" then
            self.blocked=true;self.failures=self.failures+1
            local addon,operation=...
            self.blockedAddon=blockedIdentifier(addon);self.blockedOperation=blockedIdentifier(operation)
            self.blockedStage=self.refreshStage or "outside-refresh"
            self.blockedWidget=self.view and self.view.paintOperation or "none"
        end
        self:Stop(event);return
    end
    if event=="UI_SCALE_CHANGED" or event=="DISPLAY_SIZE_CHANGED" then self.geometryDirty=true end
    if event=="UPDATE_BINDINGS" then self.bindings=nil;self:ClearPresses() end
    self:Refresh(event)
end
function HUD:ToggleFade()
    self.compare=not self.compare;self:Refresh("fade-policy")
    return self.compare and "comparison-visible" or "contextual-opacity"
end
function HUD:Toggle()
    if self.armed then self:Stop("user-stopped");return true,self.reason end
    self.autoSuppressed=false;self.autoAttempted=false
    return self:Start("user-start")
end
function HUD:StartAutomatic()
    if self.armed or self.blocked or self.autoSuppressed or self.autoAttempted then return false,"automatic-ineligible" end
    if read(InCombatLockdown)~=false or not Logres:NativeControllerActionsReady()
        or not Logres.ControllerHUDVisual then return false,"automatic-context-unavailable" end
    self.bindings=nil
    local source,why=self:Source()
    if not source then self.autoReason=why;return false,why end
    self.autoAttempted=true -- once per qualified session; no retry on actual setup failure
    local ok,result=self:Start("automatic-start")
    self.autoReason=ok and "automatic-started" or result
    return ok,result
end
function HUD:Start(startReason)
    if self.armed then return true,self.reason end
    if self.blocked or self.refreshing or read(InCombatLockdown)~=false or not Logres:NativeControllerActionsReady() then return false,"live-context-refused" end
    -- A manual request may prove native core is already ready while the
    -- stored keyboard lease still reflects the earlier login refusal.
    -- Run the same OOC ownership handoff, never bypass its positive proof.
    if Logres.controllerKeyboardYielded~=true then
        local ok,context=pcall(Logres.GetModule,Logres,"ActionContext")
        if ok and context and context:IsEnabled() then context:ReconcileControllerActions("hud-start-request",true) end
        if Logres.controllerKeyboardYielded~=true then self.reason="keyboard-owner-not-yielded";return false,self.reason end
    end
    self.bindings=nil
    local source,why=self:Source();if not source then self.reason=why;return false,why end
    local visual=Logres.ControllerHUDVisual
    local plan,reason=visual.Plan();if not plan then return false,reason end
    if Logres.ControllerCrossbar and not Logres.ControllerCrossbar:Begin() then return false,"stock-restore-pending" end
    local registry=EventRegistry
    if not registry or not field(source.unit,"RegisterCallback") or not field(source.unit,"UnregisterCallback")
        or not field(registry,"RegisterCallback") or not field(registry,"UnregisterCallback") then return false,"callback-api-unavailable" end
    local ok=pcall(function()
        if not self.view then
            local view=CreateFrame("Frame",nil,UIParent);self.view=view;view:Hide();view:SetAllPoints(UIParent)
            view:SetFrameStrata("MEDIUM");view:EnableMouse(false);view:EnableMouseWheel(false)
            visual.Build(view,Logres.Theme.action)
        end
        visual.ApplyPlan(self.view,plan,Logres.Theme.action);self.geometryDirty=false
        self:AlignAllies(plan)
        self.unit=source.unit;self.registry=registry;self.armed=true;self.compare=true
        self.pressReason="combat-failure-observer-withdrawn"
        if not self.events then
            self.events=CreateFrame("Frame");self.events:SetScript("OnEvent",function(_,event,...) self:OnEvent(event,...) end)
        end
        for _,event in ipairs(EVENTS) do
            local result=self.events:RegisterEvent(event)
            if not controllerOrdinary(result) or result==false then error("event-registration") end
        end
        local result=source.unit:RegisterCallback(NATIVE_EVENT,function() self:Refresh("native-layer-or-page") end,self)
        if not controllerOrdinary(result) or result==false then error("page-callback-registration") end
        for _,event in ipairs(MODALS) do
            local name=event
            local v=registry:RegisterCallback(event,function(_,frame) self:Modal(name,frame) end,self)
            if not controllerOrdinary(v) or v==false then error("modal-callback-registration") end
        end
        self.unsubscribe=Logres:SubscribePreferences(function(current)
            if current.immersionEnabled~=true then self:Stop("immersion-off") end
        end)
    end)
    if not ok then self.blocked=true;self.failures=self.failures+1;self:Stop("live-setup-refused");return false,self.reason end
    self:Refresh(startReason or "user-start")
    return self.armed==true,self.reason
end
function HUD:GetAudit()
    local ok,probe=pcall(Logres.GetModule,Logres,"PetActionExecutionProbe")
    local stock=Logres.ControllerCrossbar and Logres.ControllerCrossbar:GetAudit() or {}
    return {automaticAttempted=self.autoAttempted==true,automaticSuppressed=self.autoSuppressed==true,
        automaticReason=self.autoReason or "not-attempted",stanceLayer=self.stanceLayer or "none",stanceReason=self.stanceReason or "not-attempted",stanceCovered=stock.stanceCovered==true,
        normalPresentationOwner=self.normalPresentationOwner,earlyCombatRetained=self.earlyCombatRetained or 0,stockMouseLease=stock.mouseLease,stockVisualRestored=stock.visualRestored,stockCrossbarReason=stock.reason,stockCrossbarLeased=stock.leased,stockCrossbarPending=stock.pending,stockCrossbarRefused=stock.refused,shoulderReason=stock.shoulderReason,shoulderLeased=stock.shoulderLeased,modifierReason=stock.modifierReason,modifierLeased=stock.modifierLeased,nativePetPreferred=self.nativePetPreferred==true,armed=self.armed==true,shown=self.shown==true,compare=self.compare==true,page=self.page,
        layer=self.layer,slots=self.slots or 0,populated=self.populated or 0,petCommands=self.petCommands or 0,
        reason=self.reason,refreshes=self.refreshes,failures=self.failures,petReason=self.petReason,
        petYielded=ok and probe and probe.controllerPetYielded==true or false,petYieldReason=self.petYieldReason,glyphRequests=self.glyphRequests or 0,combatCooldownTransfers=self.view and self.view.combatCooldownTransfers or 0,
        petSlotClasses=self.petSlotClasses,petNativeOwners=self.petNativeOwners==true,petSlotEvidence=self.petSlotEvidence,
        petRadialActive=ok and probe and probe.controllerPetRadialActive==true or false,petRadialReason=self.petRadialReason,
        allyAlignmentReason=self.allyAlignmentReason,
        pressReason=self.pressReason,pressHooks=0,pressDowns=0,pressUps=0,
        blockedAddon=self.blockedAddon,blockedOperation=self.blockedOperation,
        blockedStage=self.blockedStage,blockedWidget=self.blockedWidget}
end
end
-- End P0640 live controller HUD adapter.

-- Begin P0648 independent blocked-action observer.
do
local Audit = {events=0, logresEvents=0, otherEvents=0, unknownEvents=0,
    blockedRegistered=false, forbiddenRegistered=false}
Logres.ControllerCombatAudit = Audit

-- Match the existing bounded incident serializer. Unknown, secret, or
-- unrepresentable payloads are classified without inspecting their value.
local function identifier(value)
    if not controllerOrdinary(value) then return "unavailable", "unclassified" end
    local kind = type(value)
    if kind ~= "string" then return "unavailable", kind end
    if #value > 72 or not value:match("^[%w _%-%./:]+$") then
        return "unavailable", "string-refused"
    end
    return value, "string"
end

function Audit:Observe(event, addon, operation)
    local source, sourceKind = identifier(addon)
    local name, operationKind = identifier(operation)
    local locked = controllerRead(InCombatLockdown)
    local lockdown = locked == true and "combat" or locked == false and "unlocked" or "unknown"
    local hud = Logres.ControllerHUDLive or {}
    self.events = self.events + 1
    local isLogres = sourceKind == "string" and source == Logres.NAME
    if isLogres then self.logresEvents = self.logresEvents + 1
    elseif sourceKind == "string" then self.otherEvents = self.otherEvents + 1
    else self.unknownEvents = self.unknownEvents + 1 end
    local stage = hud.stopAuditStage and ("hud-stop-" .. hud.stopAuditStage)
        or hud.refreshStage and ("hud-refresh-" .. hud.refreshStage)
        or Context.policyAuditStage and ("policy-" .. Context.policyAuditStage)
        or Context.controllerActionReconciling and "controller-reconcile"
        or "outside-observed-path"
    -- These are addon-owned state at delivery, not the origin of taint.
    local row = {event=event, addon=source, addonKind=sourceKind, operation=name,
        operationKind=operationKind, lockdown=lockdown, stage=stage,
        hudArmed=hud.armed==true, hudShown=hud.shown==true,
        hudReason=hud.reason or "not-attempted", hudRefreshes=hud.refreshes or 0,
        keyboardYielded=Logres.controllerKeyboardYielded==true,
        paletteLeased=Context.controllerPaletteLeased or 0,
        legendLeased=Context.controllerLegendToken~=nil,
        rootDrivers=Context.secureRootDriverCount or 0,
        combatEntries=Context.combatEnteredEvents or 0, combatExits=Context.combatLeftEvents or 0}
    self.last = row
    if isLogres then self.lastLogres = row end
    if type(Logres.TraceEvent) == "function" then
        pcall(Logres.TraceEvent, Logres, "protected-action", event,
            {source=source, reason=name, kind=operationKind, phase=stage,
             status=lockdown, shown=row.hudShown, applied=row.keyboardYielded})
    end
end

function Audit:GetAudit()
    local result = {events=self.events, logresEvents=self.logresEvents,
        otherEvents=self.otherEvents, unknownEvents=self.unknownEvents,
        blockedRegistered=self.blockedRegistered, forbiddenRegistered=self.forbiddenRegistered,
        scope=self.lastLogres and "last-logres" or self.last and "last-any" or "no-event"}
    for key, value in pairs(self.lastLogres or self.last or {}) do result[key] = value end
    return result
end

-- Session lifetime, independent of HUD Toggle/Stop and module enable/disable.
-- Registration failure is observable and does not affect gameplay.
local function register(event)
    local ok, value = pcall(Logres.RegisterEvent, Logres, event, function(observed, addon, operation)
        Audit:Observe(observed, addon, operation)
    end)
    return ok and controllerOrdinary(value) and value ~= false
end
Audit.blockedRegistered = register("ADDON_ACTION_BLOCKED")
Audit.forbiddenRegistered = register("ADDON_ACTION_FORBIDDEN")
end
-- End P0648 independent blocked-action observer.
