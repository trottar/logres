local _, Logres = ...

-- P0465 shared source-independent aura presentation.
-- Sheet 04: one Logres icon/frame primitive, independent of aura source.
-- Native consumers receive these new regions; no payload or child readback.
local Presentation = {}
Logres.AuraPresentation = Presentation
Presentation.worldStyle = "logres-sheet04-native-text"

function Presentation.CreateBase(frame)
    local style = assert(Logres.Theme and Logres.Theme.statusAura)
    local assets = assert(style.assets)
    local icon = frame:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
    local border = frame:CreateTexture(nil, "OVERLAY")
    border:SetAllPoints(frame)
    border:SetTexture(assert(assets.frame))
    -- Preserve the approved gold art. Do not tint the whole frame by filter.
    return {icon = icon, border = border}
end

function Presentation.CreateNativeMetadata(frame)
    -- Fixed non-overlapping lower-right cells. The native engine formats
    -- and updates each value, including restricted duration/applications.
    -- No empty permanent count plate, radial swipe or aura-state inference.
    local count = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    count:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -16, -1)
    count:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
    count:SetWidth(8)
    count:SetWordWrap(false)
    count:SetJustifyH("RIGHT")
    count:SetTextColor(0.97, 0.91, 0.80, 1)
    count:SetShadowColor(0, 0, 0, 0.98)
    count:SetShadowOffset(1, -1)
    local duration = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    duration:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 1, -1)
    duration:SetFont(STANDARD_TEXT_FONT, 8, "OUTLINE")
    duration:SetWidth(17)
    duration:SetWordWrap(false)
    duration:SetJustifyH("RIGHT")
    duration:SetTextColor(0.97, 0.91, 0.80, 1)
    duration:SetShadowColor(0, 0, 0, 0.98)
    duration:SetShadowOffset(1, -1)
    return count, duration
end


-- P0183: addon-owned placement, Blizzard-owned secure aura rendering.
-- Never read, classify or enumerate restricted aura payloads in Lua.
local Native = {}
Logres.NativeDebuffs = Native
local function ordinary(value)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, value)
    return ok and secret == false
end

function Native.StockPlayerHarmful()
    local root = _G.DebuffFrame
    if ordinary(root) and root ~= nil then return root end
end

-- P0519: skin preallocated stock player buttons in place. Only structural
-- handles and ordinary font configuration are read; native aura data, text,
-- timers, visibility, dispel indicators and mouse interaction are untouched.
local function styleSafe(object)
    if not ordinary(object) or object == nil then return false end
    local ok, safe = pcall(function()
        if not ordinary(object.IsProtected) or type(object.IsProtected) ~= "function"
            or not ordinary(object.IsForbidden) or type(object.IsForbidden) ~= "function" then return false end
        local p, f = object:IsProtected(), object:IsForbidden()
        return ordinary(p) and p == false and ordinary(f) and f == false
    end)
    return ok and safe == true
end

-- Texture and FontString protection is inherited from their exact Frame
-- parent on clients without per-region IsProtected. Never read region state.
local function styleRegionSafe(region, button, kind)
    if not ordinary(region) or region == nil or not styleSafe(button) then return false end
    local ok, safe = pcall(function()
        local parent, actualKind = region:GetParent(), region:GetObjectType()
        if not ordinary(parent) or parent ~= button or not ordinary(actualKind)
            or actualKind ~= kind then return false end
        for _, method in ipairs({"IsProtected", "IsForbidden"}) do
            local fn = region[method]
            if not ordinary(fn) then return false end
            if fn ~= nil then
                if type(fn) ~= "function" then return false end
                local restricted = fn(region)
                if not ordinary(restricted) or restricted ~= false then return false end
            end
        end
        return true
    end)
    return ok and safe == true
end

local function fontSnapshot(region, button)
    if not styleRegionSafe(region, button, "FontString") then return nil end
    local ok, file, size, flags = pcall(function() return region:GetFont() end)
    if not ok or not ordinary(file) or not ordinary(size) or not ordinary(flags)
        or type(file) ~= "string" or type(size) ~= "number" or size <= 0
        or (flags ~= nil and type(flags) ~= "string") then return nil end
    return {region = region, button = button, file = file, size = size, flags = flags or ""}
end

local function setStockFont(saved, file, size, flags)
    if not styleRegionSafe(saved.region, saved.button, "FontString") then return false end
    local ok, result = pcall(function() return saved.region:SetFont(file, size, flags) end)
    return ok and ordinary(result) and result ~= false
end

local function restoreStockStyle(entry)
    if not entry.active then return true end
    if not styleSafe(entry.root) or not styleSafe(entry.button) then entry.pending = true; return false end
    local restored = true
    if entry.border and not pcall(entry.border.Hide, entry.border) then restored = false end
    for _, font in ipairs(entry.fonts or {}) do
        if not setStockFont(font, font.file, font.size, font.flags) then restored = false end
    end
    entry.pending = not restored
    if restored then entry.active, entry.fonts = false, nil end
    return restored
end

local function styleStockButton(state, button, root, asset)
    if not styleSafe(button) then return false end
    local ok, icon, duration, count, nativeBorder, private = pcall(function()
        return button.Icon, button.Duration, button.Count, button.DebuffBorder, button.isAuraAnchor
    end)
    if not ok or not ordinary(private) or (private ~= nil and private ~= false)
        or not styleRegionSafe(icon, button, "Texture")
        or not styleRegionSafe(nativeBorder, button, "Texture")
        or not styleRegionSafe(duration, button, "FontString")
        or not styleRegionSafe(count, button, "FontString") then return false end
    local entry = state.stockStyleEntries[button]
    if entry and entry.active then
        if entry.root ~= root or entry.icon ~= icon or entry.fonts[1].region ~= duration
            or entry.fonts[2].region ~= count or entry.pending then
            if not restoreStockStyle(entry) then state.stockStylePending = true; return false end
        else
            return true
        end
    end
    local d, c = fontSnapshot(duration, button), fontSnapshot(count, button)
    if not d or not c then return false end
    if not entry then
        entry = {button = button, root = root}
        state.stockStyleEntries[button] = entry
    end
    if not entry.borderReady or entry.icon ~= icon or entry.root ~= root then
        -- A passive outer trim, not another icon or input frame. Keep the
        -- native coloured border and symbol visible inside the gold frame.
        local created = pcall(function()
            local border = entry.border or button:CreateTexture(nil, "OVERLAY", nil, 1)
            if not ordinary(border) or border == nil then error("style texture unavailable") end
            entry.border = border
            border:Hide()
            border:ClearAllPoints()
            border:SetPoint("TOPLEFT", icon, "TOPLEFT", -3, 3)
            border:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 3, -3)
            border:SetTexture(asset)
        end)
        if not created then
            if entry.border then pcall(entry.border.Hide, entry.border) end
            entry.borderReady = false
            return false
        end
        entry.borderReady = true
    end
    entry.root, entry.icon = root, icon
    entry.fonts, entry.active = {d, c}, true
    local styled = setStockFont(d, STANDARD_TEXT_FONT, 8, "OUTLINE")
        and setStockFont(c, STANDARD_TEXT_FONT, 8, "OUTLINE")
        and pcall(entry.border.Show, entry.border)
    if not styled then
        if not restoreStockStyle(entry) then state.stockStylePending = true end
        return false
    end
    return true
end

function Native.ReconcileStockPlayerStyle(state, active, reason)
    if not state then return end
    if active and reason ~= "PLAYER_ENTERING_WORLD" and reason ~= "PLAYER_REGEN_ENABLED"
        and reason ~= "ADDON_RESTRICTION_STATE_CHANGED" and reason ~= "preference"
        and reason ~= "preview-off" then return end
    local ok, locked = pcall(InCombatLockdown)
    if not ok or not ordinary(locked) or locked ~= false then
        state.stockStyleReason = "stock-style-combat-deferred"
        return
    end
    state.stockStyleEntries = state.stockStyleEntries or {}
    state.stockStylePending = false
    local root = Native.StockPlayerHarmful()
    for _, entry in pairs(state.stockStyleEntries) do
        if not active or entry.root ~= root or entry.pending then
            if not restoreStockStyle(entry) then state.stockStylePending = true end
        end
    end
    state.stockStyleCount = 0
    if state.stockStylePending then
        state.stockStyleReason = "stock-style-restore-deferred"
        return
    end
    if not active then state.stockStyleReason = "stock-style-default"; return end
    if not styleSafe(root) then state.stockStyleReason = "stock-style-owner-unavailable"; return end
    local accessed, frames = pcall(function() return root.auraFrames end)
    if not accessed or not ordinary(frames) or type(frames) ~= "table" then
        state.stockStyleReason = "stock-style-slots-unavailable"; return
    end
    local style = Logres.Theme and Logres.Theme.statusAura
    local asset = style and style.assets and style.assets.frame
    if type(asset) ~= "string" or not ordinary(STANDARD_TEXT_FONT) or type(STANDARD_TEXT_FONT) ~= "string" then
        state.stockStyleReason = "stock-style-assets-unavailable"; return
    end
    -- Source-owned preallocated structural slots, not live aura membership.
    -- Do not count/inspect aura payloads or any button's displayed state.
    for i = 1, 64 do
        local read, button = pcall(function() return frames[i] end)
        if read and ordinary(button) and button ~= nil then
            if styleStockButton(state, button, root, asset) then
                state.stockStyleCount = state.stockStyleCount + 1
            end
        end
    end
    state.stockStyleReason = state.stockStylePending and "stock-style-restore-deferred"
        or (state.stockStyleCount > 0 and "stock-style-requested" or "stock-style-no-compatible-slots")
end

-- P0515: inspect anchor identity only for a placement decision, never to
-- prove a write. The stock renderer remains visible in every outcome.
local function stockPlacementSafe(root)
    if not ordinary(root) or root == nil
        or type(InCombatLockdown) ~= "function" then return false end
    local lockOK, locked = pcall(InCombatLockdown)
    if not lockOK or not ordinary(locked) or locked then return false end
    local ok, safe = pcall(function()
        for _, method in ipairs({"IsProtected", "IsForbidden", "GetNumPoints",
            "GetPoint", "ClearAllPoints", "SetPoint"}) do
            if not ordinary(root[method]) or type(root[method]) ~= "function" then return false end
        end
        local protected, forbidden = root:IsProtected(), root:IsForbidden()
        return ordinary(protected) and protected == false
            and ordinary(forbidden) and forbidden == false
    end)
    return ok and safe == true
end

local function ordinaryPoint(point)
    for i = 1, 5 do
        if not ordinary(point[i]) then return false end
    end
    return type(point[1]) == "string" and type(point[3]) == "string"
        and type(point[4]) == "number" and type(point[5]) == "number"
end

local function currentStockPoints(root)
    if not stockPlacementSafe(root) then return nil end
    local ok, count = pcall(root.GetNumPoints, root)
    if not ok or not ordinary(count) or type(count) ~= "number"
        or count < 1 or count > 8 or count ~= math.floor(count) then return nil end
    local points = {}
    for i = 1, count do
        local captured, p, relative, rp, x, y = pcall(root.GetPoint, root, i)
        if not captured then return nil end
        local point = {p, relative, rp, x, y}
        if not ordinaryPoint(point) then return nil end
        points[i] = point
    end
    return points
end

local function sameStockPoints(left, right)
    if #left ~= #right then return false end
    for i = 1, #left do
        if not ordinaryPoint(left[i]) or not ordinaryPoint(right[i]) then return false end
        for j = 1, 5 do
            if left[i][j] ~= right[i][j] then return false end
        end
    end
    return true
end

local function restoreStockPlacement(state)
    local saved = state.stockPlacement
    if not saved then return true end
    if Native.StockPlayerHarmful() ~= saved.root then
        state.stockPlacement = nil
        return true
    end
    if not stockPlacementSafe(saved.root) then return false end
    local checked, protected = pcall(saved.root.IsProtected, saved.root)
    if not checked or not ordinary(protected) or protected ~= false then return false end
    local ok, _, relative = pcall(saved.root.GetPoint, saved.root, 1)
    if not ok or not ordinary(relative) then return false end
    if relative == saved.anchor then
        local current = currentStockPoints(saved.root)
        if not current then return false end
        if not sameStockPoints(current, {{"BOTTOM", saved.anchor, "CENTER", 0, 0}}) then
            state.stockPlacement = nil
            return true
        end
        ok = pcall(function()
            saved.root:ClearAllPoints()
            for _, p in ipairs(saved.points) do
                saved.root:SetPoint(p[1], p[2], p[3], p[4], p[5])
            end
        end)
        if not ok then
            pcall(saved.root.SetPoint, saved.root, "BOTTOM", saved.anchor, "CENTER", 0, 0)
            return false
        end
    end
    state.stockPlacement = nil
    return true
end

-- Only the captured original anchor is eligible for recovery. A different
-- client/user anchor is not ours to overwrite. No retry loop or postwrite read.
function Native.ReconcileStockPlayerHarmful(state, reason)
    if not state or not state.active or not state.stockPlacement then return end
    if reason ~= "PLAYER_ENTERING_WORLD" and reason ~= "PLAYER_REGEN_ENABLED"
        and reason ~= "ADDON_RESTRICTION_STATE_CHANGED" then return end
    state.stockPlacementLastEvent = reason
    local saved = state.stockPlacement
    local root = Native.StockPlayerHarmful()
    if root ~= saved.root then
        state.stockPlacementReason = "stock-placement-owner-changed"
        return
    end
    local current = currentStockPoints(root)
    if not current then
        state.stockPlacementReason = "stock-placement-unavailable"
        return
    end
    local anchor = saved.anchor
    if sameStockPoints(current, {{"BOTTOM", anchor, "CENTER", 0, 0}}) then
        state.stockPlacementReason = "stock-player-lane-retained"
        return
    end
    for _, point in ipairs(saved.points) do
        if not ordinaryPoint(point) then
            state.stockPlacementReason = "stock-placement-original-unknown"
            return
        end
    end
    if not sameStockPoints(current, saved.points) then
        state.stockPlacementReason = "stock-placement-external-anchor"
        state.stockPlacement = nil
        return
    end
    -- Restore the exact previously captured stock position if SetPoint fails.
    local moved = pcall(function()
        root:ClearAllPoints()
        root:SetPoint("BOTTOM", anchor, "CENTER", 0, 0)
    end)
    if not moved then
        local restored = pcall(function()
            root:ClearAllPoints()
            for _, p in ipairs(saved.points) do root:SetPoint(p[1], p[2], p[3], p[4], p[5]) end
        end)
        if not restored then
            -- Same best-effort visible native escape as the original P0391 placement.
            pcall(root.SetPoint, root, "TOPRIGHT", UIParent, "TOPRIGHT", -260, -95)
        end
        state.stockPlacementReason = restored and "stock-recovery-refused" or "stock-recovery-restore-refused"
        state.stockPlacement = nil
        return
    end
    state.stockPlacementRecoveries = (state.stockPlacementRecoveries or 0) + 1
    state.stockPlacementReason = "stock-player-lane-recovery-requested"
end

local function placeStockPlayerHarmful(state, active, placementReason)
    if not active then
        local restored = restoreStockPlacement(state)
        -- Keep the original restoration token if OFF was deferred. A later
        -- enable must not recapture our own placement as the stock baseline.
        state.stockPlacementAttempted = not restored
        state.stockPlacementReason = restored and "stock-default"
            or "stock-anchor-restore-deferred"
        return
    end
    local root = Native.StockPlayerHarmful()
    if not root then return end
    if state.stockPlacementAttempted then
        Native.ReconcileStockPlayerHarmful(state, placementReason)
        return
    end
    state.stockPlacementAttempted = true
    state.stockPlacementReason = "stock-default"
    local anchor = type(Logres.Layout.GetAnchor) == "function" and Logres.Layout.GetAnchor("playerHarmful")
    if not anchor or not stockPlacementSafe(root) or type(root.IsProtected) ~= "function" or type(root.GetNumPoints) ~= "function"
        or type(root.GetPoint) ~= "function" or type(root.ClearAllPoints) ~= "function"
        or type(root.SetPoint) ~= "function" then return end
    local checked, protected = pcall(root.IsProtected, root)
    if not checked or not ordinary(protected) or protected ~= false then return end
    local counted, count = pcall(root.GetNumPoints, root)
    if not counted or not ordinary(count) or type(count) ~= "number"
        or count < 1 or count > 8 or count ~= math.floor(count) then return end
    local points = {}
    for i = 1, count do
        local captured, p, relative, rp, x, y = pcall(root.GetPoint, root, i)
        if not captured then return end
        points[i] = {p, relative, rp, x, y}
    end
    local moved = pcall(function()
        root:ClearAllPoints()
        root:SetPoint("BOTTOM", anchor, "CENTER", 0, 0)
    end)
    if not moved then
        local restored = pcall(function()
            root:ClearAllPoints()
            for _, p in ipairs(points) do root:SetPoint(p[1], p[2], p[3], p[4], p[5]) end
        end)
        if not restored then
            pcall(root.SetPoint, root, "TOPRIGHT", UIParent, "TOPRIGHT", -260, -95)
        end
        return
    end
    state.stockPlacement = {root = root, anchor = anchor, points = points}
    state.stockPlacementReason = "stock-player-lane-requested"
end

-- P0647: separate reversible size lease for the already admitted stock
-- player-debuff strip. Never inspect aura membership, text or visibility.
-- Geometry is only read for eligibility/size selection, not write proof.
local function stockScaleRead(fn,...)
    if not ordinary(fn) or type(fn)~="function" then return nil end
    local ok,v=pcall(fn,...)
    if ok and ordinary(v) then return v end
end
local function stockScaleNumber(v)
    return type(v)=="number" and v==v and v>0 and v<10000
end
local function stockScaleWrite(root,value)
    if not styleSafe(root) or not ordinary(root.SetScale) or type(root.SetScale)~="function" then return false end
    local ok,result=pcall(root.SetScale,root,value)
    return ok and ordinary(result) and result~=false
end
function Native.ReconcileControllerStockScale(state,size)
    if not state then return true end
    if size~=nil and not stockScaleNumber(size) then return false end
    state.controllerStockSize=size
    if not size then state.controllerStockExternal=nil end
    if stockScaleRead(InCombatLockdown)~=false then
        state.controllerStockScaleReason="combat-deferred";return false
    end
    local root=Native.StockPlayerHarmful()
    local eligible=size and root and state.stockPlacement and state.stockPlacement.root==root and styleSafe(root)
    local token=state.controllerStockScale
    if size and root and state.controllerStockExternal==root then return false end
    if token then
        if not styleSafe(token.root) then state.controllerStockScaleReason="restore-deferred";return false end
        local current=stockScaleRead(token.root.GetScale,token.root)
        if not stockScaleNumber(current) then state.controllerStockScaleReason="restore-deferred";return false end
        if not token.pending and math.abs(current-token.applied)>.000001 then
            -- External scale change is not ours to overwrite.
            state.controllerStockScale=nil;state.controllerStockExternal=token.root;state.controllerStockScaleReason="external-scale";return false
        end
        if not token.pending and eligible and root==token.root and size==token.size then return true end
        if not stockScaleWrite(token.root,token.base) then
            token.pending=true;state.controllerStockScaleReason="restore-deferred";return false
        end
        state.controllerStockScale=nil
    end
    if not eligible then
        state.controllerStockScaleReason=size and root and "stock-placement-unadmitted" or "stock-size-default"
        return not size or not root
    end
    local base=stockScaleRead(root.GetScale,root)
    local parentScale=stockScaleRead(UIParent and UIParent.GetEffectiveScale,UIParent)
    local frames=stockScaleRead(function() return root.auraFrames end)
    if not stockScaleNumber(base) or not stockScaleNumber(parentScale) or type(frames)~="table" then
        state.controllerStockScaleReason="stock-geometry-unavailable";return false
    end
    local reference
    -- Only preallocated structural aura buttons; no payload or private
    -- anchor inspection. A nonuniform/unknown slot family refuses the lease.
    for i=1,64 do
        local read,button=pcall(function() return frames[i] end)
        if not read or not ordinary(button) then state.controllerStockScaleReason="stock-slots-unavailable";return false end
        if button~=nil then
            if not styleSafe(button) or stockScaleRead(button.GetParent,button)~=root then
                state.controllerStockScaleReason="stock-slot-unadmitted";return false
            end
            local w=stockScaleRead(button.GetWidth,button)
            local h=stockScaleRead(button.GetHeight,button)
            local effective=stockScaleRead(button.GetEffectiveScale,button)
            if not stockScaleNumber(w) or not stockScaleNumber(h) or not stockScaleNumber(effective)
                or math.abs(w-h)>.001 then state.controllerStockScaleReason="stock-slot-size-unavailable";return false end
            local measured=w*effective/parentScale
            if reference and math.abs(reference-measured)>.001 then
                state.controllerStockScaleReason="stock-slot-size-nonuniform";return false
            end
            reference=measured
        end
    end
    if not reference or size/reference<.5 or size/reference>2.5 then
        state.controllerStockScaleReason="stock-size-unavailable";return false
    end
    local value=base*size/reference
    token={root=root,base=base,applied=value,size=size}
    state.controllerStockScale=token
    if not stockScaleWrite(root,value) then
        if stockScaleWrite(root,base) then state.controllerStockScale=nil else token.pending=true end
        state.controllerStockScaleReason="stock-size-refused";return false
    end
    state.controllerStockScaleReason="stock-size-requested"
    return true
end

-- P0463: native AuraContainer keeps membership and restricted payloads.
-- Logres owns only reversible positions of positively unprotected lists.
-- Point values are opaque restoration tokens, never compared or formatted.
local function layoutRegionReady(region)
    if not ordinary(region) or region == nil then return false end
    local checked, ready = pcall(function()
        for _, method in ipairs({"IsProtected", "IsForbidden", "GetNumPoints",
            "GetPoint", "ClearAllPoints", "SetPoint"}) do
            if type(region[method]) ~= "function" then return false end
        end
        local pOK, protected = pcall(region.IsProtected, region)
        local fOK, forbidden = pcall(region.IsForbidden, region)
        return pOK and fOK and ordinary(protected) and protected == false
            and ordinary(forbidden) and forbidden == false
    end)
    return checked and ready == true
end

Native.nameplateLayoutClaims = 0
Native.nameplateLayoutRestores = 0
Native.nameplateLayoutRefusals = 0

function Native.RestoreNameplateAuraLayout(claim)
    if not claim then return true end
    local success = true
    for _, entry in ipairs(claim) do
        if not layoutRegionReady(entry.region) then
            success = false
        else
            local restored = pcall(function()
                entry.region:ClearAllPoints()
                for _, point in ipairs(entry.points) do
                    entry.region:SetPoint(point[1], point[2], point[3], point[4], point[5])
                end
            end)
            if not restored then success = false end
        end
    end
    if success then Native.nameplateLayoutRestores = Native.nameplateLayoutRestores + 1 end
    return success
end

function Native.ClaimNameplateAuraLayout(harmful, helpful, parent)
    -- Do not inspect native children, visibility, aura contents or alpha.
    if not layoutRegionReady(harmful) or not layoutRegionReady(helpful) then
        Native.nameplateLayoutRefusals = Native.nameplateLayoutRefusals + 1
        return nil, false, "native-aura-layout-unavailable"
    end
    local claim = {}
    for _, region in ipairs({harmful, helpful}) do
        local counted, count = pcall(region.GetNumPoints, region)
        if not counted or not ordinary(count) or type(count) ~= "number"
            or count < 0 or count > 8 or count ~= math.floor(count) then
            Native.nameplateLayoutRefusals = Native.nameplateLayoutRefusals + 1
            return nil, false, "native-aura-points-unavailable"
        end
        local points = {}
        for index = 1, count do
            local ok, p, relative, rp, x, y = pcall(region.GetPoint, region, index)
            if not ok then
                Native.nameplateLayoutRefusals = Native.nameplateLayoutRefusals + 1
                return nil, false, "native-aura-point-capture-refused"
            end
            points[index] = {p, relative, rp, x, y}
        end
        claim[#claim + 1] = {region = region, points = points}
    end
    -- Capture BOTH lists completely before moving either one.
    local placed = pcall(function()
        harmful:ClearAllPoints()
        harmful:SetPoint("RIGHT", parent, "LEFT", -25, 0)
        helpful:ClearAllPoints()
        helpful:SetPoint("LEFT", parent, "RIGHT", 25, 0)
    end)
    if not placed then
        Native.nameplateLayoutRefusals = Native.nameplateLayoutRefusals + 1
        if Native.RestoreNameplateAuraLayout(claim) then
            return nil, false, "native-aura-layout-refused-restored"
        end
        return claim, false, "native-aura-layout-restore-pending"
    end
    Native.nameplateLayoutClaims = Native.nameplateLayoutClaims + 1
    return claim, true, "native-aura-lists-in-logres-lanes"
end

local harmfulStyle = (Logres.Theme and Logres.Theme.nativeHarmfulAuras) or {}
local ICON = harmfulStyle.iconSize or 25
local GAP = harmfulStyle.gap or 3
local MAX = harmfulStyle.maxIcons or 40
local INSET = harmfulStyle.iconInset or 2
local FRAME_COLOR = harmfulStyle.frameColor or { 0.94, 0.65, 0.50, 0.98 }

local function createContainer(unit, key, point, relativePoint, dx, dy)
    local frame = CreateFrame(
        "AuraContainer", nil, UIParent, "CustomAuraContainerTemplate"
    )
    frame:Hide()
    -- Four columns for both native player/target harmful lanes.
    -- Native AuraContainer owns restricted membership and rendering.
    local columns = 4
    local width = columns * ICON + (columns - 1) * GAP
    local height = math.ceil(MAX / columns) * ICON
        + (math.ceil(MAX / columns) - 1) * GAP
    frame:SetSize(width, height)
    frame:SetFlowLayoutAnchorPoint("BOTTOMLEFT")
    frame:SetFlowLayoutGrowthDirection(
        AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Up)
    frame:SetFlowLayoutMaximumLineSize(width)
    frame:SetFrameStrata("BACKGROUND")
    frame:EnableMouse(false)
    Logres.Layout.Bind(frame, key, "CENTER", "CENTER")

    frame:AddAuraGroup("LogresHarmful", "HARMFUL", {
        maxFrameCount = MAX,
        layout = {
            elementWidth = ICON,
            elementHeight = ICON,
            elementSpacing = GAP,
        },
        initializeFrame = function(button)
            button:SetSize(ICON, ICON)
            local icon = button:CreateTexture(nil, "ARTWORK")
            icon:SetPoint("TOPLEFT", button, "TOPLEFT", INSET, -INSET)
            icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -INSET, INSET)
            -- The native AuraButton sets the texture, even when the aura is
            -- restricted. No aura/icon value crosses into addon Lua.
            button:SetIcon(icon)
            local border = button:CreateTexture(nil, "OVERLAY")
            border:SetAllPoints(button)
            border:SetTexture(
                (harmfulStyle.assets and harmfulStyle.assets.frame)
                    or "Interface\\Buttons\\UI-Quickslot2"
            )
            border:SetVertexColor(
                FRAME_COLOR[1], FRAME_COLOR[2],
                FRAME_COLOR[3], FRAME_COLOR[4]
            )
        end,
    })
    frame:SetUnit(unit)
    frame:SetEnabled(false)
    return frame
end

local function nativeReady()
    if type(CreateFrame) ~= "function"
        or not Logres.Layout or type(Logres.Layout.Bind) ~= "function"
    then
        return false
    end
    -- Forever's Blizzard_AuraContainer exports its custom templates globally.
    -- Loading a missing/unsupported optional dependency fails open.
    if C_AddOns and type(C_AddOns.IsAddOnLoaded) == "function"
        and C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") == true
    then
        return true
    end
    if C_AddOns and type(C_AddOns.LoadAddOn) == "function" then
        local ok, loaded = pcall(C_AddOns.LoadAddOn, "Blizzard_AuraContainer")
        return ok and loaded ~= false
    end
    if type(LoadAddOn) == "function" then
        local ok, loaded = pcall(LoadAddOn, "Blizzard_AuraContainer")
        return ok and loaded ~= false
    end
    return false
end

function Native.Create()
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        return nil, "combat-deferred"
    end
    if not nativeReady() then
        return nil, "native-unavailable"
    end
    local frames = {}
    local ok = pcall(function()
        frames.player = createContainer(
            "player", "playerHarmful", "CENTER", "CENTER", 0, 0
        )
        frames.target = createContainer(
            "target", "targetHarmful", "CENTER", "CENTER", 0, 0
        )
    end)
    if not ok then
        for _, frame in pairs(frames) do
            pcall(frame.SetEnabled, frame, false)
            pcall(frame.Hide, frame)
        end
        return nil, "native-setup-failed"
    end
    return { frames = frames, active = false }, nil
end

-- P0496: player helpful auras are restricted to secret payloads in combat.
-- Keep a precreated Blizzard-managed HELPFUL AuraContainer alive across the
-- transition. The native engine, not addon Lua, owns icons/membership then.
-- The legacy ordinary Lua grid remains available for preview and fallback.
function Native.CreatePlayerHelpfulMirror(anchor)
    if not anchor then return nil, "player-helpful-anchor-unavailable" end
    if type(InCombatLockdown) ~= "function" or InCombatLockdown() then
        return nil, "player-helpful-combat-deferred"
    end
    if not nativeReady() then return nil, "player-helpful-native-unavailable" end
    local auraStyle = (Logres.Theme and Logres.Theme.playerHelpfulAuras) or {}
    local iconSize, gap = auraStyle.iconSize or 36, auraStyle.gap or 7
    local width = 4 * iconSize + 3 * gap
    local frame
    local ok = pcall(function()
        frame = CreateFrame("AuraContainer", "LogresNativePlayerHelpfulGrid",
            UIParent, "CustomAuraContainerTemplate")
        frame:Hide()
        frame:SetSize(width, 10 * iconSize + 9 * gap)
        frame:ClearAllPoints()
        -- Anchor the native FIRST icon, not the center of a ten-row
        -- preallocated container. The legacy root owns passiveStatus
        -- projection and its LEFT midpoint is the approved first icon.
        -- Its shown/hidden state is independent of this UIParent child.
        frame:SetPoint("BOTTOMLEFT", anchor, "LEFT", 0, -iconSize / 2)
        frame:SetFlowLayoutAnchorPoint("BOTTOMLEFT")
        frame:SetFlowLayoutGrowthDirection(
            AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Up)
        frame:SetFlowLayoutMaximumLineSize(width)
        frame:SetFrameStrata("LOW")
        frame:EnableMouse(false)
        frame:AddAuraGroup("LogresPlayerHelpful", "HELPFUL", {
            maxFrameCount = 40,
            layout = {elementWidth = iconSize, elementHeight = iconSize,
                elementSpacing = gap},
            initializeFrame = function(button)
                button:SetSize(iconSize, iconSize)
                local icon = button:CreateTexture(nil, "ARTWORK")
                local inset = auraStyle.iconInset or 4
                icon:SetPoint("TOPLEFT", button, "TOPLEFT", inset, -inset)
                icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -inset, inset)
                button:SetIcon(icon)
                local border = button:CreateTexture(nil, "OVERLAY")
                border:SetAllPoints(button)
                border:SetTexture((auraStyle.assets and auraStyle.assets.frame)
                    or "Interface\\Buttons\\UI-Quickslot2")
            end,
        })
        frame:SetUnit("player")
        frame:SetEnabled(true)
        frame:UpdateAllAuras()
        frame:Show()
    end)
    if not ok then
        if frame then
            pcall(frame.SetEnabled, frame, false)
            pcall(frame.Hide, frame)
        end
        return nil, "player-helpful-native-setup-refused"
    end
    return frame, "player-helpful-native-active"
end

-- Exact P0183 player/target renderer stays unchanged above. A separate
-- world implementation avoids changing its historical protected fallback.
local function createWorldContainer(parent, filter, point, relative, x, y)
    local frame = CreateFrame(
        "AuraContainer", nil, parent, "CustomAuraContainerTemplate"
    )
    frame:Hide()
    frame:SetSize(4 * ICON + 3 * GAP,
        math.ceil(MAX / 4) * ICON + (math.ceil(MAX / 4) - 1) * GAP)
    frame:ClearAllPoints()
    frame:SetPoint(point, parent, relative, x, y)
    frame:EnableMouse(false)
    frame:AddAuraGroup(filter == "HELPFUL" and "LogresWorldHelpful"
        or "LogresWorldHarmful", filter, {
        maxFrameCount = MAX,
        layout = {
            elementWidth = ICON,
            elementHeight = ICON,
            elementSpacing = GAP,
        },
        initializeFrame = function(button)
            button:SetSize(ICON, ICON)
            button:EnableMouse(false)
            local icon = button:CreateTexture(nil, "ARTWORK")
            icon:SetPoint("TOPLEFT", button, "TOPLEFT", INSET, -INSET)
            icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -INSET, INSET)
            button:SetIcon(icon)
            local border = button:CreateTexture(nil, "OVERLAY")
            border:SetAllPoints(button)
            border:SetTexture(
                (harmfulStyle.assets and harmfulStyle.assets.frame)
                    or "Interface\\Buttons\\UI-Quickslot2"
            )
            border:SetVertexColor(
                FRAME_COLOR[1], FRAME_COLOR[2],
                FRAME_COLOR[3], FRAME_COLOR[4]
            )
        end,
    })
    frame:SetUnit("target")
    frame:SetEnabled(false)
    return frame
end

-- P0449: Blizzard-native aura data stays inside AuraContainer. Two addon-
-- owned, mouse-disabled world children inherit the transparent target parent.
-- SetUnit/SetEnabled/initial UpdateAllAuras occur only out of combat. The
-- native engine handles later restricted aura changes; Lua never receives
-- or inspects aura payloads. Failure leaves stock and ordinary lanes intact.
function Native.CreateWorldEnemyLanes(parent)
    if not parent then return nil, "missing-owner" end
    if type(InCombatLockdown) ~= "function" then
        return nil, "lockdown-unknown"
    end
    local combatOK, locked = pcall(InCombatLockdown)
    if not combatOK or not ordinary(locked) or locked ~= false then
        return nil, "combat-deferred"
    end
    if not nativeReady() then return nil, "native-unavailable" end
    local frames = {}
    local ok = pcall(function()
        frames.harmful = createWorldContainer(
            parent, "HARMFUL", "RIGHT", "LEFT", -25, 0
        )
        frames.helpful = createWorldContainer(
            parent, "HELPFUL", "LEFT", "RIGHT", 25, 0
        )
        for _, frame in pairs(frames) do
            frame:SetEnabled(true)
            frame:UpdateAllAuras()
            frame:Show() -- the owned parent remains hidden until attachment
        end
    end)
    if not ok then
        for _, frame in pairs(frames) do
            pcall(frame.SetEnabled, frame, false)
            pcall(frame.Hide, frame)
        end
        return nil, "native-world-setup-refused"
    end
    return frames, "native-delegated"
end

function Native.SetActive(state, active, placementEvent)
    if not state then return false, "unavailable" end
    active = active == true
    local targetEnabled = active
        and Logres:GetPreferences().screenSpaceEnemyFrameEnabled == true
    -- Do not mutate restricted native controls in combat. Existing Blizzard
    -- aura presentation remains untouched and available throughout.
    if type(InCombatLockdown) == "function" and InCombatLockdown() then
        if state.active == active then
            state.targetPending = state.targetEnabled ~= targetEnabled
            if state.targetEnabled == targetEnabled then
                return true, "unchanged-in-combat"
            end
            -- The global native renderer is still usable. Keep its ownership
            -- so a target-only deferral cannot duplicate player harmful auras.
            return true, "screen-target-combat-deferred"
        end
        return false, "combat-deferred"
    end
    local ok = pcall(function()
        if not active or placementEvent then placeStockPlayerHarmful(state, active, placementEvent) end
        if (not active or placementEvent) and (state.controllerStockSize or state.controllerStockScale) then
            Native.ReconcileControllerStockScale(state, active and state.controllerStockSize or nil)
        end
        for unit, frame in pairs(state.frames) do
            local visible = active and (unit ~= "player" or Native.StockPlayerHarmful() == nil)
            if unit == "target" then visible = targetEnabled end
            frame:SetEnabled(visible)
            frame:SetShown(visible)
            if visible then frame:UpdateAllAuras() end
        end
    end)
    if type(Native.ReconcileStockPlayerStyle) == "function"
        and (placementEvent or state.active ~= (active and ok)) then
        Native.ReconcileStockPlayerStyle(state, active and ok, placementEvent)
    end
    if not ok then
        for _, frame in pairs(state.frames) do
            pcall(frame.SetEnabled, frame, false)
            pcall(frame.Hide, frame)
        end
        state.active = false
        state.targetEnabled = false
        state.targetPending = false
        return false, "native-update-failed"
    end
    state.active = active
    state.targetEnabled = targetEnabled
    state.targetPending = false
    return true, active and "native-active" or "native-disabled"
end


-- P0450: Hide only our separately created screen-space target aura container
-- while a successful owned world presentation is attached. The native aura
-- renderer continues updating behind this alpha; exact original alpha is
-- retained as an opaque token and restored on every detach/OFF/failure.
-- Never inspect protected/secret state to prove a presentation mutation.
function Native.SetScreenTargetWorldOwned(state, worldOwned)
    if not state or not state.frames or not state.frames.target then
        return false, "screen-target-unavailable"
    end
    local frame = state.frames.target
    if worldOwned ~= true then
        local saved = state.screenTargetWorldAlpha
        if not saved then return true, "screen-target-default" end
        local ok = pcall(saved.frame.SetAlpha, saved.frame, saved.alpha)
        if ok then
            state.screenTargetWorldAlpha = nil
            return true, "screen-target-restored"
        end
        return false, "screen-target-restore-refused"
    end
    if state.screenTargetWorldAlpha then return true, "screen-target-owned" end
    if type(issecretvalue) ~= "function"
        or type(frame.IsProtected) ~= "function"
        or type(frame.IsForbidden) ~= "function"
        or type(frame.GetAlpha) ~= "function"
        or type(frame.SetAlpha) ~= "function"
    then
        return false, "screen-target-capability-unavailable"
    end
    local ok, frameSecret = pcall(issecretvalue, frame)
    if not ok or frameSecret then return false, "screen-target-secret" end
    local protectedOK, protected = pcall(frame.IsProtected, frame)
    local forbiddenOK, forbidden = pcall(frame.IsForbidden, frame)
    if not protectedOK or not forbiddenOK
        or not ordinary(protected) or protected ~= false
        or not ordinary(forbidden) or forbidden ~= false
    then
        return false, "screen-target-protected"
    end
    -- Alpha is opaque: capture it and pass straight back to SetAlpha later.
    local captured, alpha = pcall(frame.GetAlpha, frame)
    if not captured then return false, "screen-target-capture-refused" end
    state.screenTargetWorldAlpha = {frame = frame, alpha = alpha}
    if not pcall(frame.SetAlpha, frame, 0) then
        local restored = pcall(frame.SetAlpha, frame, alpha)
        if restored then state.screenTargetWorldAlpha = nil end
        return false, "screen-target-mutation-refused"
    end
    return true, "screen-target-owned"
end

-- P0464: per-owner native rendering, never read or relocate stock aura points.
-- All setup is OOC. Native SetUnit owns payload/event updates thereafter.
Native.worldAuraBinds, Native.worldAuraReleases, Native.worldAuraRefusals = 0, 0, 0
Native.worldAuraLastReason = "not-bound"

local function worldAuraRefused(owner, reason)
    Native.worldAuraRefusals = Native.worldAuraRefusals + 1
    Native.worldAuraLastReason = reason
    if owner and not owner.pending then owner.reason = reason end
    return false, reason
end

local function worldAuraRegionReady(region)
    if not ordinary(region) or region == nil then return false end
    local ok, ready = pcall(function()
        if type(region.IsProtected) ~= "function" or type(region.IsForbidden) ~= "function"
            or type(region.IsShown) ~= "function" or type(region.SetShown) ~= "function" then return false end
        local pOK, protected = pcall(region.IsProtected, region)
        local fOK, forbidden = pcall(region.IsForbidden, region)
        return pOK and fOK and ordinary(protected) and protected == false
            and ordinary(forbidden) and forbidden == false
    end)
    return ok and ready == true
end

local function createOwnedWorldAura(parent, filter, point, relative)
    local frame = CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")
    frame:Hide()
    frame:SetEnabled(false)
    frame:EnableMouse(false)
    frame:SetPoint(point, parent, relative, filter == "HARMFUL" and -25 or 25, 0)
    frame:SetFlowLayoutAnchorPoint(filter == "HARMFUL" and "BOTTOMRIGHT" or "BOTTOMLEFT")
    frame:SetFlowLayoutGrowthDirection(filter == "HARMFUL" and AnchorUtil.FlowDirection.Left
        or AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Up)
    frame:SetFlowLayoutMaximumLineSize(4 * ICON + 3 * GAP)
    frame:AddAuraGroup("LogresWorld" .. filter, filter, {
        maxFrameCount = MAX,
        layout = {elementWidth = ICON, elementHeight = ICON,
            elementSpacing = GAP, lineSpacing = GAP},
        initializeFrame = function(button)
            button:SetSize(ICON, ICON)
            button:EnableMouse(false)
            local presentation = Logres.AuraPresentation
            local visual = presentation.CreateBase(button)
            button:SetIcon(visual.icon)
            local count, duration = presentation.CreateNativeMetadata(button)
            button:SetApplicationCount(count, {})
            button:SetDurationText(duration, {})
        end,
    })
    return frame
end

function Native.PrepareWorldAuraOwner(parent)
    if not ordinary(parent) or parent == nil then return nil, "aura-owner-missing" end
    local ok, locked = pcall(InCombatLockdown)
    if not ok or not ordinary(locked) or locked ~= false then return nil, "aura-setup-requires-ooc" end
    if not nativeReady() then return nil, "aura-native-unavailable" end
    local owner = {frames = {}, active = false}
    local created = pcall(function()
        owner.frames.harmful = createOwnedWorldAura(parent, "HARMFUL", "RIGHT", "LEFT")
        owner.frames.helpful = createOwnedWorldAura(parent, "HELPFUL", "LEFT", "RIGHT")
    end)
    if not created then
        for _, frame in pairs(owner.frames) do
            pcall(frame.SetEnabled, frame, false); pcall(frame.Hide, frame)
        end
        return nil, "aura-native-setup-refused"
    end
    owner.style = Logres.AuraPresentation.worldStyle
    Native.worldAuraStyle = owner.style
    return owner, "aura-prepared"
end

function Native.ReleaseWorldAuraOwner(owner)
    if not owner then return true end
    -- Restore BOTH native lists before withdrawing replacement information.
    local restored = true
    for _, entry in ipairs(owner.claim or {}) do
        if not worldAuraRegionReady(entry.region)
            or not pcall(entry.region.SetShown, entry.region, entry.shown) then restored = false end
    end
    if not restored then
        owner.pending = true
        owner.reason = "aura-native-restore-pending"
        Native.worldAuraLastReason = owner.reason
        return false
    end
    owner.claim, owner.pending = nil, false
    local stopped = true
    for _, frame in pairs(owner.frames) do
        if not pcall(frame.SetEnabled, frame, false) then stopped = false end
        if not pcall(frame.Hide, frame) then stopped = false end
    end
    if not stopped then owner.reason = "aura-owned-withdraw-pending"; return false end
    if owner.active then Native.worldAuraReleases = Native.worldAuraReleases + 1 end
    owner.active, owner.unit = false, nil
    owner.reason = "aura-restored"
    Native.worldAuraLastReason = owner.reason
    return true
end

function Native.BindWorldAuraOwner(owner, unit, harmful, helpful)
    if not owner then return worldAuraRefused(owner, "aura-not-prepared") end
    if not ordinary(unit) or type(unit) ~= "string" or not unit:match("^nameplate%d+$") then
        return worldAuraRefused(owner, "aura-unit-unproven")
    end
    if owner.active and not owner.pending and owner.unit == unit then return true, owner.reason end
    if not Native.ReleaseWorldAuraOwner(owner) then return false, owner.reason end
    if not worldAuraRegionReady(harmful) or not worldAuraRegionReady(helpful) then
        return worldAuraRefused(owner, "aura-native-lists-unsafe")
    end
    -- Capture LOCAL shown flags solely as opaque restore tokens. Never test,
    -- compare or serialize them. Hide whole lists, not alpha-zero mouse regions.
    -- A later native Show fails open visibly; no hook reasserts suppression.
    local claim = {}
    for _, region in ipairs({harmful, helpful}) do
        local captured, shown = pcall(region.IsShown, region)
        if not captured then return worldAuraRefused(owner, "aura-shown-capture-refused") end
        claim[#claim + 1] = {region = region, shown = shown}
    end
    -- Parent has already been attached/shown by HP owner. All native public
    -- consumers must accept unit/filter/render activation before handoff.
    local bound = pcall(function()
        for _, frame in pairs(owner.frames) do
            frame:SetUnit(unit)
            frame:SetEnabled(true)
            frame:UpdateAllAuras()
            frame:Show()
        end
    end)
    if not bound then
        Native.ReleaseWorldAuraOwner(owner)
        return worldAuraRefused(owner, "aura-unit-bind-refused")
    end
    owner.unit, owner.active, owner.claim = unit, true, claim
    for _, entry in ipairs(claim) do
        if not pcall(entry.region.SetShown, entry.region, false) then
            Native.worldAuraRefusals = Native.worldAuraRefusals + 1
            Native.ReleaseWorldAuraOwner(owner)
            return false, owner.claim and "aura-native-restore-pending" or "aura-handoff-refused-restored"
        end
    end
    owner.reason = "aura-native-renderer-bound"
    Native.worldAuraBinds = Native.worldAuraBinds + 1
    Native.worldAuraLastReason = owner.reason
    return true, owner.reason
end
