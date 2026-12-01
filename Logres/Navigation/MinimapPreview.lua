local _, Logres = ...

-- P0524: explicit, addon-owned fixture only. Neither the renderer nor its
-- preview controls own the native minimap, change native zoom or sample blips.
local Preview = {}
Logres.MinimapPreview = Preview
local WIDTH, HEIGHT = 360, 310
local VIEW_WIDTH, FIXTURE_VIEW_HEIGHT = 328, 221
local LIVE_VIEW_HEIGHT = VIEW_WIDTH
local MIN_ZOOM, MAX_ZOOM = 0, 4
local FIXTURE = Logres.Theme.mediaRoot .. "Compass\\minimap_preview_fixture.tga"

local function fixtureModel(zoom)
    return {kind = "fixture", texture = FIXTURE, zoom = zoom,
        title = "Map preview", note = "Illustrative terrain - not live navigation"}
end

local function addLabel(parent, text, font, point, x, y)
    local label = parent:CreateFontString(nil, "OVERLAY", font)
    label:SetPoint(point, parent, point, x, y)
    label:SetTextColor(0.94, 0.84, 0.62, 1)
    label:SetText(text)
    return label
end

local function addControl(parent, text, width, anchor, relative, relativePoint, x, y, click)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width, 24)
    button:SetPoint(anchor, relative, relativePoint, x, y)
    local label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    label:SetAllPoints(button)
    label:SetTextColor(0.94, 0.84, 0.62, 1)
    label:SetText(text)
    button:SetScript("OnEnter", function() label:SetTextColor(1, 0.92, 0.72, 1) end)
    button:SetScript("OnLeave", function() label:SetTextColor(0.94, 0.84, 0.62, 1) end)
    button:SetScript("OnClick", click)
    return button
end

-- The shared shell is separate from the fixture texture and input controller.
-- A live host must have a separately accepted adapter, not pretend this art
-- contains geographical data. Use the existing quest-focus texture verbatim.
function Preview:Build()
    if self.root then return self.root end
    if self.buildFailed then return nil end
    -- Preserve the accepted fixture proportions. The live whole-cluster
    -- host needs a square budget, not a stretched native map or clipped controls.
    local viewHeight = self.liveGeometry and LIVE_VIEW_HEIGHT or FIXTURE_VIEW_HEIGHT
    local height = HEIGHT + viewHeight - FIXTURE_VIEW_HEIGHT
    local root = CreateFrame("Frame", nil, UIParent)
    root:Hide()
    root:SetSize(WIDTH, height)
    root:SetPoint("CENTER", UIParent, "CENTER", -210, 60)
    root:SetFrameStrata("FULLSCREEN_DIALOG")
    root:SetAlpha(0.75)
    root:SetMovable(true)
    root:SetClampedToScreen(true)
    local theme = Logres.Theme.activeQuest
    local surface = Logres.PanelSurface.Paint(root, {
        background = {mode = "nine-slice", corner = 20,
            referenceWidth = 512, referenceHeight = 256,
            texture = theme.assets.panel, layer = "BACKGROUND", sublevel = 0},
        divider = {texture = theme.assets.dividerPlain, layer = "ARTWORK", sublevel = 0,
            horizontalInset = 32, height = 2, x = 0, y = -40},
    }, WIDTH, height)
    if not surface then self.buildFailed = true; return nil end
    self.surface = surface
    self.title = addLabel(root, "Map preview", theme.titleFont, "TOPLEFT", 24, -15)
    self.note = addLabel(root, "", theme.ambientFont, "BOTTOMLEFT", 20, 12)
    self.note:SetTextColor(0.82, 0.76, 0.64, 1)
    local grip = CreateFrame("Button", nil, root)
    grip:SetPoint("TOPLEFT", root, "TOPLEFT", 12, -8)
    grip:SetSize(WIDTH - 58, 30)
    self.grip = grip
    if self.liveGeometry then
        self.dragMarks = {}
        for row=0,2 do
            for col=0,2 do
                local mark=grip:CreateTexture(nil,"OVERLAY")
                mark:SetTexture("Interface\\Buttons\\WHITE8X8")
                mark:SetVertexColor(0.88,0.71,0.40,1)
                mark:SetSize(3,3)
                mark:SetPoint("TOPLEFT",grip,"TOPLEFT",5+5*col,-8-5*row)
                mark:Hide()
                self.dragMarks[#self.dragMarks+1]=mark
            end
        end
    end
    grip:RegisterForDrag("LeftButton")
    grip:SetScript("OnDragStart", function()
        if self.CanDrag and not self:CanDrag() then return end
        root:StartMoving()
        self.dragging = true
    end)
    grip:SetScript("OnDragStop", function() self:StopDrag() end)
    root:SetScript("OnHide", function() self:StopDrag() end)
    self.close = addControl(root, "X", 26, "TOPRIGHT", root, "TOPRIGHT", -12, -8,
        function() self:Hide() end)
    local viewport = CreateFrame("Frame", nil, root)
    viewport:SetSize(VIEW_WIDTH, viewHeight)
    viewport:SetPoint("TOP", root, "TOP", 0, -43)
    viewport:EnableMouse(true)
    viewport:EnableMouseWheel(true)
    viewport:SetScript("OnMouseWheel", function(_, delta) self:StepZoom(delta) end)
    local terrain = viewport:CreateTexture(nil, "ARTWORK")
    terrain:SetAllPoints(viewport)
    self.viewport, self.terrain = viewport, terrain
    self.minus = addControl(root, "-", 28, "BOTTOMRIGHT", root, "BOTTOMRIGHT", -84, 9,
        function() self:StepZoom(-1) end)
    self.zoomLabel = addLabel(root, "1/5", theme.ambientFont, "BOTTOMRIGHT", -52, 13)
    self.plus = addControl(root, "+", 28, "BOTTOMRIGHT", root, "BOTTOMRIGHT", -12, 9,
        function() self:StepZoom(1) end)
    if self.liveGeometry then
        -- Real zoom buttons and readout, with an ornamental footer separator.
        -- The fixture layout is not affected and no fake slider is exposed.
        local line=root:CreateTexture(nil,"ARTWORK")
        line:SetTexture(theme.assets.dividerPlain)
        line:SetSize(132,2)
        line:SetPoint("BOTTOM",root,"BOTTOM",0,8)
        line:Hide()
        self.zoomOrnament=line
    end
    self.root = root
    return root
end

function Preview:StopDrag()
    if self.dragging and self.root then self.root:StopMovingOrSizing() end
    self.dragging = false
end

function Preview:Render(model)
    if not self.root or type(model) ~= "table" or model.kind ~= "fixture" or model.texture ~= FIXTURE
        or type(model.zoom) ~= "number" or model.zoom ~= math.floor(model.zoom)
        or model.zoom < MIN_ZOOM or model.zoom > MAX_ZOOM then return false end
    self.title:SetText(model.title)
    self.note:SetText(model.note)
    self.terrain:SetTexture(model.texture)
    local margin = (1 - 1 / (1 + model.zoom * 0.25)) / 2
    self.terrain:SetTexCoord(margin, 1 - margin, margin, 1 - margin)
    self.zoomLabel:SetText((model.zoom + 1) .. "/" .. (MAX_ZOOM + 1))
    self.minus:SetEnabled(model.zoom > MIN_ZOOM)
    self.plus:SetEnabled(model.zoom < MAX_ZOOM)
    return true
end

function Preview:StepZoom(delta)
    if not self.root or not self.root:IsShown() or type(delta) ~= "number" or delta == 0 then return end
    self.zoom = math.max(MIN_ZOOM, math.min(MAX_ZOOM, (self.zoom or 0) + (delta > 0 and 1 or -1)))
    self:Render(fixtureModel(self.zoom))
end

function Preview:Hide()
    if self.root then self.root:Hide() end
end

function Preview:Toggle()
    if Logres.MinimapLiveActive then return false, "live-map-open" end
    if self.root and self.root:IsShown() then self:Hide(); return true, "closed" end
    if not self:Build() then return false, "shell-unavailable" end
    self.zoom = self.zoom or MIN_ZOOM
    if not self:Render(fixtureModel(self.zoom)) then return false, "fixture-unavailable" end
    self.root:Show()
    return true, "fixture-shown"
end

-- Shared shell only; the live owner supplies ordinary zoom data and controls.
function Preview:NewLiveShell()
    return setmetatable({liveGeometry = true}, {__index = function(_, key)
        local method = Preview[key]
        if type(method) == "function" then return method end
    end})
end

function Preview:RenderNative(model)
    if not self.root or type(model) ~= "table" or model.kind ~= "native" then return false end
    self.title:SetText(model.terrainFit and "" or "Local map")
    self.grip:SetSize(model.terrainFit and 24 or WIDTH - 58, 30)
    for _,mark in ipairs(self.dragMarks or {}) do
        if model.terrainFit then mark:Show() else mark:Hide() end
    end
    self.note:SetText("")
    if self.zoomOrnament then
        local center=model.footerFit==true
        self.minus:ClearAllPoints()
        self.zoomLabel:ClearAllPoints()
        self.plus:ClearAllPoints()
        if center then
            self.minus:SetPoint("BOTTOM",self.root,"BOTTOM",-54,12)
            self.zoomLabel:SetPoint("BOTTOM",self.root,"BOTTOM",0,16)
            self.plus:SetPoint("BOTTOM",self.root,"BOTTOM",54,12)
            self.zoomOrnament:Show()
        else
            self.minus:SetPoint("BOTTOMRIGHT",self.root,"BOTTOMRIGHT",-84,9)
            self.zoomLabel:SetPoint("BOTTOMRIGHT",self.root,"BOTTOMRIGHT",-52,13)
            self.plus:SetPoint("BOTTOMRIGHT",self.root,"BOTTOMRIGHT",-12,9)
            self.zoomOrnament:Hide()
        end
    end
    self.terrain:Hide()
    local z, n = model.zoom, model.levels
    local ready = type(z) == "number" and type(n) == "number" and z >= 0 and z < n
    self.zoomLabel:SetText(ready and ((z + 1) .. "/" .. n) or "?")
    self.minus:SetEnabled(ready and z > 0)
    self.plus:SetEnabled(ready and z < n - 1)
    return true
end

-- Explicit read-only probe of candidate public APIs. No child, region, anchor,
-- alpha, protected-state or blip traversal. Method presence is not permission
-- to mutate native frames. Unknown/secret values are never examined or printed.
local function ordinary(value)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, value)
    return ok and secret == false
end

local function sample(fn, kind, lo, hi, integer)
    local ok, value = pcall(fn)
    if not ok then return nil, "unavailable" end
    if not ordinary(value) then return nil, "restricted-or-unverified" end
    if value == nil then return nil, "missing" end
    if type(value) ~= kind then return nil, "unexpected-type" end
    if kind == "number" then
        if value ~= value or value < lo or value > hi or (integer and value ~= math.floor(value)) then
            return nil, "out-of-range"
        end
    elseif kind == "string" and (#value == 0 or #value > 64) then
        return nil, "out-of-range"
    end
    return value, "ordinary"
end

function Preview:Probe(emit)
    local function report(label, fn, kind, lo, hi, integer)
        local value, reason = sample(fn, kind, lo, hi, integer)
        emit("Logres minimap " .. label .. "=" .. (reason == "ordinary" and tostring(value) or reason))
        return value
    end
    emit("Logres minimap capability: explicit read-only sample; native ownership unchanged")
    report("build", function() local _, build = GetBuildInfo(); return build end, "string")
    report("mapID", function() return C_Map.GetBestMapForUnit("player") end, "number", 1, 1000000, true)
    report("radiusYards", function() return C_Minimap.GetViewRadius() end, "number", 0.001, 1000000)
    local zoom = report("zoom", function() return Minimap:GetZoom() end, "number", 0, 64, true)
    local levels = report("zoomLevels", function() return Minimap:GetZoomLevels() end, "number", 1, 64, true)
    report("effectiveScale", function() return Minimap:GetEffectiveScale() end, "number", 0.001, 100)
    report("rotateMinimap", function()
        if C_CVar and type(C_CVar.GetCVarBool) == "function" then return C_CVar.GetCVarBool("rotateMinimap") end
        return GetCVarBool("rotateMinimap")
    end, "boolean")
    report("trackingTypes", function() return C_Minimap.GetNumTrackingTypes() end, "number", 0, 256, true)
    emit("Logres minimap zoom range=" .. (zoom ~= nil and levels ~= nil and zoom < levels and "consistent" or "unverified"))
    emit("Logres minimap terrain/tint, input, movement, blip positions and restoration: NOT PROVEN")
end

return Preview
