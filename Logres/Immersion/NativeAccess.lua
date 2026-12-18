local _, Logres = ...

-- Each of these sources is Blizzard-owned. This module deliberately folds
-- whole frame roots (rather than alpha-only hiding clickable children).
-- A failed capture or mutation leaves the native surface usable.
local DOMAIN_ORDER = { "navigation", "objectives", "progress", "menu", "casts" }
local DOMAIN_FRAMES = {
    navigation = { "MinimapCluster" },
    objectives = { "ObjectiveTrackerFrame" },
    progress = { "StatusTrackingBarManager" },
    menu = { "MicroMenuContainer", "BagsBar" },
    casts = { "PlayerCastingBarFrame", "OverlayPlayerCastingBarFrame", "TargetFrameSpellBar" },
}
-- Objective Tracker can be updated/re-shown by the native quest/edit
-- lifecycle after our snapshot is created. Only these source-related events
-- are allowed to request a bounded re-fold; no polling or generic hooks.
local OBJECTIVE_REFRESH_EVENTS = {
    QUEST_LOG_UPDATE = true,
    QUEST_WATCH_LIST_CHANGED = true,
    SUPER_TRACKING_CHANGED = true,
    QUEST_ACCEPTED = true,
    QUEST_REMOVED = true,
    EDIT_MODE_LAYOUTS_UPDATED = true,
    ZONE_CHANGED_NEW_AREA = true,
}
local CAST_REFRESH_EVENTS = {
    UNIT_SPELLCAST_START = true,
    UNIT_SPELLCAST_CHANNEL_START = true,
}
local SOURCE_ADDONS = {
    Blizzard_Minimap = true,
    Blizzard_ObjectiveTracker = true,
    Blizzard_StatusTrackingBar = true,
    Blizzard_MicroMenu = true,
    Blizzard_MainMenuBarBagButtons = true,
    Blizzard_UIPanels_Game = true,
    Blizzard_UnitFrame = true,
}

local function ordinaryBool(value)
    if issecretvalue and issecretvalue(value) then
        return nil
    end
    if type(value) ~= "boolean" then
        return nil
    end
    return value
end

-- Native cast-bar show policy is set OUT of combat. Blizzard's
-- CastingBarMixin:ShouldShowCastBar() consults showCastbar when a cast begins.
-- Preserve each native showCastbar value only as an opaque restoration token.
-- Do not inspect or compare that Blizzard-supplied value in addon Lua.
local function setNativeCastGate(snapshot, suppress)
    for index = 1, #snapshot do
        local item = snapshot[index]
        if suppress then
            item.frame:SetAndUpdateShowCastbar(false)
        else
            item.frame:SetAndUpdateShowCastbar(item.castShowToken)
        end
    end
end

local NativeAccess = Logres:RegisterModule("NativeAccess", {
    OnInitialize = function(self)
        self.snapshots = {}
        self.manualOpen = {}
        self.lastReasons = {}
        self.attempts = 0
        self.foldedCount = 0
        self.restoredCount = 0
        self.failures = 0
        self.refoldAttempts = 0
        self.refoldFailures = 0
        self.lastRefoldEvent = nil
        self.hookedFrames = {}
        self.restoring = {}
        self.pendingRefolds = {}
        self.nativeShows = 0
        self.showRefolds = 0
        self.combatShowDeferrals = 0
        self.lastNativeShow = nil
        self.castGateArmed = false
        self.castGateAttempts = 0
        self.castGateRestores = 0
        self.castGateFailures = 0
        self.castGateEscapes = 0
        self.lastError = nil
        self.lastEvent = "initialize"
        self.desired = false
        self.pendingDisable = false

        -- Retain the existing H.2 semantic layout anchor for diagnostics;
        -- no gameplay HUD buttons or interactive children are constructed.
        -- All nine native-access controls live in /logres panel > N.
        local dock = CreateFrame("Frame", "LogresNativeAccessDock", UIParent)
        dock:SetSize(370, 26)
        dock:SetFrameStrata("HIGH")
        dock:EnableMouse(false)
        Logres.Layout.Bind(dock, "nativeAccess", "TOPRIGHT", "TOPRIGHT")
        self.dock = dock
        dock:Hide()

        local events = CreateFrame("Frame")
        events:SetScript("OnEvent", function(_, event, arg)
            self:OnNativeEvent(event, arg)
        end)
        self.events = events
    end,

    OnEnable = function(self)
        self:SubscribePreferences(function()
            self:Reconcile("preference")
        end)
        self.events:RegisterEvent("PLAYER_ENTERING_WORLD")
        self.events:RegisterEvent("PLAYER_REGEN_ENABLED")
        self.events:RegisterEvent("PLAYER_REGEN_DISABLED")
        self.liveMapZoomEvent = pcall(self.events.RegisterEvent, self.events, "MINIMAP_UPDATE_ZOOM")
        self.liveMapTrimEvent = pcall(self.events.RegisterEvent, self.events, "CVAR_UPDATE")
        self.liveMapModifierEvent = pcall(self.events.RegisterEvent, self.events, "MODIFIER_STATE_CHANGED")
        self.liveMapZoneEvents=true
        for _,event in ipairs({"ZONE_CHANGED","ZONE_CHANGED_INDOORS","ZONE_CHANGED_NEW_AREA"}) do
            if not pcall(self.events.RegisterEvent,self.events,event) then self.liveMapZoneEvents=false end
        end
        self.events:RegisterEvent("ADDON_LOADED")
        for event in pairs(OBJECTIVE_REFRESH_EVENTS) do
            self.events:RegisterEvent(event)
        end
        -- Scope spellcast invalidation at registration; event unit payload
        -- is never read/compared by our callback.
        for event in pairs(CAST_REFRESH_EVENTS) do
            self.events:RegisterUnitEvent(event, "player", "target")
        end
        self:OwnCleanup(function()
            self.events:UnregisterAllEvents()
        end)
        self:InstallRefoldHooks()
        self:InstallLiveMapMaskObserver()
        self:InstallWorldMapPriority()
        self:Reconcile("module-enable")
    end,

    OnDisable = function(self)
        if Logres.ControllerRadialTrial then Logres.ControllerRadialTrial:StopControllerRadialTrial("module-disabled") end
        self.desired = false
        self.worldMapResume=false;self.worldMapPriorityPending=false
        self.liveMapRequested = false
        if not self:RestoreAll("module-disable") then
            -- Deferred stock restoration is still armed on regen; the
            -- native-access controls remain available through /logres panel.
            self.pendingDisable = true
        end
        self.dock:Hide()
    end,
})

-- Remains armed if the module is disabled during combat lockdown.
-- Never remove the only native-access control before restoration succeeds.
Logres:RegisterEvent("PLAYER_REGEN_ENABLED", function()
    if NativeAccess.pendingDisable then
        if NativeAccess:RestoreAll("deferred-disable") then
            NativeAccess.pendingDisable = false
            NativeAccess.dock:Hide()
        end
    end
end)

function NativeAccess:Capture(key)
    local names = DOMAIN_FRAMES[key]
    if not names then
        return nil, "unknown domain"
    end
    local snapshot = {}
    for index = 1, #names do
        local frame = _G[names[index]]
        if not frame then
            return nil, "missing " .. names[index]
        end
        local ok, shown = pcall(function()
            return frame:IsShown()
        end)
        if not ok then
            return nil, "unreadable " .. names[index]
        end
        shown = ordinaryBool(shown)
        if shown == nil then
            return nil, "unclassified " .. names[index]
        end
        if key == "casts" and type(frame.SetAndUpdateShowCastbar) ~= "function" then
            return nil, "native cast gate unavailable " .. names[index]
        end
        local item = { frame = frame, shown = shown }
        if key == "casts" then
            -- Capture opaque Blizzard flag; do not inspect or compare it.
            item.castShowToken = frame.showCastbar
        end
        snapshot[#snapshot + 1] = item
    end
    return snapshot
end

function NativeAccess:Restore(key, reason)
    local snapshot = self.snapshots[key]
    if not snapshot then
        self.lastReasons[key] = "stock-unmodified"
        return true
    end
    if InCombatLockdown() then
        self.lastReasons[key] = "combat-deferred"
        return false
    end
    if key == "objectives" and self.objectiveSecureGateArmed
        and not self:SetObjectiveSecureGate(false) then
        self.lastReasons[key] = "secure-objective-restore-deferred"
        return false
    end
    self.restoring[key] = true
    local ok, err = pcall(function()
        if key == "casts" then
            -- Native setter re-evaluates the live casting state; a stale
            -- pre-cast shown snapshot cannot safely determine restoration.
            setNativeCastGate(snapshot, false)
        else
            for index = 1, #snapshot do
                local item = snapshot[index]
                if item.shown then
                    item.frame:Show()
                else
                    item.frame:Hide()
                end
            end
        end
    end)
    self.restoring[key] = nil
    if not ok then
        self.failures = self.failures + 1
        self.lastError = "restore " .. key .. " failed: " .. tostring(err)
        self.lastReasons[key] = "restore-failed"
        return false
    end
    self.snapshots[key] = nil
    self.pendingRefolds[key] = nil
    if key == "casts" then
        self.castGateArmed = false
        self.castGateRestores = self.castGateRestores + 1
    end
    if key == "casts" and reason == "manual-open" then
        -- Re-evaluate native casting state after opening CAST in the
        -- middle of a spell. Do not force every idle bar visible.
        for _, item in ipairs(snapshot) do
            if type(item.frame.UpdateShownState) == "function" then
                pcall(item.frame.UpdateShownState, item.frame)
            end
        end
    end
    self.restoredCount = self.restoredCount + 1
    self.lastReasons[key] = reason or "restored"
    return true
end

-- A source-specific OnShow notification closes the timing gap between a
-- Blizzard Show() and the next quest/cast event. It never polls and does not
-- inspect protected native visible/alpha state.
-- P0463: protected objective roots require the native secure handler path.
-- Install/arm only OOC. The post-handler hides the whole root in combat;
-- it never changes children, reads presentation state or runs a Lua timer.
function NativeAccess:SetObjectiveSecureGate(folded)
    if InCombatLockdown() then return false end
    if not folded and not self.objectiveSecureGate then return true end
    local frame = _G.ObjectiveTrackerFrame
    if not frame or type(frame.IsProtected) ~= "function"
        or type(frame.IsForbidden) ~= "function" then return false end
    local pOK, protected = pcall(frame.IsProtected, frame)
    local fOK, forbidden = pcall(frame.IsForbidden, frame)
    if not pOK or not fOK or ordinaryBool(protected) ~= true
        or ordinaryBool(forbidden) ~= false then return false end
    if not self.objectiveSecureGate then
        if type(SecureHandlerWrapScript) ~= "function" then return false end
        local control
        local installed = pcall(function()
            control = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
            control:SetAttribute("logresObjectiveFolded", false)
            -- A non-nil pre-message enables the native post-handler after
            -- the existing OnShow, preserving Blizzard's original script.
            SecureHandlerWrapScript(frame, "OnShow", control, "return true, true", [[
                if control:GetAttribute("logresObjectiveFolded") then self:Hide() end
            ]])
        end)
        if not installed then
            self.lastReasons.objectives = "secure-objective-gate-unavailable"
            return false
        end
        self.objectiveSecureGate = control
    end
    local armed = pcall(self.objectiveSecureGate.SetAttribute,
        self.objectiveSecureGate, "logresObjectiveFolded", folded == true)
    if armed then self.objectiveSecureGateArmed = folded == true end
    return armed
end

function NativeAccess:CanRefoldObjectivesInCombat(key)
    if key ~= "objectives" or not self.snapshots[key] then return false end
    local frame = _G.ObjectiveTrackerFrame
    if not frame or type(frame.IsProtected) ~= "function"
        or type(frame.IsForbidden) ~= "function" then return false end
    local pOK, protected = pcall(frame.IsProtected, frame)
    local fOK, forbidden = pcall(frame.IsForbidden, frame)
    return pOK and fOK and ordinaryBool(protected) == false
        and ordinaryBool(forbidden) == false
end

function NativeAccess:InstallRefoldHooks()
    for _, key in ipairs({ "objectives", "casts" }) do
        for _, name in ipairs(DOMAIN_FRAMES[key]) do
            local frame = _G[name]
            if frame and not self.hookedFrames[frame] then
                if type(frame.HookScript) ~= "function" then
                    self.lastReasons[key] = "hook-unavailable"
                else
                    local hookKey = key
                    local hookName = name
                    local hookFrame = frame
                    self.hookedFrames[frame] = true
                    frame:HookScript("OnShow", function()
                        self.nativeShows = self.nativeShows + 1
                        self.lastNativeShow = hookName
                        if not self.desired
                            or self.manualOpen[hookKey]
                            or self.restoring[hookKey]
                            or not self.snapshots[hookKey]
                        then
                            return
                        end
                        if hookKey == "objectives" and self.objectiveSecureGateArmed then
                            self.lastReasons[hookKey] = "secure-onshow-gated"
                            return
                        end
                        if InCombatLockdown() and not self:CanRefoldObjectivesInCombat(hookKey) then
                            if hookKey == "casts" and self.castGateArmed then
                                -- Persist the failure even after regen clears
                                -- pending flags; no false PASS after combat.
                                self.castGateEscapes = self.castGateEscapes + 1
                            end
                            self.pendingRefolds[hookKey] = true
                            self.combatShowDeferrals = self.combatShowDeferrals + 1
                            self.lastReasons[hookKey] = "onshow-combat-deferred"
                            return
                        end
                        -- The OnShow notification itself identifies the
                        -- exact native source; no protected readback needed.
                        local ok, err = pcall(hookFrame.Hide, hookFrame)
                        if ok then
                            self.showRefolds = self.showRefolds + 1
                            self.pendingRefolds[hookKey] = nil
                            self.lastReasons[hookKey] = "onshow-refold"
                        else
                            self.failures = self.failures + 1
                            self.refoldFailures = self.refoldFailures + 1
                            self.lastReasons[hookKey] = "onshow-refold-failed"
                            self.lastError = "onshow " .. hookName .. " failed: " .. tostring(err)
                        end
                    end)
                end
            end
        end
    end
end

function NativeAccess:Refold(key, reason)
    if not self.desired or self.manualOpen[key] or not self.snapshots[key] then
        return true
    end
    if key == "objectives" then
        if not InCombatLockdown() then
            self:SetObjectiveSecureGate(true)
        elseif self.objectiveSecureGateArmed then
            self.lastReasons[key] = "secure-gate-armed"
            return true
        end
    end
    if InCombatLockdown() and not self:CanRefoldObjectivesInCombat(key) then
        self.pendingRefolds[key] = true
        self.lastReasons[key] = "combat-deferred-refold"
        return false
    end
    self.refoldAttempts = self.refoldAttempts + 1
    self.lastRefoldEvent = reason or "reconcile"
    -- Mutation-only reconciliation. Do not read secret-capable native
    -- visibility/alpha/click state just to prove that Blizzard re-showed it.
    local ok, err = pcall(function()
        if key == "casts" then
            -- Only reached outside lockdown; configure the native source.
            setNativeCastGate(self.snapshots[key], true)
        end
        for _, name in ipairs(DOMAIN_FRAMES[key]) do
            local frame = _G[name]
            if not frame then
                error("native source missing: " .. name)
            end
            frame:Hide()
        end
    end)
    if not ok then
        self.refoldFailures = self.refoldFailures + 1
        self.failures = self.failures + 1
        self.lastReasons[key] = "refold-failed"
        self.lastError = "refold " .. key .. " failed: " .. tostring(err)
        -- Keep restoration snapshot and on-demand access intact.
        return false
    end
    self.pendingRefolds[key] = nil
    self.lastReasons[key] = "folded"
    return true
end

function NativeAccess:Fold(key)
    if self.snapshots[key] then
        return self:Refold(key, "reconcile")
    end
    if InCombatLockdown() then
        self.lastReasons[key] = "combat-deferred"
        return false
    end
    self.attempts = self.attempts + 1
    local snapshot, captureError = self:Capture(key)
    if not snapshot then
        self.lastReasons[key] = captureError
        return false
    end
    if key == "objectives" then self:SetObjectiveSecureGate(true) end
    local ok, err = pcall(function()
        if key == "casts" then
            self.castGateAttempts = self.castGateAttempts + 1
            setNativeCastGate(snapshot, true)
        end
        for index = 1, #snapshot do
            snapshot[index].frame:Hide()
        end
    end)
    if not ok then
        -- Attempt exact rollback after a partial Hide failure. Keep a
        -- restoration token armed if the emergency restore is rejected.
        if key == "objectives" then self:SetObjectiveSecureGate(false) end
        local rollbackOK = pcall(function()
            if key == "casts" then
                setNativeCastGate(snapshot, false)
            end
            for index = 1, #snapshot do
                if snapshot[index].shown then
                    snapshot[index].frame:Show()
                else
                    snapshot[index].frame:Hide()
                end
            end
        end)
        if not rollbackOK then
            self.snapshots[key] = snapshot
        end
        if key == "casts" then
            self.castGateArmed = false
            self.castGateFailures = self.castGateFailures + 1
        end
        self.failures = self.failures + 1
        self.lastReasons[key] = "fold-failed"
        self.lastError = "fold " .. key .. " failed: " .. tostring(err)
        return false
    end
    self.snapshots[key] = snapshot
    self.pendingRefolds[key] = nil
    if key == "casts" then
        self.castGateArmed = true
    end
    self.foldedCount = self.foldedCount + 1
    self.lastReasons[key] = "folded"
    return true
end

-- P0525/26: reversible native-cluster and fixed north-up ring lease.
-- P0528 adds only separately captured mask, zone-font and addon-launcher
-- tokens. Native terrain, blips, scripts and map controls stay native.
local MAP_POINTS = { TOP=true, BOTTOM=true, LEFT=true, RIGHT=true,
    CENTER=true, TOPLEFT=true, TOPRIGHT=true, BOTTOMLEFT=true, BOTTOMRIGHT=true }
local MAP_STRATA = { BACKGROUND=true, LOW=true, MEDIUM=true, HIGH=true,
    DIALOG=true, FULLSCREEN=true, FULLSCREEN_DIALOG=true, TOOLTIP=true }
local function mapOrdinary(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, v)
    return ok and secret == false
end
-- P0588: explicit source-audited Forever minimap builds. Native runtime
-- parity for a newly admitted build still requires client validation.
-- Keep this list narrow; never compare a restricted build token.
function NativeAccess:IsChartBuildSupported(build)
    return mapOrdinary(build) and type(build)=="string"
        and (build=="71139" or build=="71309" or build=="71346" or build=="71427" or build=="71542")
end
local function mapNumber(v, lo, hi, integer)
    return mapOrdinary(v) and type(v) == "number" and v == v and v >= lo
        and v <= hi and (not integer or v == math.floor(v))
end
local function mapUnlocked()
    local ok, locked = pcall(InCombatLockdown)
    return ok and mapOrdinary(locked) and (locked == false or locked == nil)
end
local function mapFrameSafe(frame)
    local ok, safe = pcall(function()
        if not mapOrdinary(frame) or not frame then return false end
        local forbidden, protected = frame:IsForbidden(), frame:IsProtected()
        return mapOrdinary(forbidden) and mapOrdinary(protected)
            and forbidden == false and protected == false
    end)
    return ok and safe == true
end
local function mapZoom()
    local ok, z, n = pcall(function() return Minimap:GetZoom(), Minimap:GetZoomLevels() end)
    if ok and mapNumber(n, 1, 64, true) and mapNumber(z, 0, n - 1, true) then return z, n end
end
local function captureMapRoot(frame)
    if not mapUnlocked() or not mapFrameSafe(frame) or not mapFrameSafe(Minimap) then return nil end
    local ok, snapshot = pcall(function()
        local parent = frame:GetParent()
        if not mapOrdinary(parent) or parent ~= UIParent then return nil end
        local alpha, scale, strata, level = frame:GetAlpha(), frame:GetScale(), frame:GetFrameStrata(), frame:GetFrameLevel()
        local w, h, count = frame:GetWidth(), frame:GetHeight(), frame:GetNumPoints()
        local z, n = mapZoom()
        if not mapNumber(alpha, 0, 1) or not mapNumber(scale, 0.1, 10)
            or not mapOrdinary(strata) or type(strata) ~= "string" or not MAP_STRATA[strata]
            or not mapNumber(level, 0, 10000, true) or not mapNumber(w, 1, 2000)
            or not mapNumber(h, 1, 2000) or not mapNumber(count, 1, 8, true) or z == nil
            or type(Minimap.SetZoom) ~= "function" then return nil end
        local points = {}
        for i = 1, count do
            local p, rel, rp, x, y = frame:GetPoint(i)
            if not mapOrdinary(p) or not mapOrdinary(rel) or not mapOrdinary(rp)
                or type(p) ~= "string" or not MAP_POINTS[p] or type(rp) ~= "string" or not MAP_POINTS[rp]
                or (rel ~= UIParent and rel ~= nil) or not mapNumber(x, -100000, 100000)
                or not mapNumber(y, -100000, 100000) then return nil end
            points[i] = { p, rel, rp, x, y }
        end
        return {frame=frame, map=Minimap, alpha=alpha, scale=scale, strata=strata, level=level,
            width=w, height=h, points=points, zoom=z, levels=n}
    end)
    return ok and snapshot or nil
end

-- P0526: the upstream fixed atlas is a decorative ring. The rotated
-- atlas includes a directional pointer, so never suppress it. Do not hide
-- MinimapBackdrop: it contains native interactive descendants. Capture
-- ordinary state before any write; unknown layouts retain P0525 visuals.
local function captureMapTrim()
    local ok, trim, reason = pcall(function()
        local region, parent = MinimapCompassTexture, MinimapBackdrop
        if not mapFrameSafe(Minimap) or not mapFrameSafe(parent)
            or not mapFrameSafe(region) then return nil, "ring-unavailable-or-restricted" end
        local owner, backdropOwner = region:GetParent(), parent:GetParent()
        local kind, atlas, shown = region:GetObjectType(), region:GetAtlas(), region:IsShown()
        if not mapOrdinary(owner) or not mapOrdinary(backdropOwner)
            or owner ~= parent or backdropOwner ~= Minimap
            or not mapOrdinary(kind) or kind ~= "Texture"
            or not mapOrdinary(atlas) or type(atlas) ~= "string"
            or not mapOrdinary(shown) or type(shown) ~= "boolean" then
            return nil, "ring-identity-unavailable"
        end
        if atlas:lower() ~= "ui-hud-minimap-frame" then return nil, "not-fixed-ring" end
        if not shown then return nil, "ring-already-hidden" end
        return {region=region, parent=parent}, "fixed-ring-captured"
    end)
    if not ok then return nil, "ring-capture-failed" end
    return trim, reason
end

-- P0528 exact observed/getter assets retain priority. P0530 adds a narrowly
-- build/layout-gated canonical stock restoration policy for first open only
-- when no external setter was seen. This is not proof of the prior asset.
-- Never persist mask tokens, reset CVars, or reassert foreign writes.
local SQUARE_MAP_MASK = "Interface\\Buttons\\WHITE8X8"
local FOREVER_STOCK_MASK = "ui-hud-minimap-frame-generic-mask"
local function stockMapMaskPolicy(lease)
    -- Exact Forever client observed in #29991-30009 and pinned Camelot
    -- ModeData. Only the recognized fixed native independent layout.
    -- No inference for rotated, custom/restricted, or other client layouts.
    if not lease.independentLayout or not lease.trim or not mapUnlocked() then return false,"stock-layout-unavailable" end
    local ok, eligible, reason = pcall(function()
        local version, build, _, interface = GetBuildInfo()
        if not mapOrdinary(version) or not mapOrdinary(build) or not mapOrdinary(interface)
            or version ~= "1.60.1" or not NativeAccess:IsChartBuildSupported(build) or interface ~= 16001 then return false,"stock-build-unverified" end
        local rotated
        if C_CVar and type(C_CVar.GetCVarBool)=="function" then
            rotated=C_CVar.GetCVarBool("rotateMinimap")
        elseif type(GetCVarBool)=="function" then
            rotated=GetCVarBool("rotateMinimap")
        end
        if not mapOrdinary(rotated) or rotated ~= false then return false,"stock-fixed-mode-unverified" end
        local method = lease.frame.UpdateMinimapConfig
        local nativeMethod = MinimapClusterMixin and MinimapClusterMixin.UpdateMinimapConfig
        if not mapOrdinary(method) or not mapOrdinary(nativeMethod) or type(method)~="function"
            or method~=nativeMethod then return false,"stock-method-unverified" end
        return true,"stock-policy-eligible"
    end)
    if not ok then return false,"stock-policy-query-failed" end
    return eligible==true,reason
end
local function mapAsset(asset)
    return mapOrdinary(asset) and ((type(asset) == "string" and #asset > 0 and #asset <= 512)
        or mapNumber(asset, 1, 2147483647, true))
end

function NativeAccess:InstallLiveMapMaskObserver()
    local map = Minimap
    if not mapUnlocked() or not mapFrameSafe(map) then return false end
    if self.liveMapMaskObserverFrame == map then return true end
    if type(hooksecurefunc) ~= "function" or type(map.SetMaskTexture) ~= "function" then return false end
    local owner = self
    local ok = pcall(hooksecurefunc, map, "SetMaskTexture", function(frame, asset)
        if not mapOrdinary(frame) or frame ~= owner.liveMapMaskObserverFrame then return end
        -- The wrapper is synchronous. Ignore only our exact ordinary write;
        -- a nested or later foreign write supersedes our mask lease.
        local ordinary = mapAsset(asset)
        if ordinary and owner.liveMapMaskWriting ~= nil and asset == owner.liveMapMaskWriting then return end
        owner.liveMapMaskExternalSeen = true
        owner.liveMapMaskObserved = ordinary and asset or nil
        local lease = owner.liveMapLease
        if lease and lease.mask and lease.map == frame then
            lease.mask.external = true
            owner.liveMapMaskReason = "external-mask-change"
        end
    end)
    if not ok then return false end
    self.liveMapMaskObserverFrame = map
    self.liveMapMaskObserved = nil
    self.liveMapMaskExternalSeen = false
    return true
end

function NativeAccess:CaptureLiveMapMask(lease)
    self.liveMapStockPolicyReason="not-needed"
    if not lease.trim then return nil, "fixed-layout-required" end
    if not self:InstallLiveMapMaskObserver() then return nil, "mask-observer-unavailable" end
    local map = lease.map
    local asset = self.liveMapMaskObserved
    -- Some clients may expose an additional getter. Do not assume it exists.
    if type(map.GetMaskTexture) == "function" then
        local ok, observed = pcall(map.GetMaskTexture, map)
        if not ok or not mapAsset(observed) then
            self.liveMapMaskObserved = nil
            self.liveMapMaskExternalSeen = true
            self.liveMapStockPolicyReason="restricted-getter"
            return nil, "mask-getter-restricted-or-invalid"
        end
        asset = observed
        self.liveMapMaskObserved = asset
    end
    if not mapAsset(asset) then
        -- Do not replace a restricted/invalid external token. Stock policy
        -- is deliberately separate from an exact capture and never claims it.
        if not self.liveMapMaskExternalSeen then
            local eligible,reason=stockMapMaskPolicy(lease)
            self.liveMapStockPolicyReason=reason
            if eligible then
                return {asset=FOREVER_STOCK_MASK, stockPolicy=true}, "stock-mask-policy-captured"
            end
        else
            self.liveMapStockPolicyReason="external-token-unavailable"
        end
        return nil, "mask-restore-token-unobserved"
    end
    return {asset=asset}, "mask-token-captured"
end

function NativeAccess:WriteLiveMapMask(lease, asset)
    if not mapUnlocked() or not mapFrameSafe(lease.map) or not mapAsset(asset)
        or lease.map ~= self.liveMapMaskObserverFrame then return false end
    self.liveMapMaskWriting = asset
    local ok = pcall(lease.map.SetMaskTexture, lease.map, asset)
    self.liveMapMaskWriting = nil
    return ok
end

-- Only named addon launchers from the public LibDBIcon registry and the
-- native addon-only compartment are eligible. Do not enumerate children or
-- alter another addon's saved hide preference. Hide removes the hit region.
local function captureMapLauncher(button, parent, expectedName, compartment)
    if not mapFrameSafe(button) then return nil, false end
    local ok, token, valid = pcall(function()
        local owner, name, kind, shown = button:GetParent(), button:GetName(), button:GetObjectType(), button:IsShown()
        if not mapOrdinary(owner) or owner ~= parent or not mapOrdinary(name) or name ~= expectedName
            or not mapOrdinary(kind) or (kind ~= "Button" and not (compartment and kind == "DropdownButton"))
            or not mapOrdinary(shown) or type(shown) ~= "boolean" then return nil, false end
        if not shown then return nil, true end
        return {button=button, parent=parent}, true
    end)
    return ok and token or nil, ok and valid == true
end

local function mapLeaseParentSafeContainer(container, frame)
    if not mapFrameSafe(container) or not mapFrameSafe(frame) then return false end
    local ok, owner = pcall(container.GetParent, container)
    return ok and mapOrdinary(owner) and owner == frame
end

local function captureMapLaunchers(lease)
    local tokens, rejected = {}, 0
    local compartment = captureMapLauncher(AddonCompartmentFrame, lease.frame, "AddonCompartmentFrame", true)
    if compartment then tokens[#tokens+1] = compartment end
    local ok, library, names = pcall(function()
        if not mapOrdinary(LibStub) or type(LibStub) ~= "table" or type(LibStub.GetLibrary) ~= "function" then return end
        local lib = LibStub:GetLibrary("LibDBIcon-1.0", true)
        if not mapOrdinary(lib) or type(lib) ~= "table" or type(lib.GetButtonList) ~= "function"
            or type(lib.GetMinimapButton) ~= "function" then return end
        return lib, lib:GetButtonList()
    end)
    if not ok or not mapOrdinary(names) or type(names) ~= "table" or not mapNumber(#names, 0, 128, true) then
        return tokens, "registry-unavailable"
    end
    local seen = {}
    for i=1,#names do
        local name = names[i]
        if mapOrdinary(name) and type(name) == "string" and #name > 0 and #name <= 128 and not seen[name] then
            seen[name] = true
            local found, button = pcall(library.GetMinimapButton, library, name)
            if found then
                local parentOK, parent = false, nil
                if mapFrameSafe(button) then parentOK, parent = pcall(button.GetParent, button) end
                local container = lease.frame.MinimapContainer
                local accepted = parentOK and mapOrdinary(parent) and (parent == lease.map
                    or parent == lease.frame or (mapOrdinary(container) and container ~= nil and parent == container
                        and mapLeaseParentSafeContainer(container, lease.frame))
                    or (mapOrdinary(MinimapBackdrop) and MinimapBackdrop ~= nil and parent == MinimapBackdrop
                        and mapLeaseParentSafeContainer(MinimapBackdrop, lease.map)))
                local token, known
                if accepted then token, known = captureMapLauncher(button, parent, "LibDBIcon10_" .. name, false) end
                if token then tokens[#tokens+1] = token end
                if not known then rejected = rejected + 1 end
            else
                rejected = rejected + 1
            end
        else
            rejected = rejected + 1
        end
    end
    return tokens, rejected > 0 and "registry-partial" or "registry-captured"
end

local function mapFont(path, size, flags)
    return mapOrdinary(path) and type(path) == "string" and #path > 0 and #path <= 512
        and mapNumber(size, 1, 100) and mapOrdinary(flags)
        and (flags == nil or (type(flags) == "string" and #flags <= 128))
end

local function captureMapTerrainFit(lease)
    local ok, w, h, childScale, clusterScale = pcall(function()
        return lease.map:GetWidth(), lease.map:GetHeight(), lease.map:GetEffectiveScale(), lease.frame:GetEffectiveScale()
    end)
    if not ok or not mapNumber(w, 1, 2000) or not mapNumber(h, 1, 2000)
        or not mapNumber(childScale, 0.001, 100) or not mapNumber(clusterScale, 0.001, 100) then return end
    local ratio = childScale / clusterScale
    local width, height = w * ratio * lease.fitScale, h * ratio * lease.fitScale
    if mapNumber(width, 1, 2000) and mapNumber(height, 1, 2000) then
        lease.terrainWidth, lease.terrainHeight = width, height
    end
end

local function captureMapZoneFont(lease)
    local ok, token = pcall(function()
        local region, button = MinimapZoneText, lease.frame.ZoneTextButton
        if not mapFrameSafe(region) or not mapFrameSafe(button) then return nil end
        local owner, parent, kind = region:GetParent(), button:GetParent(), region:GetObjectType()
        if not mapOrdinary(owner) or owner ~= button or not mapOrdinary(parent) or parent ~= lease.frame
            or not mapOrdinary(kind) or kind ~= "FontString" then return nil end
        local path, size, flags = region:GetFont()
        local theme = _G[Logres.Theme.activeQuest.titleFont]
        if not mapOrdinary(theme) or not theme then return nil end
        local targetPath, targetSize, targetFlags = theme:GetFont()
        local height = region:GetHeight()
        if not mapFont(path,size,flags) or not mapFont(targetPath,targetSize,targetFlags)
            or not mapNumber(height, 1, 100) or type(region.SetFont) ~= "function" then return nil end
        -- Keep native text, PvP/faction color, tooltips, and world-map click.
        -- The compact title face is bounded to the stock label height.
        return {region=region, parent=button, path=path, size=size, flags=flags,
            targetPath=targetPath, targetSize=math.min(targetSize, height, 12), targetFlags=targetFlags}
    end)
    if not ok or not token then return nil, "zone-font-unavailable" end
    return token, "zone-font-captured"
end

local function writeMapZoneFont(region, path, size, flags)
    local result = region:SetFont(path, size, flags)
    -- FontString implementations may return nil (void). Explicit false or
    -- restricted results are not treated as successful.
    if not mapOrdinary(result) or result == false then error("zone-font-write-failed") end
end

local function mapLeaseParentSafe(region, parent)
    if not mapFrameSafe(region) or not mapFrameSafe(parent) then return false end
    local ok, current = pcall(region.GetParent, region)
    return ok and mapOrdinary(current) and current == parent
end

-- P0529: independent, reversible geometry of the source-identified native
-- MinimapContainer and native zone header. Only a centered, square-sized
-- fixed layout with fully captured ordinary geometry is eligible. Shape
-- remains a separate mask lease; exact token preferred, P0530 stock policy bounded.
local function captureMapPoints(frame, allowedParent)
    local count = frame:GetNumPoints()
    if not mapNumber(count, 1, 8, true) then return nil end
    local points = {}
    for i=1,count do
        local p, rel, rp, x, y = frame:GetPoint(i)
        if not mapOrdinary(p) or not mapOrdinary(rel) or not mapOrdinary(rp)
            or type(p) ~= "string" or not MAP_POINTS[p] or type(rp) ~= "string" or not MAP_POINTS[rp]
            or (rel ~= allowedParent and rel ~= nil) or not mapNumber(x,-100000,100000)
            or not mapNumber(y,-100000,100000) then return nil end
        points[i] = {p,rel,rp,x,y}
    end
    return points
end

local function captureMapHeaderTexture(region, button)
    if not mapLeaseParentSafe(region, button) then return nil end
    local kind, atlas = region:GetObjectType(), region:GetAtlas()
    if not mapOrdinary(kind) or kind ~= "Texture" or not mapOrdinary(atlas)
        or type(atlas) ~= "string" or atlas:lower() ~= "ui-hud-minimap-header-button" then return nil end
    local r,g,b,a = region:GetVertexColor()
    if not mapNumber(r,0,1) or not mapNumber(g,0,1) or not mapNumber(b,0,1) or not mapNumber(a,0,1) then return nil end
    return {region=region,parent=button,r=r,g=g,b=b,a=a}
end

local function captureMapIndependentLayout(lease)
    if not lease.trim or not lease.zoneFont then return nil, "fixed-layout-and-header-required" end
    local ok, token, reason = pcall(function()
        local container, map, frame = lease.frame.MinimapContainer, lease.map, lease.frame
        if not mapLeaseParentSafe(container,frame) or not mapLeaseParentSafe(map,container)
            or not mapOrdinary(container.Minimap) or container.Minimap ~= map then return nil, "container-identity-unavailable" end
        local mp = captureMapPoints(map,container)
        if not mp or #mp ~= 1 or mp[1][1] ~= "CENTER" or mp[1][3] ~= "CENTER"
            or mp[1][4] ~= 0 or mp[1][5] ~= 0 then return nil, "terrain-not-centered" end
        local cp = captureMapPoints(container,frame)
        local cs = container:GetScale()
        local mw,mh = lease.terrainWidth,lease.terrainHeight
        if not cp or not mapNumber(cs,0.1,10) or not mapNumber(mw,1,2000) or not mapNumber(mh,1,2000)
            or math.abs(mw-mh)>1 then return nil, "terrain-geometry-unavailable" end
        local factor = math.min(lease.viewWidth/mw,lease.viewHeight/mh)
        local target = cs*factor
        if not mapNumber(factor,0.5,2) or not mapNumber(target,0.1,3) then return nil, "terrain-fit-out-of-range" end
        local z=lease.zoneFont
        local button,region = z.parent,z.region
        if not mapLeaseParentSafe(button,frame) or not mapLeaseParentSafe(region,button) then return nil,"header-identity-unavailable" end
        local bp,rp = captureMapPoints(button,frame),captureMapPoints(region,button)
        local bw,bh,rw,rh = button:GetWidth(),button:GetHeight(),region:GetWidth(),region:GetHeight()
        local bs,rs,fs = button:GetEffectiveScale(),region:GetEffectiveScale(),frame:GetEffectiveScale()
        if not bp or not rp or not mapNumber(bw,1,1000) or not mapNumber(bh,1,100)
            or not mapNumber(rw,1,1000) or not mapNumber(rh,1,100)
            or not mapNumber(bs,0.001,100) or not mapNumber(rs,0.001,100) or not mapNumber(fs,0.001,100)
            or math.abs(bs/fs-1)>0.001 or math.abs(rs/bs-1)>0.001 then return nil,"header-geometry-unavailable" end
        local base, hover = captureMapHeaderTexture(button.StateTexture,button),captureMapHeaderTexture(button.AddTexture,button)
        if not base or not hover then return nil,"header-art-unavailable" end
        -- The native clock and calendar are adjacent to this button. Keep
        -- dedicated horizontal space for tracking (left) and clock/calendar (right).
        local scale=lease.fitScale
        local headerW=280/scale
        local labelW=230/scale
        if not mapNumber(headerW,120,424) or not mapNumber(labelW,90,336) or bh*scale>32 then return nil,"header-fit-out-of-range" end
        return {container=container,frame=frame,points=cp,scale=cs,targetScale=target,
            width=mw*factor,height=mh*factor,button=button,buttonPoints=bp,buttonWidth=bw,buttonHeight=bh,
            region=region,regionPoints=rp,regionWidth=rw,regionHeight=rh,
            targetButtonWidth=headerW,targetRegionWidth=labelW,headerTextures={base,hover}},"independent-layout-captured"
    end)
    if not ok then return nil,"independent-layout-capture-failed" end
    return token,reason
end

-- P0530: move the known native day/night and coordinate displays into the
-- footer. Preserve native content and scripts; no invisible click regions.
local function captureMapFooter(lease)
    local t=lease.independentLayout
    if not t then return nil,"footer-layout-required" end
    local function capture(frame, relative, width, height, x)
        if not mapLeaseParentSafe(frame,t.container) then return nil end
        local points=captureMapPoints(frame,relative)
        local w,h,scale=frame:GetWidth(),frame:GetHeight(),frame:GetScale()
        local effective,rootEffective=frame:GetEffectiveScale(),lease.frame:GetEffectiveScale()
        if not points or not mapNumber(w,1,500) or not mapNumber(h,1,500)
            or not mapNumber(scale,0.1,10) or not mapNumber(effective,0.001,100)
            or not mapNumber(rootEffective,0.001,100) then return nil end
        local projected=effective/rootEffective*lease.fitScale*t.targetScale/t.scale
        local factor=math.min(width/(w*projected),height/(h*projected))
        local target=scale*factor
        local targetEffective=projected*factor
        if not mapNumber(target,0.05,3) or not mapNumber(targetEffective,0.05,5) then return nil end
        return {frame=frame,parent=t.container,points=points,scale=scale,targetScale=target,
            targetEffective=targetEffective,x=x}
    end
    local tokens={}
    local ok,diel=pcall(function()
        local d=lease.frame.DielFrame
        if not mapLeaseParentSafe(d,t.container) or not mapLeaseParentSafe(d.Background,d) then return nil end
        local kind,atlas=d:GetObjectType(),d.Background:GetAtlas()
        if not mapOrdinary(kind) or kind~="Frame" or not mapOrdinary(atlas) or type(atlas)~="string"
            or (atlas:lower()~="ui-hud-minimap-daycycle" and atlas:lower()~="ui-hud-minimap-nightcycle") then return nil end
        return capture(d,t.container,22,22,30)
    end)
    if ok and diel then tokens[#tokens+1]=diel end
    local coordOK,coords=pcall(function()
        local c=t.container.PlayerCoords
        if not mapLeaseParentSafe(c,t.container) or not mapLeaseParentSafe(c.CoordText,c) then return nil end
        local kind,textKind=c:GetObjectType(),c.CoordText:GetObjectType()
        if not mapOrdinary(kind) or kind~="Frame" or not mapOrdinary(textKind) or textKind~="FontString" then return nil end
        return capture(c,lease.map,96,18,298)
    end)
    if coordOK and coords then tokens[#tokens+1]=coords end
    if #tokens==0 then return nil,"footer-owners-unavailable" end
    return {tokens=tokens,centerZoom=coordOK and coords~=nil},#tokens==2 and "footer-captured" or "footer-partial"
end

local function restoreMapPoints(frame, points, fallback)
    local ok=pcall(function()
        frame:ClearAllPoints()
        for _,p in ipairs(points) do frame:SetPoint(p[1],p[2],p[3],p[4],p[5]) end
    end)
    if not ok then
        -- Retain the lease and an explicit usable anchor for a later retry.
        pcall(function() frame:ClearAllPoints();frame:SetPoint(fallback[1],fallback[2],fallback[3],fallback[4],fallback[5]) end)
        error("independent-anchor-restore-failed")
    end
end

local function applyMapIndependentLayout(lease, shell)
    local t=lease.independentLayout
    t.containerTouched=true
    t.container:SetScale(t.targetScale)
    t.container:ClearAllPoints()
    t.container:SetPoint("CENTER",shell.viewport,"CENTER",0,0)
    t.buttonTouched=true
    t.button:SetSize(t.targetButtonWidth,t.buttonHeight)
    t.button:ClearAllPoints()
    t.button:SetPoint("TOPLEFT",shell.root,"TOPLEFT",60/lease.fitScale,-8/lease.fitScale)
    t.regionTouched=true
    t.region:SetSize(t.targetRegionWidth,t.regionHeight)
    t.region:ClearAllPoints()
    t.region:SetPoint("LEFT",t.button,"LEFT",4,0)
    for _,v in ipairs(t.headerTextures) do
        v.touched=true
        -- Decorative texture only. The visible native label, button and
        -- hover/click/PvP scripts remain native; vertex alpha is independent
        -- of the native hover animation's alpha setter.
        v.region:SetVertexColor(v.r,v.g,v.b,0)
    end
    lease.terrainWidth,lease.terrainHeight=t.width,t.height
end

local function applyMapFooter(lease,shell)
    for _,v in ipairs(lease.footer.tokens) do
        v.touched=true
        v.frame:SetScale(v.targetScale)
        v.frame:ClearAllPoints()
        v.frame:SetPoint("CENTER",shell.root,"BOTTOMLEFT",v.x/v.targetEffective,14/v.targetEffective)
    end
end

-- P0529 explicit incident-only, bounded named button inventory. Never use
-- this evidence as a suppression list. Skip protected/restricted surfaces.
function NativeAccess:CaptureLiveMapButtonAudit()
    local lease=self.liveMapLease
    if not lease or not mapUnlocked() then return "unavailable",0,0,{} end
    local names,unnamed,skipped={},0,0
    local roots={lease.frame,lease.map}
    local container=lease.frame.MinimapContainer
    if mapLeaseParentSafe(container,lease.frame) then roots[#roots+1]=container end
    if mapLeaseParentSafe(MinimapBackdrop,lease.map) then roots[#roots+1]=MinimapBackdrop end
    for _,parent in ipairs(roots) do
        if mapFrameSafe(parent) then
            local ok,children=pcall(function()
                local n=parent:GetNumChildren()
                if not mapNumber(n,0,128,true) then return nil end
                return {parent:GetChildren()}
            end)
            if ok and mapOrdinary(children) and type(children)=="table" and #children<=128 then
                for _,button in ipairs(children) do
                    if mapLeaseParentSafe(button,parent) then
                        local good,name=pcall(function()
                            local kind=button:GetObjectType()
                            if not mapOrdinary(kind) or (kind~="Button" and kind~="DropdownButton" and kind~="CheckButton") then return false end
                            local shown=button:IsShown()
                            if not mapOrdinary(shown) or shown~=true then return false end
                            local n=button:GetName()
                            if not mapOrdinary(n) then return nil end
                            if n==nil and type(button.GetDebugName)=="function" then n=button:GetDebugName() end
                            if mapOrdinary(n) and type(n)=="string" and #n>0 and #n<=72
                                and n:match("^[%w _%-%./:]+$") then return n end
                            return nil
                        end)
                        if good and type(name)=="string" then
                            if #names<32 then names[#names+1]=name else skipped=skipped+1 end
                        elseif good and name==nil then unnamed=unnamed+1
                        elseif not good then skipped=skipped+1 end
                    else skipped=skipped+1 end
                end
            else skipped=skipped+1 end
        else skipped=skipped+1 end
    end
    table.sort(names)
    return skipped>0 and "partial" or "captured",#names,unnamed,names
end

-- P0532: exact native Button identities only. Parking in a hidden parent
-- prevents native mouseover Show calls from recreating the duplicate hit areas.
-- Preserve anchors, scripts and button enabled state (native wheel calls Click).
local function captureMapPark(button,parent)
    local ok,t=pcall(function()
        if not mapLeaseParentSafe(button,parent) then return nil end
        local kind,shown,strata,level=button:GetObjectType(),button:IsShown(),button:GetFrameStrata(),button:GetFrameLevel()
        local points,scale=captureMapPoints(button,parent),button:GetScale()
        if not mapOrdinary(kind) or kind~="Button" or not mapOrdinary(shown) or type(shown)~="boolean"
            or not mapOrdinary(strata) or type(strata)~="string" or not MAP_STRATA[strata] or not mapNumber(level,0,10000,true)
            or not points or not mapNumber(scale,0.05,10) or type(button.SetParent)~="function" then return nil end
        return {button=button,parent=parent,shown=shown,strata=strata,level=level,points=points,scale=scale}
    end)
    return ok and t or nil
end

-- Single authorized parent mutation, on a previously captured exact button.
-- Restoration refuses a foreign owner rather than overwriting another addon.
local function writeMapParkParent(token,from,to)
    if not mapUnlocked() or not mapLeaseParentSafe(token.button,from) or not mapFrameSafe(to) then error("park-owner-unavailable") end
    token.button:SetParent(to)
end

local function captureMapZoomParking(lease,shell)
    if not lease.independentLayout or not shell.nativeParking or not shell.minus or not shell.plus then return nil end
    local ok,a,b=pcall(function()
        return captureMapPark(lease.map.ZoomIn,lease.map),captureMapPark(lease.map.ZoomOut,lease.map)
    end)
    if ok and a and b and a.button~=b.button then return {a,b} end
end

local function mapLocationModel()
    local ok,model=pcall(function()
        if type(GetMinimapZoneText)~="function" or type(ToggleWorldMap)~="function" or not C_PvP or type(C_PvP.GetZonePVPInfo)~="function" then return nil end
        local name=GetMinimapZoneText()
        local pvp,_,faction=C_PvP.GetZonePVPInfo()
        if not mapOrdinary(name) or type(name)~="string" or #name==0 or #name>256
            or not mapOrdinary(pvp) or (pvp~=nil and type(pvp)~="string")
            or not mapOrdinary(faction) or (faction~=nil and type(faction)~="string") then return nil end
        -- Gold/ivory for ordinary names; territory distinctions remain meaningful.
        local colors={friendly={0.55,0.88,0.55},hostile={1,0.42,0.35},contested={0.94,0.84,0.62},
            sanctuary={0.55,0.78,1},arena={1,0.42,0.35},combat={1,0.42,0.35}}
        local c=colors[pvp] or {0.94,0.84,0.62}
        local zone,subzone
        if type(GetZoneText)=="function" then zone=GetZoneText() end
        if type(GetSubZoneText)=="function" then subzone=GetSubZoneText() end
        if not mapOrdinary(zone) or (zone~=nil and type(zone)~="string") then zone=nil end
        if not mapOrdinary(subzone) or (subzone~=nil and type(subzone)~="string") then subzone=nil end
        return {name=name,zone=zone,subzone=subzone,pvp=pvp,faction=faction,r=c[1],g=c[2],b=c[3]}
    end)
    return ok and model or nil
end

local function captureMapLocationParking(lease,shell,zoneEvents)
    if not zoneEvents or not lease.independentLayout or not shell.locationHeader or not shell.nativeParking then return nil end
    local model=mapLocationModel()
    local token=captureMapPark(lease.independentLayout.button,lease.frame)
    if model and token and token.shown then return token,model end
end

local function parkMapControl(token,park)
    token.touched=true
    writeMapParkParent(token,token.parent,park)
end

local function restoreMapControl(token,park)
    if not token.touched then return end
    -- A failed SetParent can leave either the original or the parked owner.
    if mapLeaseParentSafe(token.button,park) then writeMapParkParent(token,park,token.parent)
    elseif not mapLeaseParentSafe(token.button,token.parent) then error("park-foreign-owner") end
end
local function finishMapControl(token)
    if not token.touched then return end
    if not mapLeaseParentSafe(token.button,token.parent) then error("park-restore-owner-unavailable") end
    token.button:SetScale(token.scale)
    restoreMapPoints(token.button,token.points,token.points[1])
    token.button:SetFrameStrata(token.strata)
    token.button:SetFrameLevel(token.level)
    if token.shown then token.button:Show() else token.button:Hide() end
    token.touched=false
end

-- Standard de-facto addon geometry interface. Do not change Questie/HBD
-- pins, saved variables, scripts, or force refresh by resetting its map.
local function captureMapShapeProvider(lease)
    if not lease.mask or lease.mask.external then return nil end
    local prior=_G.GetMinimapShape
    if not mapOrdinary(prior) or (prior~=nil and type(prior)~="function") then return nil end
    return {prior=prior}
end
local function publishMapShape(lease)
    local t=lease.shapeProvider
    if not t or not lease.mask.touched or lease.mask.external or not mapOrdinary(_G.GetMinimapShape) or _G.GetMinimapShape~=t.prior then return end
    t.provider=function(...)
        if t.active and not lease.mask.external then return "SQUARE" end
        if t.prior then return t.prior(...) end
        return "ROUND"
    end
    t.active=true
    _G.GetMinimapShape=t.provider
end
local function releaseMapShape(lease)
    local t=lease.shapeProvider
    if not t then return end
    t.active=false
    if t.provider and mapOrdinary(_G.GetMinimapShape) and _G.GetMinimapShape==t.provider then _G.GetMinimapShape=t.prior end
end

-- P0533: a deliberately bounded decorative palette lease. The named
-- tracking textures and Diel background retain native atlases, visibility,
-- hover/press updates and scripts. The coordinate string remains native.
local function captureMapPalette(lease)
    if not lease.independentLayout then return {} end
    local tokens={}
    local function tint(region,parent,atlases,r,g,b)
        if not mapLeaseParentSafe(region,parent) then return end
        local kind,atlas=region:GetObjectType(),region:GetAtlas()
        if not mapOrdinary(kind) or kind~="Texture" or not mapOrdinary(atlas)
            or type(atlas)~="string" or not atlases[atlas:lower()] then return end
        local a1,a2,a3,a4=region:GetVertexColor()
        if not mapNumber(a1,0,1) or not mapNumber(a2,0,1) or not mapNumber(a3,0,1) or not mapNumber(a4,0,1) then return end
        tokens[#tokens+1]={region=region,parent=parent,r=a1,g=a2,b=a3,a=a4,targetR=r,targetG=g,targetB=b,kind="texture"}
    end
    pcall(function()
        local tracking=lease.frame.Tracking
        if not mapLeaseParentSafe(tracking,lease.frame) or not mapLeaseParentSafe(tracking.Button,tracking) then return end
        local button=tracking.Button
        local atlases={["ui-hud-minimap-tracking-button"]=true}
        tint(button.StateTexture,button,atlases,1,0.85,0.61)
        tint(button.AddTexture,button,atlases,1,0.85,0.61)
    end)
    pcall(function()
        local clock,region=TimeManagerClockButton,TimeManagerClockTicker
        if not mapLeaseParentSafe(clock,lease.frame) or not mapLeaseParentSafe(region,clock) then return end
        local k=region:GetObjectType()
        if not mapOrdinary(k) or k~="FontString" then return end
        local r,g,b,a=region:GetTextColor()
        if not mapNumber(r,0,1) or not mapNumber(g,0,1) or not mapNumber(b,0,1) or not mapNumber(a,0,1) then return end
        tokens[#tokens+1]={region=region,parent=clock,r=r,g=g,b=b,a=a,targetR=0.94,targetG=0.84,targetB=0.62,kind="text"}
    end)
    for _,v in ipairs(lease.footer and lease.footer.tokens or {}) do
        pcall(function()
            if v.frame==lease.frame.DielFrame then
                tint(v.frame.Background,v.frame,{["ui-hud-minimap-daycycle"]=true,["ui-hud-minimap-nightcycle"]=true},1,0.89,0.68)
            elseif v.frame==lease.independentLayout.container.PlayerCoords then
                local region=v.frame.CoordText
                if not mapLeaseParentSafe(region,v.frame) then return end
                local kind=region:GetObjectType()
                if not mapOrdinary(kind) or kind~="FontString" then return end
                local r,g,b,a=region:GetTextColor()
                if not mapNumber(r,0,1) or not mapNumber(g,0,1) or not mapNumber(b,0,1) or not mapNumber(a,0,1) then return end
                tokens[#tokens+1]={region=region,parent=v.frame,r=r,g=g,b=b,a=a,targetR=0.94,targetG=0.84,targetB=0.62,kind="text"}
            end
        end)
    end
    return tokens
end
local function writeMapPalette(t,restoring)
    if not mapUnlocked() or not mapLeaseParentSafe(t.region,t.parent) then error("palette-owner-unavailable") end
    local r,g,b=t.targetR,t.targetG,t.targetB
    if restoring then r,g,b=t.r,t.g,t.b end
    if t.kind=="texture" then t.region:SetVertexColor(r,g,b,t.a)
    else t.region:SetTextColor(r,g,b,t.a) end
end

-- P0540: source-identified native utility artwork. Keep the actual controls,
-- their scripts, menu state, native mail visibility and calendar alert layers.
-- Capture all original vertex colours before changing a single texture.
local function captureMapUtilityArt(lease)
    if not lease.independentLayout then return {} end
    local out={}
    local function capture(key,frame,parent,kind,regions,asset,w,h)
        if not mapLeaseParentSafe(frame,parent) or type(frame.CreateTexture)~="function" then return end
        local actual=frame:GetObjectType()
        if not mapOrdinary(actual) or actual~=kind then return end
        local parts={}
        for _,v in ipairs(regions) do
            local region,expected=v[1],v[2]
            if not mapLeaseParentSafe(region,frame) then return end
            local atlas,k=region:GetAtlas(),region:GetObjectType()
            if not mapOrdinary(atlas) or type(atlas)~="string" or atlas:lower()~=expected
                or not mapOrdinary(k) or k~="Texture" then return end
            local r,g,b,a=region:GetVertexColor()
            if not mapNumber(r,0,1) or not mapNumber(g,0,1) or not mapNumber(b,0,1) or not mapNumber(a,0,1) then return end
            parts[#parts+1]={region=region,r=r,g=g,b=b,a=a}
        end
        out[#out+1]={key=key,frame=frame,parent=parent,parts=parts,asset=asset,w=w,h=h}
    end
    pcall(function()
        local t=lease.frame.Tracking
        if not mapLeaseParentSafe(t,lease.frame) then return end
        local button=t.Button
        if not mapLeaseParentSafe(button,t) then return end
        capture("tracking",button,t,"DropdownButton",{{button.StateTexture,"ui-hud-minimap-tracking-button"},
            {button.AddTexture,"ui-hud-minimap-tracking-button"}},"chart_tracking.tga",23,23)
    end)
    pcall(function()
        local button=GameTimeFrame
        if not mapLeaseParentSafe(button,lease.frame) then return end
        capture("calendar",button,lease.frame,"Button",{{button.StateTexture,"ui-hud-minimap-calendar-button"},
            {button.AddTexture,"ui-hud-minimap-calendar-button"}},"chart_calendar.tga",23,23)
    end)
    pcall(function()
        local indicator=lease.frame.IndicatorFrame
        if not mapLeaseParentSafe(indicator,lease.frame) then return end
        local mail=indicator.MailFrame
        if not mapLeaseParentSafe(mail,indicator) then return end
        -- Camelot has a static MailIcon; animated/foreign owners stay stock.
        local anim,reminder=mail.NewMailAnim,mail.MailReminderAnim
        if not mapOrdinary(anim) or anim~=nil or not mapOrdinary(reminder) or reminder~=nil then return end
        capture("mail",mail,indicator,"Frame",{{mail.MailIcon,"ui-hud-minimap-mail-icon"}},"chart_mail.tga",28,22)
    end)
    return out
end

local function restoreMapUtilityArt(t)
    if not t.touched then return end
    if not mapUnlocked() or not mapLeaseParentSafe(t.frame,t.parent) then error("utility-owner-unavailable") end
    local success=true
    for _,v in ipairs(t.parts) do
        if v.touched then
            if not mapLeaseParentSafe(v.region,t.frame) then success=false
            else
                local ok=pcall(v.region.SetVertexColor,v.region,v.r,v.g,v.b,v.a)
                if ok then v.touched=false else success=false end
            end
        end
    end
    -- Do not remove visible replacement art until native restoration succeeds.
    if not success then error("utility-restore-failed") end
    if t.art then t.art:Hide() end
    t.touched=false
end

local function applyMapUtilityArt(owner,t)
    if not mapUnlocked() or not mapLeaseParentSafe(t.frame,t.parent) then return end
    owner.liveMapUtilityArt=owner.liveMapUtilityArt or {}
    local cached=owner.liveMapUtilityArt[t.key]
    if cached and cached.frame~=t.frame then return end -- bounded allocation, foreign owner retained
    if not cached then
        local art=t.frame:CreateTexture(nil,"BACKGROUND",nil,0)
        art:Hide()
        cached={frame=t.frame,art=art};owner.liveMapUtilityArt[t.key]=cached
    end
    t.art=cached.art
    -- SetTexture has a documented success boolean. Never hide native art if
    -- the addon asset was rejected. A texture is not an input-owning frame.
    local loaded=t.art:SetTexture(Logres.Theme.mediaRoot.."Compass\\"..t.asset)
    if not mapOrdinary(loaded) or loaded~=true then return end
    t.art:SetSize(t.w,t.h)
    t.art:ClearAllPoints()
    t.art:SetPoint("CENTER",t.frame,"CENTER",0,0)
    t.touched=true
    t.art:Show()
    for _,v in ipairs(t.parts) do
        if not mapLeaseParentSafe(v.region,t.frame) then error("utility-region-unavailable") end
        v.touched=true
        v.region:SetVertexColor(v.r,v.g,v.b,0)
    end
end

-- P0533: ordinary left drag on the actual terrain, without a covering
-- click plane, drag registration changes, or mutation of Questie pin frames.
-- Only the recognized stock minimap with three readable script slots is eligible.
local MAP_DRAG_EVENTS={"OnMouseDown","OnMouseUp","OnClick"}
local function mapDragCursor()
    local ok,x,y=pcall(GetCursorPosition)
    if ok and mapNumber(x,-100000,100000) and mapNumber(y,-100000,100000) then return x,y end
end
local function captureMapDirectDrag(lease)
    if not lease.independentLayout or not mapUnlocked() then return nil,"direct-layout-unavailable" end
    local ok,t=pcall(function()
        local map=lease.map
        if map~=Minimap or not mapLeaseParentSafe(map,lease.independentLayout.container)
            or type(map.HasScript)~="function" or type(map.GetScript)~="function" or type(map.SetScript)~="function"
            or type(GetCursorPosition)~="function" then return nil end
        local prior={}
        for _,event in ipairs(MAP_DRAG_EVENTS) do
            local supported=map:HasScript(event)
            if not mapOrdinary(supported) or supported~=true then return nil end
            local fn=map:GetScript(event)
            if not mapOrdinary(fn) or (fn~=nil and type(fn)~="function") then return nil end
            prior[event]=fn
        end
        -- Do not take over another addon's down/up gesture or a foreign
        -- click implementation. XML method bindings may wrap the stock
        -- function, so require both an ordinary binding and stock mixin method.
        local clickMethod=map.OnClick
        local stock=MinimapMixin and MinimapMixin.OnClick
        if prior.OnMouseDown~=nil or prior.OnMouseUp~=nil or type(prior.OnClick)~="function"
            or not mapOrdinary(clickMethod) or not mapOrdinary(stock) or type(stock)~="function"
            or clickMethod~=stock then return nil end
        return {map=map,parent=lease.independentLayout.container,prior=prior,handlers={},touched={},stockClick=prior.OnClick==stock}
    end)
    if ok and t then return t,"direct-captured" end
    return nil,"direct-scripts-unavailable"
end
-- Only this writer can change native minimap script bindings. Check ownership,
-- availability and the current binding before every apply/restore write.
local function writeMapDragScript(t,event,expected,replacement)
    if not mapUnlocked() or t.map~=Minimap or not mapLeaseParentSafe(t.map,t.parent) then error("direct-owner-unavailable") end
    local current=t.map:GetScript(event)
    if not mapOrdinary(current) or current~=expected then error("direct-binding-changed") end
    t.map:SetScript(event,replacement)
end
local function cancelMapDirectDrag(t,shell)
    if not t then return end
    local g=t.gesture
    if g and not g.finished then
        g.finished=true;g.moved=true;g.clickArgs=nil
        if shell.dragging then shell:StopDrag() end
    end
end
local function restoreMapDirectDrag(t,shell)
    if not t then return end
    cancelMapDirectDrag(t,shell)
    t.active=false
    if not next(t.touched) then return end
    if not mapUnlocked() or t.map~=Minimap or not mapLeaseParentSafe(t.map,t.parent) then error("direct-restore-owner-unavailable") end
    for _,event in ipairs(MAP_DRAG_EVENTS) do
        if t.touched[event] then
            local current=t.map:GetScript(event)
            if not mapOrdinary(current) then error("direct-binding-restricted") end
            if current==t.handlers[event] then
                writeMapDragScript(t,event,current,t.prior[event])
            end
            -- A newer foreign binding is never overwritten.
            t.touched[event]=nil
        end
    end
end
local function applyMapDirectDrag(owner,lease,shell)
    local t=lease.directDrag
    if not t then return end
    local function active()
        return t.active and owner.liveMapLease==lease and owner.liveMapRequested and shell.root:IsShown() and mapUnlocked()
    end
    local function dispatch(g,frame)
        if g.dispatched or g.moved then return end
        g.dispatched=true
        -- Preserve exact click arguments for observed bindings. Only the
        -- source-identified stock callback may be called without an observed
        -- click event (StartMoving can suppress a stationary native click).
        local ok
        if g.clickArgs then
            local args=g.clickArgs
            g.clickArgs=nil
            ok=pcall(t.prior.OnClick,frame,(unpack or table.unpack)(args,1,args.n))
        else
            ok=pcall(t.prior.OnClick,frame)
        end
        if ok then shell.directClicks=(shell.directClicks or 0)+1
        else
            shell.directFailures=(shell.directFailures or 0)+1
            owner.liveMapDirectReason="direct-click-dispatch-failed"
            -- Disable our movement handler immediately; retry any failed
            -- binding restoration at the existing native lease release.
            pcall(restoreMapDirectDrag,t,shell)
        end
    end
    t.handlers.OnMouseDown=function(_,button)
        if not mapOrdinary(button) then return end
        cancelMapDirectDrag(t,shell)
        t.gesture=nil
        if not active() or button~="LeftButton" or shell.dragging or shell.moveOverlay:IsShown() then return end
        local x,y=mapDragCursor()
        if not x then return end
        shell:StartDrag()
        if shell.dragging then
            t.gesture={x=x,y=y}
            shell.directDown=(shell.directDown or 0)+1
        end
    end
    t.handlers.OnMouseUp=function(frame,button)
        local g=t.gesture
        if not g or g.finished or not mapOrdinary(button) or button~="LeftButton" then return end
        local x,y=mapDragCursor()
        -- Movement outside the click tolerance or an unavailable sample
        -- must never produce a ping. Stop/save even if the sample failed.
        g.moved=not active() or not x or ((x-g.x)^2+(y-g.y)^2>=16)
        g.finished=true
        shell:StopDrag()
        shell.directUp=(shell.directUp or 0)+1
        if g.moved then
            g.clickArgs=nil
            shell.directDrags=(shell.directDrags or 0)+1
        elseif g.clickArgs or t.stockClick then dispatch(g,frame) end
    end
    t.handlers.OnClick=function(frame,button,...)
        local g=t.gesture
        if t.active and g and mapOrdinary(button) and (button==nil or button=="LeftButton") then
            -- Accept either client event ordering: if Click arrives before
            -- mouse-up, defer until we know whether this was a drag.
            if not g.dispatched and not g.moved then
                g.clickArgs={n=select("#",button,...),button,...}
                if not g.finished and type(IsMouseButtonDown)=="function" then
                    -- Some clients deliver Click before (or instead of) the
                    -- frame's up event. Finish only on an ordinary released
                    -- button sample, never by polling or a global hook.
                    local ok,held=pcall(IsMouseButtonDown,"LeftButton")
                    if ok and mapOrdinary(held) and held==false then t.handlers.OnMouseUp(frame,"LeftButton") end
                end
                if g.finished and active() then dispatch(g,frame) end
            end
            return
        end
        return t.prior.OnClick(frame,button,...)
    end
    for _,event in ipairs(MAP_DRAG_EVENTS) do
        t.touched[event]=true
        writeMapDragScript(t,event,t.prior[event],t.handlers[event])
    end
    t.active=true
end

function NativeAccess:RefreshLiveMapLocation()
    local lease=self.liveMapLease
    if not lease or not lease.locationPark then return end
    local model=mapLocationModel()
    if model then
        lease.locationModel=model
        self.liveMapLocationDeferred=false
        self.liveMapShell:RenderLocation(model)
    else
        -- A temporarily unavailable location is not a user close request.
        -- Never retain a stale title/tooltip. The prepared chart stays usable;
        -- the existing zone and regen events can restore the owned header.
        lease.locationModel=nil
        self.liveMapShell:RenderLocation(nil)
        if self.liveMapPrepared then self.liveMapLocationDeferred=true;return end
        self:RequestLiveMinimap(false,"location-data-unavailable")
    end
end

function NativeAccess:BuildLiveMinimap()
    if self.liveMapShell then return self.liveMapShell end
    local shell = Logres.MinimapPreview:NewLiveShell()
    if not shell or not shell:Build() then return nil end
    local owner = self
    shell.CanDrag = function() return owner.liveMapLease ~= nil and owner.liveMapRequested == true and mapUnlocked() end
    shell.CanWaypointInput = function(_,view)
        local lease=owner.liveMapLease
        return owner.liveMapModifierEvent==true and owner.liveMapRequested==true and not owner.liveMapClosePending
            and not owner.worldMapPriorityOpen and mapUnlocked() and Logres:GetPreference("immersionEnabled")==true
            and lease and lease.map==Minimap and mapFrameSafe(lease.map)
            and (not owner.liveMapPrepared or owner.liveMapVisible==true)
            and (not owner.blipTrial or (owner.blipTrial.clean and not owner.blipTrial.pending))
            and (not view or owner:IsChartBuildSupported(view.build))
            and shell.root:IsShown() and not shell.dragging
            and not (lease.directDrag and lease.directDrag.gesture and not lease.directDrag.gesture.finished)
    end
    shell.CancelMoveMode=function(s)
        if s.CancelWaypointInput then pcall(s.CancelWaypointInput,s) end
        Logres.MinimapPreview.CancelMoveMode(s)
    end
    shell.Hide = function() owner:RequestLiveMinimap(false, "close-button") end
    shell.StepZoom = function(_, delta) owner:StepLiveMinimapZoom(delta) end
    shell.SetZoomLevel = function(_, level) owner:SetLiveMinimapZoom(level) end
    shell.StopDrag = function(s)
        local moving = s.dragging
        Logres.MinimapPreview.StopDrag(s)
        if moving and owner:SaveLiveMinimapPosition() then s.moveSaves=(s.moveSaves or 0)+1 end
    end
    shell.root:SetFrameStrata("MEDIUM")
    shell:ConfigureLiveInputLayers()
    pcall(shell.BuildCleanBlipControls,shell,owner)
    shell.OpenWorldMap=function()
        local lease=owner.liveMapLease
        if lease and lease.locationPark and owner.liveMapRequested and mapUnlocked() and type(ToggleWorldMap)=="function" then ToggleWorldMap() end
    end
    shell.ShowLocationTooltip=function(_,header)
        local lease=owner.liveMapLease
        local m=lease and lease.locationModel
        if not m or not GameTooltip then return end
        GameTooltip:SetOwner(header,"ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(m.zone or m.name)
        if m.subzone and m.subzone~="" and m.subzone~=m.zone then GameTooltip:AddLine(m.subzone) end
        if m.pvp then GameTooltip:AddLine(m.pvp,m.r,m.g,m.b) end
        if m.faction and m.faction~="" then GameTooltip:AddLine(m.faction) end
        GameTooltip:AddLine("Click: world map | Drag: move map",0.94,0.84,0.62)
        GameTooltip:Show()
    end
    shell.HideLocationTooltip=function() if GameTooltip then GameTooltip:Hide() end end
    -- Stock map receives mouse, wheel, ping and tooltip input. No invisible
    -- fixture hit region lies above it. The header/footer remain ours.
    shell.viewport:EnableMouse(false)
    shell.viewport:EnableMouseWheel(false)
    self.liveMapShell = shell
    return shell
end

-- P0620: scale only at an owned chart acquisition. Keep the logical
-- fit, header offsets, marker sizes and native restoration token distinct.
function NativeAccess:ControllerChartFactor(shell)
    local ok,factor=pcall(function()
        local wanted=Logres.Layout and Logres.Layout.GetControllerScaleFactor and Logres.Layout.GetControllerScaleFactor() or 1
        if not mapNumber(wanted,1,1.25) or wanted==1 then return 1 end
        local w,h=UIParent:GetWidth(),UIParent:GetHeight()
        local sw,sh=shell.root:GetWidth(),shell.root:GetHeight()
        if not mapNumber(w,1,100000) or not mapNumber(h,1,100000)
            or not mapNumber(sw,1,100000) or not mapNumber(sh,1,100000) then return 1 end
        -- Craft Journal is a child with up to 56+6*48+16 logical height.
        return math.max(1,math.min(wanted,(w-12)/sw,(h-12)/(sh+360)))
    end)
    return ok and mapNumber(factor,1,1.25) and factor or 1
end

function NativeAccess:SaveLiveMinimapPosition()
    local shell = self.liveMapShell
    if not shell or not Logres.db or not Logres.db.meta then return end
    local ok, x, y, w, h = pcall(function()
        local cx, cy = shell.root:GetCenter()
        local factor=shell.presentationScale or 1
        if not mapNumber(cx,-100000,100000) or not mapNumber(cy,-100000,100000) then return nil end
        return cx*factor, cy*factor, UIParent:GetWidth(), UIParent:GetHeight()
    end)
    if ok and mapNumber(w, 1, 100000) and mapNumber(h, 1, 100000)
        and mapNumber(x, 0, w) and mapNumber(y, 0, h) then
        Logres.db.meta.minimapPosition = { x = x / w, y = y / h }
        return true
    end
end

function NativeAccess:PlaceLiveMinimapShell(shell)
    local pos = Logres.db and Logres.db.meta and Logres.db.meta.minimapPosition
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    local sw, sh = shell.root:GetWidth(), shell.root:GetHeight()
    if not mapNumber(sw, 1, 100000) or not mapNumber(sh, 1, 100000)
        or not mapNumber(w, sw, 100000) or not mapNumber(h, sh, 100000) then return false end
    -- Clamp even the first open. A display too small for the full shell
    -- cannot safely host the native controls; keep stock available instead.
    local x, y = w / 2 - 210, h / 2 + 60
    if type(pos) == "table" and mapNumber(pos.x, 0, 1) and mapNumber(pos.y, 0, 1) then
        x, y = pos.x * w, pos.y * h
    end
    local factor=shell.presentationScale or 1
    if not mapNumber(factor,1,1.25) then return false end
    sw,sh=sw*factor,sh*factor
    if w<sw or h<sh then return false end
    x = math.max(sw / 2, math.min(w - sw / 2, x))
    local bottomReserve=factor>1 and 360*factor+6 or 0
    y = math.max(sh / 2+bottomReserve, math.min(h - sh / 2, y))
    if y>h-sh/2 then return false end
    shell.root:ClearAllPoints()
    shell.root:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x/factor, y/factor)
    return true
end

function NativeAccess:UpdateLiveMapMoveMode()
    local shell=self.liveMapShell
    if not shell then return end
    local active=false
    if self.liveMapModifierEvent and self.liveMapLease and self.liveMapRequested and mapUnlocked()
        and type(IsAltKeyDown)=="function" then
        local ok,held=pcall(IsAltKeyDown)
        active=ok and mapOrdinary(held) and held==true
    end
    local direct=self.liveMapLease and self.liveMapLease.directDrag
    -- Never switch input planes halfway through a native terrain gesture.
    if direct and direct.gesture and not direct.gesture.finished then active=false end
    if self.blipTrial then active=false end
    shell:SetMoveMode(active)
    if shell.UpdateWaypointInput then
        local ok=pcall(shell.UpdateWaypointInput,shell)
        if not ok then pcall(shell.CancelWaypointInput,shell) end
    end
end

function NativeAccess:RefreshLiveMinimapZoom()
    if not self.liveMapLease then return end
    local z, n = mapZoom()
    self.liveMapShell:RenderNative({kind="native", zoom=z, levels=n, terrainFit=self.liveMapLease.independentLayout ~= nil, squareFit=self.liveMapLease.mask ~= nil and not self.liveMapLease.mask.external, footerFit=self.liveMapLease.footer and self.liveMapLease.footer.centerZoom})
end

function NativeAccess:StepLiveMinimapZoom(delta)
    local lease = self.liveMapLease
    if not lease or not self.liveMapRequested or not mapUnlocked() or not mapNumber(delta, -100, 100) or delta == 0
        or not mapFrameSafe(lease.map) or lease.map ~= Minimap then return end
    local z, n = mapZoom()
    if z == nil then self:RefreshLiveMinimapZoom(); return end
    local nextZoom = math.max(0, math.min(n - 1, z + (delta > 0 and 1 or -1)))
    self:SetLiveMinimapZoom(nextZoom)
end

function NativeAccess:SetLiveMinimapZoom(level)
    local lease=self.liveMapLease
    if not lease or not self.liveMapRequested or not mapUnlocked()
        or not mapFrameSafe(lease.map) or lease.map ~= Minimap or not mapNumber(level,0,64,true) then return end
    local z,n=mapZoom()
    if z==nil or level>=n then return end
    if level ~= z then
        local ok = pcall(lease.map.SetZoom, lease.map, level)
        if not ok then self.liveMapReason = "native-zoom-failed" end
    end
    self:RefreshLiveMinimapZoom()
end

-- P0569: explicit, session-only developer trial. P0572 also uses this
-- exact lease for a capability-gated clean chart with a developer stock fallback.
-- The exact Forever API documents no icon-scale getter. The button explicitly
-- establishes normal scale 1 if a readable getter is absent; this is a reset,
-- not an assertion about a pre-existing foreign icon-scale preference.
local BLIP_TRIAL_SCALES={1,0.1,0.01,0}
-- P0570: native wheel zoom is independent of click/hover. Leave the
-- original wheel channel and its stock handler untouched at every scale.
-- Native click and motion still remain gated until scale restoration.
local BLIP_INPUT={{"IsMouseClickEnabled","SetMouseClickEnabled"},
    {"IsMouseMotionEnabled","SetMouseMotionEnabled"}}
local function blipUnlocked()
    local ok,locked=pcall(InCombatLockdown)
    return ok and mapOrdinary(locked) and locked==false
end
local function blipWrite(map,method,value)
    local ok,result=pcall(map[method],map,value)
    return ok and mapOrdinary(result) and result~=false
end
local function blipOwner(t)
    return blipUnlocked() and mapOrdinary(Minimap) and t.map==Minimap
        and mapLeaseParentSafe(t.map,t.parent)
end
-- P0580: a suspended clean preference belongs only to the same open lease.
-- Cancel without touching native state; the existing restore transaction owns it.
function NativeAccess:CancelCleanBlipRecovery(reason)
    if not self.cleanBlipRecoveryLease then return end
    self.cleanBlipRecoveryLease=nil;self.cleanBlipRecoveryResult=reason
    local o=Logres.LiveMinimapQuests
    if o and o.cleanBlipOwner==self and not (self.blipTrial and self.blipTrial.clean) then o.cleanBlipOwner=nil end
end
-- P0582: only the source-identified ordinary Tracking container and Button.
-- The native scripts and all tracking settings remain untouched. Capture the
-- shown stock owner before hiding; restore it before hiding the owned control.
local function captureCleanTracking(lease)
    local ok,token=pcall(function()
        if not blipUnlocked() or not lease or not lease.independentLayout then return end
        local frame=lease.frame.Tracking
        if not mapLeaseParentSafe(frame,lease.frame) then return end
        local button=frame.Button
        if not mapLeaseParentSafe(button,frame) then return end
        local kind,buttonKind=frame:GetObjectType(),button:GetObjectType()
        if not mapOrdinary(kind) or kind~="Frame" or not mapOrdinary(buttonKind)
            or (buttonKind~="DropdownButton" and buttonKind~="Button") then return end
        local shown,visible=frame:IsShown(),button:IsVisible()
        if not mapOrdinary(shown) or shown~=true or not mapOrdinary(visible) or visible~=true then return end
        return {frame=frame,parent=lease.frame,button=button}
    end)
    if ok then return token end
end
local function restoreCleanTracking(token)
    if not token or not token.touched then return true end
    if not blipUnlocked() or not mapLeaseParentSafe(token.frame,token.parent) then return false end
    local ok,result=pcall(token.frame.Show,token.frame)
    if not ok or not mapOrdinary(result) or result==false then return false end
    token.touched=false
    return true
end
function NativeAccess:RefreshCleanBlipControl()
    local t,s=self.blipTrial,self.liveMapShell
    if s then pcall(s.RenderCleanBlipState,s,t~=nil,t and t.pending==true or false,t and t.clean==true or false,self.cleanBlipRecoveryLease~=nil) end
end
function NativeAccess:RestoreBlipTrial(reason)
    -- Only indoor suspension may survive its restore or deferred regen restore.
    if reason~="clean-context-lost" and reason~="combat-ended" then
        self:CancelCleanBlipRecovery(reason)
    end
    local t=self.blipTrial
    if not t then self:RefreshCleanBlipControl();return true,"no-trial" end
    if not blipOwner(t) then
        t.pending=true;self.blipTrialReason="restore-deferred";self:RefreshCleanBlipControl();return false,self.blipTrialReason
    end
    -- Restore icon visibility before enabling native input, even if the
    -- original setter threw after a partial mutation. Retain failed tokens.
    if t.scaleTouched then
        if not blipWrite(t.map,"SetIconScale",t.restoreScale) then
            t.pending=true;self.blipTrialReason="scale-restore-failed";self:RefreshCleanBlipControl();return false,self.blipTrialReason
        end
        t.scaleTouched=false
    end
    local restored=true
    for i,token in ipairs(t.input) do
        if token.touched then
            if blipWrite(t.map,BLIP_INPUT[i][2],token.value) then token.touched=false
            else restored=false end
        end
    end
    if not restored then t.pending=true;self.blipTrialReason="input-restore-failed";self:RefreshCleanBlipControl();return false,self.blipTrialReason end
    if not restoreCleanTracking(t.tracking) then
        t.pending=true;self.blipTrialReason="tracking-restore-failed";self:RefreshCleanBlipControl();return false,self.blipTrialReason
    end
    self.blipTrial=nil;self.blipTrialReason="restored-"..reason
    if t.clean then
        local overlay=Logres.LiveMinimapQuests
        if overlay and overlay.cleanBlipOwner==self and not self.cleanBlipRecoveryLease then overlay.cleanBlipOwner=nil end
        if reason=="manual" then self.cleanBlipsWanted=false end
    end
    self:RefreshCleanBlipControl()
    self.blipTrialLastScale=t.restoreScale
    return true,self.blipTrialReason
end
function NativeAccess:StepBlipTrial(clean)
    if not clean and self.cleanBlipRecoveryLease then
        self:CancelCleanBlipRecovery("developer-trial");self:RefreshCleanBlipControl()
    end
    if clean and not self.cleanBlipPrepared then return false,"clean-cue-unavailable" end
    local lease=self.liveMapLease
    if not blipUnlocked() or not lease or not self.liveMapRequested or self.liveMapClosePending
        or Logres:GetPreference("immersionEnabled")~=true or not mapOrdinary(Minimap)
        or lease.map~=Minimap or not mapFrameSafe(lease.map) then return false,"open-live-map-out-of-combat" end
    local t=self.blipTrial
    if t and t.pending then return false,"restore-required" end
    if t and t.clean then
        if clean then return false,"clean-already-active" end
        return self:RestoreBlipTrial("manual")
    end
    if clean and t then return false,"developer-trial-active" end
    if t and t.step==#BLIP_TRIAL_SCALES then return self:RestoreBlipTrial("cycle") end
    if not t then
        local map=lease.map
        if type(map.SetIconScale)~="function" then return false,"icon-scale-api-unavailable" end
        local ok,parent=pcall(map.GetParent,map)
        if not ok or not mapOrdinary(parent) or not mapLeaseParentSafe(map,parent) then return false,"native-owner-unavailable" end
        t={map=map,parent=parent,input={},step=clean and 3 or 0,clean=clean==true,restoreScale=1,restorePolicy="normal-1-reset"}
        if type(map.GetIconScale)=="function" then
            local read,scale=pcall(map.GetIconScale,map)
            if not read or not mapNumber(scale,0.001,100) then return false,"prior-scale-unverified" end
            t.restoreScale=scale;t.restorePolicy="captured"
        end
        for i,pair in ipairs(BLIP_INPUT) do
            if type(map[pair[1]])~="function" or type(map[pair[2]])~="function" then return false,"input-api-unavailable" end
            local read,value=pcall(map[pair[1]],map)
            if not read or not mapOrdinary(value) or type(value)~="boolean" then return false,"input-state-unverified" end
            t.input[i]={value=value}
        end
        cancelMapDirectDrag(lease.directDrag,self.liveMapShell)
        self.liveMapShell:CancelMoveMode()
        if clean then
            local tracking=self.cleanBlipTrackingPrepared
            if not tracking or not mapLeaseParentSafe(tracking.frame,tracking.parent)
                or not mapLeaseParentSafe(tracking.button,tracking.frame) then return false,"tracking-owner-unavailable" end
            t.tracking=tracking
        end
        self.blipTrial=t;self.blipTrialRestorePolicy=t.restorePolicy
        if t.tracking then
            t.tracking.touched=true
            local hidden,result=pcall(t.tracking.frame.Hide,t.tracking.frame)
            if not hidden or not mapOrdinary(result) or result==false then
                self:RestoreBlipTrial("tracking-setup-failed");return false,"tracking-hide-failed"
            end
        end
        for i,token in ipairs(t.input) do
            token.touched=true
            if not blipWrite(map,BLIP_INPUT[i][2],false) then
                self:RestoreBlipTrial("setup-failed");return false,"input-disable-failed"
            end
        end
    end
    if not blipOwner(t) then return false,"native-owner-unavailable" end
    local scale=BLIP_TRIAL_SCALES[t.step+1]
    t.scaleTouched=true
    if not blipWrite(t.map,"SetIconScale",scale) then
        self:RestoreBlipTrial("setter-failed");return false,"scale-setter-failed"
    end
    t.step=t.step+1;self.blipTrialLastScale=scale;self.blipTrialReason="scale-requested-visual-unverified"
    self:RefreshCleanBlipControl()
    return true,self.blipTrialReason
end
function NativeAccess:RefreshBlipTrial()
    local t=self.blipTrial
    if not t or t.pending or not blipOwner(t) then return false,"no-active-trial" end
    if type(t.map.UpdateBlips)~="function" then return false,"refresh-api-unavailable" end
    local ok,result=pcall(t.map.UpdateBlips,t.map)
    if not ok or not mapOrdinary(result) or result==false then return false,"refresh-failed" end
    self.blipTrialReason="refresh-requested-visual-unverified"
    return true,self.blipTrialReason
end
-- P0572: acquire once per eligible open or deliberate developer toggle.
-- P0580 also permits one reacquisition after confirmed indoor suspension.
-- Never reassert scaling on a timer, zoom, movement or tracking event.
-- P0586: opt-in indoor ordinary world-basis projection may use the same
-- clean lease. No new native writer; mismatched or unqualified scope refuses.
local function cleanScopeEligible(o,view)
    if not o or not view or view.surfaceScope=="instance-local-map" then return false end
    if o.ordinaryIndoor==true or view.surfaceScope=="indoor-zone-comparison" then
        return o.ordinaryIndoor==true and view.surfaceScope=="indoor-zone-comparison"
            and o.indoorTrialWanted==true and view.combat==false
    end
    return true
end
function NativeAccess:TryCleanBlips()
    local s,o,l=self.liveMapShell,Logres.LiveMinimapQuests,self.liveMapLease
    local function refuse(reason)
        self.cleanBlipReason=reason;self:RefreshCleanBlipControl();return false,reason
    end
    if self.blipTrial then return false,"blip-lease-active" end
    if self.cleanBlipsWanted==false then return refuse("stock-selected") end
    if not blipUnlocked() or not self.liveMapRequested or self.liveMapClosePending
        or Logres:GetPreference("immersionEnabled")~=true or not l or not mapFrameSafe(l.map)
        or not mapOrdinary(Minimap) or l.map~=Minimap then return refuse("live-map-unavailable") end
    if not s or not s.cleanBlipReady or not s.chartTrackingButton or not o or o.nativeMap~=l.map
        or not o.running or not o.presented or not o.view or o.view.combat~=false
        or not cleanScopeEligible(o,o.view)
        or not self:IsChartBuildSupported(o.view.build)
        or not o.fieldReady or not o.markerReady or not o.territoryReady
        or not o.cache or not o.cache.result or o.cache.result.densityMapStatus~="ordinary-list" then
        return refuse("chart-replacement-unavailable")
    end
    local tracking=captureCleanTracking(l)
    if not tracking then return refuse("tracking-owner-unavailable") end
    local calledPrepare,preparedTracking=pcall(s.PrepareChartTracking,s,tracking.button)
    if not calledPrepare or preparedTracking~=true then return refuse("tracking-control-unavailable") end
    local visible,shown=pcall(s.chartTrackingButton.IsVisible,s.chartTrackingButton)
    if not visible or not mapOrdinary(shown) or shown~=true then return refuse("stock-control-unavailable") end
    local detailed,detailReady,detailReason=pcall(o.UpdateDetails,o,o.view,true)
    if not detailed or detailReady~=true then
        return refuse(detailed and detailReason or "chart-details-unavailable")
    end
    local prepared,ready=pcall(s.RenderCleanBlipCue,s,o.view,l.map)
    if not prepared or ready~=true then return refuse("player-cue-unavailable") end
    local labeled=pcall(s.RenderCleanBlipState,s,true,false,true)
    if not labeled then return refuse("stock-control-unavailable") end
    -- Both cue and tracking replacement are ready. Developer toggle is always available.
    -- The same lease captures input
    -- and restore tokens before the single zero-scale write.
    self.cleanBlipTrackingPrepared=tracking
    self.cleanBlipPrepared=true
    local called,ok,reason=pcall(self.StepBlipTrial,self,true)
    self.cleanBlipPrepared=nil;self.cleanBlipTrackingPrepared=nil
    if not called then
        if self.blipTrial and self.blipTrial.clean then self:RestoreBlipTrial("clean-setup-failed") end
        return refuse("clean-setup-failed")
    end
    if not ok then return refuse(reason) end
    o.cleanBlipOwner=self
    self.cleanBlipReason="clean-requested-visual-unverified"
    return true,self.cleanBlipReason
end
function NativeAccess:ToggleCleanBlips()
    if self.blipTrial or self.cleanBlipRecoveryLease then
        self.cleanBlipsWanted=false
        return self:RestoreBlipTrial("manual")
    end
    self.cleanBlipsWanted=true
    return self:TryCleanBlips()
end
function NativeAccess:UpdateCleanBlipView(view,why,ordinaryIndoor)
    local t,s,o=self.blipTrial,self.liveMapShell,Logres.LiveMinimapQuests
    -- A confirmed indoor, non-instanced transition is the sole new automatic
    -- recovery cause. Unknown reads, instances, and failed capability gates
    -- do not arm recovery. Native stock must be restored before reacquisition.
    if ordinaryIndoor==true and t and t.clean and self.cleanBlipsWanted~=false
        and not self.cleanBlipRecoveryLease and self.liveMapLease and self.liveMapRequested
        and not self.liveMapClosePending and Logres:GetPreference("immersionEnabled")==true then
        self.cleanBlipRecoveryLease=self.liveMapLease
        self.cleanBlipRecoveryResult="indoor-suspended"
    end
    if self.cleanBlipRecoveryLease then
        if self.cleanBlipRecoveryLease~=self.liveMapLease or not self.liveMapRequested
            or self.liveMapClosePending or self.cleanBlipsWanted==false
            or Logres:GetPreference("immersionEnabled")~=true
            or not o or o.cleanBlipOwner~=self or not o.running
            or (not view and (not why or why=="shell-hidden" or why=="inactive" or why=="native-map-identity-changed")) then
            self:CancelCleanBlipRecovery("lease-or-context-ended");self:RefreshCleanBlipControl()
        elseif not t and view and view.combat==false and blipUnlocked()
            and cleanScopeEligible(o,view)
            and o.presented and o.fieldReady and o.markerReady and o.territoryReady
            and o.cache and o.cache.result and o.cache.result.densityMapStatus=="ordinary-list" then
            -- Consume before the attempt, including refusal. Repeated ordinary
            -- draws can never retry a failed acquire or reassert a zero scale.
            self:CancelCleanBlipRecovery("attempted")
            self.cleanBlipRecoveryAttempts=(self.cleanBlipRecoveryAttempts or 0)+1
            local ok,reason=self:TryCleanBlips()
            self.cleanBlipRecoveryResult=ok and (view.surfaceScope=="indoor-zone-comparison" and "indoor-reacquired" or "outdoor-reacquired") or reason
            return
        end
    end
    if not t or not t.clean then return end
    if t.pending and self.cleanBlipRecoveryLease then return end
    local valid=view and o and cleanScopeEligible(o,view) and o.fieldReady and o.markerReady and o.territoryReady
        and o.cache and o.cache.result and o.cache.result.densityMapStatus=="ordinary-list"
    local visible,shown=false,false
    if s and s.chartTrackingButton then visible,shown=pcall(s.chartTrackingButton.IsVisible,s.chartTrackingButton) end
    valid=valid and visible and mapOrdinary(shown) and shown==true
    local called,ready=false,false
    if s then called,ready=pcall(s.RenderCleanBlipCue,s,valid and view or nil) end
    if called and ready==true and valid then
        local detailCalled,detailReady,detailReason=pcall(o.UpdateDetails,o,view,false)
        if not detailCalled or detailReady~=true then
            ready=false;self.cleanBlipReason=detailCalled and detailReason or "chart-details-unavailable"
        end
    end
    if not called or ready~=true then
        -- Context loss is a single release request, not repeated native writes.
        -- If locked or restore fails, retain the visible cue/fallback and tokens
        -- until manual restoration or the existing PLAYER_REGEN_ENABLED path.
        if not t.pending then self:RestoreBlipTrial("clean-context-lost") end
    end
end
function NativeAccess:GetBlipTrialStatus()
    local t=self.blipTrial
    local s=self.liveMapShell
    local cue=s and s.cleanBlipCue
    return {active=t~=nil,step=t and t.step or 0,pending=t and t.pending==true or false,
        requestedScale=self.blipTrialLastScale,restorePolicy=self.blipTrialRestorePolicy,
        wheelPolicy="native-unchanged",reason=self.blipTrialReason or "not-requested",
        clean=t and t.clean==true or false,cleanWanted=self.cleanBlipsWanted~=false,
        cleanReason=self.cleanBlipReason or "not-requested",
        cleanRecoveryPending=self.cleanBlipRecoveryLease~=nil,
        cleanRecoveryAttempts=self.cleanBlipRecoveryAttempts or 0,
        cleanRecoveryResult=self.cleanBlipRecoveryResult or "not-requested",
        trackingReplacement=t and t.tracking and t.tracking.touched==true or false,
        playerCueArt=s and s.cleanBlipArtShown==true or false,
        playerCueHoverReady=cue and cue.chartHoverReady==true or false,
        playerCueHoverShows=cue and cue.chartHoverShows or 0}
end

-- Only a deferred close of the still-valid lease may keep its read-only
-- geography. Rotation, OFF, native transitions and unknown state fail open.
function NativeAccess:CanRetainDeferredMinimap()
    local source=self.liveMapCloseSource
    if self.liveMapPrepared or not self.liveMapClosePending or not self.liveMapLease
        or Logres:GetPreference("immersionEnabled")~=true
        or (source~="binding" and source~="command" and source~="close-button" and source~="location-data-unavailable") then return false end
    local ok,locked=pcall(InCombatLockdown)
    return ok and mapOrdinary(locked) and locked==true
end

-- P0593: chart artwork remains HIGH; lift only known foreground panel owners
-- when the chart is actually visible. No inventory changes or global hooks.
-- Exact native roots are source-defined, never discovered by frame enumeration.
local CHART_FOREGROUND_ROOTS = {
    "MerchantFrame", "CharacterFrame", "PlayerSpellsFrame", "ProfessionsFrame",
    -- P0594: the world map and its quest-detail popup are native-owned.
    -- Their independently managed strata must not enter this transaction.
    "QuestFrame", "GossipFrame",
    "ClassTrainerFrame", "BankFrame", "TradeFrame", "GuildRegistrarFrame",
    "PetitionFrame", "TabardFrame", "MailFrame", "AuctionHouseFrame", "TaxiFrame",
}
local CHART_FOREGROUND_ADDONS = {
    Blizzard_UIPanels_Game=true, Blizzard_CharacterFrame=true,
    Blizzard_PlayerSpells=true, Blizzard_Professions=true,
    Blizzard_TrainerUI=true, Blizzard_MailFrame=true, Blizzard_AuctionHouseUI=true,
    Blizzard_Bank=true,
}
local FOREGROUND_ORDER = {BACKGROUND=1,LOW=2,MEDIUM=3,HIGH=4,DIALOG=5,
    FULLSCREEN=6,FULLSCREEN_DIALOG=7,TOOLTIP=8}
local FOREGROUND_LIMIT=1024
local CHART_FOREGROUND_NAMES={}
for _,name in ipairs(CHART_FOREGROUND_ROOTS) do CHART_FOREGROUND_NAMES[name]=true end

local function foregroundMethod(frame,key)
    local ok,fn=pcall(function() return frame[key] end)
    if ok and mapOrdinary(fn) and type(fn)=="function" then return fn end
end

local function foregroundParent(frame,parent)
    -- The parent is an identity token only; UIParent is never inspected or
    -- mutated. The actual frame must be ordinary, unprotected and nonforbidden.
    if not mapFrameSafe(frame) or not mapOrdinary(parent) then return false end
    local get=foregroundMethod(frame,"GetParent")
    if not get then return false end
    local ok,current=pcall(get,frame)
    return ok and mapOrdinary(current) and current==parent
end

local function foregroundRoot(name, frame)
    return CHART_FOREGROUND_NAMES[name]==true and mapOrdinary(frame) and frame~=nil
        and mapOrdinary(_G[name]) and _G[name]==frame and foregroundParent(frame,UIParent)
end

local function foregroundStrata(frame, parent)
    if not foregroundParent(frame,parent) then return nil end
    local get=foregroundMethod(frame,"GetFrameStrata")
    if not get then return nil end
    local ok,v=pcall(get,frame)
    if ok and mapOrdinary(v) and type(v)=="string" and FOREGROUND_ORDER[v] then return v end
end

local function foregroundWrite(frame, parent, value)
    if not mapUnlocked() or not foregroundStrata(frame,parent) then return false end
    local set=foregroundMethod(frame,"SetFrameStrata")
    if not set then return false end
    local ok,v=pcall(set,frame,value)
    return ok and mapOrdinary(v) and v~=false and foregroundStrata(frame,parent)==value
end

-- Record all ordinary descendants of this exact foreground root BEFORE the
-- first setter. Native SetFrameStrata can propagate to descendants; explicit
-- HIGH children (paper doll, spell book, map border etc.) need independent
-- restoration tokens. No frame levels, anchors, input, visibility or content
-- reads/writes. Refuse the entire owner if any required token is unavailable.
local function captureForeground(name,frame)
    if not foregroundRoot(name,frame) then return nil,"owner-refused" end
    local original=foregroundStrata(frame,UIParent)
    if not original then return nil,"strata-refused" end
    if FOREGROUND_ORDER[original]>=FOREGROUND_ORDER.DIALOG then return nil,"already-foreground" end
    local rows,seen={},{}
    local function visit(node,parent,depth)
        if depth>24 or #rows>=FOREGROUND_LIMIT or not mapOrdinary(node) or node==nil or seen[node] then return false end
        local strata=foregroundStrata(node,parent)
        if not strata or not foregroundMethod(node,"SetFrameStrata") then return false end
        seen[node]=true
        rows[#rows+1]={frame=node,parent=parent,original=strata,
            -- Preserve native modal/tooltip strata and intentionally lower
            -- background layers. Only bring foreground descendants to DIALOG.
            target=FOREGROUND_ORDER[strata]>=FOREGROUND_ORDER[original]
                and FOREGROUND_ORDER[strata]<FOREGROUND_ORDER.DIALOG and "DIALOG" or strata}
        local getCount=foregroundMethod(node,"GetNumChildren")
        if not getCount then return false end
        local count=getCount(node)
        if not mapNumber(count,0,FOREGROUND_LIMIT,true) or #rows+count>FOREGROUND_LIMIT then return false end
        if count==0 then return true end
        local getChildren=foregroundMethod(node,"GetChildren")
        if not getChildren then return false end
        local children={getChildren(node)}
        if #children~=count then return false end
        for i=1,count do
            if not visit(children[i],node,depth+1) then return false end
        end
        return true
    end
    local ok,complete=pcall(visit,frame,UIParent,0)
    if not ok or complete~=true then return nil,"descendant-capability-refused" end
    return {name=name,root=frame,rows=rows,original=original},"captured"
end

function NativeAccess:RestoreChartForeground(name)
    local leases=self.chartForegroundLeases
    local t=leases and leases[name]
    if not t then return true end
    if not mapUnlocked() or not foregroundRoot(name,t.root) then
        t.pending=true;self.chartForegroundPending=true;self.chartForegroundReason=name..":restore-deferred";return false
    end
    -- Preflight the entire captured group before another propagating write.
    -- A newer foreign layer wins, even when an independent child changed.
    local current={}
    for i,row in ipairs(t.rows) do
        local actual=foregroundStrata(row.frame,row.parent)
        if not actual then
            t.pending=true;self.chartForegroundPending=true;self.chartForegroundReason=name..":restore-capability-refused";return false
        end
        current[i]=actual
    end
    if not t.restoring and not t.acquiring and current[1]~="DIALOG" and current[1]~=t.original then
        leases[name]=nil;self.chartForegroundReason=name..":external-root-preserved";return true
    end
    if not t.restoring then
        for i,row in ipairs(t.rows) do
            row.restore=(t.acquiring or current[i]==row.target or current[i]==row.original) and row.original or current[i]
        end
        t.restoring=true;t.applied=false
    end
    -- Parent-first, then distinct children: undo any inherited cascade.
    for _,row in ipairs(t.rows) do
        local actual=foregroundStrata(row.frame,row.parent)
        if not actual or (actual~=row.restore and not foregroundWrite(row.frame,row.parent,row.restore)) then
            t.pending=true;self.chartForegroundPending=true;self.chartForegroundReason=name..":restore-refused";return false
        end
    end
    for _,row in ipairs(t.rows) do
        if foregroundStrata(row.frame,row.parent)~=row.restore then
            t.pending=true;self.chartForegroundPending=true;self.chartForegroundReason=name..":restore-readback-refused";return false
        end
    end
    leases[name]=nil;self.chartForegroundReason=name..":restored"
    return true
end

function NativeAccess:ChartForegroundWanted()
    return self.chartForegroundWanted==true and self.liveMapLease~=nil
        and self.liveMapRequested==true and Logres.MinimapLiveActive==true
        and not self.liveMapPreparedInvalid and Logres:GetPreference("immersionEnabled")==true
end

function NativeAccess:ChartForegroundEligible()
    if not self:ChartForegroundWanted() or not mapUnlocked() then return false end
    local ok,yes=pcall(function()
        local v,b,_,i=GetBuildInfo()
        return mapOrdinary(v) and v=="1.60.1" and mapOrdinary(i) and i==16001
            and self:IsChartBuildSupported(b)
    end)
    return ok and yes==true
end

function NativeAccess:AcquireChartForeground(name,frame)
    if not mapOrdinary(name) or type(name)~="string" or CHART_FOREGROUND_NAMES[name]~=true then return false end
    if not self:ChartForegroundWanted() then return false end
    if not mapUnlocked() then self.chartForegroundPending=true;return false end
    if not self:ChartForegroundEligible() or not foregroundRoot(name,frame) then return false end
    if name=="TaxiFrame" and self.chartFlightRecovery~=frame then return false end
    self.chartForegroundLeases=self.chartForegroundLeases or {}
    local leases=self.chartForegroundLeases
    local existing=leases[name]
    if existing then
        -- Never reassert a layer during the same lease or acquire over an
        -- incomplete restoration. The next explicit show/open is a new edge.
        if existing.applied and not existing.pending then return true end
        local failedAcquire=existing.acquiring
        if not self:RestoreChartForeground(name) or failedAcquire then return false end
        -- A deferred hide followed by an explicit reopen may need one fresh
        -- acquisition at the regen edge; never retry a failed acquisition.
    end
    local isShown=foregroundMethod(frame,"IsShown")
    if not isShown then return false end
    local ok,shown=pcall(isShown,frame)
    if not ok or not mapOrdinary(shown) or shown~=true then return false end
    local t,reason=captureForeground(name,frame)
    self.chartForegroundReason=name..":"..reason
    if not t then
        if reason~="already-foreground" then self.chartForegroundRefusals=(self.chartForegroundRefusals or 0)+1 end
        return reason=="already-foreground"
    end
    leases[name]=t;t.acquiring=true
    for _,row in ipairs(t.rows) do
        local actual=foregroundStrata(row.frame,row.parent)
        if not actual or (actual~=row.target and not foregroundWrite(row.frame,row.parent,row.target)) then
            self.chartForegroundFailures=(self.chartForegroundFailures or 0)+1
            if self:RestoreChartForeground(name) then self.chartForegroundReason=name..":acquire-rolled-back" end
            return false
        end
    end
    for _,row in ipairs(t.rows) do
        if foregroundStrata(row.frame,row.parent)~=row.target then
            self.chartForegroundFailures=(self.chartForegroundFailures or 0)+1
            if self:RestoreChartForeground(name) then self.chartForegroundReason=name..":acquire-rolled-back" end
            return false
        end
    end
    t.acquiring=false;t.applied=true
    self.chartForegroundReason=name..":foreground-requested"
    return true
end

function NativeAccess:SyncChartForeground(wanted)
    self.chartForegroundWanted=wanted==true
    self.chartForegroundLeases=self.chartForegroundLeases or {}
    self.chartForegroundHooks=self.chartForegroundHooks or setmetatable({}, {__mode="k"})
    if not mapUnlocked() then
        self.chartForegroundPending=self.chartForegroundWanted or next(self.chartForegroundLeases)~=nil
        return false
    end
    self.chartForegroundPending=false
    if not self:ChartForegroundEligible() then
        for _,name in ipairs(CHART_FOREGROUND_ROOTS) do self:RestoreChartForeground(name) end
        return not self.chartForegroundPending
    end
    -- Only exact, audited foreground roots get show/hide observers. No
    -- global Show hook, no per-frame work, no native mutation on mere load.
    for _,name in ipairs(CHART_FOREGROUND_ROOTS) do
        local frame=_G[name]
        -- The centered flight host adopts native pins; never acquire a taxi
        -- subtree before that transaction. Only its explicit recovery owner
        -- may request foreground, after its own plan has completed.
        if name=="TaxiFrame" then
            if mapOrdinary(frame) and frame~=nil and self.chartFlightRecovery==frame then
                self:AcquireChartForeground(name,frame)
            end
        elseif foregroundRoot(name,frame) then
            local hooks=self.chartForegroundHooks[frame]
            if not hooks then hooks={};self.chartForegroundHooks[frame]=hooks end
            local hook=foregroundMethod(frame,"HookScript")
            local ownerName,ownerFrame=name,frame
            if hook and not hooks.hide then
                local ok,result=pcall(hook,frame,"OnHide",function()
                    local t=self.chartForegroundLeases and self.chartForegroundLeases[ownerName]
                    if t and t.root==ownerFrame then self:RestoreChartForeground(ownerName) end
                end)
                hooks.hide=ok and mapOrdinary(result) and result~=false
            end
            if hook and hooks.hide and not hooks.show then
                local ok,result=pcall(hook,frame,"OnShow",function()
                    self:AcquireChartForeground(ownerName,ownerFrame)
                end)
                hooks.show=ok and mapOrdinary(result) and result~=false
            end
            if hooks.hide and hooks.show then self:AcquireChartForeground(name,frame) end
        end
    end
    return not self.chartForegroundPending
end

function NativeAccess:SetChartFlightRecovery(frame,active)
    if active==true then
        if not mapUnlocked() or not foregroundRoot("TaxiFrame",frame) then return false end
        self.chartFlightRecovery=frame
        if self:ChartForegroundWanted() then self:AcquireChartForeground("TaxiFrame",frame) end
        return true
    end
    if self.chartFlightRecovery~=frame then return true end
    if not self:RestoreChartForeground("TaxiFrame") then return false end
    self.chartFlightRecovery=nil
    return true
end

-- P0591: preserve the proven MEDIUM terrain / HIGH chart artwork. The
-- exact observed foreground owner is the Combined Backpack, not an arbitrary
-- panel. Its explicit HIGH CountContainer must survive root strata changes.
-- Acquire/release only at chart visibility edges or an existing safe event.
-- Never hide, reparent, reposition, or change bag interaction or frame levels.
local function chartBagStrata(bag, count)
    local ok, a, b = pcall(function()
        if not mapOrdinary(ContainerFrameCombinedBags) or bag ~= ContainerFrameCombinedBags
            or not mapFrameSafe(bag) or not mapFrameSafe(count) then return end
        local parent, child = bag:GetParent(), bag.CountContainer
        local countParent = count:GetParent()
        if not mapOrdinary(parent) or parent ~= UIParent or not mapOrdinary(child)
            or child ~= count or not mapOrdinary(countParent) or countParent ~= bag then return end
        local x, y = bag:GetFrameStrata(), count:GetFrameStrata()
        if not mapOrdinary(x) or type(x) ~= "string" or not MAP_STRATA[x]
            or not mapOrdinary(y) or type(y) ~= "string" or not MAP_STRATA[y] then return end
        return x, y
    end)
    if ok then return a, b end
end

local function chartBagWrite(frame, strata)
    if not mapUnlocked() or not mapFrameSafe(frame) then return false end
    local ok, value = pcall(frame.SetFrameStrata, frame, strata)
    return ok and mapOrdinary(value) and value ~= false
end

function NativeAccess:RestoreChartBagForeground()
    local t = self.chartBagLayer
    if not t then self.chartBagPending=false;return true end
    if not mapUnlocked() then
        self.chartBagPending=true;self.chartBagReason="bag-restore-deferred";return false
    end
    local a, b = chartBagStrata(t.bag,t.count)
    if not a then self.chartBagPending=true;self.chartBagReason="bag-restore-capability-refused";return false end
    if a ~= "DIALOG" and a ~= t.rootStrata then
        -- A newer foreign root layer wins; do not reassert our old layout.
        self.chartBagLayer=nil;self.chartBagPending=false;self.chartBagReason="bag-external-layer-preserved";return true
    end
    -- Capture the desired child restoration before the parent setter can
    -- propagate strata. Retain it if that setter or the child setter fails.
    if not t.restoreCount then t.restoreCount=(b=="DIALOG" or b==t.countStrata) and t.countStrata or b end
    t.applied=false
    local rootOK = a==t.rootStrata or chartBagWrite(t.bag,t.rootStrata)
    local nowRoot, nowCount = chartBagStrata(t.bag,t.count)
    local countOK = rootOK and nowRoot==t.rootStrata and (nowCount==t.restoreCount or chartBagWrite(t.count,t.restoreCount))
    nowRoot, nowCount = chartBagStrata(t.bag,t.count)
    if not rootOK or not countOK or nowRoot~=t.rootStrata or nowCount~=t.restoreCount then
        self.chartBagPending=true;self.chartBagReason="bag-restore-refused";return false
    end
    self.chartBagLayer=nil;self.chartBagPending=false;self.chartBagReason="bag-restored"
    return true
end

function NativeAccess:SyncChartBagForeground(wanted)
    self.chartBagSyncSerial=(self.chartBagSyncSerial or 0)+1
    wanted=wanted==true and self.liveMapLease~=nil and self.liveMapRequested==true
        and Logres.MinimapLiveActive==true and not self.liveMapPreparedInvalid
        and Logres:GetPreference("immersionEnabled")==true
    if not wanted then return self:RestoreChartBagForeground() end
    if self.chartBagLayer then
        if self.chartBagLayer.applied then self.chartBagPending=false;return true end
        -- Never acquire again over a partial/failed restoration token.
        return self:RestoreChartBagForeground()
    end
    if not mapUnlocked() then self.chartBagPending=true;self.chartBagReason="bag-open-deferred";return false end
    self.chartBagPending=false
    local ok, eligible=pcall(function()
        local v,b,_,i=GetBuildInfo()
        return mapOrdinary(v) and v=="1.60.1" and mapOrdinary(i) and i==16001
            and self:IsChartBuildSupported(b)
    end)
    if not ok or eligible~=true then self.chartBagReason="bag-build-unverified";return false end
    local bag=ContainerFrameCombinedBags
    if not mapOrdinary(bag) or not mapFrameSafe(bag) then self.chartBagReason="bag-owner-unavailable";return false end
    local captured,count=pcall(function() return bag.CountContainer end)
    if not captured or not mapOrdinary(count) then self.chartBagReason="bag-count-unavailable";return false end
    local a,b=chartBagStrata(bag,count)
    if a~="MEDIUM" or b~="HIGH" then self.chartBagReason="bag-native-strata-unverified";return false end
    local t={bag=bag,count=count,rootStrata=a,countStrata=b}
    self.chartBagLayer=t
    -- Capture both ordinary tokens before the first write. Parent changes
    -- may propagate to CountContainer, so do not assume inherited behavior.
    local rootOK=chartBagWrite(bag,"DIALOG")
    local newRoot,newCount=chartBagStrata(bag,count)
    local countOK=rootOK and newRoot=="DIALOG" and (newCount=="DIALOG" or chartBagWrite(count,"DIALOG"))
    newRoot,newCount=chartBagStrata(bag,count)
    if not rootOK or not countOK or newRoot~="DIALOG" or newCount~="DIALOG" then
        self.chartBagFailures=(self.chartBagFailures or 0)+1
        if self:RestoreChartBagForeground() then self.chartBagReason="bag-acquire-rolled-back" end
        return false
    end
    t.applied=true;self.chartBagReason="bag-foreground-requested"
    return true
end

-- P0589: preparation is OOC; the only combat native mutation in this
-- path is explicit visibility of the exact ordinary, unprotected owner.
-- Do not read protected/secret shown state to prove the request. The
-- visibility latch records accepted operations, not a native pixel proof.
function NativeAccess:CanUsePreparedMap()
    local l,s=self.liveMapLease,self.liveMapShell
    if not l or not s or not l.independentLayout or not l.mask or l.mask.external
        or not l.shapeProvider or not l.shapeProvider.active then return false end
    local ok,result=pcall(function()
        local version,build,_,interface=GetBuildInfo()
        if not mapOrdinary(version) or version~="1.60.1" or not mapOrdinary(interface)
            or interface~=16001 or not self:IsChartBuildSupported(build) then return false end
        if not mapOrdinary(MinimapCluster) or l.frame~=MinimapCluster
            or not mapOrdinary(Minimap) or l.map~=Minimap then return false end
        if not mapFrameSafe(l.frame) or not mapFrameSafe(s.root) then return false end
        local fp,sp=l.frame:GetParent(),s.root:GetParent()
        if not mapOrdinary(fp) or fp~=UIParent or not mapOrdinary(sp) or sp~=UIParent
            or not mapLeaseParentSafe(l.independentLayout.container,l.frame)
            or not mapLeaseParentSafe(l.map,l.independentLayout.container) then return false end
        local locked=InCombatLockdown()
        if not mapOrdinary(locked) or (locked~=nil and type(locked)~="boolean") then return false end
        return true
    end)
    return ok and result==true
end

-- Hide the native root, not its alpha. All captured footer/header controls
-- descend from it; parked controls descend from the hidden shell parking
-- frame. The independent overlay is stopped separately after the pair.
function NativeAccess:WritePreparedVisibility(wanted)
    if not self:CanUsePreparedMap() then return false,"visibility-capability-refused" end
    local l,s=self.liveMapLease,self.liveMapShell
    local function set(frame,method)
        local ok,value=pcall(frame[method],frame)
        return ok and mapOrdinary(value) and value~=false
    end
    if wanted then
        if C_GameRules and Enum and Enum.GameRule and Enum.GameRule.MinimapDisabled then
            local ok,blocked=pcall(C_GameRules.IsGameRuleActive,Enum.GameRule.MinimapDisabled)
            if not ok or not mapOrdinary(blocked) or blocked~=false then return false,"visibility-game-rule-refused" end
        end
        if not set(s.root,"Show") then
            if not set(s.root,"Hide") then self.liveMapPreparedInvalid=true end
            return false,"visibility-shell-show-refused"
        end
        if not set(l.frame,"Show") then
            -- One rollback to the previous closed pair. If native Hide is
            -- refused, leave the shell available with the retained owner.
            if set(l.frame,"Hide") then
                if not set(s.root,"Hide") then self.liveMapPreparedInvalid=true end
            else self.liveMapPreparedInvalid=true end
            return false,"visibility-native-show-refused"
        end
    else
        if not set(l.frame,"Hide") then
            if not set(l.frame,"Show") then self.liveMapPreparedInvalid=true end
            return false,"visibility-native-hide-refused"
        end
        if not set(s.root,"Hide") then
            local shellOK=set(s.root,"Show")
            local nativeOK=set(l.frame,"Show")
            if not shellOK or not nativeOK then self.liveMapPreparedInvalid=true end
            return false,"visibility-shell-hide-refused"
        end
    end
    self.liveMapVisible=wanted
    if not wanted then Logres.ControllerDirectCombatChartView=false end
    Logres.MinimapLiveActive=wanted
    if not wanted and Logres.RefreshControllerChartPlayerMenu then Logres:RefreshControllerChartPlayerMenu() end
    return true,wanted and "prepared-visible" or "prepared-hidden"
end

function NativeAccess:CanStartPreparedOverlay(root)
    return self.liveMapPrepared==true and self.liveMapVisible==true
        and not self.liveMapPreparedInvalid and self.liveMapShell and self.liveMapShell.root==root
        and self:CanUsePreparedMap()
end

function NativeAccess:RequestPreparedMap(wanted,source)
    if self.liveMapPreparedInvalid then return false,"prepared-layout-invalid" end
    if self.liveMapVisible==wanted then return true,wanted and "prepared-visible" or "prepared-hidden" end
    if not self:CanUsePreparedMap() then
        self.liveMapVisibilityReason="visibility-capability-refused"
        -- Only OOC may the old restoration path replace a refused prepared
        -- layout. Do not retry a failed visibility setter or a combat refusal.
        if mapUnlocked() then
            self.liveMapRequested=false
            if self:ReleaseLiveMinimap("visibility-capability-lost") then
                return self:RequestLiveMinimap(wanted,source)
            end
        end
        return false,self.liveMapVisibilityReason
    end
    if not wanted then
        if mapUnlocked() and self.blipTrial and not self:RestoreBlipTrial("chart-hidden") then
            return false,"blip-restore-deferred"
        end
        cancelMapDirectDrag(self.liveMapLease.directDrag,self.liveMapShell)
        self.liveMapShell:CancelMoveMode()
    end
    local ok,reason=self:WritePreparedVisibility(wanted)
    self.liveMapVisibilityReason=reason
    if not ok then
        self.liveMapVisibilityFailures=(self.liveMapVisibilityFailures or 0)+1
        return false,reason
    end
    self.liveMapRequested=wanted;self.liveMapClosePending=false
    if not wanted then self.liveMapCloseSource=source end
    self.liveMapReason=reason
    self.liveMapVisibilityChanges=(self.liveMapVisibilityChanges or 0)+1
    if wanted then
        Logres.MinimapPreview:Hide()
        self:StartLiveMapPresentation()
    else
        self:CancelCleanBlipRecovery("chart-hidden");self:RefreshCleanBlipControl()
        local o=Logres.LiveMinimapQuests
        if o then
            local stopped=pcall(o.Stop,o,"chart-hidden")
            if not stopped then
                -- The independent overlay is not a child of the hidden
                -- native root. Withdraw its owned surface on Stop failure.
                if o.root then pcall(o.root.Hide,o.root) end
                self.liveMapVisibilityFailures=(self.liveMapVisibilityFailures or 0)+1
                self.liveMapPreparedInvalid=true
                self.liveMapVisibilityReason="owned-overlay-stop-refused"
            end
        end
        self.liveMapShell:SetLiveProgressionWanted(false)
        self:SyncChartBagForeground(false)
        self:SyncChartForeground(false)
    end
    if Logres.TraceEvent then Logres:TraceEvent("navigation","live-minimap",{reason=reason,result=wanted}) end
    return true,reason
end

-- One explicit preparation edge at world entry, never a polling/reassertion
-- path. A refused preparation falls back to the historical reversible lease.
function NativeAccess:PrepareLiveMinimap()
    if not self.liveMapPrepareEnabled or not mapUnlocked() or self.liveMapLease
        or self.liveMapPrior~=nil or self.manualOpen.navigation or self.liveMapRequested
        or Logres:GetPreference("immersionEnabled")~=true then return false end
    local ok,eligible=pcall(function()
        local v,b,_,i=GetBuildInfo()
        return mapOrdinary(v) and v=="1.60.1" and mapOrdinary(i) and i==16001
            and self:IsChartBuildSupported(b) and mapFrameSafe(MinimapCluster) and mapFrameSafe(Minimap)
    end)
    if not ok or eligible~=true then self.liveMapVisibilityReason="prepare-capability-refused";return false end
    self.liveMapPreparing=true
    local called,prepared=pcall(self.OpenLiveMinimap,self)
    self.liveMapPreparing=false
    if called and prepared==true and self.liveMapPrepared then return true end
    self.liveMapRequested=false
    if self.liveMapLease or self.liveMapPrior~=nil then self:ReleaseLiveMinimap("prepare-refused") end
    self.liveMapVisibilityReason="prepare-refused"
    return false
end

function NativeAccess:ReleaseLiveMinimap(reason)
    Logres.ControllerDirectCombatChartView=false
    if Logres.ControllerChartFocus then Logres.ControllerChartFocus:CancelReturn(self) end
    if Logres.ControllerChartBack then Logres.ControllerChartBack:ReleaseFor(self,"chart-lease-release") end
    -- A visibility close is not a release. Actual invalidation/stock/OFF
    -- restores the captured layout OOC, including its originally shown root.
    if self.liveMapPrepared then
        self.liveMapPreparedInvalid=true
        if not mapUnlocked() then self.liveMapClosePending=true;self.liveMapReason="restore-deferred";return false end
    end
    if self.cleanBlipRecoveryLease then
        self:CancelCleanBlipRecovery("lease-release");self:RefreshCleanBlipControl()
    end
    if self.blipTrial and not self:RestoreBlipTrial("lease-release") then
        self.liveMapReason="blip-restore-deferred";return false
    end
    if self.liveMapPrepared and not self.liveMapVisible then
        -- Restore the originally shown stock root before dropping ownership
        -- so a subsequent Fold cannot capture a falsely hidden snapshot.
        local l,s=self.liveMapLease,self.liveMapShell
        local ok,ready=pcall(function()
            if not l or not s or not mapFrameSafe(l.frame) or not mapFrameSafe(s.root) then return false end
            local parent=l.frame:GetParent()
            if not mapOrdinary(parent) or parent~=UIParent then return false end
            local shellResult=s.root:Show()
            if not mapOrdinary(shellResult) or shellResult==false then return false end
            local result=l.frame:Show()
            return mapOrdinary(result) and result~=false
        end)
        if not ok or ready~=true then self.liveMapReason="restore-failed";return false end
        self.liveMapVisible=true;Logres.MinimapLiveActive=true
    end
    if reason=="closed" and self:CanRetainDeferredMinimap() then
        self.liveMapReason="restore-deferred"
        return false
    end
    -- Invalid leases and actual restoration withdraw owned overlays.
    if Logres.LiveMinimapQuests then pcall(Logres.LiveMinimapQuests.Stop,Logres.LiveMinimapQuests,reason) end
    if self.liveMapShell then
        cancelMapDirectDrag(self.liveMapLease and self.liveMapLease.directDrag,self.liveMapShell)
        self.liveMapShell:CancelMoveMode()
    end
    local lease = self.liveMapLease
    if lease then
        if not mapUnlocked() or not mapFrameSafe(lease.frame) then
            self.liveMapReason = "restore-deferred"
            return false
        end
        local frame = lease.frame
        -- Attempt every independent restoration even if another setter fails.
        -- Retain the lease and shell on failure; never hide a still-anchored map.
        local result = true
        local function restore(fn)
            if not pcall(fn) then result = false end
        end
        restore(function() restoreMapDirectDrag(lease.directDrag,self.liveMapShell) end)
        for _,t in ipairs(lease.utilityArt or {}) do restore(function() restoreMapUtilityArt(t) end) end
        for _,t in ipairs(lease.palette or {}) do
            if t.touched then restore(function() writeMapPalette(t,true);t.touched=false end) end
        end
        if lease.mask then
            if lease.mask.external then
                -- Do not overwrite a newer foreign native configuration.
                self.liveMapMaskReason = "external-mask-preserved"
            elseif not lease.mask.touched then
                -- Setup did not reach the mask setter.
            elseif self:WriteLiveMapMask(lease, lease.mask.asset) then
                self.liveMapMaskReason = lease.mask.stockPolicy and "stock-mask-restored" or "mask-restored"
            else
                result = false
            end
        end
        -- Restore native controls before discarding the replacement shell.
        if lease.mask and (lease.mask.external or self.liveMapMaskReason=="mask-restored" or self.liveMapMaskReason=="stock-mask-restored" or not lease.mask.touched) then releaseMapShape(lease) end
        for _,v in ipairs(lease.zoomPark or {}) do
            restore(function() restoreMapControl(v,self.liveMapShell.nativeParking) end)
        end
        if lease.locationPark then
            restore(function() restoreMapControl(lease.locationPark,self.liveMapShell.nativeParking) end)
        end
        if lease.footer then
            for _,v in ipairs(lease.footer.tokens) do
                if v.touched then
                    if mapLeaseParentSafe(v.frame,v.parent) then
                        restore(function() v.frame:SetScale(v.scale) end)
                        restore(function() restoreMapPoints(v.frame,v.points,{"CENTER",self.liveMapShell.root,"BOTTOMLEFT",v.x/v.targetEffective,14/v.targetEffective}) end)
                    else result=false end
                end
            end
        end
        local t=lease.independentLayout
        if t then
            for _,v in ipairs(t.headerTextures) do
                if v.touched then
                    if mapLeaseParentSafe(v.region,v.parent) then
                        restore(function() v.region:SetVertexColor(v.r,v.g,v.b,v.a) end)
                    else result=false end
                end
            end
            if t.regionTouched then
                if mapLeaseParentSafe(t.region,t.button) then
                    restore(function() t.region:SetSize(t.regionWidth,t.regionHeight) end)
                    restore(function() restoreMapPoints(t.region,t.regionPoints,{"LEFT",t.button,"LEFT",4,0}) end)
                else result=false end
            end
            if t.buttonTouched then
                if mapLeaseParentSafe(t.button,t.frame) then
                    restore(function() t.button:SetSize(t.buttonWidth,t.buttonHeight) end)
                    restore(function() restoreMapPoints(t.button,t.buttonPoints,{"TOPLEFT",self.liveMapShell.root,"TOPLEFT",60/lease.fitScale,-8/lease.fitScale}) end)
                else result=false end
            end
            if t.containerTouched then
                if mapLeaseParentSafe(t.container,t.frame) then
                    restore(function() t.container:SetScale(t.scale) end)
                    restore(function() restoreMapPoints(t.container,t.points,{"CENTER",self.liveMapShell.viewport,"CENTER",0,0}) end)
                else result=false end
            end
        end
        if lease.zoneFont and lease.zoneFont.touched then
            local z = lease.zoneFont
            if mapLeaseParentSafe(z.region, z.parent) then
                restore(function() writeMapZoneFont(z.region, z.path, z.size, z.flags) end)
            else
                result = false
            end
        end
        for _, token in ipairs(lease.launchers or {}) do
            if token.touched then
                if mapLeaseParentSafe(token.button, token.parent) then
                    restore(function() token.button:Show() end)
                else
                    result = false
                end
            end
        end
        if lease.trim then
            local trim = lease.trim
            if mapFrameSafe(trim.parent) and mapFrameSafe(trim.region) then
                -- Capture accepted only an originally shown texture. Restore
                -- its native Show even if another layout setter fails.
                restore(function() trim.region:Show() end)
            else
                result = false
            end
        end
        local anchored = pcall(function()
            frame:ClearAllPoints()
            for _, p in ipairs(lease.points) do frame:SetPoint(p[1], p[2], p[3], p[4], p[5]) end
        end)
        if not anchored then
            result = false
            -- If original anchors are rejected, retain the visible host and
            -- attempt its known safe anchor rather than leave zero points.
            pcall(function()
                frame:ClearAllPoints()
                frame:SetPoint("CENTER", self.liveMapShell.viewport, "CENTER", 0, 0)
            end)
        end
        restore(function() frame:SetScale(lease.scale) end)
        restore(function() frame:SetAlpha(lease.alpha) end)
        restore(function() frame:SetFrameStrata(lease.strata) end)
        restore(function() frame:SetFrameLevel(lease.level) end)
        for _,v in ipairs(lease.zoomPark or {}) do restore(function() finishMapControl(v) end) end
        if lease.locationPark then
            restore(function() finishMapControl(lease.locationPark); self.liveMapShell:RenderLocation(nil) end)
        end
        if not result then self.liveMapReason = "restore-failed"; return false end
        -- Restore stock first; then remove the owned shell/marker scale.
        -- The shell is an owned root and never has a permanent native parent.
        if lease.presentationTouched then
            restore(function()
                local v=self.liveMapShell.root:SetScale(1)
                assert(mapOrdinary(v) and v~=false)
            end)
        end
        local overlay=Logres.LiveMinimapQuests
        if overlay and overlay.SetControllerPresentationScale then
            restore(function() assert(overlay:SetControllerPresentationScale(1)) end)
        end
        if not result then self.liveMapReason="restore-failed";return false end
        self.liveMapShell.presentationScale=1
        -- Native zoom is an intentional user action, not an automatic layout
        -- mutation; preserve it as stock normally would. Native tracking settings are untouched.
        self.liveMapLease = nil
        self.liveMapPrepared=false;self.liveMapPreparedInvalid=false;self.liveMapVisible=false;self.liveMapCombatResume=false
        self.liveMapLocationDeferred=false
        self.liveMapTrimReason = "restored"
        Logres.MinimapLiveActive = false
        self.liveMapShell:SetLiveProgressionWanted(false)
        self.liveMapShell.root:Hide()
        if Logres.RefreshControllerChartPlayerMenu then Logres:RefreshControllerChartPlayerMenu() end
    end
    if self.liveMapPrior ~= nil then
        self.manualOpen.navigation = self.liveMapPrior
        self.liveMapPrior = nil
    end
    self.liveMapClosePending = false
    self.liveMapReason = reason or "closed"
    self:SyncChartBagForeground(false)
    self:SyncChartForeground(false)
    return true
end

function NativeAccess:OpenLiveMinimap()
    if self.liveMapLease then return true end
    if not mapUnlocked() then self.liveMapReason = "open-deferred"; return false end
    if C_GameRules and Enum and Enum.GameRule and Enum.GameRule.MinimapDisabled then
        local ok, blocked = pcall(C_GameRules.IsGameRuleActive, Enum.GameRule.MinimapDisabled)
        if not ok or not mapOrdinary(blocked) or blocked ~= false then
            self.liveMapRequested = false
            self.liveMapReason = "native-map-rule-unavailable-or-disabled"
            return false
        end
    end
    if self.liveMapPrior == nil then self.liveMapPrior = self.manualOpen.navigation == true end
    self.manualOpen.navigation = true
    -- First restore the existing native-fold snapshot; never force a map that
    -- was originally hidden by the client to become visible.
    if not self:Restore("navigation", "live-map-open") then
        self.liveMapRequested = false; self.liveMapReason = "stock-restore-failed"; return false
    end
    local frame = MinimapCluster
    local lease = captureMapRoot(frame)
    local function fallback(reason)
        self.liveMapRequested = false
        self.liveMapReason = reason
        -- Keep the restored stock surface available and binding able to close
        -- the fallback lease. No fixture art is displayed as live geography.
        return false
    end
    if not lease then return fallback("stock-fallback-capability") end
    local ok, shown = pcall(frame.IsShown, frame)
    if not ok or not mapOrdinary(shown) or shown ~= true then return fallback("stock-map-not-shown") end
    local built, shell = pcall(self.BuildLiveMinimap, self)
    if not built or not shell then return fallback("stock-fallback-shell") end
    local presentation=self:ControllerChartFactor(shell)
    shell.presentationScale=presentation
    local prepared, scale, vw, vh = pcall(function()
        if not self:PlaceLiveMinimapShell(shell) then return nil end
        local width, height = shell.viewport:GetWidth(), shell.viewport:GetHeight()
        if not mapNumber(width, 1, 2000) or not mapNumber(height, 1, 2000) then return nil end
        -- Fit the stock cluster first. A separate square-capable container
        -- lease may enlarge its terrain without resizing the map itself.
        return math.min(width / lease.width, height / lease.height), width, height
    end)
    if not prepared or not mapNumber(scale, 0.5, 2) then return fallback("stock-fallback-size") end
    lease.fitScale, lease.viewWidth, lease.viewHeight = scale, vw, vh
    lease.presentationScale=presentation
    -- The independent layout capture and projection remain in logical chart
    -- units. The actual cluster, shell and owned overlay receive the same
    -- multiplier, once, only inside this already reversible acquisition.
    if not mapNumber(scale*presentation,0.5,2.5) then return fallback("stock-fallback-controller-fit") end
    captureMapTerrainFit(lease)
    -- All getters are captured before writes. One owner retains the lease
    -- until exact restoration succeeds, including on partial setup failure.
    if self.liveMapTrimEvent then
        lease.trim, self.liveMapTrimReason = captureMapTrim()
    else
        self.liveMapTrimReason = "rotation-event-unavailable"
    end
    lease.launchers, self.liveMapLauncherReason = captureMapLaunchers(lease)
    lease.zoneFont, self.liveMapZoneFontReason = captureMapZoneFont(lease)
    lease.independentLayout, self.liveMapIndependentReason = captureMapIndependentLayout(lease)
    lease.mask, self.liveMapMaskReason = self:CaptureLiveMapMask(lease)
    lease.footer, self.liveMapFooterReason = captureMapFooter(lease)
    lease.zoomPark=captureMapZoomParking(lease,shell)
    lease.locationPark,lease.locationModel=captureMapLocationParking(lease,shell,self.liveMapZoneEvents)
    lease.shapeProvider=captureMapShapeProvider(lease)
    lease.directDrag,self.liveMapDirectReason=captureMapDirectDrag(lease)
    lease.palette=captureMapPalette(lease)
    lease.utilityArt=captureMapUtilityArt(lease)
    local prior = self.liveMapPrior
    self.liveMapLease = lease
    Logres.MinimapLiveActive = true
    local applied = pcall(function()
        if presentation~=1 then
            local original=shell.root:GetScale()
            assert(mapNumber(original,1,1))
            lease.presentationTouched=true
            local set=shell.root:SetScale(presentation)
            assert(mapOrdinary(set) and set~=false)
        end
        local overlay=Logres.LiveMinimapQuests
        if overlay and overlay.SetControllerPresentationScale then
            assert(overlay:SetControllerPresentationScale(presentation))
        elseif presentation~=1 then error("controller-overlay-unavailable") end
        Logres.MinimapPreview:Hide()
        assert(shell:RenderNative({kind="native", zoom=lease.zoom, levels=lease.levels, terrainFit=lease.independentLayout ~= nil, squareFit=lease.mask ~= nil and not lease.mask.external, footerFit=lease.footer and lease.footer.centerZoom}))
        shell.root:Show()
        scale=scale*presentation
        frame:SetScale(scale)
        -- P0541: partial native opacity may blank indoor terrain while blips survive.
        -- Keep the parchment shell translucent; restore the captured stock alpha on release.
        frame:SetAlpha(1)
        lease.requestedAlpha = 1
        frame:SetFrameStrata("MEDIUM")
        frame:SetFrameLevel(shell.root:GetFrameLevel() + 2)
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", shell.viewport, "CENTER", 0, 0)
        if lease.trim then
            lease.trim.region:Hide()
            self.liveMapTrimReason = "fixed-ring-hide-requested"
        end
        if lease.mask and not lease.mask.external then
            lease.mask.touched = true
            assert(self:WriteLiveMapMask(lease, SQUARE_MAP_MASK))
            if not lease.mask.external then self.liveMapMaskReason = lease.mask.stockPolicy and "square-stock-policy-requested" or "square-mask-requested" end
        end
        for _, token in ipairs(lease.launchers) do
            token.touched = true
            token.button:Hide()
        end
        if lease.zoneFont then
            local z = lease.zoneFont
            z.touched = true
            writeMapZoneFont(z.region, z.targetPath, z.targetSize, z.targetFlags)
            self.liveMapZoneFontReason = "zone-font-requested"
        end
        if lease.independentLayout then
            applyMapIndependentLayout(lease,shell)
            self.liveMapIndependentReason="independent-layout-requested"
        end
        if lease.footer then
            applyMapFooter(lease,shell)
            self.liveMapFooterReason=lease.footer.centerZoom and "footer-integrated-requested" or "footer-diel-requested"
        end
        for _,v in ipairs(lease.zoomPark or {}) do parkMapControl(v,shell.nativeParking) end
        if lease.locationPark then
            shell:RenderLocation(lease.locationModel)
            parkMapControl(lease.locationPark,shell.nativeParking)
        end
        publishMapShape(lease)
        for _,t in ipairs(lease.palette) do t.touched=true;writeMapPalette(t,false) end
        for _,t in ipairs(lease.utilityArt) do applyMapUtilityArt(self,t) end
        applyMapDirectDrag(self,lease,shell)
        if lease.directDrag then self.liveMapDirectReason="direct-requested" end
        self:UpdateLiveMapMoveMode()
    end)
    if not applied then
        self.liveMapRequested = false
        if self:ReleaseLiveMinimap("setup-rolled-back") then
            -- Retain stock access on failed styling, not an invisible fold.
            self.liveMapPrior = prior
            self.manualOpen.navigation = true
            self.liveMapReason = "stock-fallback-setup"
        end
        return false
    end
    if self.liveMapPrepareEnabled and self:CanUsePreparedMap() then
        self.liveMapPrepared=true;self.liveMapPreparedInvalid=false;self.liveMapVisible=true
        -- Build owned frames before first possible combat open; no source
        -- sample, suppression, progression driver or overlay driver while closed.
        local o=Logres.LiveMinimapQuests
        if o and type(o.Build)=="function" then pcall(o.Build,o) end
        pcall(shell.BuildLiveProgression,shell)
        if self.liveMapPreparing then
            local hidden,reason=self:WritePreparedVisibility(false)
            self.liveMapVisibilityReason=reason
            if not hidden then return false end
            self.liveMapReason="prepared-hidden"
            return true
        end
    elseif self.liveMapPreparing then
        return false
    end
    self:StartLiveMapPresentation()
    self.liveMapReason = "native-layout-requested"
    return true
end

function NativeAccess:StartLiveMapPresentation()
    local shell=self.liveMapShell
    if not shell then return end
    self:SyncChartBagForeground(true)
    self:SyncChartForeground(true)
    if Logres.RefreshControllerChartPlayerMenu then Logres:RefreshControllerChartPlayerMenu() end
    shell:SetLiveProgressionWanted(true)
    if Logres.LiveMinimapQuests then pcall(Logres.LiveMinimapQuests.Start,Logres.LiveMinimapQuests,shell.root) end
    if not mapUnlocked() then
        if self.liveMapPrepared then self.liveMapCombatResume=true end
        return
    end
    local acquired,reason=self:TryCleanBlips()
    -- P0583: the first synchronous overlay tick can confirm indoor context
    -- before a clean trial exists. Retain only a same-lease callback/token;
    -- leave native stock untouched until the existing outdoor readiness gate.
    local o=Logres.LiveMinimapQuests
    if not acquired and reason=="chart-replacement-unavailable"
        and not self.blipTrial and not self.cleanBlipRecoveryLease
        and self.cleanBlipsWanted~=false and o and o.running
        and o.ordinaryIndoor==true and o.nativeMap==self.liveMapLease.map
        and o.shellRoot==shell.root then
        self.cleanBlipRecoveryLease=self.liveMapLease
        self.cleanBlipRecoveryResult="indoor-open-pending"
        o.cleanBlipOwner=self
        self:RefreshCleanBlipControl()
    end
end

-- A refused preparation need not block all navigation. Use the existing
-- originally-shown fold token, and only visibility of the exact ordinary
-- stock cluster. No styled acquisition or clean suppression while locked.
function NativeAccess:RequestCombatStockMap(wanted)
    if not self.liveMapPrepareEnabled or self.liveMapLease or self.liveMapPrior~=nil
        or self.manualOpen.navigation then return false,"combat-stock-unavailable" end
    local tokens=self.snapshots.navigation
    local token=tokens and #tokens==1 and tokens[1]
    local ok,eligible=pcall(function()
        local locked=InCombatLockdown()
        if not mapOrdinary(locked) or locked~=true or not token or token.shown~=true
            or not mapOrdinary(MinimapCluster) or token.frame~=MinimapCluster
            or not mapFrameSafe(token.frame) or not mapFrameSafe(Minimap) then return false end
        local parent=token.frame:GetParent()
        if not mapOrdinary(parent) or parent~=UIParent then return false end
        if wanted and C_GameRules and Enum and Enum.GameRule and Enum.GameRule.MinimapDisabled then
            local blocked=C_GameRules.IsGameRuleActive(Enum.GameRule.MinimapDisabled)
            if not mapOrdinary(blocked) or blocked~=false then return false end
        end
        return true
    end)
    if not ok or eligible~=true then return false,"combat-stock-unavailable" end
    local method=wanted and "Show" or "Hide"
    local called,result=pcall(token.frame[method],token.frame)
    if not called or not mapOrdinary(result) or result==false then
        -- One attempt to retain the prior explicit stock visibility. Do not
        -- change the fold snapshot or claim the refused action succeeded.
        local rollback=self.liveMapCombatStock and "Show" or "Hide"
        pcall(token.frame[rollback],token.frame)
        self.liveMapVisibilityFailures=(self.liveMapVisibilityFailures or 0)+1
        return false,"combat-stock-visibility-refused"
    end
    self.liveMapCombatStock=wanted;self.liveMapRequested=wanted
    self.liveMapVisibilityReason=wanted and "combat-stock-visible" or "combat-stock-hidden"
    self.liveMapReason=self.liveMapVisibilityReason
    self.liveMapVisibilityChanges=(self.liveMapVisibilityChanges or 0)+1
    if Logres.TraceEvent then Logres:TraceEvent("navigation","live-minimap",{reason=self.liveMapReason,result=wanted}) end
    return true,self.liveMapReason
end

-- P0630: exact visible captured utility controls, not native child enumeration.
function NativeAccess:ChartControllerUtility(kind)
    local l=self.liveMapLease
    if not l or not self.liveMapVisible or not mapUnlocked() then return nil end
    for _,t in ipairs(l.utilityArt or {}) do
        if t.key==kind and t.touched and mapLeaseParentSafe(t.frame,t.parent) then
            local ok,shown=pcall(t.frame.IsVisible,t.frame)
            if ok and mapOrdinary(shown) and shown==true then return t.frame end
        end
    end
end

function NativeAccess:RequestLiveMinimap(wanted, source)
    if not wanted or source~="binding" then Logres.ControllerDirectCombatChartView=false end
    if not wanted and source~="world-map-priority" and Logres.ControllerChartFocus then
        Logres.ControllerChartFocus:CancelReturn(self)
    end
    if not wanted and Logres.ControllerChartBack then Logres.ControllerChartBack:ReleaseFor(self,"chart-close-requested") end
    if not self:IsEnabled() or Logres:GetPreference("immersionEnabled") ~= true then
        return false, "immersion-off-or-disabled"
    end
    local explicit=source=="binding" or source=="command" or source=="close-button"
    local priority=source=="world-map-priority" or source=="world-map-resume"
    if self.worldMapPriorityOpen and explicit then
        self.worldMapResume=wanted==true
        -- No visibility/layout write while the chart is suspended. A new
        -- explicit close can make one attempt to complete a refused hide.
        if not wanted and not self:SuspendChartForWorldMap() then return false,self.worldMapPriorityReason end
        self.worldMapPriorityReason=wanted and "chart-open-queued" or "chart-close-queued"
        return true,self.worldMapPriorityReason
    end
    if explicit then self.worldMapPriorityPending=false end
    if self.worldMapPriorityOpen and not priority and not wanted then self.worldMapResume=false end
    -- An existing visible lease is never resized mid-interaction. Rebase
    -- a closed chart on the next explicit open, after restoring stock OOC.
    if self.liveMapPrepared and wanted==true and explicit and not self.liveMapVisible
        and not self.liveMapPreparedInvalid and mapUnlocked() and self.liveMapShell and self.liveMapLease
        and self:ControllerChartFactor(self.liveMapShell)~=(self.liveMapLease.presentationScale or 1) then
        self.liveMapRequested=false
        if not self:ReleaseLiveMinimap("controller-scale-rebase") then return false,self.liveMapReason end
    end
    if self.liveMapPrepared and (explicit or priority) then
        if not self.liveMapPreparedInvalid then return self:RequestPreparedMap(wanted==true,source) end
        if not mapUnlocked() or not self:ReleaseLiveMinimap("prepared-invalid") then
            return false,"prepared-layout-invalid"
        end
    end
    if self.liveMapPrepared and wanted~=true then self.liveMapPreparedInvalid=true end
    if self.liveMapPrepareEnabled and not self.liveMapLease and not mapUnlocked()
        and (source=="binding" or source=="command" or priority) then
        local ok,reason=self:RequestCombatStockMap(wanted==true)
        if ok then return true,reason end
        self.liveMapVisibilityReason=reason
    end
    self.liveMapRequested = wanted == true
    if not self.liveMapRequested then
        if self.cleanBlipRecoveryLease then
            self:CancelCleanBlipRecovery("close-requested");self:RefreshCleanBlipControl()
        end
        self.liveMapCloseSource=source=="binding" and "binding" or source=="command" and "command"
            or source=="close-button" and "close-button" or source=="location-data-unavailable" and "location-data-unavailable"
            or source=="rotation-changed" and "rotation-changed" or "other"
    end
    self.liveMapStockPending = false
    -- Explicit map requests reconcile only the navigation domain.
    if self.liveMapRequested then
        self.liveMapClosePending = false
        local existing=self.liveMapLease~=nil
        self:OpenLiveMinimap()
        if existing and Logres.LiveMinimapQuests then pcall(Logres.LiveMinimapQuests.Start,Logres.LiveMinimapQuests,self.liveMapShell.root) end
    elseif self.liveMapLease or self.liveMapPrior ~= nil then
        if self.liveMapShell then
            cancelMapDirectDrag(self.liveMapLease and self.liveMapLease.directDrag,self.liveMapShell)
            self.liveMapShell:CancelMoveMode()
        end
        if not mapUnlocked() then
            self.liveMapClosePending = true
            if not self:CanRetainDeferredMinimap() and Logres.LiveMinimapQuests then
                pcall(Logres.LiveMinimapQuests.Stop,Logres.LiveMinimapQuests,"close-requested")
            end
            self.liveMapReason = "restore-deferred"
            return false, self.liveMapReason
        end
        self:ReleaseLiveMinimap("closed")
    end
    if not self.liveMapRequested and not self.liveMapLease and self.liveMapPrior == nil
        and self.snapshots.navigation and not mapUnlocked() then
        self.liveMapReason = "open-cancelled"
        return true, self.liveMapReason
    end
    local reconciled
    if self.manualOpen.navigation then reconciled = self:Restore("navigation", "manual-open")
    else reconciled = self:Fold("navigation") end
    if not reconciled and not self.liveMapRequested and not self.liveMapLease and self.liveMapPrior == nil then
        self.liveMapReason = "stock-fold-deferred-or-failed"
        return false, self.liveMapReason
    end
    local reason = self.liveMapReason or "not-attempted"
    if Logres.TraceEvent then Logres:TraceEvent("navigation", "live-minimap", {reason=reason, result=self.liveMapLease ~= nil}) end
    return (wanted == true and self.liveMapRequested and self.liveMapLease ~= nil)
        or (wanted ~= true and self.liveMapLease == nil and self.liveMapPrior == nil), reason
end

function NativeAccess:ToggleLiveMinimap(source)
    if self.worldMapPriorityOpen then return self:RequestLiveMinimap(not self.worldMapResume,source) end
    -- Pending open can be cancelled; a failed style attempt has a distinct
    -- stock access lease that the same explicit toggle can close.
    local open = self.liveMapRequested == true or self.liveMapLease ~= nil or self.liveMapPrior ~= nil
    if self.liveMapPrepared then open=self.liveMapVisible==true end
    return self:RequestLiveMinimap(not open, source)
end

-- P0595: WorldMap owns its hierarchy. Only the chart's existing reversible
-- visibility path yields to the native map. The queued selection is separate
-- from actual chart visibility, and never triggers a native map mutation.
function NativeAccess:SuspendChartForWorldMap()
    self.worldMapPriorityPending=false
    if not self.worldMapPriorityOpen then return false end
    if self.liveMapPrepared and not self.liveMapVisible then
        self.worldMapPriorityReason="chart-already-hidden";return true
    end
    if not self.liveMapRequested and not self.liveMapLease and self.liveMapPrior==nil
        and not self.liveMapCombatStock then
        self.worldMapPriorityReason="chart-already-hidden";return true
    end
    local ok,reason=self:RequestLiveMinimap(false,"world-map-priority")
    self.worldMapPriorityReason=ok and "chart-suspended" or reason
    if not ok then
        self.worldMapPriorityFailures=(self.worldMapPriorityFailures or 0)+1
        self.worldMapPriorityPending=not mapUnlocked()
    end
    return ok
end

function NativeAccess:OnWorldMapPriority(open)
    if not self.worldMapPriorityRegistered or self.worldMapPriorityOpen==open then return end
    self.worldMapPriorityOpen=open
    -- OnEnable runs before the module enabled flag is set. Record native
    -- priority then, without requesting a chart from a disabled module.
    if not self:IsEnabled() then self.worldMapResume=false;self.worldMapPriorityPending=false;return end
    if open then
        self.worldMapResume=self.liveMapRequested==true or self.liveMapCombatStock==true
            or (self.liveMapPrepared and self.liveMapVisible==true)
            or (not self.liveMapPrepared and (self.liveMapLease~=nil or self.liveMapPrior~=nil))
        if Logres:GetPreference("immersionEnabled")==true then self:SuspendChartForWorldMap()
        else self.worldMapResume=false end
    else
        local resume=self.worldMapResume==true
        self.worldMapResume=false;self.worldMapPriorityPending=false
        if Logres:GetPreference("immersionEnabled")~=true then return end
        if resume then
            local ok,reason=self:RequestLiveMinimap(true,"world-map-resume")
            self.worldMapPriorityReason=ok and "chart-resumed" or reason
            if ok and Logres.ControllerChartFocus then Logres.ControllerChartFocus:ReturnWorldMap(self) end
            if not ok then self.worldMapPriorityFailures=(self.worldMapPriorityFailures or 0)+1 end
        elseif self.liveMapRequested or self.liveMapCombatStock or (self.liveMapPrepared and self.liveMapVisible) then
            local ok,reason=self:RequestLiveMinimap(false,"world-map-priority")
            self.worldMapPriorityReason=ok and "chart-selection-closed" or reason
            if not ok then
                self.worldMapPriorityFailures=(self.worldMapPriorityFailures or 0)+1
                self.worldMapPriorityPending=not mapUnlocked()
            end
        else self.worldMapPriorityReason="chart-selection-closed" end
    end
end

function NativeAccess:InstallWorldMapPriority()
    if self.worldMapPriorityRegistered then return true end
    local registry=EventRegistry
    if not mapOrdinary(registry) or not registry or type(registry.RegisterCallback)~="function"
        or type(registry.UnregisterCallback)~="function" then return false end
    local function register(event,open)
        local ok,result=pcall(registry.RegisterCallback,registry,event,function() self:OnWorldMapPriority(open) end,self)
        return ok and mapOrdinary(result) and result~=false
    end
    local function cleanup()
        self.worldMapPriorityRegistered=false;self.worldMapPriorityOpen=false
        self.worldMapResume=false;self.worldMapPriorityPending=false
        pcall(registry.UnregisterCallback,registry,"WorldMapOnShow",self)
        pcall(registry.UnregisterCallback,registry,"WorldMapOnHide",self)
    end
    if not register("WorldMapOnShow",true) or not register("WorldMapOnHide",false) then cleanup();return false end
    self.worldMapPriorityRegistered=true;self.worldMapPriorityOpen=false
    self:OwnCleanup(cleanup)
    -- A module re-enable may occur with a map already open. At this single
    -- installation edge, sample only ordinary unprotected visibility; the
    -- callbacks thereafter carry the native event, not protected state.
    if mapUnlocked() and mapFrameSafe(WorldMapFrame) then
        local ok,shown=pcall(WorldMapFrame.IsShown,WorldMapFrame)
        if ok and mapOrdinary(shown) and shown==true then self:OnWorldMapPriority(true) end
    end
    return true
end

BINDING_NAME_LOGRES_TOGGLE_MINIMAP = "Toggle Logres Minimap"
function Logres_ToggleMinimap()
    local owner = Logres:GetModule("NativeAccess")
    if owner and owner:IsEnabled() then
        local focus=Logres.ControllerPanelFocus
        local combatOK,locked=pcall(InCombatLockdown)
        local combat=combatOK and mapOrdinary(locked) and locked==true
        local viewOnly=focus and focus:Mode()==true and combat and owner.liveMapPrepared==true
            and not owner.liveMapPreparedInvalid and not owner.liveMapVisible and not owner.worldMapPriorityOpen
        Logres.ControllerDirectCombatChartView=viewOnly==true
        local ok, reason = owner:ToggleLiveMinimap("binding")
        if not (viewOnly and ok and owner.liveMapVisible==true and owner.liveMapPrepared==true
            and not owner.liveMapPreparedInvalid and not owner.worldMapPriorityOpen) then
            Logres.ControllerDirectCombatChartView=false
        end
        -- Direct user binding avoids dispatching Blizzard's full world map.
        -- OOC, reuse the exact prepared-chart focus admission. During lockdown
        -- visibility only is supported: never acquire/clear an override or
        -- close a Blizzard UIPanel. The same binding closes the chart.
        if focus and focus:Mode()==true then
            local open=ok and owner.liveMapVisible==true and owner.liveMapPrepared==true
            if owner.worldMapPriorityOpen then
                owner.controllerDirectChartReason="direct-world-map-priority"
            elseif open and mapUnlocked() and Logres.ControllerChartFocus then
                owner.controllerDirectChartReason=Logres.ControllerChartFocus:Begin(owner,nil)
                    and "direct-focus-requested" or "direct-focus-refused"
            elseif open and combat then
                owner.controllerDirectChartReason="direct-combat-view-only"
            elseif ok and owner.liveMapVisible==false then
                owner.controllerDirectChartReason="direct-closed"
            else owner.controllerDirectChartReason="direct-prepared-chart-unavailable" end
            Logres:TraceEvent("controller-radial","direct-binding",
                {reason=owner.controllerDirectChartReason,result=ok==true})
        end
        print("Logres minimap: " .. reason)
    end
end

function NativeAccess:RestoreAll(reason)
    local result = self:ReleaseLiveMinimap(reason)
    if self.chartBagLayer then result=false end
    if self.chartForegroundLeases and next(self.chartForegroundLeases) then result=false end
    for _, key in ipairs(DOMAIN_ORDER) do
        if not self:Restore(key, reason) then
            result = false
        end
    end
    return result
end

function NativeAccess:Reconcile(reason)
    self.lastEvent = reason or "reconcile"
    local wasDesired=self.desired
    self.desired = Logres:GetPreference("immersionEnabled") == true
    -- Never create or expose gameplay HUD click regions for stock access.
    -- The panel routes to the original Toggle handler and retains fallback.
    self.dock:Hide()
    if not self.desired then
        self.worldMapResume=false;self.worldMapPriorityPending=false
        self.liveMapRequested = false
        self.liveMapStockPending = false
        self.liveMapCombatStock=false
        self:RestoreAll("immersion-off")
        return
    end
    if reason=="preference" and not wasDesired and self.liveMapPrepareEnabled then self:PrepareLiveMinimap() end
    if self.liveMapPrepared and self.liveMapPreparedInvalid then
        if self:ReleaseLiveMinimap("closed") and self.liveMapStockPending then
            self.manualOpen.navigation=true;self.liveMapStockPending=false
        end
    elseif self.liveMapPrepared or (self.liveMapCombatStock and not mapUnlocked()) then
        -- Prepared/stock combat visibility belongs to explicit input, not reconciliation.
    elseif self.liveMapRequested then
        self:OpenLiveMinimap()
    elseif self.liveMapLease or self.liveMapClosePending then
        if self:ReleaseLiveMinimap("closed") and self.liveMapStockPending then
            self.manualOpen.navigation = true
            self.liveMapStockPending = false
        end
    end
    for _, key in ipairs(DOMAIN_ORDER) do
        if self.manualOpen[key] then
            self:Restore(key, "manual-open")
        else
            self:Fold(key)
        end
    end
end

function NativeAccess:Toggle(key)
    if key == "minimap" then return self:ToggleLiveMinimap("command") end
    if key=="navigation" or key=="all" then self.worldMapResume=false;self.worldMapPriorityPending=false end
    if (key == "navigation" or key == "all") and (self.liveMapLease or self.liveMapPrior ~= nil or self.liveMapRequested) then
        self.liveMapRequested = false
        self.liveMapCloseSource = "native-access-requested"
        if self.liveMapPrepared then self.liveMapPreparedInvalid=true end
        if self.cleanBlipRecoveryLease then
            self:CancelCleanBlipRecovery("stock-request");self:RefreshCleanBlipControl()
        end
        if self.blipTrial and not self:RestoreBlipTrial("stock-request") then
            self.liveMapClosePending=true;self.liveMapStockPending=key=="navigation"
            self.liveMapReason="blip-restore-deferred";return false,self.liveMapReason
        end
        if Logres.LiveMinimapQuests then pcall(Logres.LiveMinimapQuests.Stop,Logres.LiveMinimapQuests,"native-access-requested") end
        if self.liveMapShell then
            cancelMapDirectDrag(self.liveMapLease and self.liveMapLease.directDrag,self.liveMapShell)
            self.liveMapShell:CancelMoveMode()
        end
        if not mapUnlocked() then
            self.liveMapClosePending = true
            self.liveMapStockPending = key == "navigation"
            self.liveMapReason = "restore-deferred"
            return false, self.liveMapReason
        end
        if not self:ReleaseLiveMinimap("native-access-requested") then
            self.liveMapStockPending = key == "navigation"
            return false, self.liveMapReason
        end
        if key == "navigation" then
            self.manualOpen.navigation = true
            local ok = self:Restore("navigation", "manual-open")
            return ok, ok and "stock-map" or "deferred-combat"
        end
    end
    if key == "all" then
        local everythingOpen = true
        for _, domain in ipairs(DOMAIN_ORDER) do
            if not self.manualOpen[domain] then
                everythingOpen = false
            end
        end
        for _, domain in ipairs(DOMAIN_ORDER) do
            self.manualOpen[domain] = not everythingOpen
        end
    elseif DOMAIN_FRAMES[key] then
        self.manualOpen[key] = not self.manualOpen[key]
    else
        return false, "unknown-domain"
    end
    self:Reconcile("manual-toggle")
    if InCombatLockdown() then
        return false, "deferred-combat"
    end
    return true, "updated"
end

function NativeAccess:OnNativeEvent(event, arg)
    local bagSerial=self.chartBagSyncSerial or 0
    if event == "CVAR_UPDATE" then
        -- Native config may replace the fixed ring with a rotating pointer.
        -- Withdraw the lease rather than reasserting a visual mutation.
        if self.liveMapLease and self.liveMapLease.trim and mapOrdinary(arg)
            and type(arg) == "string" and arg:lower() == "rotateminimap" then
            self:RequestLiveMinimap(false, "rotation-changed")
        end
        return
    end
    if event == "MINIMAP_UPDATE_ZOOM" then self:RefreshLiveMinimapZoom(); return end
    if event == "MODIFIER_STATE_CHANGED" then self:UpdateLiveMapMoveMode(); return end
    if event=="ZONE_CHANGED" or event=="ZONE_CHANGED_INDOORS" or event=="ZONE_CHANGED_NEW_AREA" then
        if self.liveMapShell and self.liveMapShell.CancelWaypointInput then self.liveMapShell:CancelWaypointInput() end
        self:RefreshLiveMapLocation(); return
    end
    if event == "PLAYER_REGEN_DISABLED" then
        if self.liveMapPrepared and self.liveMapVisible then self.liveMapCombatResume=true end
        if self.blipTrial then self.blipTrial.pending=true;self.blipTrialReason="combat-restore-deferred";self:RefreshCleanBlipControl() end
        if self.liveMapShell then
            cancelMapDirectDrag(self.liveMapLease and self.liveMapLease.directDrag,self.liveMapShell)
            pcall(self.liveMapShell.CancelMoveMode, self.liveMapShell)
        end
        return
    end
    if event=="PLAYER_REGEN_ENABLED" then
        self.liveMapCombatStock=false
        if self.liveMapPrepared and not self.liveMapPreparedInvalid and self.liveMapLocationDeferred then
            self:RefreshLiveMapLocation()
        end
    end
    if event=="PLAYER_REGEN_ENABLED" and self.blipTrial then self:RestoreBlipTrial("combat-ended") end
    if event=="PLAYER_REGEN_ENABLED" and self.worldMapPriorityPending then
        if self.worldMapPriorityOpen then self:SuspendChartForWorldMap()
        else
            self.worldMapPriorityPending=false
            local ok,reason=self:RequestLiveMinimap(false,"world-map-priority")
            self.worldMapPriorityReason=ok and "chart-selection-closed" or reason
            if not ok then self.worldMapPriorityFailures=(self.worldMapPriorityFailures or 0)+1 end
        end
    end
    if event=="PLAYER_REGEN_ENABLED" and self.liveMapCombatResume then
        self.liveMapCombatResume=false
        if self.liveMapPrepared and not self.liveMapPreparedInvalid and self.liveMapVisible and not self.blipTrial then
            local o=Logres.LiveMinimapQuests
            if o and o.running and type(o.Tick)=="function" then pcall(o.Tick,o) end
            if not self.blipTrial then self:StartLiveMapPresentation() end
        end
    end
    if (event == "PLAYER_ENTERING_WORLD" or event == "EDIT_MODE_LAYOUTS_UPDATED") and self.liveMapLease then
        self.worldMapResume=false;self.worldMapPriorityPending=false
        self.liveMapRequested = false
        self:ReleaseLiveMinimap("native-layout-transition")
        if event == "EDIT_MODE_LAYOUTS_UPDATED" then self:Reconcile(event) end
    end
    if event=="PLAYER_ENTERING_WORLD" then
        self.liveMapPrepareEnabled=true
        if mapUnlocked() then self:PrepareLiveMinimap() else self.liveMapPreparePending=true end
    elseif event=="PLAYER_REGEN_ENABLED" and self.liveMapPreparePending then
        self.liveMapPreparePending=false;self:PrepareLiveMinimap()
    end
    if OBJECTIVE_REFRESH_EVENTS[event] then
        self:Refold("objectives", event)
        return
    end
    if CAST_REFRESH_EVENTS[event] then
        self:Refold("casts", event)
        return
    end
    if event=="ADDON_LOADED" and mapOrdinary(arg) and CHART_FOREGROUND_ADDONS[arg] and self:ChartForegroundWanted() then
        self:SyncChartForeground(true)
    end
    if event == "ADDON_LOADED" and (not mapOrdinary(arg) or not SOURCE_ADDONS[arg]) then
        return
    end
    if event == "ADDON_LOADED" then
        self:InstallRefoldHooks()
    end
    -- This is event-gated (never polled), and never mutates protected stock
    -- presentation while combat lockdown is active.
    self:Reconcile(event)
    -- One event-edge completion only, never a per-frame bag reassertion.
    if bagSerial==(self.chartBagSyncSerial or 0) and ((event=="PLAYER_REGEN_ENABLED" and self.chartBagPending)
        or (event=="ADDON_LOADED" and arg=="Blizzard_UIPanels_Game" and self.liveMapRequested)) then
        self:SyncChartBagForeground(self.liveMapRequested)
    end
    if event=="PLAYER_REGEN_ENABLED" and self.chartForegroundPending then
        self:SyncChartForeground(self:ChartForegroundWanted())
    end
end

function NativeAccess:IsLiveUtilityArtRequested(key)
    for _,t in ipairs(self.liveMapLease and self.liveMapLease.utilityArt or {}) do
        if t.key==key then return t.touched==true end
    end
    return false
end

-- P0542: expose owned acquisition intent only; no native pin geometry reads.
function NativeAccess:GetLiveProjectionIntent()
    local lease, shell = self.liveMapLease, self.liveMapShell
    if self.liveMapPrepared and (not self.liveMapVisible or self.liveMapPreparedInvalid) then return nil end
    if not lease or not shell or ((self.liveMapClosePending or not self.liveMapRequested) and not self:CanRetainDeferredMinimap())
        or not lease.independentLayout or not mapNumber(lease.terrainWidth,1,10000)
        or not mapNumber(lease.terrainHeight,1,10000) then return nil end
    local shape = lease.mask and not lease.mask.external and lease.shapeProvider
        and lease.shapeProvider.active == true and mapOrdinary(_G.GetMinimapShape)
        and _G.GetMinimapShape == lease.shapeProvider.provider and "SQUARE" or "UNKNOWN"
    return {width=lease.terrainWidth,height=lease.terrainHeight,shape=shape,
        zoom=shell.liveRenderedZoom}
end

-- P0562: explicit incident-only, read-only capability check. A getter
-- result cannot prove the CVar has a visual effect or a writable setter.
function NativeAccess:ProbeQuestBlobCapability()
    local cvar=C_CVar
    if not cvar or type(cvar.GetCVarInfo)~="function" then return {status="api-unavailable"} end
    local ok,value,defaultValue,serverAccount,serverCharacter,locked,secure,readOnly=pcall(cvar.GetCVarInfo,"minimapShowQuestBlobs")
    if not ok then return {status="query-failed"} end
    if not mapOrdinary(value) then return {status="restricted"} end
    if value==nil then return {status="cvar-unavailable"} end
    if type(value)~="string" or (value~="0" and value~="1") then return {status="value-unverified"} end
    if not mapOrdinary(locked) or type(locked)~="boolean" or not mapOrdinary(secure) or type(secure)~="boolean"
        or not mapOrdinary(readOnly) or type(readOnly)~="boolean" then return {status="flags-unverified"} end
    return {status=(locked or secure or readOnly) and "not-writable" or "ordinary-candidate",
        enabled=value=="1",locked=locked,secure=secure,readOnly=readOnly,
        setterPresent=type(cvar.SetCVar)=="function"}
end

function NativeAccess:GetDebugStatus()
    local pendingRefolds = 0
    for _, key in ipairs(DOMAIN_ORDER) do
        if self.pendingRefolds[key] then
            pendingRefolds = pendingRefolds + 1
        end
    end
    local folded = 0
    local open = 0
    local incomplete = 0
    local details = {}
    for _, key in ipairs(DOMAIN_ORDER) do
        local isFolded = self.snapshots[key] ~= nil
        local isOpen = self.manualOpen[key] == true
        if isFolded then folded = folded + 1 end
        if isOpen then open = open + 1 end
        if (self.desired and not isOpen and not isFolded)
            or (isOpen and isFolded)
        then
            incomplete = incomplete + 1
        end
        details[#details + 1] = key .. ":"
            .. (isFolded and "folded" or (isOpen and "open" or "native"))
            .. "/" .. tostring(self.lastReasons[key] or "none")
    end
    local foregroundCount=0
    for _,t in pairs(self.chartForegroundLeases or {}) do if t.applied then foregroundCount=foregroundCount+1 end end
    return {
        moduleEnabled = self:IsEnabled(),
        controllerRadialTrialReason=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.controllerRadialTrialReason or "not-attempted",
        controllerRadialTrialArmed=Logres.ControllerRadialTrial~=nil and Logres.ControllerRadialTrial.controllerRadialTrial~=nil,
        controllerRadialRepeatActive=Logres.ControllerRadialTrial~=nil and Logres.ControllerRadialTrial.controllerRadialTrial~=nil and Logres.ControllerRadialTrial.controllerRadialTrial.repeatDirect==true,
        controllerRadialRepeatSuccesses=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.controllerRadialRepeatSuccesses or 0,
        controllerRadialAutoEnabled=Logres.ControllerRadialTrial~=nil and Logres.ControllerRadialTrial.autoObserver~=nil and not Logres.ControllerRadialTrial.autoSuspended and not Logres.ControllerRadialTrial.autoBlocked,
        controllerRadialAutoBlocked=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.autoBlocked or "none",
        controllerRadialAutoSuccesses=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.controllerRadialAutoSuccesses or 0,
        controllerRadialAutoCloses=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.controllerRadialAutoCloses or 0,
        controllerRadialSameDispatchSuccesses=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.sameDispatchSuccesses or 0,
        controllerDirectChartReason=self.controllerDirectChartReason or "not-attempted",
        controllerChartBackActive=Logres.ControllerChartBack~=nil and Logres.ControllerChartBack.lease~=nil,
        controllerChartBackPending=Logres.ControllerChartBack~=nil and Logres.ControllerChartBack.pending==true,
        controllerChartBackReason=Logres.ControllerChartBack and Logres.ControllerChartBack.reason or "not-attempted",
        controllerChartBackRequests=Logres.ControllerChartBack and Logres.ControllerChartBack.requests or 0,
        controllerChartBackCloses=Logres.ControllerChartBack and Logres.ControllerChartBack.closes or 0,
        controllerChartBackFailures=Logres.ControllerChartBack and Logres.ControllerChartBack.failures or 0,
        controllerChartBackBagWaiting=Logres.ControllerRadialTrial~=nil and Logres.ControllerRadialTrial.controllerRadialTrial~=nil and Logres.ControllerRadialTrial.controllerRadialTrial.bagBackWait~=nil,
        controllerChartBackBagReason=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.bagBackReason or "not-attempted",
        controllerChartBackBagRestores=Logres.ControllerRadialTrial and Logres.ControllerRadialTrial.bagBackRestores or 0,
        liveMinimapWorldMapPriorityRegistered=self.worldMapPriorityRegistered==true,
        liveMinimapWorldMapPriorityOpen=self.worldMapPriorityOpen==true,
        liveMinimapWorldMapResume=self.worldMapResume==true,
        liveMinimapWorldMapPriorityPending=self.worldMapPriorityPending==true,
        liveMinimapWorldMapPriorityReason=self.worldMapPriorityReason or "not-attempted",
        liveMinimapWorldMapPriorityFailures=self.worldMapPriorityFailures or 0,
        liveMinimapForegroundCount=foregroundCount,
        liveMinimapForegroundPending=self.chartForegroundPending==true,
        liveMinimapForegroundReason=self.chartForegroundReason or "not-attempted",
        liveMinimapForegroundFailures=self.chartForegroundFailures or 0,
        liveMinimapForegroundRefusals=self.chartForegroundRefusals or 0,
        liveMinimapRequested = self.liveMapRequested == true,
        liveMinimapLease = self.liveMapLease ~= nil,
        liveMinimapFallback = self.liveMapPrior ~= nil and not self.liveMapLease,
        liveMinimapReason = self.liveMapReason or "not-attempted",
        liveMinimapZoomEvent = self.liveMapZoomEvent == true,
        liveMinimapClosePending = self.liveMapClosePending == true,
        liveMinimapCloseSource = self.liveMapCloseSource,
        liveMinimapCloseRetained = self:CanRetainDeferredMinimap(),
        liveMinimapPrepared = self.liveMapPrepared==true,
        liveMinimapVisible = self.liveMapCombatStock==true or (self.liveMapPrepared and self.liveMapVisible==true) or (not self.liveMapPrepared and self.liveMapLease~=nil),
        liveMinimapCombatStock = self.liveMapCombatStock==true,
        liveMinimapLocationDeferred = self.liveMapLocationDeferred==true,
        liveMinimapVisibilityReason = self.liveMapVisibilityReason or "not-attempted",
        liveMinimapVisibilityChanges = self.liveMapVisibilityChanges or 0,
        liveMinimapVisibilityFailures = self.liveMapVisibilityFailures or 0,
        liveMinimapBagLayerLease = self.chartBagLayer~=nil and self.chartBagLayer.applied==true,
        liveMinimapBagLayerPending = self.chartBagPending==true,
        liveMinimapBagLayerReason = self.chartBagReason or "not-attempted",
        liveMinimapBagLayerFailures = self.chartBagFailures or 0,
        liveMinimapTrimLease = self.liveMapLease ~= nil and self.liveMapLease.trim ~= nil,
        liveMinimapTrimReason = self.liveMapTrimReason or "not-attempted",
        liveMinimapMaskReason = self.liveMapMaskReason or "not-attempted",
        liveMinimapMaskObserved = self.liveMapMaskObserved ~= nil,
        liveMinimapMaskObserver = self.liveMapMaskObserverFrame ~= nil,
        liveMinimapMaskLease = self.liveMapLease ~= nil and self.liveMapLease.mask ~= nil,
        liveMinimapStockMaskPolicy = self.liveMapLease ~= nil and self.liveMapLease.mask ~= nil and self.liveMapLease.mask.stockPolicy == true,
        liveMinimapStockPolicyReason = self.liveMapStockPolicyReason or "not-attempted",
        liveMinimapFooterReason = self.liveMapFooterReason or "not-attempted",
        liveMinimapFooterCount = self.liveMapLease and self.liveMapLease.footer and #self.liveMapLease.footer.tokens or 0,
        liveMinimapModifierEvent = self.liveMapModifierEvent == true,
        liveMinimapZoomParkCount = self.liveMapLease and self.liveMapLease.zoomPark and #self.liveMapLease.zoomPark or 0,
        liveMinimapLocationOwned = self.liveMapLease ~= nil and self.liveMapLease.locationPark ~= nil and self.liveMapLease.locationPark.touched==true,
        liveMinimapShapePublished = self.liveMapLease ~= nil and self.liveMapLease.shapeProvider ~= nil and self.liveMapLease.shapeProvider.active==true and not self.liveMapLease.mask.external and mapOrdinary(_G.GetMinimapShape) and _G.GetMinimapShape==self.liveMapLease.shapeProvider.provider,
        liveMinimapPaletteCount = self.liveMapLease and #(self.liveMapLease.palette or {}) or 0,
        liveMinimapDirectReason = self.liveMapDirectReason or "not-attempted",
        liveMinimapDirectActive = self.liveMapLease ~= nil and self.liveMapLease.directDrag ~= nil and self.liveMapLease.directDrag.active==true,
        liveMinimapDirectDown = self.liveMapShell and self.liveMapShell.directDown or 0,
        liveMinimapDirectUp = self.liveMapShell and self.liveMapShell.directUp or 0,
        liveMinimapDirectDrags = self.liveMapShell and self.liveMapShell.directDrags or 0,
        liveMinimapDirectClicks = self.liveMapShell and self.liveMapShell.directClicks or 0,
        liveMinimapWaypointInputReady=self.liveMapShell and self.liveMapShell.waypointInputReady==true,
        liveMinimapWaypointInputActive=self.liveMapShell and self.liveMapShell.waypointInputActive==true,
        liveMinimapWaypointAttempts=self.liveMapShell and self.liveMapShell.waypointAttempts or 0,
        liveMinimapWaypointResult=self.liveMapShell and self.liveMapShell.waypointResult or "not-attempted",
        liveMinimapDirectFailures = self.liveMapShell and self.liveMapShell.directFailures or 0,
        liveMinimapMoveDown = self.liveMapShell and self.liveMapShell.moveDown or 0,
        liveMinimapMoveUp = self.liveMapShell and self.liveMapShell.moveUp or 0,
        liveMinimapMoveStarts = self.liveMapShell and self.liveMapShell.moveStarts or 0,
        liveMinimapMoveStops = self.liveMapShell and self.liveMapShell.moveStops or 0,
        liveMinimapMoveSaves = self.liveMapShell and self.liveMapShell.moveSaves or 0,
        liveMinimapMoveFailures = self.liveMapShell and self.liveMapShell.moveFailures or 0,
        liveMinimapMoveMode = self.liveMapLease ~= nil and self.liveMapShell ~= nil and self.liveMapShell.moveOverlay ~= nil and self.liveMapShell.moveOverlay:IsShown(),
        liveMinimapLauncherReason = self.liveMapLauncherReason or "not-attempted",
        liveMinimapLauncherCount = self.liveMapLease and #(self.liveMapLease.launchers or {}) or 0,
        liveMinimapZoneFontReason = self.liveMapZoneFontReason or "not-attempted",
        liveMinimapIndependentReason = self.liveMapIndependentReason or "not-attempted",
        liveMinimapIndependentLease = self.liveMapLease ~= nil and self.liveMapLease.independentLayout ~= nil,
        -- Requested geometry from the addon-owned lease, not native readback.
        liveMinimapFitScale = self.liveMapLease and self.liveMapLease.fitScale or 0,
        controllerChartScale = self.liveMapLease and (self.liveMapLease.presentationScale or 1) or 0,
        -- P0539 owned render intent, never native pixel/visibility readback.
        liveMinimapRenderedZoom = self.liveMapLease and self.liveMapShell.liveRenderedZoom or nil,
        liveMinimapRenderedSquare = self.liveMapLease ~= nil and self.liveMapShell.liveRenderedSquare == true,
        liveMinimapRenderedFit = self.liveMapLease ~= nil and self.liveMapShell.liveRenderedFit == true,
        liveMinimapTerrainOverlay = self.liveMapLease and ((self.liveMapShell.liveRenderedFit and self.liveMapShell.liveRenderedSquare) and "edge-only" or "none") or "inactive",
        -- Owned setup intent and already captured restoration token, not pixel/readback proof.
        liveMinimapRequestedAlpha = self.liveMapLease and self.liveMapLease.requestedAlpha or nil,
        liveMinimapCapturedAlpha = self.liveMapLease and self.liveMapLease.alpha or nil,
        liveMinimapUtilityTracking = self:IsLiveUtilityArtRequested("tracking"),
        liveMinimapUtilityCalendar = self:IsLiveUtilityArtRequested("calendar"),
        liveMinimapUtilityMail = self:IsLiveUtilityArtRequested("mail"),
        liveMinimapViewWidth = self.liveMapLease and self.liveMapLease.viewWidth or 0,
        liveMinimapViewHeight = self.liveMapLease and self.liveMapLease.viewHeight or 0,
        liveMinimapClusterWidth = self.liveMapLease and self.liveMapLease.width or 0,
        liveMinimapClusterHeight = self.liveMapLease and self.liveMapLease.height or 0,
        liveMinimapTerrainWidth = self.liveMapLease and self.liveMapLease.terrainWidth or 0,
        liveMinimapTerrainHeight = self.liveMapLease and self.liveMapLease.terrainHeight or 0,
        objectiveTrackerSecureGateArmed = self.objectiveSecureGateArmed == true,
        objectiveTrackerReason = self.lastReasons.objectives or "not-attempted",
        objectiveTrackerPending = self.pendingRefolds.objectives == true,
        objectiveTrackerManualOpen = self.manualOpen.objectives == true,
        desired = self.desired,
        dockShown = self.dock:IsShown(),
        foldedDomains = folded,
        openDomains = open,
        incompleteDomains = incomplete,
        attempts = self.attempts,
        folds = self.foldedCount,
        restores = self.restoredCount,
        failures = self.failures,
        refoldAttempts = self.refoldAttempts,
        refoldFailures = self.refoldFailures,
        nativeShows = self.nativeShows,
        showRefolds = self.showRefolds,
        combatShowDeferrals = self.combatShowDeferrals,
        pendingRefolds = pendingRefolds,
        lastNativeShow = self.lastNativeShow,
        castGateArmed = self.castGateArmed,
        castGateExpected = self.desired and not self.manualOpen.casts,
        castGateAttempts = self.castGateAttempts,
        castGateRestores = self.castGateRestores,
        castGateFailures = self.castGateFailures,
        castGateEscapes = self.castGateEscapes,
        lastRefoldEvent = self.lastRefoldEvent,
        lastError = self.lastError,
        lastEvent = self.lastEvent,
        domains = table.concat(details, " "),
        mainAndPetStockRetained = true,
    }
end
