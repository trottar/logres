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
    return button, label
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
    local function bindDrag(frame)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", function() self:StartDrag() end)
        frame:SetScript("OnDragStop", function() self:StopDrag() end)
    end
    bindDrag(grip)
    root:SetScript("OnHide", function() self:CancelMoveMode() end)
    self.close, self.closeLabel = addControl(root, "X", 26, "TOPRIGHT", root, "TOPRIGHT", -12, -8,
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

        -- Live-only styling: no fixture geography or native control is replaced.
        -- The shell sits below the native cluster; exposed parchment is draggable.
        root:EnableMouse(true)
        bindDrag(root)
        -- P0532: own the title input and artwork, not the native zone button.
        local header=CreateFrame("Button",nil,root)
        header:SetSize(168,30)
        header:SetPoint("TOPLEFT",root,"TOPLEFT",60,-8)
        header:EnableMouse(true)
        bindDrag(header)
        local name=header:CreateFontString(nil,"OVERLAY",theme.titleFont)
        name:SetAllPoints(header)
        name:SetJustifyH("LEFT")
        -- Compact the established title face so common subzone names fit
        -- without consuming the native clock/calendar lane.
        if type(name.GetFont)=="function" and type(name.SetFont)=="function" then
            pcall(function()
                local path,size,flags=name:GetFont()
                if type(issecretvalue)=="function" and not issecretvalue(path) and not issecretvalue(size) and not issecretvalue(flags)
                    and type(path)=="string" and type(size)=="number" and size>13 then name:SetFont(path,13,flags) end
            end)
        end
        if type(name.SetWordWrap)=="function" then name:SetWordWrap(true) end
        if type(name.SetMaxLines)=="function" then name:SetMaxLines(2) end
        name:SetTextColor(0.94,0.84,0.62,1)
        header:SetScript("OnMouseDown",function() self.headerDragged=false end)
        header:SetScript("OnDragStart",function() self.headerDragged=true; self:StartDrag() end)
        header:SetScript("OnClick",function() if not self.headerDragged and self.OpenWorldMap then self:OpenWorldMap() end end)
        header:SetScript("OnEnter",function() if self.ShowLocationTooltip then self:ShowLocationTooltip(header) end end)
        header:SetScript("OnLeave",function() if self.HideLocationTooltip then self:HideLocationTooltip() end end)
        header:Hide()
        self.locationHeader,self.locationName=header,name
        local park=CreateFrame("Frame",nil,root)
        park:EnableMouse(false)
        park:Hide()
        self.nativeParking=park
        local function gold(parent, w, h, rotation)
            local t=parent:CreateTexture(nil,"OVERLAY")
            t:SetTexture("Interface\\Buttons\\WHITE8X8")
            t:SetSize(w,h)
            t:SetVertexColor(0.87,0.68,0.36,1)
            if rotation then t:SetRotation(rotation) end
            return t
        end
        self.closeLabel:Hide()
        for _,rotation in ipairs({math.pi/4,-math.pi/4}) do
            local stroke=gold(self.close,17,2.5,rotation)
            stroke:SetPoint("CENTER",self.close,"CENTER",0,0)
        end

        -- A discrete six-stop control, not a decorative fake slider. The
        -- current zoom indicator follows actual ordinary native zoom values.
        local footerArt=root:CreateTexture(nil,"BACKGROUND",nil,1)
        footerArt:SetSize(142,36)
        footerArt:SetPoint("BOTTOM",root,"BOTTOM",0,7)
        footerArt:SetTexture(theme.assets.panel)
        footerArt:Hide()
        self.footerArt=footerArt
        local slider=CreateFrame("Frame",nil,root)
        slider:SetSize(80,16)
        slider:SetPoint("BOTTOM",root,"BOTTOM",0,12)
        slider:EnableMouse(false)
        local track=gold(slider,70,2)
        track:SetPoint("CENTER",slider,"CENTER",0,0)
        self.zoomStops={}
        for i=1,6 do
            local stop=CreateFrame("Button",nil,slider)
            stop:SetSize(14,16)
            stop:SetPoint("CENTER",slider,"CENTER",(i-3.5)*13,0)
            local tick=gold(stop,1,5)
            tick:SetPoint("CENTER",stop,"CENTER",0,0)
            local index=i-1
            stop:SetScript("OnClick",function() if self.SetZoomLevel then self:SetZoomLevel(index) end end)
            self.zoomStops[i]=stop
        end
        self.zoomDiamond=gold(slider,9,9,math.pi/4)
        slider:Hide()
        self.zoomSlider=slider

        -- A mouse-disabled warm wash and thin cartographic inset over real
        -- terrain; this is not a shader and also tints any underlying blips.
        local wash=CreateFrame("Frame",nil,root)
        wash:SetAllPoints(viewport)
        wash:SetFrameLevel(root:GetFrameLevel()+40)
        wash:EnableMouse(false)
        wash:EnableMouseWheel(false)
        local paper=wash:CreateTexture(nil,"ARTWORK")
        paper:SetAllPoints(wash)
        paper:SetTexture("Interface\\Buttons\\WHITE8X8")
        paper:SetVertexColor(0.80,0.70,0.42,0.20)
        for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
            local horizontal=edge=="TOP" or edge=="BOTTOM"
            local border=gold(wash,horizontal and VIEW_WIDTH or 1,horizontal and 1 or viewHeight)
            border:SetPoint(edge,wash,edge,0,0)
            border:SetVertexColor(0.64,0.43,0.19,0.85)
        end
        wash:Hide()
        self.paperWash=wash
        local footerAccents={}
        for _,x in ipairs({58,246}) do
            local accent=gold(root,1,21)
            accent:SetPoint("BOTTOMLEFT",root,"BOTTOMLEFT",x,13)
            accent:SetVertexColor(0.70,0.51,0.28,0.72)
            accent:Hide()
            footerAccents[#footerAccents+1]=accent
        end
        self.footerAccents=footerAccents

        -- Explicit modifier mode, visible while it owns input. Never install
        -- a script on the native map or cover it with an invisible hit region.
        local move=CreateFrame("Button",nil,root)
        move:SetAllPoints(root)
        move:SetFrameLevel(root:GetFrameLevel()+80)
        move:EnableMouse(true)
        move:EnableMouseWheel(false)
        local shade=move:CreateTexture(nil,"ARTWORK")
        shade:SetAllPoints(move)
        shade:SetTexture("Interface\\Buttons\\WHITE8X8")
        shade:SetVertexColor(0.16,0.10,0.04,0.32)
        local prompt=move:CreateFontString(nil,"OVERLAY",theme.titleFont)
        prompt:SetPoint("CENTER",move,"CENTER",0,0)
        prompt:SetTextColor(1,0.88,0.62,1)
        prompt:SetText("Move map  |  Alt + drag")
        bindDrag(move)
        -- A click on the explicit move surface begins movement immediately;
        -- no dependency on the client's drag threshold or Questie pin scripts.
        move:SetScript("OnMouseDown",function(_,button)
            if button=="LeftButton" and self.moveOverlay:IsShown() then
                self.moveDown=(self.moveDown or 0)+1; self:StartDrag()
            end
        end)
        move:SetScript("OnMouseUp",function(_,button)
            if button=="LeftButton" then self.moveUp=(self.moveUp or 0)+1; self:StopDrag() end
        end)
        move:Hide()
        self.moveOverlay=move
    end
    self.root = root
    return root
end

function Preview:StartDrag()
    if self.dragging or not self.root or not self.root:IsShown() then return end
    if self.CanDrag and not self:CanDrag() then return end
    local ok=pcall(self.root.StartMoving,self.root)
    if not ok then self.moveFailures=(self.moveFailures or 0)+1; return end
    self.dragging = true
    self.moveStarts=(self.moveStarts or 0)+1
end

function Preview:SetMoveMode(active)
    if not self.moveOverlay then return end
    if active == true and self.root:IsShown() and self.CanDrag and self:CanDrag() then
        self.moveOverlay:Show()
    elseif self.moveOverlay:IsShown() then
        self:CancelMoveMode()
    end
end

function Preview:CancelMoveMode()
    if self.moveOverlay then self.moveOverlay:Hide() end
    self:StopDrag()
end

function Preview:StopDrag()
    if self.dragging and self.root then
        self.root:StopMovingOrSizing()
        self.moveStops=(self.moveStops or 0)+1
    end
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

-- Set final strata after the live shell has been lowered to MEDIUM.
-- Questie pins use fixed high frame levels within the minimap's strata.
function Preview:ConfigureLiveInputLayers()
    for _,entry in ipairs({{self.locationHeader,"HIGH"},{self.moveOverlay,"DIALOG"}}) do
        local f,strata=entry[1],entry[2]
        if f then
            f:SetFrameStrata(strata)
            if type(f.SetFixedFrameStrata)=="function" then f:SetFixedFrameStrata(true) end
            if type(f.SetMouseClickEnabled)=="function" then f:SetMouseClickEnabled(true) end
            if type(f.SetPropagateMouseClicks)=="function" then f:SetPropagateMouseClicks(false) end
            if type(f.SetPropagateMouseMotion)=="function" then f:SetPropagateMouseMotion(false) end
        end
    end
end

function Preview:RenderLocation(model)
    if not self.locationHeader then return end
    if not model then self.locationHeader:Hide(); return end
    self.locationName:SetText(model.name)
    self.locationName:SetTextColor(model.r,model.g,model.b,1)
    self.locationHeader:Show()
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
    if self.paperWash then
        if model.terrainFit and model.squareFit then self.paperWash:Show() else self.paperWash:Hide() end
    end
    for _,accent in ipairs(self.footerAccents or {}) do
        if model.footerFit then accent:Show() else accent:Hide() end
    end
    if self.zoomSlider then
        if ready and n == 6 and model.footerFit == true then
            self.zoomLabel:ClearAllPoints()
            self.zoomLabel:SetPoint("BOTTOM",self.root,"BOTTOM",0,29)
            self.zoomDiamond:ClearAllPoints()
            self.zoomDiamond:SetPoint("CENTER",self.zoomStops[z+1],"CENTER",0,0)
            self.zoomSlider:Show()
            self.footerArt:Show()
        else self.zoomSlider:Hide(); self.footerArt:Hide() end
    end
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
