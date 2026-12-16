local _, Logres = ...

local ActionButton = Logres.ActionButton
local MAX_PET_SLOTS = 10
local COLUMNS = 5
local ROWS = 2

local Probe = Logres:RegisterModule("PetActionExecutionProbe", {
    autoEnable = true,
})

local PET_EVENTS = {
    "PET_BAR_UPDATE",
    "PET_BAR_UPDATE_COOLDOWN",
    "PET_BAR_UPDATE_USABLE",
    "PET_UI_UPDATE",
    "UPDATE_BINDINGS",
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

local function ordinaryBoolean(value)
    if isSecret(value) then
        return nil, "secret"
    end
    if value == nil then
        return nil, "absent"
    end
    if type(value) ~= "boolean" then
        return nil, "invalid"
    end
    return value, "ordinary"
end

local function safePetHasActionBar(self)
    if type(PetHasActionBar) ~= "function" then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "PetHasActionBar:api-unavailable"
        return nil, "failure"
    end

    local ok, raw = pcall(PetHasActionBar)
    if not ok then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "PetHasActionBar:call-failed"
        return nil, "failure"
    end

    if isSecret(raw) then
        self.secretSkipCount = self.secretSkipCount + 1
        self.lastSecret = "pet.hasActionBar"
        return nil, "secret"
    end

    if type(raw) ~= "boolean" then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "pet.hasActionBar:unexpected-" .. type(raw)
        return nil, "failure"
    end

    return raw, "ordinary"
end

function Probe:ResetAttempt()
    self.pendingAttempt = false
    self.postClickSeen = false
    self.attemptCount = 0
    self.clickCount = 0
    self.lastClickedSlot = nil
    self.lastClickButton = nil
    self.preActive = nil
    self.postActive = nil
    self.preActiveState = nil
    self.postActiveState = nil
    self.preAutocast = nil
    self.postAutocast = nil
    self.preAutocastState = nil
    self.postAutocastState = nil
    self.followupEventCount = 0
    self.lastFollowupEvent = nil
    self.activeStateChanged = false
    self.autocastStateChanged = false
end

local function safePetBindingLabel(slot)
    if type(GetBindingKey) ~= "function" then
        return nil
    end
    -- Blizzard pet bar bindings use BONUSACTIONBUTTON1 through 10.
    -- Capture only the first key, as in the existing action-bar plate.
    local ok, rawKey = pcall(GetBindingKey, "BONUSACTIONBUTTON" .. slot)
    if not ok or isSecret(rawKey) then
        return nil
    end
    if rawKey == nil then
        return ""
    end
    if type(rawKey) ~= "string" then
        return nil
    end
    return rawKey
end

function Probe:RefreshBindingLabels()
    -- Keybind metadata inherits the secure pet button, while activation
    -- feedback remains UIParent-owned and follows contextual opacity.
    -- Only addon-owned, already secret-checked availability is inspected.
    local showLabels = self.moduleEnabled == true
        and self.armed == true
        and self.petHasActionBar == true
        and self.occupiedCount > 0
        and not self.controllerPetRadialActive
    for slot = 1, MAX_PET_SLOTS do
        if showLabels then
            local label = safePetBindingLabel(slot)
            if label ~= nil then
                ActionButton.SetHotkeyLabel(self.buttons[slot], label)
            else
                -- An invalid/secret binding never becomes a guessed label.
                ActionButton.SetHotkeyLabel(self.buttons[slot], "")
            end
        else
            ActionButton.SetHotkeyLabel(self.buttons[slot], "")
        end
    end
end

function Probe:ConfigureSecureButtons()
    if InCombatLockdown() then
        self.pendingConfigure = true
        self.lastSetupReason = "combat-lockdown"
        return false, self.lastSetupReason
    end

    for slot = 1, MAX_PET_SLOTS do
        if not ActionButton.RegisterPet(self.buttons[slot], slot) then
            self.failureCount = self.failureCount + 1
            self.lastFailure = "register-pet-slot:" .. tostring(slot)
            self.configured = false
            return false, self.lastFailure
        end
    end

    self.configured = true
    self.pendingConfigure = false
    self.lastSetupReason = "configured"
    self:RefreshBindingLabels()
    return true, self.lastSetupReason
end

function Probe:CaptureActiveState(slot)
    if type(GetPetActionInfo) ~= "function" then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "GetPetActionInfo:api-unavailable"
        return nil, "failure"
    end

    local ok, _rawName, _rawTexture, _rawIsToken, rawIsActive =
        pcall(GetPetActionInfo, slot)
    if not ok then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "GetPetActionInfo:call-failed"
        return nil, "failure"
    end

    local value, state = ordinaryBoolean(rawIsActive)
    if state == "secret" then
        self.secretSkipCount = self.secretSkipCount + 1
        self.lastSecret = "pet.isActive"
    elseif state == "invalid" then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "pet.isActive:unexpected-" .. type(rawIsActive)
    end

    return value, state
end

function Probe:CaptureAutocastState(slot)
    if type(GetPetActionInfo) ~= "function" then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "GetPetActionInfo:api-unavailable"
        return nil, "failure"
    end

    local ok, _name, _texture, _isToken, _isActive,
        rawAllowed, rawEnabled = pcall(GetPetActionInfo, slot)
    if not ok then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "GetPetActionInfo:call-failed"
        return nil, "failure"
    end

    local allowed, allowedState = ordinaryBoolean(rawAllowed)
    if allowedState == "secret" then
        self.secretSkipCount = self.secretSkipCount + 1
        self.lastSecret = "pet.autoCastAllowed"
        return nil, "secret"
    end
    if allowedState == "invalid" then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "pet.autoCastAllowed:unexpected-" .. type(rawAllowed)
        return nil, "failure"
    end
    if allowed ~= true then
        return nil, "not-capable"
    end

    local enabled, enabledState = ordinaryBoolean(rawEnabled)
    if enabledState == "secret" then
        self.secretSkipCount = self.secretSkipCount + 1
        self.lastSecret = "pet.autoCastEnabled"
    elseif enabledState == "invalid" then
        self.failureCount = self.failureCount + 1
        self.lastFailure = "pet.autoCastEnabled:unexpected-" .. type(rawEnabled)
    end

    return enabled, enabledState
end

function Probe:RefreshPresentation()
    local hasBar, barState = safePetHasActionBar(self)
    self.petHasActionBar = hasBar
    self.petBarState = barState
    self.occupiedCount = 0

    for slot = 1, MAX_PET_SLOTS do
        local state = ActionButton.UpdatePet(self.buttons[slot], slot)
        if state and state.occupied == true then
            self.occupiedCount = self.occupiedCount + 1
        end
    end

    self:RefreshBindingLabels()
    return hasBar == true and self.occupiedCount > 0
end

function Probe:AfterSecureClick(slot, mouseButton)
    self.pendingAttempt = true
    self.postClickSeen = true
    self.attemptCount = self.attemptCount + 1
    self.clickCount = self.clickCount + 1
    self.lastClickedSlot = slot
    self.lastClickButton = mouseButton
    self.followupEventCount = 0
    self.lastFollowupEvent = nil

    local baselineActive = self.baselineActive and self.baselineActive[slot] or nil
    local baselineActiveState = self.baselineActiveState
        and self.baselineActiveState[slot] or nil
    self.preActive = baselineActive
    self.preActiveState = baselineActiveState
    self.postActive, self.postActiveState = self:CaptureActiveState(slot)

    if baselineActiveState == "ordinary"
        and self.postActiveState == "ordinary"
        and baselineActive ~= self.postActive
    then
        self.activeStateChanged = true
    end

    if mouseButton == "RightButton" then
        local current = self.buttons and self.buttons[slot]
        self.lastAutocastSlot = slot
        if current and current.petAutocastMacroReady == true then
            self.autocastToggleCount = self.autocastToggleCount + 1
            self.lastAutocastReason = "secure-macro"
        else
            self.lastAutocastReason = "not-autocast-capable"
        end
        local baselineAutocast = self.baselineAutocast
            and self.baselineAutocast[slot] or nil
        local baselineAutocastState = self.baselineAutocastState
            and self.baselineAutocastState[slot] or nil
        self.preAutocast = baselineAutocast
        self.preAutocastState = baselineAutocastState
        self.postAutocast, self.postAutocastState =
            self:CaptureAutocastState(slot)

        if baselineAutocastState == "ordinary"
            and self.postAutocastState == "ordinary"
            and baselineAutocast ~= self.postAutocast
        then
            self.autocastStateChanged = true
        end
    end

    self:RefreshPresentation()
end

function Probe:CaptureFollowup(event)
    if not self.pendingAttempt or not self.lastClickedSlot then
        return
    end

    self.followupEventCount = self.followupEventCount + 1
    self.lastFollowupEvent = event

    local slot = self.lastClickedSlot
    local active, activeState = self:CaptureActiveState(slot)
    self.postActive = active
    self.postActiveState = activeState

    local baselineActive = self.baselineActive and self.baselineActive[slot] or nil
    local baselineActiveState = self.baselineActiveState
        and self.baselineActiveState[slot] or nil
    if baselineActiveState == "ordinary"
        and activeState == "ordinary"
        and baselineActive ~= active
    then
        self.activeStateChanged = true
    end

    if self.lastClickButton == "RightButton" then
        local autocast, autocastState = self:CaptureAutocastState(slot)
        self.postAutocast = autocast
        self.postAutocastState = autocastState

        local baselineAutocast = self.baselineAutocast
            and self.baselineAutocast[slot] or nil
        local baselineAutocastState = self.baselineAutocastState
            and self.baselineAutocastState[slot] or nil
        if baselineAutocastState == "ordinary"
            and autocastState == "ordinary"
            and baselineAutocast ~= autocast
        then
            self.autocastStateChanged = true
        end
    end
end

-- Only addon-owned presentation receives contextual alpha. This does not
-- touch stock PetActionBar, secure attributes, bindings, or click routing.
-- Activation feedback frames are siblings under UIParent, not cluster children.
function Probe:ApplyContextOpacity(alpha, feedbackOnly)
    if type(alpha) ~= "number" or alpha < 0 or alpha > 1 then
        return false
    end
    self.contextAlpha = alpha
    if self.controllerPetRadialActive then alpha=.85 end
    -- The combat state driver owns protected cluster alpha during lockdown.
    -- These UIParent sibling feedback frames are safe to update separately.
    if self.cluster and feedbackOnly ~= true then
        self.cluster:SetAlpha(alpha)
    end
    local updated = 0
    for _, button in ipairs(self.buttons or {}) do
        if button.activationFeedbackFrame then
            button.activationFeedbackFrame:SetAlpha(alpha)
            updated = updated + 1
        end
    end
    self.contextFeedbackCount = updated
    return true
end

function Probe:ApplyLayout()
    if InCombatLockdown() then
        return false
    end

    self.cluster:ClearAllPoints()
    self.cluster:SetPoint("CENTER", UIParent, "CENTER", -375, -160)

    local bound =
        Logres.Layout.Bind(
            self.cluster,
            "classPet",
            "CENTER",
            "CENTER"
        )

    if bound then
        self.layoutAnchor = "classPet"
    else
        self.layoutAnchor = "lower-left-fallback"
    end

    return true
end

function Probe:Arm()
    if self.controllerPetYielded == true or self.controllerPetYieldInProgress == true then
        self.lastArmReason="native-controller-pet-owned"
        return false,self.lastArmReason
    end
    -- P0209 R3: native stock buttons are now the only interactive pet bar.
    -- Protect against event-driven Probe re-arming after native acquisition.
    local nativeReuse = Logres:GetModule("PetBarVisibilityTrial")
    if nativeReuse:IsAcquired() then
        self.lastArmReason = "native-pet-bar-reuse-owned"
        return false, self.lastArmReason
    end
    if InCombatLockdown() then
        self.lastArmReason = "combat-lockdown"
        return false, self.lastArmReason
    end

    local configured = self:ConfigureSecureButtons()
    if not configured then
        self.lastArmReason = self.lastSetupReason
        return false, self.lastArmReason
    end

    self:ApplyLayout()

    self.failureCount = 0
    self.secretSkipCount = 0
    self.lastFailure = nil
    self.lastSecret = nil
    self.autocastToggleCount = 0
    self.lastAutocastSlot = nil
    self.lastAutocastReason = nil
    self.baselineActive = {}
    self.baselineActiveState = {}
    self.baselineAutocast = {}
    self.baselineAutocastState = {}
    self:ResetAttempt()

    local available = self:RefreshPresentation()
    if not available then
        self.lastArmReason = self.petBarState == "ordinary"
            and "pet-action-bar-absent-or-empty"
            or "pet-action-bar-unavailable"
        self.armed = false
        self.cluster:Hide()
        return false, self.lastArmReason
    end

    self.baselineActive = {}
    self.baselineActiveState = {}
    self.baselineAutocast = {}
    self.baselineAutocastState = {}
    for slot = 1, MAX_PET_SLOTS do
        self.baselineActive[slot], self.baselineActiveState[slot] =
            self:CaptureActiveState(slot)
        self.baselineAutocast[slot], self.baselineAutocastState[slot] =
            self:CaptureAutocastState(slot)
    end

    self.armCount = self.armCount + 1
    self.armed = true
    self.lastArmReason = "armed"
    self.cluster:Show()
    if self.controllerPetFeedbackHidden then
        for _,button in ipairs(self.buttons) do
            if button.activationFeedbackFrame then button.activationFeedbackFrame:Show() end
        end
        self.controllerPetFeedbackHidden=false
    end
    self:ApplyContextOpacity(self.contextAlpha)
    self:RefreshBindingLabels()
    -- P0211: signal the *actual* secure-probe readiness transition.
    -- Event delivery order at initial login need not match module order;
    -- do not poll or touch Blizzard presentation to recover readiness.
    local trial = Logres:GetModule("PetBarVisibilityTrial")
    if trial:IsEnabled() then
        trial:Reconcile("pet-probe-armed")
    end
    return true, self.lastArmReason
end

function Probe:Check()
    if self.lastClickedSlot then
        local slot = self.lastClickedSlot
        local active, activeState = self:CaptureActiveState(slot)
        self.postActive = active
        self.postActiveState = activeState

        local baselineActive = self.baselineActive and self.baselineActive[slot] or nil
        local baselineActiveState = self.baselineActiveState
            and self.baselineActiveState[slot] or nil
        if baselineActiveState == "ordinary"
            and activeState == "ordinary"
            and baselineActive ~= active
        then
            self.activeStateChanged = true
        end

        if self.lastClickButton == "RightButton" then
            local autocast, autocastState = self:CaptureAutocastState(slot)
            self.postAutocast = autocast
            self.postAutocastState = autocastState
            local baselineAutocast = self.baselineAutocast
                and self.baselineAutocast[slot] or nil
            local baselineAutocastState = self.baselineAutocastState
                and self.baselineAutocastState[slot] or nil
            if baselineAutocastState == "ordinary"
                and autocastState == "ordinary"
                and baselineAutocast ~= autocast
            then
                self.autocastStateChanged = true
            end
        end
    end

    self:RefreshPresentation()
    return self:GetResultState()
end

function Probe:HideProbe()
    if InCombatLockdown() then
        self.lastHideReason = "combat-lockdown"
        return false, self.lastHideReason
    end

    self.cluster:Hide()
    self.armed = false
    self.pendingAttempt = false
    self:RefreshBindingLabels()
    self.lastHideReason = "hidden"
    return true, self.lastHideReason
end

-- Begin P0655 secure pet radial layout.
-- These are positions of existing secure buttons, never new action routes.
-- Preserve six semantic sectors; reserve the four corner cells for every
-- remaining slot, even when the native flyout cannot classify that action.
local PET_RADIAL_CELLS={{-.5,-1},{.5,-1},{1.5,0},{.5,1},{-.5,1},{-1.5,0},
    {-1.5,-1},{1.5,-1},{1.5,1},{-1.5,1}}
local function petRadialUnlocked()
    local ok,value=pcall(InCombatLockdown)
    return ok and ordinaryBoolean(value)==false
end
local function radialNumber(value)
    return not isSecret(value) and type(value)=="number" and value==value and math.abs(value)<100000
end
function Probe:ControllerRadialScale()
    if not petRadialUnlocked() or not self.cluster then return nil end
    local ok,a,b=pcall(function() return self.cluster:GetEffectiveScale(),UIParent:GetEffectiveScale() end)
    if not ok or not radialNumber(a) or not radialNumber(b) or a<=0 or b<=0 then return nil end
    local ratio=a/b
    if ratio>0 and ratio<=10 then return ratio end
end
local function radialAssignment(commandSlots)
    local result,used={},{}
    for i=1,6 do
        local slot=commandSlots[i]
        if type(slot)=="number" and slot>=1 and slot<=MAX_PET_SLOTS and slot==math.floor(slot) and not result[slot] then
            result[slot]=i;used[i]=true
        end
    end
    local nextCell=1
    for slot=1,MAX_PET_SLOTS do
        if not result[slot] then
            while used[nextCell] do nextCell=nextCell+1 end
            result[slot]=nextCell;used[nextCell]=true
        end
    end
    return result
end
-- Apply only owned geometry, with the original keyboard shape as the
-- rollback target. Each slot keeps its secure attributes and hit region.
local function writePetRadial(self,geometry)
    local style=Logres.Theme.action
    local size,gap=style.buttonSize or 42,style.buttonGap or 5
    local success=true
    for slot=1,MAX_PET_SLOTS do
        if not petRadialUnlocked() then return false end
        local button=self.buttons[slot]
        local ok=pcall(function()
            if geometry then
                local cell=PET_RADIAL_CELLS[geometry.assignment[slot]]
                button:SetSize(geometry.size/geometry.ratio,geometry.size/geometry.ratio)
                button:ClearAllPoints()
                button:SetPoint("CENTER",self.cluster,"CENTER",(geometry.dx+cell[1]*geometry.pitch)/geometry.ratio,
                    -(geometry.dy+cell[2]*geometry.pitch)/geometry.ratio)
            else
                button:SetSize(size,size);button:ClearAllPoints()
                button:SetPoint("TOPLEFT",self.cluster,"TOPLEFT",((slot-1)%COLUMNS)*(size+gap),-math.floor((slot-1)/COLUMNS)*(size+gap))
            end
        end)
        if not ok then success=false end
    end
    return success
end
function Probe:RequestControllerRadial(plan,commandSlots)
    self.controllerRadialWanted=plan~=nil
    if self.controllerRadialWriting then return false,"pet-radial-write-in-progress" end
    if not petRadialUnlocked() then return false,"pet-radial-combat-deferred" end
    local old=self.controllerRadialGeometry
    local wasPending=self.controllerRadialRestorePending
    if not plan and not old and not self.controllerRadialRestorePending then return true,"pet-radial-keyboard" end
    local geometry
    if plan then
        if not self.moduleEnabled or not self.armed or not self.configured or self.controllerPetYielded
            or self.layoutAnchor~="classPet" or Logres.controllerKeyboardYielded~=true
            or Logres:GetPreference("immersionEnabled")~=true or #self.buttons~=MAX_PET_SLOTS then return false,"pet-radial-owner-unavailable" end
        local ratio=self:ControllerRadialScale()
        if not ratio or not radialNumber(plan.radialRatio) or math.abs(ratio-plan.radialRatio)>.00001
            or plan.anchor~=Logres.Layout.GetAnchor("classPet") or not radialNumber(plan.size) or plan.size<=0
            or not radialNumber(plan.radialPitch) or plan.radialPitch<plan.size or not radialNumber(plan.dx) or not radialNumber(plan.dy)
            or type(commandSlots)~="table" then return false,"pet-radial-geometry-unavailable" end
        geometry={size=plan.size,pitch=plan.radialPitch,ratio=ratio,dx=plan.dx,dy=plan.dy,assignment=radialAssignment(commandSlots)}
    end
    self.controllerRadialWriting=true
    local written=writePetRadial(self,geometry)
    if written and (not geometry or self.controllerRadialWanted) then
        self.controllerRadialGeometry=geometry;self.controllerPetRadialActive=geometry~=nil
        self.controllerRadialRestorePending=false
    else
        -- A refusal/cancellation restores every known keyboard anchor;
        -- if lockdown intervened, the existing regen event restores it.
        self.controllerRadialWanted=false
        local restored=writePetRadial(self,nil)
        self.controllerRadialGeometry=nil;self.controllerPetRadialActive=false
        self.controllerRadialRestorePending=not restored
        self.controllerRadialWriting=false
        self:RefreshBindingLabels()
        if petRadialUnlocked() then
            self:ApplyContextOpacity(self.contextAlpha)
            if not restored then
                local trial=Logres:GetModule("PetBarVisibilityTrial")
                if trial then pcall(trial.ReleaseControllerActionBar,trial) end
            end
        end
        return false,restored and "pet-radial-refused-restored" or "pet-radial-restore-deferred"
    end
    self.controllerRadialWriting=false
    self:RefreshBindingLabels();self:ApplyContextOpacity(self.contextAlpha)
    if wasPending and not geometry then
        local trial=Logres:GetModule("PetBarVisibilityTrial")
        if trial then trial:Reconcile("pet-radial-restored") end
    end
    return true,geometry and "pet-radial-secure" or "pet-radial-keyboard"
end
-- End P0655 secure pet radial layout.

-- P0641: a bounded OOC keyboard presentation handoff. The live HUD
-- adapter supplies source-qualified native class coverage. This does not
-- change any pet bindings/attributes or the native pet action flyouts.
function Probe:RequestControllerPresentation(wanted)
    if wanted and (self.controllerPetRadialActive or self.controllerRadialRestorePending) then return false,"pet-radial-secure-owned" end
    self.controllerPetWanted=wanted==true
    if self.controllerPetYieldInProgress then return false,"pet-yield-in-progress" end
    local okLock,rawLock=pcall(InCombatLockdown)
    if not okLock or ordinaryBoolean(rawLock)~=false then return false,"pet-yield-combat-deferred" end
    if wanted then
        if self.controllerPetYielded then return true,"native-controller-pet-owned" end
        if not self.moduleEnabled or not self.armed or not self.configured
            or Logres.controllerKeyboardYielded~=true then return false,"pet-keyboard-owner-unavailable" end
        local trial=Logres:GetModule("PetBarVisibilityTrial")
        if not trial or trial.manualOpen or trial.editModeSuspended then return false,"pet-stock-release-refused" end
        self.controllerPetYieldInProgress=true
        local released,ready=pcall(trial.ReleaseControllerActionBar,trial)
        if not released or ready~=true then self.controllerPetYieldInProgress=false;return false,"pet-stock-release-refused" end
        local okAfter,rawAfter=pcall(InCombatLockdown)
        if not self.controllerPetWanted or Logres.controllerKeyboardYielded~=true or Logres:GetPreference("immersionEnabled")~=true or not okAfter or ordinaryBoolean(rawAfter)~=false then
            self.controllerPetYieldInProgress=false;return false,"pet-yield-cancelled"
        end
        -- Stock action controls have been restored. Only now hide our
        -- existing secure cluster and its noninteractive sibling feedback.
        self.controllerPetYielded=true;self.controllerPetFeedbackHidden=true
        local ok=pcall(function()
            if self:HideProbe()~=true then error("pet-hide-refused") end
            for _,button in ipairs(self.buttons) do
                if button.activationAnimation then button.activationAnimation:Stop() end
                if button.activationPressedOverlay then button.activationPressedOverlay:Hide() end
                if button.activationFeedbackFrame then button.activationFeedbackFrame:Hide() end
            end
        end)
        self.controllerPetYieldInProgress=false
        if not ok then
            self.controllerPetYielded=false;self:Arm();return false,"pet-keyboard-hide-refused"
        end
        if not self.controllerPetWanted then return self:RequestControllerPresentation(false) end
        return true,"native-controller-pet-owned"
    end
    if not self.controllerPetYielded then return true,"pet-keyboard-retained" end
    self.controllerPetYielded=false
    if self.moduleEnabled and Logres:GetPreference("immersionEnabled")==true then
        local restored=self:Arm()
        return restored,restored and "pet-keyboard-restored" or "pet-stock-fallback-retained"
    end
    return true,"pet-stock-fallback-retained"
end

function Probe:GetResultState()
    if self.failureCount > 0 then
        return "FAIL"
    end
    if self.petBarState == "ordinary" and self.petHasActionBar ~= true then
        return "DEFERRED"
    end
    if not self.armed then
        return "READY"
    end
    if self.clickCount == 0 then
        return "READY"
    end
    if self.postClickSeen
        and self.followupEventCount > 0
        and (self.activeStateChanged or self.autocastStateChanged)
    then
        return "PASS"
    end
    return "PENDING"
end

function Probe:GetDebugStatus()
    return {
        moduleEnabled = self.moduleEnabled,
        controllerPetYielded = self.controllerPetYielded == true,
        controllerPetWanted = self.controllerPetWanted == true,
        configured = self.configured,
        pendingConfigure = self.pendingConfigure,
        armed = self.armed,
        visible = self.cluster and self.cluster:IsShown() or false,
        layoutAnchor = self.layoutAnchor,
        armCount = self.armCount,
        contextAlpha = self.contextAlpha,
        contextFeedbackCount = self.contextFeedbackCount,
        attemptCount = self.attemptCount,
        clickCount = self.clickCount,
        lastClickedSlot = self.lastClickedSlot,
        lastClickButton = self.lastClickButton,
        followupEventCount = self.followupEventCount,
        lastFollowupEvent = self.lastFollowupEvent,
        preActive = self.preActive,
        postActive = self.postActive,
        preActiveState = self.preActiveState,
        postActiveState = self.postActiveState,
        activeStateChanged = self.activeStateChanged,
        preAutocast = self.preAutocast,
        postAutocast = self.postAutocast,
        preAutocastState = self.preAutocastState,
        postAutocastState = self.postAutocastState,
        autocastStateChanged = self.autocastStateChanged,
        petHasActionBar = self.petHasActionBar,
        occupiedCount = self.occupiedCount,
        autocastToggleCount = self.autocastToggleCount,
        lastAutocastSlot = self.lastAutocastSlot,
        lastAutocastReason = self.lastAutocastReason,
        secretSkipCount = self.secretSkipCount,
        failureCount = self.failureCount,
        lastSecret = self.lastSecret,
        lastFailure = self.lastFailure,
        combat = InCombatLockdown(),
        result = self:GetResultState(),
    }
end

function Probe:GetDiagnosticLines()
    local status = self:GetDebugStatus()
    return {
        string.format(
            "cluster=configured:%s armed:%s visible:%s anchor:%s occupied:%s combat:%s",
            tostring(status.configured),
            tostring(status.armed),
            tostring(status.visible),
            tostring(status.layoutAnchor),
            tostring(status.occupiedCount),
            tostring(status.combat)
        ),
        string.format(
            "attempt=attempts:%s clicks:%s slot:%s button:%s pre:%s/%s post:%s/%s changed:%s",
            tostring(status.attemptCount),
            tostring(status.clickCount),
            tostring(status.lastClickedSlot),
            tostring(status.lastClickButton),
            tostring(status.preActive),
            tostring(status.preActiveState),
            tostring(status.postActive),
            tostring(status.postActiveState),
            tostring(status.activeStateChanged)
        ),
        string.format(
            "autocast=clicks:%s slot:%s pre:%s/%s post:%s/%s changed:%s",
            tostring(status.autocastToggleCount),
            tostring(status.lastAutocastSlot),
            tostring(status.preAutocast),
            tostring(status.preAutocastState),
            tostring(status.postAutocast),
            tostring(status.postAutocastState),
            tostring(status.autocastStateChanged)
        ),
        string.format(
            "followup=events:%s last:%s postClick:%s secretSkips:%s failures:%s lastSecret:%s lastFailure:%s",
            tostring(status.followupEventCount),
            tostring(status.lastFollowupEvent),
            tostring(self.postClickSeen),
            tostring(status.secretSkipCount),
            tostring(status.failureCount),
            tostring(status.lastSecret),
            tostring(status.lastFailure)
        ),
    }
end

Probe.OnInitialize = function(self)
    self.moduleEnabled = false
    self.buttons = {}
    self.configured = false
    self.pendingConfigure = false
    self.armed = false
    self.armCount = 0
    self.failureCount = 0
    self.secretSkipCount = 0
    self.lastFailure = nil
    self.lastSecret = nil
    self.contextAlpha = 0
    self.contextFeedbackCount = 0
    self.petHasActionBar = nil
    self.petBarState = nil
    self.occupiedCount = 0
    self.autocastToggleCount = 0
    self.lastAutocastSlot = nil
    self.lastAutocastReason = nil
    self:ResetAttempt()

    local cluster = ActionButton.CreateCluster(
        "LogresPetActionExecutionProbeCluster",
        COLUMNS,
        ROWS,
        0,
        0,
        0
    )
    self.cluster = cluster
    self:ApplyLayout()
    cluster:Hide()

    for slot = 1, MAX_PET_SLOTS do
        local button = ActionButton.Create(
            "LogresPetActionExecutionButton" .. slot,
            cluster,
            slot,
            COLUMNS
        )

        ActionButton.SetHotkeyLabel(button, "")

        button:HookScript("PostClick", function(current, mouseButton)
            if mouseButton == "LeftButton" or mouseButton == "RightButton" then
                self:AfterSecureClick(current.petActionSlot, mouseButton)
            end
        end)

        self.buttons[slot] = button
    end

    local eventFrame = CreateFrame("Frame")
    eventFrame:SetScript("OnEvent", function(_, event, unit)
        if event == "UPDATE_BINDINGS" then
            self:RefreshBindingLabels()
            return
        end
        if event == "PLAYER_REGEN_ENABLED" then
            if self.controllerRadialRestorePending or (self.controllerPetRadialActive and not self.controllerRadialWanted) then self:RequestControllerRadial(nil) end
            if self.controllerPetYielded and not self.controllerPetWanted then self:RequestControllerPresentation(false) end
            if self.pendingConfigure then
                self:ConfigureSecureButtons()
            end
            if not InCombatLockdown() then
                if Logres:GetPreference("immersionEnabled") == true then
                    if not self.armed then self:Arm() end
                elseif self.armed then
                    self:HideProbe()
                end
            end
            return
        end

        if event == "UNIT_PET" and unit ~= "player" then
            return
        end

        if Logres:GetPreference("immersionEnabled") ~= true then
            if self.armed and not InCombatLockdown() then
                self:HideProbe()
            end
        elseif self.armed then
            local present = self:RefreshPresentation()
            if not present and not InCombatLockdown() then
                self:HideProbe()
            end
        elseif not InCombatLockdown() then
            self:Arm()
        end
        self:CaptureFollowup(event)
    end)

    self.eventFrame = eventFrame
end

Probe.OnEnable = function(self)
    self.moduleEnabled = true
    if self.controllerRadialRestorePending or (self.controllerPetRadialActive and not self.controllerRadialWanted) then self:RequestControllerRadial(nil) end

    for index = 1, #PET_EVENTS do
        self.eventFrame:RegisterEvent(PET_EVENTS[index])
    end
    self.eventFrame:RegisterUnitEvent("UNIT_PET", "player")
    self.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    self.eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

    self:OwnCleanup(function()
        self.eventFrame:UnregisterAllEvents()
    end)

    self:ConfigureSecureButtons()
    self:SubscribePreferences(function(preferences)
        if InCombatLockdown() then return end
        if preferences.immersionEnabled == true then
            if not self.armed then self:Arm() end
        elseif self.armed then
            self:HideProbe()
        end
    end)
    if Logres:GetPreference("immersionEnabled") == true
        and not InCombatLockdown() then
        self:Arm()
    end
end

Probe.OnDisable = function(self)
    self.moduleEnabled = false
    self:RequestControllerRadial(nil)
    self.controllerPetWanted=false
    if not InCombatLockdown() then self.controllerPetYielded=false end

    if not InCombatLockdown() then
        self.cluster:Hide()
        self.armed = false
    end
    self:RefreshBindingLabels()
end
