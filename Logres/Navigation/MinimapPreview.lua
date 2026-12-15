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
    local width = WIDTH
    -- P0540: landscape folio with a square, undistorted native terrain pane.
    -- Extra width is useful parchment margin, not a stretched native view.
    if self.liveGeometry then width,height = 460,405 end
    local root = CreateFrame("Frame", nil, UIParent)
    root:Hide()
    root:SetSize(width, height)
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
    }, width, height)
    if not surface then self.buildFailed = true; return nil end
    self.surface = surface
    self.title = addLabel(root, "Map preview", theme.titleFont, "TOPLEFT", 24, -15)
    self.note = addLabel(root, "", theme.ambientFont, "BOTTOMLEFT", 20, 12)
    self.note:SetTextColor(0.82, 0.76, 0.64, 1)
    local grip = CreateFrame("Button", nil, root)
    grip:SetPoint("TOPLEFT", root, "TOPLEFT", 12, -8)
    grip:SetSize(WIDTH - 58, 30)
    self.grip = grip
    local function bindDrag(frame)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", function() self:StartDrag() end)
        frame:SetScript("OnDragStop", function() self:StopDrag() end)
    end
    bindDrag(grip)
    root:SetScript("OnHide", function()
        self:CancelMoveMode()
        if self.liveGeometry then
            self:StopLiveProgression()
            if Logres.LiveMinimapQuests then pcall(Logres.LiveMinimapQuests.Clear,Logres.LiveMinimapQuests,"shell-hidden") end
        end
    end)
    if self.liveGeometry then root:SetScript("OnShow",function() self:StartLiveProgression() end) end
    self.close, self.closeLabel = addControl(root, "X", 26, "TOPRIGHT", root, "TOPRIGHT", -12, -8,
        function() self:Hide() end)
    local viewport = CreateFrame("Frame", nil, root)
    viewport:SetSize(VIEW_WIDTH, viewHeight)
    if self.liveGeometry then viewport:SetPoint("TOPLEFT",root,"TOPLEFT",16,-43)
    else viewport:SetPoint("TOP", root, "TOP", 0, -43) end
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
        line:SetPoint("BOTTOM",root,"BOTTOM",-50,2)
        line:Hide()
        self.zoomOrnament=line

        -- Live-only styling: no fixture geography or native control is replaced.
        -- The shell sits below the native cluster; exposed parchment is draggable.
        root:EnableMouse(true)
        bindDrag(root)
        -- P0532: own the title input and artwork, not the native zone button.
        local header=CreateFrame("Button",nil,root)
        header:SetSize(230,32)
        header:SetPoint("TOPLEFT",root,"TOPLEFT",52,-6)
        header:EnableMouse(true)
        bindDrag(header)
        local name=header:CreateFontString(nil,"OVERLAY",theme.titleFont)
        name:SetAllPoints(header)
        name:SetJustifyH("CENTER")
        if type(name.SetJustifyV)=="function" then name:SetJustifyV("MIDDLE") end
        -- Center the established Logres title within the reserved native
        -- tracking and clock/calendar lanes; allow two complete lines.
        if type(name.GetFont)=="function" and type(name.SetFont)=="function" then
            pcall(function()
                local path,size,flags=name:GetFont()
                if type(issecretvalue)=="function" and not issecretvalue(path) and not issecretvalue(size) and not issecretvalue(flags)
                    and type(path)=="string" and type(size)=="number" and size>15 then name:SetFont(path,15,flags) end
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
        local slider=CreateFrame("Frame",nil,root)
        slider:SetSize(80,16)
        slider:SetPoint("BOTTOM",root,"BOTTOM",-50,4)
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

        -- P0539: edge-only cartographic inset; no texture covers the terrain.
        -- The intermittent brown viewport is not a proven wash or mask defect.
        local inset=CreateFrame("Frame",nil,root)
        inset:SetAllPoints(viewport)
        inset:SetFrameLevel(root:GetFrameLevel()+40)
        inset:EnableMouse(false)
        inset:EnableMouseWheel(false)
        for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
            local horizontal=edge=="TOP" or edge=="BOTTOM"
            local border=gold(inset,horizontal and VIEW_WIDTH or 1,horizontal and 1 or viewHeight)
            border:SetPoint(edge,inset,edge,0,0)
            border:SetVertexColor(0.64,0.43,0.19,0.85)
        end
        inset:Hide()
        self.terrainInset=inset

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
    if self.questJournal and self.questJournal.open and Logres.QuestJournal then
        pcall(Logres.QuestJournal.Close,Logres.QuestJournal,self)
    end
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
    -- Territory remains in the existing tooltip; the title has one art palette.
    self.locationName:SetTextColor(0.94,0.84,0.62,1)
    self.locationHeader:Show()
end

function Preview:RenderNative(model)
    if not self.root or type(model) ~= "table" or model.kind ~= "native" then return false end
    self.title:SetText(model.terrainFit and "" or "Local map")
    self.grip:SetSize(model.terrainFit and 24 or WIDTH - 58, 30)
    self.note:SetText("")
    if self.zoomOrnament then
        local center=model.footerFit==true
        self.minus:ClearAllPoints()
        self.zoomLabel:ClearAllPoints()
        self.plus:ClearAllPoints()
        if center then
            self.minus:SetPoint("BOTTOM",self.root,"BOTTOM",-104,4)
            self.zoomLabel:SetPoint("BOTTOM",self.root,"BOTTOM",-50,20)
            self.plus:SetPoint("BOTTOM",self.root,"BOTTOM",4,4)
            self.zoomOrnament:Show()
        else
            self.minus:SetPoint("BOTTOMRIGHT",self.root,"BOTTOMRIGHT",-84,2)
            self.zoomLabel:SetPoint("BOTTOMRIGHT",self.root,"BOTTOMRIGHT",-52,6)
            self.plus:SetPoint("BOTTOMRIGHT",self.root,"BOTTOMRIGHT",-12,2)
            self.zoomOrnament:Hide()
        end
    end
    self.terrain:Hide()
    local z, n = model.zoom, model.levels
    local ready = type(z) == "number" and type(n) == "number" and z >= 0 and z < n
    self.zoomLabel:SetText(ready and ((z + 1) .. "/" .. n) or "?")
    self.minus:SetEnabled(ready and z > 0)
    self.plus:SetEnabled(ready and z < n - 1)
    if self.terrainInset then
        if model.terrainFit and model.squareFit then self.terrainInset:Show() else self.terrainInset:Hide() end
    end
    -- Owned render intent only. Never infer that the native terrain drew.
    self.liveRenderedZoom=ready and z or nil
    self.liveRenderedSquare=model.squareFit==true
    self.liveRenderedFit=model.terrainFit==true
    if self.zoomSlider then
        if ready and n == 6 and model.footerFit == true then
            self.zoomLabel:ClearAllPoints()
            self.zoomLabel:SetPoint("BOTTOM",self.root,"BOTTOM",-50,20)
            self.zoomDiamond:ClearAllPoints()
            self.zoomDiamond:SetPoint("CENTER",self.zoomStops[z+1],"CENTER",0,0)
            self.zoomSlider:Show()
            self.zoomOrnament:Hide()
        else self.zoomSlider:Hide() end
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

-- P0538: native-backed shell progression only. No native terrain or input writes.
-- These are ordinary addon-owned render models, not the rejected tile chart.
local CAMP_BENEFITS_ID = 1229741 -- Forever #32129; positive evidence only.
local LIVE_PROGRESS_EVENTS = {"PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP", "UPDATE_EXHAUSTION",
    "UNIT_AURA", "ADDON_RESTRICTION_STATE_CHANGED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED"}

local function progressNumber(value, lo, hi)
    return ordinary(value) and type(value)=="number" and value==value and value>=lo and value<=hi
end

-- A missing direct lookup alone does not prove absence (the guarded API
-- can return no values). Require nonsecret global/spell predicates and a
-- complete ordinary helpful list, including its terminal nil. No aura
-- identity or timing is retained from the scan; a contradiction is unknown.
local function verifyHearthAbsence()
    local function falsePredicate(fn,...)
        if type(fn)~="function" then return false end
        local ok,v=pcall(fn,...)
        return ok and ordinary(v) and v==false
    end
    if not C_Secrets or not falsePredicate(C_Secrets.ShouldAurasBeSecret)
        or not falsePredicate(C_Secrets.ShouldSpellAuraBeSecret,CAMP_BENEFITS_ID)
        or type(C_UnitAuras.GetAuraDataByIndex)~="function" then return false,"absence-source-unavailable" end
    for i=1,40 do
        if not falsePredicate(C_Secrets.ShouldUnitAuraIndexBeSecret,"player",i,"HELPFUL") then
            return false,"absence-index-unverified"
        end
        local ok,aura=pcall(C_UnitAuras.GetAuraDataByIndex,"player",i,"HELPFUL")
        if not ok or not ordinary(aura) then return false,"absence-query-unverified" end
        if aura==nil then return true,"complete-helpful-list" end
        if type(aura)~="table" then return false,"absence-payload-unverified" end
        local id=aura.spellId
        if not progressNumber(id,1,2147483647) or id~=math.floor(id) then return false,"absence-identity-unverified" end
        if id==CAMP_BENEFITS_ID then return false,"absence-source-conflict" end
    end
    return false,"absence-scan-bounded"
end

local function readLiveHearth()
    local out={state="unknown",reason="aura-api-unavailable"}
    if not C_UnitAuras or type(C_UnitAuras.GetPlayerAuraBySpellID)~="function" then return out end
    local ok,aura=pcall(C_UnitAuras.GetPlayerAuraBySpellID,CAMP_BENEFITS_ID)
    if not ok then out.reason="aura-query-failed";return out end
    if not ordinary(aura) then out.reason="aura-restricted";return out end
    if aura==nil then
        local absent,reason=verifyHearthAbsence()
        out.reason=reason
        if absent then out.state="absent" end
        return out
    end
    if type(aura)~="table" then out.reason="aura-not-observed";return out end
    local id=aura.spellId
    if not ordinary(id) then out.reason="aura-identity-restricted";return out end
    if id~=CAMP_BENEFITS_ID then out.reason="aura-identity-unverified";return out end
    local expiration=aura.expirationTime
    local duration=aura.duration
    if progressNumber(expiration,0,1000000000) and expiration>0 then
        local nowOK,now=pcall(GetTime)
        if nowOK and progressNumber(now,0,1000000000) then
            if expiration<=now then out.reason="aura-expiration-unverified";return out end
            out.expiration=expiration
        end
    end
    if progressNumber(duration,0,1000000000) then out.duration=duration end
    out.state="active";out.reason="positive-spell-id";out.spellID=CAMP_BENEFITS_ID
    return out
end

local function readLiveXP()
    local ok,x=pcall(function() return Logres:GetModule("QuestXP"):ReadChartSample() end)
    if not ok or not ordinary(x) or type(x)~="table" then
        return {reason="xp-sample-unavailable",restReason="rest-unavailable"}
    end
    local result={reason="xp-unavailable",restReason="rest-unavailable"}
    if ordinary(x.reason) and type(x.reason)=="string" then result.reason=x.reason end
    if ordinary(x.restReason) and type(x.restReason)=="string" then result.restReason=x.restReason end
    if progressNumber(x.level,1,1000) and x.level==math.floor(x.level) then result.level=x.level end
    if result.reason=="ordinary" and progressNumber(x.earned,0,1) then result.earned=x.earned end
    if result.earned~=nil and result.restReason=="ordinary" and progressNumber(x.reserve,0,1000000000) then result.reserve=x.reserve end
    return result
end

local function hideProgressTooltip(frame)
    if GameTooltip and type(GameTooltip.IsOwned)=="function" then
        local ok,owned=pcall(GameTooltip.IsOwned,GameTooltip,frame)
        if ok and ordinary(owned) and owned==true then GameTooltip:Hide() end
    end
end

function Preview:BuildLiveProgression()
    if self.progression then return true end
    if not self.liveGeometry or not self.root then return false end
    local group=CreateFrame("Frame",nil,self.root)
    group:Hide()
    self.progression=group
    group:SetSize(96,232)
    group:SetPoint("TOPLEFT",self.viewport,"TOPRIGHT",8,-48)
    group:EnableMouse(false)
    group:EnableMouseWheel(false)
    local theme=Logres.Theme.activeQuest
    local function plate(anchor,offset)
        local f=CreateFrame("Frame",nil,group)
        f:SetSize(48,48)
        f:SetPoint(anchor,group,anchor,0,offset)
        f:EnableMouse(true)
        f:EnableMouseWheel(false)
        f:RegisterForDrag("LeftButton")
        f:SetScript("OnDragStart",function() hideProgressTooltip(f);self:StartDrag() end)
        f:SetScript("OnDragStop",function() self:StopDrag() end)
        f:SetScript("OnLeave",function() hideProgressTooltip(f) end)
        return f
    end
    local xp=plate("TOP",-14)
    local base=xp:CreateTexture(nil,"BACKGROUND")
    base:SetAllPoints(xp)
    base:SetTexture(Logres.Theme.mediaRoot.."Compass\\chart_medallion.tga")
    self.progressionXPPlate=xp
    self.progressionTicks={}
    for i=1,72 do
        local angle=(i-0.5)*2*math.pi/72
        local tick=xp:CreateTexture(nil,"ARTWORK")
        tick:SetTexture("Interface\\Buttons\\WHITE8X8")
        tick:SetSize(1.7,3.8)
        tick:SetPoint("CENTER",xp,"CENTER",18.4*math.sin(angle),18.4*math.cos(angle))
        tick:SetRotation(-angle)
        tick:Hide()
        self.progressionTicks[i]=tick
    end
    self.progressionLevel=addLabel(xp,"?",theme.titleFont,"CENTER",0,0)
    local hearth=plate("BOTTOM",14)
    local neutral=hearth:CreateTexture(nil,"BACKGROUND")
    neutral:SetAllPoints(hearth)
    neutral:SetTexture(Logres.Theme.mediaRoot.."Compass\\chart_medallion.tga")
    self.progressionFire=hearth:CreateTexture(nil,"ARTWORK")
    self.progressionFire:SetAllPoints(hearth)
    self.progressionFire:SetTexture(Logres.Theme.mediaRoot.."Compass\\chart_campfire.tga")
    self.progressionFire:Hide()
    self.progressionEmbers=hearth:CreateTexture(nil,"ARTWORK")
    self.progressionEmbers:SetAllPoints(hearth)
    self.progressionEmbers:SetTexture(Logres.Theme.mediaRoot.."Compass\\chart_embers.tga")
    self.progressionEmbers:Hide()
    self.progressionUnknown=addLabel(hearth,"?",theme.titleFont,"CENTER",0,0)
    self.progressionHearthPlate=hearth
    -- Small engraved margin captions, not a separate conventional status bar.
    local xpCaption=addLabel(group,"Experience",theme.ambientFont,"TOP",0,-68)
    local hearthCaption=addLabel(group,"Camp Benefits",theme.ambientFont,"BOTTOM",0,2)
    local divider=group:CreateTexture(nil,"ARTWORK")
    divider:SetTexture(theme.assets.dividerPlain)
    divider:SetSize(72,2)
    divider:SetPoint("CENTER",group,"CENTER",0,0)
    self.progressionXPCaption=xpCaption
    self.progressionHearthCaption=hearthCaption
    self.progressionDivider=divider
    local function tooltip(frame,title,lines)
        if not self.progressionRunning or not GameTooltip then return end
        GameTooltip:SetOwner(frame,"ANCHOR_TOP")
        GameTooltip:SetText(title)
        for _,line in ipairs(lines) do GameTooltip:AddLine(line) end
        GameTooltip:Show()
    end
    xp:SetScript("OnEnter",function()
        local x=self.progressionXP or {}
        local earned=x.earned~=nil and string.format("Experience: %.1f%%",100*x.earned)
            or (x.reason=="level-cap" and "Level cap" or "Experience unknown")
        local rest=x.reserve~=nil and string.format("Rested reserve: %.1f%% of current level",100*x.reserve) or "Rested reserve unknown"
        pcall(tooltip,xp,"Progression",{earned,rest})
    end)
    hearth:SetScript("OnEnter",function()
        local h=self.progressionHearth or {}
        pcall(tooltip,hearth,"Camp Benefits",{h.state=="active" and "Active" or (h.state=="absent" and "Not active" or "Status unknown")})
    end)
    group:SetScript("OnEvent",function(_,event,unit)
        if not self.progressionRunning then return end
        if event=="UNIT_AURA" and ordinary(unit) and unit~=nil and unit~="player" then return end
        if not self:RefreshLiveProgression(event) then self:StopLiveProgression("refresh-failed") end
    end)
    self.progressionBuilt=true
    return true
end

function Preview:RefreshLiveProgression(trigger)
    if not self.progressionRunning then return false end
    local ok=pcall(function()
        local events=self.progressionEvents or {}
        local all=events.ADDON_RESTRICTION_STATE_CHANGED and events.PLAYER_REGEN_DISABLED and events.PLAYER_REGEN_ENABLED
        if trigger~="UNIT_AURA" then
            if all and events.PLAYER_XP_UPDATE and events.PLAYER_LEVEL_UP and events.UPDATE_EXHAUSTION then
                self.progressionXP=readLiveXP()
            else self.progressionXP={reason="xp-events-unavailable",restReason="rest-events-unavailable"} end
            hideProgressTooltip(self.progressionXPPlate)
            local x=self.progressionXP
            self.progressionLevel:SetText(x.level and tostring(x.level) or "?")
            for i,tick in ipairs(self.progressionTicks) do
                local at=(i-0.5)/#self.progressionTicks
                if x.earned~=nil and at<=x.earned then tick:SetVertexColor(0.94,0.66,0.22,1);tick:Show()
                elseif x.earned~=nil and x.reserve~=nil and at<=math.min(1,x.earned+x.reserve) then tick:SetVertexColor(0.32,0.59,0.76,1);tick:Show()
                else tick:Hide() end
            end
        end
        if trigger~="PLAYER_XP_UPDATE" and trigger~="PLAYER_LEVEL_UP" and trigger~="UPDATE_EXHAUSTION" then
            if all and events.UNIT_AURA then self.progressionHearth=readLiveHearth()
            else self.progressionHearth={state="unknown",reason="aura-events-unavailable"} end
            hideProgressTooltip(self.progressionHearthPlate)
            local state=self.progressionHearth.state
            self.progressionFire:Hide();self.progressionEmbers:Hide();self.progressionUnknown:Hide()
            if state=="active" then self.progressionFire:Show()
            elseif state=="absent" then self.progressionEmbers:Show()
            else self.progressionUnknown:Show() end
        end
        self.progressionReason=trigger
        self.progressionRefreshes=(self.progressionRefreshes or 0)+1
    end)
    return ok
end

function Preview:StopLiveProgression(reason)
    self.progressionRunning=false
    if Logres.QuestJournal then pcall(Logres.QuestJournal.Stop,Logres.QuestJournal,self) end
    if Logres.CraftJournal then pcall(Logres.CraftJournal.Stop,Logres.CraftJournal,self) end
    self.progressionXP=nil;self.progressionHearth=nil;self.progressionEvents={}
    self.progressionReason=reason or "closed"
    if self.progression then
        pcall(self.progression.UnregisterAllEvents,self.progression)
        pcall(self.progression.Hide,self.progression)
    end
    if self.progressionXPPlate then pcall(hideProgressTooltip,self.progressionXPPlate) end
    if self.progressionHearthPlate then pcall(hideProgressTooltip,self.progressionHearthPlate) end
end

function Preview:StartLiveProgression()
    if self.progressionRunning or not self.progressionWanted or not self.root:IsShown() then return end
    local ok=pcall(function()
        assert(self:BuildLiveProgression() and self.progressionBuilt)
        local group=self.progression
        self.progressionEvents={}
        for _,event in ipairs(LIVE_PROGRESS_EVENTS) do
            local called,value=pcall(group.RegisterEvent,group,event)
            if called and ordinary(value) and value~=false then self.progressionEvents[event]=true end
        end
        self.progressionRunning=true
        assert(self:RefreshLiveProgression("open"))
        group:Show()
    end)
    if not ok then self:StopLiveProgression("progression-unavailable")
    elseif Logres.CraftJournal then
        local started=pcall(Logres.CraftJournal.Start,Logres.CraftJournal,self)
        if not started then pcall(Logres.CraftJournal.Stop,Logres.CraftJournal,self)
        elseif Logres.QuestJournal then
            local ready=pcall(Logres.QuestJournal.Start,Logres.QuestJournal,self)
            if not ready then pcall(Logres.QuestJournal.Stop,Logres.QuestJournal,self) end
        end
    end
end

function Preview:SetLiveProgressionWanted(wanted)
    self.progressionWanted=wanted==true
    if self.progressionWanted then self:StartLiveProgression() else self:StopLiveProgression() end
end

function Preview:GetLiveProgressionStatus()
    local x,h=self.progressionXP or {},self.progressionHearth or {}
    local count=0;for _ in pairs(self.progressionEvents or {}) do count=count+1 end
    return {shown=self.progressionRunning==true,reason=self.progressionReason or "not-attempted",eventCount=count,
        refreshes=self.progressionRefreshes or 0,level=x.level,earned=x.earned,reserve=x.reserve,xpReason=x.reason,restReason=x.restReason,
        hearthState=h.state or "unknown",hearthReason=h.reason or "not-sampled",hearthSpellID=h.spellID,hearthDuration=h.duration,hearthExpiration=h.expiration}
end

-- P0581: optional motion-only tooltips on addon-owned chart markers.
-- No click/wheel/drag bindings and no native frame mutation. If the client
-- cannot prove separate motion and click capability, keep the marker passive.
local function hideChartMarkerTooltip(frame)
    pcall(function()
        if GameTooltip and type(GameTooltip.IsOwned)=="function" then
            local owned=GameTooltip:IsOwned(frame)
            if ordinary(owned) and owned==true then GameTooltip:Hide() end
        end
    end)
end

local function prepareChartMarkerHover(frame,describe)
    local ok=pcall(function()
        assert(type(frame.SetMouseClickEnabled)=="function" and type(frame.SetMouseMotionEnabled)=="function"
            and type(frame.IsMouseClickEnabled)=="function" and type(frame.IsMouseMotionEnabled)=="function"
            and type(frame.SetPropagateMouseMotion)=="function" and type(frame.IsVisible)=="function")
        local clickSet=frame:SetMouseClickEnabled(false)
        assert(ordinary(clickSet) and clickSet~=false)
        local propagate=frame:SetPropagateMouseMotion(true)
        assert(ordinary(propagate) and propagate~=false)
        local motionSet=frame:SetMouseMotionEnabled(true)
        assert(ordinary(motionSet) and motionSet~=false)
        local click,motion=frame:IsMouseClickEnabled(),frame:IsMouseMotionEnabled()
        assert(ordinary(click) and click==false and ordinary(motion) and motion==true)
        frame:SetScript("OnEnter",function(f)
            pcall(function()
                local visible=f:IsVisible()
                if not f.chartHoverReady or not ordinary(visible) or visible~=true or not GameTooltip then return end
                local title,lines=describe(f)
                if not title then return end
                GameTooltip:SetOwner(f,"ANCHOR_RIGHT")
                GameTooltip:SetText(title)
                for _,line in ipairs(lines or {}) do GameTooltip:AddLine(line,.94,.84,.62,true) end
                GameTooltip:Show()
                f.chartHoverShows=(f.chartHoverShows or 0)+1
            end)
        end)
        frame:SetScript("OnLeave",hideChartMarkerTooltip)
        frame:SetScript("OnHide",hideChartMarkerTooltip)
    end)
    if not ok then
        -- Undo any partial motion setup; markers are precreated passive.
        pcall(frame.EnableMouse,frame,false)
        pcall(frame.SetMouseMotionEnabled,frame,false)
        pcall(frame.SetMouseClickEnabled,frame,false)
        hideChartMarkerTooltip(frame)
    end
    frame.chartHoverReady=ok
    return ok
end

-- P0572: a visible stock-blip fallback and minimal player cue, owned by the
-- live shell. No native frame is a parent, and no native input is installed here.
function Preview:BuildCleanBlipControls(owner)
    if not self.liveGeometry or not self.root or self.chartTrackingButton then return false end
    -- P0582: one owned magnifier, aligned to the recognized stock control.
    -- The lease prepares it before parking stock; fallback is in the developer panel.
    local host=CreateFrame("Frame",nil,self.root)
    host:Hide();host:SetSize(23,23)
    host:EnableMouse(false);host:EnableMouseWheel(false)
    if type(Logres.GetChartTrackingPolicy)~="function" or type(Logres.UncheckChartTracking)~="function" then return false end
    local button=CreateFrame("Button",nil,host)
    button:SetAllPoints(host);button:EnableMouse(true);button:EnableMouseWheel(false)
    button:SetFrameStrata("HIGH");button:SetFrameLevel(25)
    if type(button.SetFixedFrameStrata)=="function" then button:SetFixedFrameStrata(true) end
    local art=button:CreateTexture(nil,"ARTWORK")
    art:SetAllPoints(button)
    local loaded=art:SetTexture(Logres.Theme.mediaRoot.."Compass\\chart_tracking.tga")
    if not ordinary(loaded) or loaded==false then return false end
    self.chartTrackingHost,self.chartTrackingButton=host,button
    local categories = {
        {"ambientNPC_auction", "Auctioneer"}, {"ambientNPC_banker", "Banker"},
        {"ambientNPC_battle", "Battlemaster"}, {"ambientNPC_inn", "Innkeeper"},
        {"chartMailbox", "Mailbox"}, {"chartClassTrainer", "Class Trainer"},
        {"chartProfessionTrainer", "Profession Trainers"}, {"ambientNPC_repair", "Repair"},
        {"ambientNPC_stable", "Stable Master"}, {"ambientNPC_flight", "Flight Master"},
        {"chartLowLevelQuests", "Low-Level Quests"}, {"chartOtherServices", "Other Services"},
    }
    local menu = CreateFrame("Frame", nil, host)
    self.chartTrackingMenu=menu
    menu:SetSize(190, 24*(#categories+2)+8)
    menu:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 0, -3)
    menu:SetClampedToScreen(true)
    menu:SetFrameStrata("HIGH");menu:SetFrameLevel(40);menu:EnableMouse(true);menu:EnableMouseWheel(false)
    local backing = menu:CreateTexture(nil, "BACKGROUND")
    backing:SetAllPoints(menu);backing:SetColorTexture(.11, .075, .04, .97)
    menu:Hide()
    local rows = {}
    local function refresh()
        for _, row in ipairs(rows) do
            row.label:SetText((Logres:GetPreference(row.key) and "[x] " or "[ ] ") .. row.title)
        end
    end
    self.chartTrackingRows={}
    self.chartTrackingRows[1]=addControl(menu, "Uncheck All", 182, "TOP", menu, "TOP", 0, -4,
        function() Logres:UncheckChartTracking("minimap-tracking-all-off");refresh() end)
    for index, category in ipairs(categories) do
        local key,title=category[1],category[2]
        local rowButton, caption = addControl(menu, title, 182, "TOP", menu, "TOP", 0, -4-index*24,
            function() Logres:SetPreference(key, not Logres:GetPreference(key), "minimap-tracking");refresh() end)
        rows[index] = {key=key, title=title, label=caption}
        self.chartTrackingRows[index+1]=rowButton
    end
    self.chartTrackingRows[#categories+2]=addControl(menu, "Close", 182, "TOP", menu, "TOP", 0, -4-(#categories+1)*24, function() menu:Hide() end)
    button:SetScript("OnClick",function()
        hideChartMarkerTooltip(button)
        if menu:IsShown() then menu:Hide() else refresh();menu:Show() end
    end)
    button:SetScript("OnEnter",function()
        if not GameTooltip then return end
        pcall(function()
            GameTooltip:SetOwner(button,"ANCHOR_BOTTOMLEFT")
            GameTooltip:SetText("Tracking")
            GameTooltip:Show()
        end)
    end)
    button:SetScript("OnLeave",hideChartMarkerTooltip)
    host:SetScript("OnHide",function() menu:Hide();hideChartMarkerTooltip(button) end)
    local cue=CreateFrame("Frame",nil,self.root)
    self.cleanBlipCue=cue;cue:Hide();cue:SetSize(24,24)
    cue:SetFrameStrata("HIGH");cue:SetFrameLevel(25)
    if type(cue.SetFixedFrameStrata)=="function" then cue:SetFixedFrameStrata(true) end
    if type(cue.SetFixedFrameLevel)=="function" then cue:SetFixedFrameLevel(true) end
    cue:EnableMouse(false);cue:EnableMouseWheel(false)
    local function ink(w,h,r,g,b,layer)
        local t=cue:CreateTexture(nil,layer)
        local result=t:SetTexture("Interface\\Buttons\\WHITE8X8")
        assert(ordinary(result) and result~=false)
        t:SetSize(w,h);t:SetVertexColor(r,g,b,1);return t
    end
    local rim=ink(11,11,0.14,0.11,0.08,"ARTWORK")
    self.cleanBlipRim=rim
    rim:SetRotation(math.pi/4);rim:SetPoint("CENTER",cue,"CENTER",0,0)
    local dot=ink(7,7,1,0.96,0.81,"OVERLAY")
    self.cleanBlipDot=dot
    dot:SetRotation(math.pi/4);dot:SetPoint("CENTER",cue,"CENTER",0,0)
    self.cleanBlipHeading=ink(2.5,11,1,0.96,0.81,"OVERLAY")
    self.cleanBlipHeading:Hide()
    local policy=Logres.Theme.minimapPlayerArt
    self.cleanBlipArtAvailable=policy~=nil and pcall(function()
        local art=cue:CreateTexture(nil,"OVERLAY",nil,1)
        self.cleanBlipArt=art;art:Hide();art:SetAllPoints(cue)
        local loaded=art:SetTexture(policy.texture)
        assert(ordinary(loaded) and loaded~=false and type(art.SetRotation)=="function")
    end)
    prepareChartMarkerHover(cue,function()
        if self.cleanBlipAngle==nil then return "You",{"Player position"} end
        return "You",{"Player position and facing"}
    end)
    button:Show();self.cleanBlipReady=true
    return true
end

-- Called only after ordinary native owner capture; never mutate the stock button here.
function Preview:PrepareChartTracking(stockButton)
    if not self.cleanBlipReady or not self.chartTrackingHost or not self.chartTrackingButton then return false end
    self.chartTrackingHost:ClearAllPoints()
    self.chartTrackingHost:SetPoint("CENTER",stockButton,"CENTER",0,0)
    self.chartTrackingButton:Show();self.chartTrackingHost:Show()
    return true
end

function Preview:RenderCleanBlipState(active,pending,clean,recovering)
    if not self.cleanBlipReady then return end
    if not clean then
        self.chartTrackingMenu:Hide()
        hideChartMarkerTooltip(self.chartTrackingButton)
        self.chartTrackingHost:Hide()
        local overlay=Logres.LiveMinimapQuests
        if overlay and overlay.ClearDetails then overlay:ClearDetails("stock-mode") end
        hideChartMarkerTooltip(self.cleanBlipCue)
        self.cleanBlipCue:Hide();self.cleanBlipHeading:Hide();self.cleanBlipAngle=nil
        if self.cleanBlipArt then self.cleanBlipArt:Hide() end
        self.cleanBlipArtShown=false
    elseif pending then
        self.chartTrackingMenu:Hide()
        hideChartMarkerTooltip(self.chartTrackingButton)
        hideChartMarkerTooltip(self.cleanBlipCue)
    end
end

function Preview:RenderCleanBlipCue(view,map)
    if not self.cleanBlipReady then return false end
    local cue,heading=self.cleanBlipCue,self.cleanBlipHeading
    if map then
        cue:ClearAllPoints();cue:SetPoint("CENTER",map,"CENTER",0,0)
    end
    local angle
    if ordinary(view) and type(view)=="table" and ordinary(view.rotating) and type(view.rotating)=="boolean" then
        if view.rotating then angle=0
        elseif ordinary(view.facing) and type(view.facing)=="number"
            and view.facing==view.facing and math.abs(view.facing)<=2*math.pi+0.001 then angle=view.facing end
    end
    local art=self.cleanBlipArt
    if angle==nil then
        hideChartMarkerTooltip(cue)
        if art then art:Hide() end
        self.cleanBlipArtShown=false
        self.cleanBlipRim:Show();self.cleanBlipDot:Show()
        heading:Hide();self.cleanBlipAngle=nil
        return false
    end
    if self.cleanBlipAngle~=angle or not self.cleanBlipArtShown and self.cleanBlipArtAvailable then
        local shown=false
        if self.cleanBlipArtAvailable then
            shown=pcall(function()
                local rotated=art:SetRotation(angle)
                assert(ordinary(rotated) and rotated~=false)
                art:Show()
            end)
            if not shown then self.cleanBlipArtAvailable=false end
        end
        self.cleanBlipArtShown=shown
        if shown then
            self.cleanBlipRim:Hide();self.cleanBlipDot:Hide();heading:Hide()
        else
            if art then art:Hide() end
            self.cleanBlipRim:Show();self.cleanBlipDot:Show()
            heading:ClearAllPoints()
            heading:SetPoint("CENTER",cue,"CENTER",-math.sin(angle)*10,math.cos(angle)*10)
            heading:SetRotation(angle);heading:Show()
        end
        self.cleanBlipAngle=angle
    end
    if not cue:IsShown() then cue:Show() end
    local visible,shown=pcall(cue.IsVisible,cue)
    return visible and ordinary(shown) and shown==true
end

-- P0535: isolated, explicitly opened geographic snapshot. This controller
-- shares the loaded preview file, not the native shell, state or input lease.
-- North-up; no marker placement, pin suppression or fictional terrain.
do
    local Chart = { zoom = 3, generation = 0, pool = {}, moving = false }
    Logres.AdventurersChart = Chart
    local SIDE, HALF, MAX_TILES = 328, 164, 256
    local RADII = {1600, 800, 400, 200, 100, 50}
    local function num(v, lo, hi, integer)
        return ordinary(v) and type(v)=="number" and v==v and v>=lo and v<=hi
            and (not integer or v==math.floor(v))
    end
    local function checked(fn, ...)
        if type(fn)~="function" then return nil end
        local ok,a,b=pcall(fn,...)
        if not ok or not ordinary(a) or not ordinary(b) then return nil end
        return a,b
    end
    local function permitted()
        local ok,combat=pcall(InCombatLockdown)
        local preference=checked(Logres.GetPreference,Logres,"immersionEnabled")
        return ok and ordinary(combat) and (combat==false or combat==nil) and preference==true and not Logres.MinimapLiveActive
    end
    -- Shared forward/inverse, down-positive in the owned square canvas.
    -- A generation is usable only while this exact sample remains current.
    function Chart:Project(u,v,generation)
        local m=self.model
        if not m or not num(generation,0,1000000000,true) or generation~=m.generation or not num(u,0,1) or not num(v,0,1) then return end
        local x,y=HALF+(u-m.px)*m.sx, HALF+(v-m.py)*m.sy
        if not num(x,0,SIDE) or not num(y,0,SIDE) then return end
        return x,y
    end
    function Chart:Unproject(x,y,generation)
        local m=self.model
        if not m or not num(generation,0,1000000000,true) or generation~=m.generation or not num(x,0,SIDE) or not num(y,0,SIDE) then return end
        local u,v=m.px+(x-HALF)/m.sx,m.py+(y-HALF)/m.sy
        if not num(u,0,1) or not num(v,0,1) then return end
        return u,v
    end
    function Chart:ReadMap()
        if not C_Map then return nil,"map-api-unavailable" end
        local mapID=checked(C_Map.GetBestMapForUnit,"player")
        if not num(mapID,1,1000000,true) then return nil,"map-id-unavailable" end
        local artID=checked(C_Map.GetMapArtID,mapID)
        if not num(artID,1,1000000000,true) then return nil,"art-id-unavailable" end
        local w,h=checked(C_Map.GetMapWorldSize,mapID)
        if not num(w,1,1000000) or not num(h,1,1000000) then return nil,"map-size-unavailable" end
        local pos=checked(C_Map.GetPlayerMapPosition,mapID,"player")
        if pos==nil or not ordinary(pos) then return nil,"position-unavailable" end
        local px,py=checked(function() return pos:GetXY() end)
        if not num(px,0,1) or not num(py,0,1) then return nil,"position-unavailable" end
        local layers=checked(C_Map.GetMapArtLayers,mapID)
        if type(layers)~="table" or #layers<1 or #layers>16 then return nil,"layers-unavailable" end
        -- Highest supported pixel density, not necessarily last layer.
        -- Reject incomplete or unordinary arrays before any texture write.
        local best
        for i=1,#layers do
            local l=layers[i]
            if ordinary(l) and type(l)=="table" then
                local lw,lh,tw,th=l.layerWidth,l.layerHeight,l.tileWidth,l.tileHeight
                if num(lw,1,32768,true) and num(lh,1,32768,true) and num(tw,1,4096,true) and num(th,1,4096,true) then
                    local cols,rows=math.ceil(lw/tw),math.ceil(lh/th)
                    if cols*rows<=MAX_TILES and (not best or lw*lh>best.lw*best.lh) then
                        local ids=checked(C_Map.GetMapArtLayerTextures,mapID,i)
                        if type(ids)=="table" and #ids==cols*rows then
                            local copy,valid={},true
                            for j=1,cols*rows do
                                local id=ids[j]
                                if not num(id,1,1000000000,true) then valid=false; break end
                                copy[j]=id
                            end
                            if valid then best={layer=i,lw=lw,lh=lh,tw=tw,th=th,cols=cols,rows=rows,ids=copy} end
                        end
                    end
                end
            end
        end
        if not best then return nil,"complete-tile-layer-unavailable" end
        if checked(C_Map.GetBestMapForUnit,"player")~=mapID or checked(C_Map.GetMapArtID,mapID)~=artID then
            return nil,"map-changed-during-sample"
        end
        local name="Map "..mapID
        local info=checked(C_Map.GetMapInfo,mapID)
        if type(info)=="table" and ordinary(info.name) and type(info.name)=="string" and #info.name>0 and #info.name<=128 then name=info.name end
        local radius=RADII[self.zoom]
        best.mapID,best.artID,best.name,best.px,best.py,best.w,best.h,best.radius=mapID,artID,name,px,py,w,h,radius
        best.sx,best.sy=HALF*w/radius,HALF*h/radius
        return best,"tile-snapshot"
    end
    function Chart:ClearMap(reason)
        self.generation=self.generation+1
        self.model=nil
        self.reason=reason
        self.visibleTiles=0
        for _,texture in ipairs(self.pool) do texture:Hide() end
        if self.player then self.player:Hide() end
        if self.note then self.note:SetText(reason) end
        if self.title then self.title:SetText("Chart snapshot") end
    end
    function Chart:RenderMap(m)
        -- Blizzard MapCanvasDetailLayer uses row-major texture indices:
        -- (row-1)*columns+column. Edge tiles retain their full native UV basis.
        -- Clip each tile analytically to both map extents and viewport.
        local count=0
        local minU,maxU=m.px-HALF/m.sx,m.px+HALF/m.sx
        local minV,maxV=m.py-HALF/m.sy,m.py+HALF/m.sy
        for row=1,m.rows do
            for col=1,m.cols do
                local u0,v0=(col-1)*m.tw/m.lw,(row-1)*m.th/m.lh
                local du,dv=m.tw/m.lw,m.th/m.lh
                local a,b=math.max(u0,minU,0),math.min(u0+du,maxU,1)
                local c,d=math.max(v0,minV,0),math.min(v0+dv,maxV,1)
                if b>a and d>c then
                    count=count+1
                    local tile=self.pool[count]
                    if not tile then tile=self.viewport:CreateTexture(nil,"BACKGROUND");self.pool[count]=tile end
                    tile:ClearAllPoints()
                    tile:SetPoint("TOPLEFT",self.viewport,"TOPLEFT",HALF+(a-m.px)*m.sx,-(HALF+(c-m.py)*m.sy))
                    tile:SetSize((b-a)*m.sx,(d-c)*m.sy)
                    local assigned=tile:SetTexture(m.ids[(row-1)*m.cols+col],nil,nil,"TRILINEAR")
                    if not ordinary(assigned) or assigned==false then return false end
                    local function uv(value) return math.max(0,math.min(1,value)) end
                    tile:SetTexCoord(uv((a-u0)/du),uv((b-u0)/du),uv((c-v0)/dv),uv((d-v0)/dv))
                    tile:SetVertexColor(0.94,0.86,0.69,1)
                    tile:Show()
                end
            end
        end
        self.visibleTiles=count
        if count==0 then return false end
        self.player:Show()
        return true
    end
    function Chart:RefreshXP()
        local xp=Logres:GetModule("QuestXP"):ReadChartSample()
        self.xp=xp
        if not self.level then return end
        self.level:SetText(xp.level and tostring(xp.level) or "?")
        if xp.earned then
            self.xpNote:SetText(string.format("XP %.1f%%",xp.earned*100))
        else self.xpNote:SetText("XP unavailable") end
        if xp.reserve then
            self.restNote:SetText(string.format("Rest %.1f%%",xp.reserve*100))
        else self.restNote:SetText("Rest unknown") end
        for i,tick in ipairs(self.xpTicks) do
            local at=(i-0.5)/#self.xpTicks
            if xp.earned and at<=xp.earned then tick:SetVertexColor(0.92,0.69,0.27,1)
            elseif xp.earned and xp.reserve and at<=math.min(1,xp.earned+xp.reserve) then tick:SetVertexColor(0.40,0.65,0.76,1)
            else tick:SetVertexColor(0.35,0.24,0.13,0.8) end
        end
    end
    -- P0536: revalidate at event boundaries; retain identical ordinary snapshots.
    -- A historical sample is diagnostics only and never reused as live geography.
    local function sameSample(a,b)
        if not a or not b then return false end
        for _,key in ipairs({"mapID","artID","layer","lw","lh","tw","th","rows","cols","px","py","w","h","radius","name"}) do
            if a[key]~=b[key] then return false end
        end
        if #a.ids~=#b.ids then return false end
        for i=1,#a.ids do if a.ids[i]~=b.ids[i] then return false end end
        return true
    end
    function Chart:Refresh(trigger)
        self.lastRefreshTrigger=trigger or "manual"
        self.refreshAttempts=(self.refreshAttempts or 0)+1
        if not permitted() then self:Hide();return false,"chart-unavailable" end
        self:RefreshXP()
        self.zoomNote:SetText(self.zoom.."/"..#RADII)
        self.minus:SetEnabled(self.zoom>1);self.plus:SetEnabled(self.zoom<#RADII)
        if self.moving or self.controlLost then
            local reason=self.controlLost and "Waiting for player control" or "Moving - refresh when stopped"
            if self.model or self.reason~=reason then self:ClearMap(reason) end
            return false,self.reason
        end
        local ok,m,reason=pcall(self.ReadMap,self)
        if not ok or not m then
            self.refreshFailures=(self.refreshFailures or 0)+1
            self.lastFailureTrigger=self.lastRefreshTrigger
            self.lastFailureReason=ok and reason or "map-read-failed"
            self:ClearMap(self.lastFailureReason);return false,self.reason
        end
        if self.lastRefreshTrigger~="manual" and sameSample(self.model,m) then
            self.refreshReused=(self.refreshReused or 0)+1
            return true,self.reason
        end
        self:ClearMap("Sampling map art")
        m.generation=self.generation
        local rendered,success=pcall(self.RenderMap,self,m)
        if not rendered or not success then
            self.refreshFailures=(self.refreshFailures or 0)+1
            self.lastFailureTrigger=self.lastRefreshTrigger;self.lastFailureReason="tile-render-failed"
            self:ClearMap(self.lastFailureReason);return false,self.reason
        end
        self.model=m;self.reason="tile-snapshot"
        self.refreshRenders=(self.refreshRenders or 0)+1
        self.lastGood={mapID=m.mapID,artID=m.artID,layer=m.layer,layerWidth=m.lw,layerHeight=m.lh,
            tileWidth=m.tw,tileHeight=m.th,mapWidth=m.w,mapHeight=m.h,radius=m.radius,
            playerX=m.px,playerY=m.py,visibleTiles=self.visibleTiles,generation=m.generation}
        self.title:SetText(m.name)
        self.note:SetText(string.format("Snapshot | %d yd half-width | %d tiles",m.radius,self.visibleTiles))
        return true,self.reason
    end
    function Chart:Zoom(delta)
        if not self.root or not self.root:IsShown() or not num(delta,-100,100) or delta==0 then return end
        self.zoom=math.max(1,math.min(#RADII,self.zoom+(delta>0 and 1 or -1)))
        self:Refresh("zoom")
    end
    function Chart:StopDrag()
        if self.dragging then
            self.root:StopMovingOrSizing()
            self.dragging=false
            self.dragStops=(self.dragStops or 0)+1
        end
    end
    function Chart:Hide()
        if self.root and self.root:IsShown() then self.root:Hide() end
    end
    function Chart:OnHidden()
        self:StopDrag()
        self:ClearMap("closed")
        self.xp=nil
        self.root:UnregisterAllEvents()
        if self.unsubscribe then self.unsubscribe();self.unsubscribe=nil end
    end
    function Chart:Build()
        if self.root then return true end
        if self.buildFailed then return false end
        local root=CreateFrame("Frame",nil,UIParent)
        root:Hide()
        root:SetSize(360,458)
        root:SetPoint("CENTER",UIParent,"CENTER",-210,60)
        root:SetFrameStrata("DIALOG")
        root:SetAlpha(0.75)
        root:SetMovable(true);root:SetClampedToScreen(true)
        local theme=Logres.Theme.activeQuest
        local surface=Logres.PanelSurface.Paint(root,{background={mode="nine-slice",corner=20,referenceWidth=512,referenceHeight=256,texture=theme.assets.panel,layer="BACKGROUND",sublevel=0},divider={texture=theme.assets.dividerPlain,layer="ARTWORK",sublevel=0,horizontalInset=32,height=2,x=0,y=-40}},360,458)
        if not surface then self.buildFailed=true;return false end
        self.root=root
        self.title=addLabel(root,"Chart prototype",theme.titleFont,"TOPLEFT",20,-13)
        self.title:SetWidth(215);self.title:SetJustifyH("LEFT");self.title:SetWordWrap(false)
        self.note=addLabel(root,"",theme.ambientFont,"BOTTOMLEFT",16,75)
        local view=CreateFrame("Frame",nil,root)
        view:SetSize(SIDE,SIDE);view:SetPoint("TOP",root,"TOP",0,-43)
        self.viewport=view
        local backing=view:CreateTexture(nil,"BACKGROUND",nil,-8)
        backing:SetAllPoints(view);backing:SetTexture("Interface\\Buttons\\WHITE8X8");backing:SetVertexColor(0.27,0.18,0.10,1)
        self.player=view:CreateTexture(nil,"OVERLAY")
        self.player:SetTexture(Logres.Theme.mediaRoot.."Compass\\compass_center.tga")
        self.player:SetSize(18,18);self.player:SetPoint("CENTER",view,"CENTER",0,0);self.player:Hide()
        local function drag(frame)
            frame:EnableMouse(true);frame:RegisterForDrag("LeftButton")
            frame:SetScript("OnDragStart",function()
                if permitted() and not self.dragging then
                    root:StartMoving();self.dragging=true;self.dragStarts=(self.dragStarts or 0)+1
                end
            end)
            frame:SetScript("OnDragStop",function() self:StopDrag() end)
            frame:SetScript("OnMouseUp",function(_,button) if button=="LeftButton" then self:StopDrag() end end)
        end
        drag(root);drag(view)
        view:EnableMouseWheel(true);view:SetScript("OnMouseWheel",function(_,d) self:Zoom(d) end)
        self.close=addControl(root,"X",26,"TOPRIGHT",root,"TOPRIGHT",-12,-8,function() self:Hide() end)
        self.minus=addControl(root,"-",25,"BOTTOM",root,"BOTTOM",-23,36,function() self:Zoom(-1) end)
        self.plus=addControl(root,"+",25,"BOTTOM",root,"BOTTOM",73,36,function() self:Zoom(1) end)
        self.zoomNote=addLabel(root,"3/6",theme.ambientFont,"BOTTOM",25,41)
        self.refresh=addControl(root,"Refresh",64,"BOTTOM",root,"BOTTOM",25,10,function() self:Refresh() end)
        self.native=addControl(root,"Native",62,"TOPRIGHT",root,"TOPRIGHT",-42,-8,function() self:Hide();if type(Logres_ToggleMinimap)=="function" then Logres_ToggleMinimap() end end)
        self.level=root:CreateFontString(nil,"OVERLAY",theme.titleFont)
        self.level:SetPoint("CENTER",root,"BOTTOMLEFT",43,43)
        self.level:SetTextColor(0.94,0.84,0.62,1);self.level:SetText("?")
        self.xpNote=addLabel(root,"XP unavailable",theme.ambientFont,"BOTTOMLEFT",72,45)
        self.restNote=addLabel(root,"Rest unknown",theme.ambientFont,"BOTTOMLEFT",72,32)
        self.xpTicks={}
        for i=1,72 do
            local angle=(i-0.5)*2*math.pi/72
            local t=root:CreateTexture(nil,"ARTWORK")
            t:SetTexture("Interface\\Buttons\\WHITE8X8");t:SetSize(2,5)
            t:SetPoint("CENTER",root,"BOTTOMLEFT",43+22*math.sin(angle),43+22*math.cos(angle))
            t:SetRotation(-angle);self.xpTicks[i]=t
        end
        addLabel(root,"Hearth unknown",theme.ambientFont,"BOTTOMRIGHT",-14,13)
        root:SetScript("OnHide",function() self:OnHidden() end)
        root:SetScript("OnEvent",function(_,event,unit)
            if event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_ENTERING_WORLD" then self:Hide()
            elseif event=="PLAYER_STARTED_MOVING" then
                self.moving=true;self.lastMapEvent=event;self:Refresh(event)
            elseif event=="PLAYER_STOPPED_MOVING" then
                self.moving=false;self.lastMapEvent=event;self:Refresh(event)
            elseif event=="PLAYER_CONTROL_LOST" then
                self.controlLost=true;self.lastMapEvent=event;self:Refresh(event)
            elseif event=="PLAYER_CONTROL_GAINED" then
                self.controlLost=false;self.lastMapEvent=event;self:Refresh(event)
            elseif event=="ZONE_CHANGED" or event=="ZONE_CHANGED_INDOORS" or event=="ZONE_CHANGED_NEW_AREA" or event=="NEW_WMO_CHUNK" or event=="PLAYER_MOUNT_DISPLAY_CHANGED" then
                self.lastMapEvent=event;self:Refresh(event)
            elseif event=="PLAYER_XP_UPDATE" or event=="PLAYER_LEVEL_UP" or event=="UPDATE_EXHAUSTION" then
                if permitted() then self:RefreshXP() else self:Hide() end
            elseif event=="ADDON_RESTRICTION_STATE_CHANGED" then
                self.lastMapEvent=event
                self:ClearMap("Restriction changed")
                self:Refresh(event)
            end
        end)
        return true
    end
    function Chart:Toggle()
        if self.root and self.root:IsShown() then self:Hide();return true,"closed" end
        if not permitted() then return false,"chart-unavailable" end
        local ok,built=pcall(self.Build,self)
        if not ok or not built then self.buildFailed=true;self:Hide();return false,"chart-shell-unavailable" end
        Preview:Hide()
        self.eventCount=0
        for _,event in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_ENTERING_WORLD","PLAYER_STARTED_MOVING","PLAYER_STOPPED_MOVING","ZONE_CHANGED","ZONE_CHANGED_INDOORS","ZONE_CHANGED_NEW_AREA","NEW_WMO_CHUNK","PLAYER_MOUNT_DISPLAY_CHANGED","PLAYER_CONTROL_LOST","PLAYER_CONTROL_GAINED","PLAYER_XP_UPDATE","PLAYER_LEVEL_UP","UPDATE_EXHAUSTION","ADDON_RESTRICTION_STATE_CHANGED"}) do
            local ok,result=pcall(self.root.RegisterEvent,self.root,event)
            local registered=ok and ordinary(result) and result~=false
            if registered then self.eventCount=self.eventCount+1 end
            if not registered and (event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_ENTERING_WORLD") then
                self.root:UnregisterAllEvents();return false,"chart-lifecycle-unavailable"
            end
        end
        self.unsubscribe=Logres:SubscribePreferences(function(p) if not p.immersionEnabled then self:Hide() end end)
        self.moving=false;self.controlLost=false;self.root:Show();self:Refresh("open")
        return self.root:IsShown(),self.reason
    end
    -- Explicit evidence only. Never infer absence or guess the campfire ID.
    -- Captures bounded ordinary helpful-aura identities for positive identification.
    function Chart:ProbeHearth(emit)
        self.auraEvidence={};self.auraTiming={};self.auraReason="identity-unverified"
        local now=checked(GetTime)
        self.auraSampleTime=num(now,0,1000000000) and now or nil
        if not C_Secrets or not C_UnitAuras then self.auraReason="aura-api-unavailable";emit(self.auraReason);return end
        for i=1,40 do
            local secret=checked(C_Secrets.ShouldUnitAuraIndexBeSecret,"player",i,"HELPFUL")
            if secret~=false then self.auraReason="partial-restricted";break end
            local ok,aura=pcall(C_UnitAuras.GetAuraDataByIndex,"player",i,"HELPFUL")
            if not ok or not ordinary(aura) then self.auraReason="partial-unavailable";break end
            if aura==nil then break end
            if type(aura)~="table" then self.auraReason="partial-invalid";break end
            local id,name=aura.spellId,aura.name
            if num(id,1,1000000000,true) and ordinary(name) and type(name)=="string" and #name<=55 and name:match("^[%w _%-]+$") then
                local line=id.." "..name
                if #line<=72 then
                    local index=#self.auraEvidence+1
                    self.auraEvidence[index]=line
                    local duration,expires=aura.duration,aura.expirationTime
                    self.auraTiming[index]={duration=num(duration,0,1000000000) and duration or nil,
                        expires=num(expires,0,1000000000) and expires or nil}
                    emit(line)
                end
            else self.auraReason="partial-identity" end
            if i==40 then self.auraReason="bounded-scan" end
        end
        emit("Logres chart hearth: "..self.auraReason.." (no buff identity assumed)")
    end
    function Chart:GetDebugStatus()
        local m,x=self.model,self.xp
        local d={shown=self.root~=nil and self.root:IsShown(),reason=self.reason or "not-attempted",generation=self.generation,
            zoom=self.zoom,visibleTiles=self.visibleTiles or 0,poolSize=#self.pool,eventCount=self.eventCount or 0,
            dragStarts=self.dragStarts or 0,dragStops=self.dragStops or 0,hearthReason=self.auraReason or "not-probed",
            mapID=m and m.mapID,artID=m and m.artID,layer=m and m.layer,layerWidth=m and m.lw,layerHeight=m and m.lh,
            tileWidth=m and m.tw,tileHeight=m and m.th,mapWidth=m and m.w,mapHeight=m and m.h,playerX=m and m.px,playerY=m and m.py,radius=m and m.radius,
            xpReason=x and x.reason,restReason=x and x.restReason,earned=x and x.earned,reserve=x and x.reserve,level=x and x.level}
        d.lastMapEvent=self.lastMapEvent or "none"
        d.lastRefreshTrigger=self.lastRefreshTrigger or "none"
        d.lastFailureTrigger=self.lastFailureTrigger or "none"
        d.lastFailureReason=self.lastFailureReason or "none"
        d.refreshAttempts=self.refreshAttempts or 0
        d.refreshReused=self.refreshReused or 0
        d.refreshRenders=self.refreshRenders or 0
        d.refreshFailures=self.refreshFailures or 0
        d.moving=self.moving
        d.controlLost=self.controlLost or false
        for key,value in pairs(self.lastGood or {}) do d["lastGood_"..key]=value end
        d.hearthSampleTime=self.auraSampleTime
        for i,line in ipairs(self.auraEvidence or {}) do
            d["hearthAura"..i]=line
            local timing=self.auraTiming[i]
            if timing then d["hearthDuration"..i]=timing.duration;d["hearthExpires"..i]=timing.expires end
        end
        return d
    end
end

-- P0544: independent native-minimap quest presentation trial. Own only our
-- frames, use ordinary geographic data, never read/alter foreign pin state.
-- P0548: merge geographic Gaussian densities before applying the approved
-- gold/bronze palette. A bounded interpolated atlas mesh has no per-giver rims.
do
    -- P0587: default ON once per UI load; explicit OFF survives map close/reopen.
    local Overlay={indoorTrialWanted=true}
    Logres.LiveMinimapQuests=Overlay
    local REGION_CAP, PIN_CAP, PIN_SIZE, MARGIN = 128,32,16,64
    -- P0556: narrower DISPLAY kernel. The P0543 analytic source and
    -- conservative source footprint remain unchanged.
    local REGION_SIGMA = 28
    local FIELD_OPACITY = 0.65
    local REGION_CUTOFF = 3*REGION_SIGMA
    local FIELD_GRID, ATLAS_SIZE = 64,1024
    -- P0549: retain the 64-cell visible resolution; sample four extra
    -- cells per side and explicitly crop to the native square on each move.
    local FIELD_PAD, MOTION_INTERVAL = 4,1/30
    local FIELD_MESH = FIELD_GRID+2*FIELD_PAD
    local FIELD_CAP = (FIELD_GRID+2)^2
    -- P0545: native terrain is in MEDIUM. Use an independent UIParent
    -- child, anchored to the terrain, above that strata. No native setters.
    local OVERLAY_STRATA, FIELD_LEVEL, REGION_LEVEL, MARKER_LEVEL = "HIGH",20,21,22
    local function number(v,lo,hi)
        return ordinary(v) and type(v)=="number" and v==v and v>=lo and v<=hi
    end
    local function read(fn,...)
        if type(fn)~="function" then return nil end
        local ok,v=pcall(fn,...)
        if ok and ordinary(v) then return v end
    end
    local function ordinaryFalse(fn)
        if type(fn)~="function" then return false end
        local ok,value=pcall(fn)
        return ok and ordinary(value) and (value==false or value==nil)
    end
    local function unlocked() return ordinaryFalse(InCombatLockdown) end
    local function modifierFree() return ordinaryFalse(IsModifierKeyDown) end
    local function hideTooltip(button)
        button.hoverQuestID=nil
        if GameTooltip and read(GameTooltip.IsOwned,GameTooltip,button)==true then GameTooltip:Hide() end
    end
    local function nextChoice(choices,focused)
        for i,choice in ipairs(choices) do
            if choice.questID==focused then return choices[i%#choices+1] end
        end
        return choices[1]
    end
    -- Keep the existing geographic source/aggregation and analytic model.
    -- Here only the visual transfer changes: sum S first, color once.
    local Regions={}
    Logres.MinimapQuestRegions=Regions
    function Regions:Validate(model)
        if not ordinary(model) or type(model)~="table" or not ordinary(model.cells)
            or type(model.cells)~="table" or #model.cells>REGION_CAP then return false end
        for _,cell in ipairs(model.cells) do
            if not ordinary(cell) or type(cell)~="table" or not number(cell.x,-1e9,1e9)
                or not number(cell.y,-1e9,1e9) or not number(cell.weight,0,1.5) then return false end
        end
        return true
    end
    function Regions:Plan(model,view)
        local plans,cropped={},0
        if not self:Validate(model) or view.shape~="SQUARE" then return plans,cropped end
        local hw,hh=view.width/2,view.height/2
        local rx,ry=hw*REGION_CUTOFF/view.radius,hh*REGION_CUTOFF/view.radius
        if not number(rx,0.001,1e7) or not number(ry,0.001,1e7) then return plans,cropped end
        for i,cell in ipairs(model.cells) do
            local point={mapID=view.mapID,instanceID=view.instanceID,floorKey=view.floorKey,
                generation=view.generation,x=cell.x,y=cell.y}
            local pos=Logres.MinimapProjection:Project(view,point)
            if pos and cell.weight>0 then
                local dx,dy=math.max(0,math.abs(pos.x)-hw)/rx,math.max(0,math.abs(pos.y)-hh)/ry
                if dx*dx+dy*dy<1 then
                    local x0,x1=pos.x-rx,pos.x+rx
                    local y0,y1=pos.y-ry,pos.y+ry
                    local l,r=math.max(-hw,x0),math.min(hw,x1)
                    local bot,top=math.max(-hh,y0),math.min(hh,y1)
                    if r>l and top>bot then
                        if l>x0 or r<x1 or bot>y0 or top<y1 then cropped=cropped+1 end
                        plans[#plans+1]={x=l,y=top,width=r-l,height=top-bot,
                            u0=(l-x0)/(2*rx),u1=(r-x0)/(2*rx),v0=(y1-top)/(2*ry),v1=(y1-bot)/(2*ry),
                            cx=pos.x,cy=pos.y,rx=rx,ry=ry,weight=cell.weight,cellIndex=i}
                    end
                end
            end
        end
        return plans,cropped
    end
    -- Sample only the clipped support. The Gaussian is separable; each axis
    -- needs at most GRID+1 exponentials per source, not one per sample pair.
    -- Sample corners are shared by neighboring tiles, so the bronze band
    -- follows the combined field contour rather than individual pin edges.
    function Regions:Field(plans,view)
        local n=view.grid or FIELD_GRID
        local stride=n+1
        local hw,hh=view.width/2,view.height/2
        local sx,sy=view.width/n,view.height/n
        local sums={}
        for _,p in ipairs(plans) do
            local xl=math.max(0,math.ceil((p.x+hw)/sx-1e-9))
            local xr=math.min(n,math.floor((p.x+p.width+hw)/sx+1e-9))
            local yt=math.max(0,math.ceil((hh-p.y)/sy-1e-9))
            local yb=math.min(n,math.floor((hh-p.y+p.height)/sy+1e-9))
            local xs,xd={},{}
            for j=xl,xr do
                local dx=(-hw+j*sx-p.cx)/p.rx
                xd[j]=dx*dx;xs[j]=math.exp(-4.5*xd[j])*p.weight
            end
            for i=yt,yb do
                local dy=(hh-i*sy-p.cy)/p.ry
                local d2=dy*dy
                local ey=math.exp(-4.5*d2)
                local row=i*stride
                for j=xl,xr do
                    if xd[j]+d2<=1 then
                        local k=row+j
                        sums[k]=(sums[k] or 0)+xs[j]*ey
                    end
                end
            end
        end
        local peak=0
        for k,value in pairs(sums) do
            peak=math.max(peak,value)
            -- Fixed concave response; no viewport peak normalization or
            -- brightness pumping as a region enters/leaves the chart.
            sums[k]=math.floor(15*(1-math.exp(-math.max(0,value-.10)))+0.5)
        end
        local tiles={}
        for i=0,n-1 do
            local j=0
            while j<n do
                local k=i*stride+j
                local a,b,c,d=sums[k] or 0,sums[k+1] or 0,sums[k+stride] or 0,sums[k+stride+1] or 0
                local span=1
                -- Palette index 0 is transparent. Equal neighboring RGBA
                -- corners can share a single texture over a horizontal run.
                if a>0 and a==b and b==c and c==d then
                    while j+span<n and sums[k+span+1]==a and sums[k+stride+span+1]==a do span=span+1 end
                end
                if math.max(a,b,c,d)>0 then
                    local code=a+16*b+256*c+4096*d
                    tiles[i*n+j+1]={code=code,span=span}
                end
                j=j+span
            end
        end
        return tiles,peak
    end
    function Regions:UV(code)
        local x,y=(code%256)*4,math.floor(code/256)*4
        return (x+1.5)/ATLAS_SIZE,(x+2.5)/ATLAS_SIZE,(y+1.5)/ATLAS_SIZE,(y+2.5)/ATLAS_SIZE
    end
    -- A stable geographic lattice at the current zoom and orientation.
    -- Snapping the mesh origin, not the rendered position, makes shared
    -- samples identical across successive padded windows. No position lag.
    function Regions:MeshView(view)
        local step=2*view.radius/FIELD_GRID
        local c,s=1,0
        if view.rotating then c,s=math.cos(view.facing),math.sin(view.facing) end
        local east,south=view.x*c-view.y*s,view.x*s+view.y*c
        east=math.floor(east/step+0.5)*step
        south=math.floor(south/step+0.5)*step
        local mesh={}
        for k,v in pairs(view) do mesh[k]=v end
        local factor=FIELD_MESH/FIELD_GRID
        mesh.x,mesh.y=east*c+south*s,-east*s+south*c
        mesh.width,mesh.height,mesh.radius=view.width*factor,view.height*factor,view.radius*factor
        mesh.grid=FIELD_MESH
        return mesh
    end
    function Regions:MeshOffset(mesh,view)
        if not mesh or mesh.generation~=view.generation or mesh.mapID~=view.mapID
            or mesh.instanceID~=view.instanceID or mesh.floorKey~=view.floorKey
            or mesh.rotating~=view.rotating or (view.rotating and mesh.facing~=view.facing)
            or mesh.radius~=view.radius*(FIELD_MESH/FIELD_GRID)
            or mesh.width~=view.width*(FIELD_MESH/FIELD_GRID) or mesh.height~=view.height*(FIELD_MESH/FIELD_GRID) then return end
        local p=Logres.MinimapProjection:Project(view,mesh)
        if p and math.abs(p.x)<=view.width*FIELD_PAD/FIELD_GRID
            and math.abs(p.y)<=view.height*FIELD_PAD/FIELD_GRID then return p end
    end
    -- P0567: grade the same quantized field on a fixed geographic lattice.
    -- Connect only adjacent samples at the admitted region's boundary. No
    -- hull across disjoint clusters, no interior lattice, no overlapping art.
    local DIAMOND_THRESHOLD, DIAMOND_STEP, PERIMETER_CAP = 0.15,2,2592
    local function diamondDensity(code)
        return (code%16+math.floor(code/16)%16+math.floor(code/256)%16+math.floor(code/4096)%16)/60
    end
    function Regions:DiamondStyle(code)
        local q=diamondDensity(code)
        return .20+.80*q,.56+.44*q,.35+.51*q,.17+.35*q,.36+.27*q
    end
    function Regions:Diamonds(mesh)
        local v=mesh.view
        local n=v.grid
        local sx,sy=v.width/n,v.height/n
        local step=2*v.radius/n
        local c,s=1,0
        if v.rotating then c,s=math.cos(v.facing),math.sin(v.facing) end
        local x0=math.floor((v.x*c-v.y*s)/step+0.5)-n/2
        local y0=math.floor((v.x*s+v.y*c)/step+0.5)-n/2
        local nodes,marks,edges,seen={},{},{},{}
        for i,tile in pairs(mesh.tiles) do
            local col,row=(i-1)%n,math.floor((i-1)/n)
            if diamondDensity(tile.code)>=DIAMOND_THRESHOLD and (y0+row)%DIAMOND_STEP==0 then
                for k=0,tile.span-1 do
                    local gx=x0+col+k
                    if gx%DIAMOND_STEP==0 then
                        local id=row*n+col+k+1
                        nodes[id]={code=tile.code,x=-v.width/2+(col+k+0.5)*sx,
                            y=v.height/2-(row+0.5)*sy}
                    end
                end
            end
        end
        local function link(a,b)
            if a>b then a,b=b,a end
            local key=a*n*n+b
            if seen[key] then return end
            assert(#edges<PERIMETER_CAP)
            seen[key]=true
            local p,q=nodes[a],nodes[b]
            edges[#edges+1]={a=a,b=b,x1=p.x,y1=p.y,x2=q.x,y2=q.y}
        end
        -- Visit complete 2x2 lattice squares. A 3-of-4 square joins the
        -- neighbors of its missing corner; adjacent 2-of-4 joins the pair.
        -- Diagonal-only pairs never bridge a saddle/disconnected islands.
        -- Full squares have no outline. Ignore mesh-edge partial squares.
        for row=0,n-1-DIAMOND_STEP do
            if (y0+row)%DIAMOND_STEP==0 then
                for col=0,n-1-DIAMOND_STEP do
                    if (x0+col)%DIAMOND_STEP==0 then
                        local a=row*n+col+1
                        local ids={a,a+DIAMOND_STEP,a+DIAMOND_STEP*n+DIAMOND_STEP,a+DIAMOND_STEP*n}
                        local count,missing=0,nil
                        for j,id in ipairs(ids) do if nodes[id] then count=count+1 else missing=j end end
                        if count==3 then link(ids[(missing+2)%4+1],ids[missing%4+1])
                        elseif count==2 then
                            for j=1,4 do local k=j%4+1;if nodes[ids[j]] and nodes[ids[k]] then link(ids[j],ids[k]) end end
                        end
                    end
                end
            end
        end
        for id,p in pairs(nodes) do
            -- P0568: fill every admitted lattice node. Size, not missing
            -- samples, conveys density. The contour uses the same nodes;
            -- rectangles remain strictly narrower than the two-cell pitch.
            local scale=self:DiamondStyle(p.code)
            local w=math.min(8.5,sx*1.60)*scale
            local hgt=math.min(10.5,sy*1.70)*scale
            marks[id]={code=p.code,left=p.x-w/2,right=p.x+w/2,
                top=p.y+hgt/2,bottom=p.y-hgt/2,u0=0,u1=1,v0=0,v1=1}
        end
        return marks,edges
    end
    -- Liang-Barsky segment clipping in translated mesh coordinates.
    function Regions:ClipPerimeter(edge,l,r,b,t)
        local x,y,dx,dy=edge.x1,edge.y1,edge.x2-edge.x1,edge.y2-edge.y1
        local u,v=0,1
        local function clip(p,q)
            if p==0 then return q>=0 end
            local a=q/p
            if p<0 then if a>v then return false end;u=math.max(u,a)
            else if a<u then return false end;v=math.min(v,a) end
            return true
        end
        if clip(-dx,x-l) and clip(dx,r-x) and clip(-dy,y-b) and clip(dy,t-y) and v>u then
            return x+u*dx,y+u*dy,x+v*dx,y+v*dy
        end
    end
    function Regions:PrepareMesh(model,view)
        local mesh=self:MeshView(view)
        local plans=self:Plan(model,mesh)
        local tiles,peak=self:Field(plans,mesh)
        local n=mesh.grid
        local sx,sy=mesh.width/n,mesh.height/n
        for i,tile in pairs(tiles) do
            local j,row=(i-1)%n,math.floor((i-1)/n)
            tile.left,tile.top=-mesh.width/2+j*sx,mesh.height/2-row*sy
            tile.right,tile.bottom=tile.left+sx*tile.span,tile.top-sy
            tile.u0,tile.u1,tile.v0,tile.v1=self:UV(tile.code)
        end
        return {view=mesh,tiles=tiles,peak=peak}
    end
    -- Crop in translated mesh coordinates, including UV fractions. Interior
    -- spans keep their original texture rectangle and UVs while the parent
    -- moves. No native clipping capability or mask manipulation is assumed.
    function Regions:ClipTile(tile,l,r,b,t)
        local left,right=math.max(l,tile.left),math.min(r,tile.right)
        local bottom,top=math.max(b,tile.bottom),math.min(t,tile.top)
        if right<=left or top<=bottom then return end
        if left==tile.left and right==tile.right and bottom==tile.bottom and top==tile.top then return tile end
        local w,h=tile.right-tile.left,tile.top-tile.bottom
        local du,dv=tile.u1-tile.u0,tile.v1-tile.v0
        return {code=tile.code,left=left,right=right,bottom=bottom,top=top,
            u0=tile.u0+du*(left-tile.left)/w,u1=tile.u0+du*(right-tile.left)/w,
            v0=tile.v0+dv*(tile.top-top)/h,v1=tile.v0+dv*(tile.top-bottom)/h}
    end
    -- P0571: separate, world-phased x-hatching over the same historical
    -- spawn neighborhoods. One mark per lattice node, never additive overlap.
    local Territory={}
    Logres.MinimapObjectiveTerritory=Territory
    local TERRITORY_RADIUS, HATCH_SPACING, HATCH_CAP = 24,10,384
    local HATCH_RADIUS=3.2
    local function hatchMarks(points,origin,hw,hh,rx,ry,spacing)
        local ox,oy=origin.x%spacing,origin.y%spacing
        local marks,count={},0
        for _,p in ipairs(points) do
            local i0=math.ceil((math.max(-hw,p.x-rx)-ox)/spacing)
            local i1=math.floor((math.min(hw,p.x+rx)-ox)/spacing)
            local j0=math.ceil((math.max(-hh,p.y-ry)-oy)/spacing)
            local j1=math.floor((math.min(hh,p.y+ry)-oy)/spacing)
            for j=j0,j1 do
                local y=oy+j*spacing
                local dy=(y-p.y)/ry
                for i=i0,i1 do
                    local x=ox+i*spacing
                    local dx=(x-p.x)/rx
                    local d2=dx*dx+dy*dy
                    if d2<1 then
                        local q=1-math.sqrt(d2)
                        -- Entire glyph fits in one admitted ellipse and chart.
                        -- Distance-based grading is not a spawn probability.
                        local radius=math.min(HATCH_RADIUS,1.25+2*q+(p.focus and .35 or 0),
                            q*math.min(rx,ry)/math.sqrt(2),hw-math.abs(x),hh-math.abs(y))
                        if radius>=1 then
                            local key=i..":"..j
                            local prev=marks[key]
                            if not prev then
                                if count>=HATCH_CAP/2 then return nil end
                                count=count+1
                            end
                            -- All admitted quest contributors survive the visual winner.
                            local quests=prev and prev.quests or {}
                            quests[p.questID]=true
                            if not prev or (p.focus and not prev.focus) or (p.focus==prev.focus and radius>prev.radius) then
                                marks[key]={x=x,y=y,radius=radius,focus=p.focus,i=i,j=j,quests=quests}
                            end
                        end
                    end
                end
            end
        end
        local ordered={}
        for _,mark in pairs(marks) do ordered[#ordered+1]=mark end
        table.sort(ordered,function(a,b) return a.j<b.j or (a.j==b.j and a.i<b.i) end)
        return ordered
    end
    function Territory:Plan(regions,view,focused)
        local strokes,points={},{}
        local stats={projected=0,rejected=0,offscreen=0,visible=0}
        if view.shape~="SQUARE" or #regions>16 then return strokes,"invalid-territory-context",stats end
        local hw,hh=view.width/2-1,view.height/2-1
        local rx,ry=view.width*TERRITORY_RADIUS/(2*view.radius),view.height*TERRITORY_RADIUS/(2*view.radius)
        if hw<=0 or hh<=0 or rx<=0 or ry<=0 then return strokes,"invalid-territory-geometry",stats end
        for _,region in ipairs(regions) do
            for _,point in ipairs(region.points) do
                if #points>=128 then return {},"point-cap",stats end
                local pos=Logres.MinimapProjection:Project(view,{mapID=view.mapID,instanceID=view.instanceID,
                    floorKey=view.floorKey,generation=view.generation,x=point.x*view.mapWidth,y=point.y*view.mapHeight})
                if not pos then stats.rejected=stats.rejected+1
                else
                    stats.projected=stats.projected+1
                    if math.abs(pos.x)<=hw+rx and math.abs(pos.y)<=hh+ry then
                        stats.visible=stats.visible+1
                        points[#points+1]={x=pos.x,y=pos.y,focus=region.questID==focused,questID=region.questID}
                    else stats.offscreen=stats.offscreen+1 end
                end
            end
        end
        if #points==0 then return strokes,stats.rejected>0 and "projection-rejected" or stats.offscreen>0 and "offscreen-territory" or "no-admitted-territory",stats end
        local origin=Logres.MinimapProjection:Project(view,{mapID=view.mapID,instanceID=view.instanceID,
            floorKey=view.floorKey,generation=view.generation,x=0,y=0})
        if not origin then return strokes,"projection-rejected",stats end
        -- Coarsen the entire lattice only when the original physical line
        -- budget would be exceeded; never truncate the map in scan order.
        local spacing=math.max(HATCH_SPACING,view.width/32,view.height/32)
        local marks
        for _=1,4 do
            marks=hatchMarks(points,origin,hw,hh,rx,ry,spacing)
            if marks then break end
            spacing=spacing*1.5
        end
        if not marks then return {},"stroke-cap",stats end
        for _,mark in ipairs(marks) do
            local x,y,r=mark.x,mark.y,mark.radius
            for _,d in ipairs({1,-1}) do
                strokes[#strokes+1]={x1=x-r,y1=y-d*r,x2=x+r,y2=y+d*r,focus=mark.focus}
            end
        end
        return strokes,#strokes>0 and "historical-hatch" or "hatch-no-intersection",stats,marks
    end
    -- P0601: bounded, motion-only hit areas exactly at rendered X glyphs.
    -- Quest-level progress is not attributed to an individual spawn point.
    local function hatchTooltip(frame) return frame.hatchTitle,frame.hatchLines end
    local function hatchDescription(mark,byID)
        local ids={}
        for id in pairs(mark.quests) do ids[#ids+1]=id end
        table.sort(ids)
        local lines={}
        local function title(id)
            local row=byID[id]
            return row and row.name or ("Quest "..id)
        end
        if #ids==1 then
            local row=byID[ids[1]]
            if row and row.objectives and #row.objectives>0 then
                lines[#lines+1]="Unfinished objectives:"
                for _,text in ipairs(row.objectives) do lines[#lines+1]=text end
            end
            return title(ids[1]),lines
        end
        for _,id in ipairs(ids) do lines[#lines+1]=title(id) end
        return "Quest objectives",lines
    end
    function Overlay:ClearTerritoryHover()
        for _,frame in ipairs(self.territoryHoverFrames or {}) do
            frame.hatchTitle,frame.hatchLines,frame.hatchSignature=nil,nil,nil
            frame.hatchX,frame.hatchY,frame.hatchW,frame.hatchH=nil,nil,nil,nil
            hideChartMarkerTooltip(frame);frame:Hide()
        end
        self.territoryHoverCount=0
        if Logres.ControllerChartFocus then Logres.ControllerChartFocus:ValidateSelection() end
    end
    function Overlay:BuildTerritoryHover()
        self.territoryHoverFrames={}
        -- Build occurs in the existing out-of-combat overlay setup only.
        self.territoryHoverReady=self.territoryReady and pcall(function()
            for i=1,HATCH_CAP/2 do
                local frame=CreateFrame("Frame",nil,self.root)
                self.territoryHoverFrames[i]=frame
                frame:Hide();frame:EnableMouse(false);frame:EnableMouseWheel(false)
                frame:SetFrameStrata(OVERLAY_STRATA);frame:SetFrameLevel(MARKER_LEVEL-1)
                if type(frame.SetFixedFrameLevel)=="function" then frame:SetFixedFrameLevel(true) end
                assert(prepareChartMarkerHover(frame,hatchTooltip))
            end
        end)
        if not self.territoryHoverReady then self:ClearTerritoryHover() end
    end
    function Overlay:DrawTerritoryHover(marks,regions,view)
        if not self.territoryHoverReady then return end
        local ok=pcall(function()
            local byID={}
            for _,region in ipairs(regions) do byID[region.questID]=region end
            for i,mark in ipairs(marks) do
                local frame=self.territoryHoverFrames[i]
                local title,lines=hatchDescription(mark,byID)
                local signature=title.."\n"..table.concat(lines,"\n")
                if frame.hatchSignature~=signature then
                    hideChartMarkerTooltip(frame)
                    frame.hatchTitle,frame.hatchLines,frame.hatchSignature=title,lines,signature
                end
                -- At most one unit of padding, never overlap the neighboring
                -- lattice hit area or extend outside the chart.
                local w=2*math.min(mark.radius+1,view.width/2-math.abs(mark.x))
                local h=2*math.min(mark.radius+1,view.height/2-math.abs(mark.y))
                if frame.hatchX~=mark.x or frame.hatchY~=mark.y or frame.hatchW~=w or frame.hatchH~=h then
                    frame:SetSize(w,h);frame:ClearAllPoints();frame:SetPoint("CENTER",self.root,"CENTER",mark.x,mark.y)
                    frame.hatchX,frame.hatchY,frame.hatchW,frame.hatchH=mark.x,mark.y,w,h
                    frame:Show()
                end
            end
            for i=#marks+1,#self.territoryHoverFrames do
                local frame=self.territoryHoverFrames[i]
                if frame.hatchSignature then
                    hideChartMarkerTooltip(frame);frame:Hide()
                    frame.hatchTitle,frame.hatchLines,frame.hatchSignature=nil,nil,nil
                    frame.hatchX,frame.hatchY,frame.hatchW,frame.hatchH=nil,nil,nil,nil
                end
            end
            self.territoryHoverCount=#marks
        end)
        if not ok then self.territoryHoverReady=false;self:ClearTerritoryHover() end
    end
    function Overlay:ClearTerritory()
        self:ClearTerritoryHover()
        for _,line in ipairs(self.territoryLines or {}) do line:Hide() end
        self.territoryStrokes=0;self.territoryProjection=nil
    end
    function Overlay:DrawTerritory(regions,view,focused)
        local strokes,reason,stats,marks=Territory:Plan(regions,view,focused)
        self.territoryProjection=stats
        self.territoryRenderReason=reason or (#strokes>0 and "historical-hatch" or "no-visible-territory")
        for i,s in ipairs(strokes) do
            local line=self.territoryLines[i]
            if not line then
                line=self.territoryRoot:CreateLine(nil,"ARTWORK")
                self.territoryLines[i]=line;line:Hide()
                if type(line.EnableMouse)=="function" then line:EnableMouse(false) end
                if type(line.EnableMouseWheel)=="function" then line:EnableMouseWheel(false) end
                line:SetHitRectThickness(0)
            end
            line:SetThickness(s.focus and 1.4 or 1)
            line:SetColorTexture(0.86,0.73,0.48,s.focus and 0.72 or 0.42)
            line:SetStartPoint("CENTER",self.root,s.x1,s.y1)
            line:SetEndPoint("CENTER",self.root,s.x2,s.y2)
            line:Show()
        end
        for i=#strokes+1,#self.territoryLines do self.territoryLines[i]:Hide() end
        self.territoryStrokes=#strokes
        self:DrawTerritoryHover(marks or {},regions,view)
    end
    function Overlay:GroupMarkers(rows,view)
        local groups={}
        for _,row in ipairs(rows) do
            local p=Logres.MinimapProjection:Project(view,{mapID=view.mapID,instanceID=view.instanceID,
                floorKey=view.floorKey,generation=view.generation,x=row.x*view.mapWidth,y=row.y*view.mapHeight})
            if p and p.inside and math.abs(p.x)<=view.width/2-PIN_SIZE/2
                and math.abs(p.y)<=view.height/2-PIN_SIZE/2 then
                local group
                for _,candidate in ipairs(groups) do
                    if math.abs(candidate.x-p.x)<PIN_SIZE and math.abs(candidate.y-p.y)<PIN_SIZE then
                        group=candidate;break
                    end
                end
                if not group and #groups<PIN_CAP then
                    group={x=p.x,y=p.y,choices={}};groups[#groups+1]=group
                end
                if group then
                    local duplicate=false
                    for _,choice in ipairs(group.choices) do
                        if choice.questID==row.questID then
                            duplicate=true
                            if row.readyForTurnIn~=true then group.turnInVeto=true end
                            break
                        end
                    end
                    if not duplicate then group.choices[#group.choices+1]=row end
                end
            end
        end
        for _,group in ipairs(groups) do table.sort(group.choices,function(a,b)return a.questID<b.questID end) end
        return groups
    end
    -- P0554: display-only turn-in coexistence. Reserve every original anchor
    -- (including eventual fallback buttons), then reserve displaced buttons.
    local TURN_IN_OFFSET = 24
    local DIAGONAL = 1/math.sqrt(2)
    local DIRECTIONS={{1,0},{-1,0},{0,1},{0,-1},{DIAGONAL,DIAGONAL},
        {-DIAGONAL,DIAGONAL},{DIAGONAL,-DIAGONAL},{-DIAGONAL,-DIAGONAL}}
    function Overlay:PlaceTurnIns(groups,view)
        local previous=self.turnInDirections or {}
        local directions,placed={},{}
        local function clear(x,y,other)
            return math.abs(x-other.x)>=PIN_SIZE+2 or math.abs(y-other.y)>=PIN_SIZE+2
        end
        for _,g in ipairs(groups) do
            local ready=#g.choices>0 and not g.turnInVeto
            local ids={}
            for _,row in ipairs(g.choices) do
                if row.readyForTurnIn~=true then ready=false end
                ids[#ids+1]=row.questID
            end
            if ready then
                local anchor=g.choices[1]
                local key=table.concat(ids,",")..":"..anchor.x..":"..anchor.y
                local function try(index)
                    local d=DIRECTIONS[index]
                    local x,y=g.x+d[1]*TURN_IN_OFFSET,g.y+d[2]*TURN_IN_OFFSET
                    if math.abs(x)>view.width/2-PIN_SIZE/2 or math.abs(y)>view.height/2-PIN_SIZE/2 then return false end
                    for _,other in ipairs(groups) do
                        if other~=g and not clear(x,y,other) then return false end
                    end
                    for _,other in ipairs(placed) do if not clear(x,y,other) then return false end end
                    g.displayX,g.displayY=x,y
                    g.direction=index
                    directions[key]=index
                    placed[#placed+1]={x=x,y=y}
                    return true
                end
                local kept=previous[key] and try(previous[key])
                if not kept then for i=1,#DIRECTIONS do if try(i) then break end end end
            end
        end
        self.turnInDirections=directions
    end
    function Overlay:DrawTurnInConnector(button,g)
        local line=button.turnInLine
        if not line then return false end
        line:Hide()
        if not g.direction then return false end
        local d=DIRECTIONS[g.direction]
        local finish=TURN_IN_OFFSET-(PIN_SIZE/2+1)/math.max(math.abs(d[1]),math.abs(d[2]))
        local ok=pcall(function()
            line:SetStartPoint("CENTER",self.root,g.x+d[1]*7,g.y+d[2]*7)
            line:SetEndPoint("CENTER",self.root,g.x+d[1]*finish,g.y+d[2]*finish)
            line:Show()
        end)
        if not ok then line:Hide();self.connectorReady=false;return false end
        return true
    end
    function Overlay:Clear(reason)
        if self.waypointShell then self.waypointShell:CancelWaypointInput() end
        if reason=="shell-hidden" and self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(nil) end
        self.reason=reason or "withdrawn"
        self.regions,self.markers,self.overlapGroups,self.peakDensity,self.croppedRegions,self.tiles=0,0,0,0,0,0
        self.lastDraw=nil;self.fieldMesh=nil;self.fieldOffsetX=nil;self.fieldOffsetY=nil;self.lastClickable=false
        self.turnInDirections=nil;self.offsetMarkers=0;self.detailReservations=nil
        self:ClearDetails(reason);self:ClearTerritory();self:ClearPerimeter()
        if not self.presented then return end
        self.presented=false
        if self.root then self.root:Hide() end
        for _,art in ipairs(self.field or {}) do art:Hide();art.fieldCode=nil end
        self.fieldActive={};self.fieldFree={}
        for _,art in ipairs(self.field or {}) do self.fieldFree[#self.fieldFree+1]=art end
        for _,button in ipairs(self.buttons or {}) do
            if button.turnInLine then button.turnInLine:Hide() end
            if button.focusHalo then button.focusHalo:Hide() end
            button.choices=nil;button:EnableMouse(false);button:Hide();hideTooltip(button)
        end
        if Logres.ControllerChartFocus then Logres.ControllerChartFocus:ValidateSelection() end
    end
    function Overlay:Stop(reason)
        if self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(nil) end
        self.running=false;self.cache=nil;self.view=nil;self.shellRoot=nil;self.dirty=true;self.ordinaryIndoor=false
        self:Clear(reason or "closed")
        if self.driver then
            self.driver:SetScript("OnUpdate",nil);self.driver:UnregisterAllEvents();self.driver:Hide()
        end
    end
    function Overlay:Context()
        self.projectionReason=nil;self.projectionMapID=nil;self.projectionMapType=nil;self.projectionInstanceID=nil
        if not self.running or Logres.MinimapLiveActive~=true
            or Logres:GetPreference("immersionEnabled")~=true then return nil,"inactive" end
        -- P0563: ordinary combat state permits read-only projection and
        -- addon-owned artwork; lease acquisition and focus input remain OOC-only.
        local ok,combat=pcall(InCombatLockdown)
        if not ok or not ordinary(combat) or (combat~=nil and type(combat)~="boolean") then
            return nil,"combat-state-unverified"
        end
        self.combatMode=combat==true
        if not self.shellRoot or read(self.shellRoot.IsShown,self.shellRoot)~=true then return nil,"shell-hidden" end
        -- P0586/P0587: indoor clean trial uses the same ordinary zone
        -- projection as P0584. It is not floor qualification.
        local outdoors,instanced=read(IsOutdoors),read(IsInInstance)
        local indoor=outdoors==false and instanced==false
        if not ordinary(instanced) or type(instanced)~="boolean" then return nil,"instance-context-unverified" end
        if instanced==false and outdoors~=true then
            local access=Logres:GetModule("NativeAccess")
            if not (indoor and self.indoorTrialWanted==true and combat==false
                and access and access.cleanBlipsWanted~=false and access.liveMapLease
                and access.liveMapRequested and not access.liveMapClosePending) then
                return nil,"surface-context-unavailable",outdoors==false and instanced==false
            end
        end
        if not ordinary(Minimap) or Minimap~=self.nativeMap then return nil,"native-map-identity-changed" end
        local probe=Logres:GetModule("NavigationSourceProbe")
        if not probe or not probe.ReadMinimapProjection then return nil,"projection-unavailable",indoor end
        local view=probe:ReadMinimapProjection(nil,false)
        self.projectionReason=view.reason
        self.projectionMapID=view.mapID
        self.projectionMapType=view.mapType
        self.projectionInstanceID=view.instanceID
        if view.reason~="ordinary-world-basis-candidate" then return nil,view.reason,indoor end
        if instanced then
            if view.instanceLocalMap~=true or not number(view.instanceID,0,1000000000)
                or (view.mapIdentityEvidence~="matched-minimap-map"
                    and view.mapIdentityEvidence~="world-corroborated-without-minimap-id") then
                return nil,"instance-floor-unverified",false
            end
        elseif view.mapType~=3 then return nil,"surface-map-type-unsupported",indoor end
        if view.shape~="SQUARE" then return nil,"surface-shape-unsupported",indoor end
        if indoor then
            local access=Logres:GetModule("NativeAccess")
            if not access or not access.IsChartBuildSupported or not access:IsChartBuildSupported(view.build) then
                return nil,"indoor-trial-build-unverified",true
            end
        end
        view.combat=self.combatMode
        view.surfaceScope="outdoor-zone-trial"
        view.floorKey="outdoor-zone:"..view.mapID
        if instanced then
            -- Exact native UI map + independently corroborated world basis;
            -- do not reuse another floor or claim landmark alignment proof.
            view.surfaceScope="instance-local-map"
            view.floorKey="instance-map:"..view.instanceID..":"..view.mapID
        elseif indoor then
            view.surfaceScope="indoor-zone-comparison"
            view.floorKey="indoor-comparison:"..view.mapID
        end
        -- Dimensions are those of our own anchored frame in its local scale.
        -- Using the screen-space lease size here would double-scale offsets.
        local w,h=read(self.root.GetWidth,self.root),read(self.root.GetHeight,self.root)
        if not number(w,32,2000) or not number(h,32,2000) or math.abs(w-h)>1 then return nil,"owned-geometry-unavailable",indoor end
        view.width,view.height=w,h
        view.x,view.y=view.playerX*view.mapWidth,view.playerY*view.mapHeight
        return view,nil,indoor
    end
    function Overlay:ToggleIndoorTrial()
        self.indoorTrialWanted=self.indoorTrialWanted~=true
        local access=Logres:GetModule("NativeAccess")
        -- An existing same-lease recovery may consume this explicit edge in
        -- Tick. Do not retry a refusal from that path. Otherwise the toggle
        -- itself is a single deliberate acquire, never a periodic retry.
        local hadRecovery=access and access.cleanBlipRecoveryLease~=nil
        if self.running then self:Tick() end
        if self.indoorTrialWanted and self.ordinaryIndoor and self.view and self.presented
            and access and not hadRecovery and not access.blipTrial and not access.cleanBlipRecoveryLease
            and access.cleanBlipsWanted~=false and access.ToggleCleanBlips then
            access:ToggleCleanBlips()
        end
        return self.indoorTrialWanted
    end
    function Overlay:FocusedID()
        local id=read(C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID)
        if number(id,1,1000000000) and id%1==0 then return id end
    end
    function Overlay:QuestieState()
        local fn=C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
        if type(fn)~="function" then return "unknown" end
        local ok,loading,loaded=pcall(fn,"Questie")
        if not ok or not ordinary(loading) or not ordinary(loaded) then return "unknown" end
        if loading==true or loaded==true then return "loaded-or-loading" end
        if loading==false and (loaded==false or loaded==nil) then return "not-loaded" end
        return "unknown"
    end
    function Overlay:CanClick()
        if self.ordinaryIndoor==true or self.markerClickReady~=true or not modifierFree() or not unlocked()
            or Logres:GetPreference("activeQuestEnabled")~=true then return false end
        if type(ChatEdit_GetActiveWindow)=="function" then
            local ok,window=pcall(ChatEdit_GetActiveWindow)
            if not ok or not ordinary(window) or window~=nil then return false end
        end
        local active=Logres:GetModule("ActiveQuest")
        local progress=Logres:GetModule("QuestObjectiveProgress")
        return active and active:IsEnabled() and active.moduleEnabled and active.immersionEnabled
            and active.activeQuestEnabled and active.previewMode==nil and type(active.FocusQuestID)=="function"
            and progress and progress:IsEnabled() and type(progress.RequestFocus)=="function"
            and C_SuperTrack and type(C_SuperTrack.SetSuperTrackedQuestID)=="function"
            and type(C_SuperTrack.GetSuperTrackedQuestID)=="function"
    end
    function Overlay:Click(button)
        if not button.choices or not self.cache or not self:CanClick() then return end
        local view=self:Context()
        local prior=self.lastDraw
        if not view or not prior or view.surfaceScope=="indoor-zone-comparison"
            or view.mapID~=prior.mapID or view.instanceID~=prior.instanceID or view.floorKey~=prior.floorKey
            or view.radius~=prior.radius or view.rotating~=prior.rotating
            or (view.x-prior.x)^2+(view.y-prior.y)^2>25
            or (view.rotating and math.abs(view.facing-prior.facing)>0.05) then return end
        local choice=nextChoice(button.choices,self:FocusedID())
        if not choice then return end
        self.focusAttempts=(self.focusAttempts or 0)+1
        self.focusQuestID=choice.questID
        local active=Logres:GetModule("ActiveQuest")
        local ok,changed,reason=pcall(active.FocusQuestID,active,choice.questID)
        self.focusResult=ok and reason or "focus-call-failed"
        self.markerDirty=true
    end
    -- The overlay is our own UIParent sibling, anchored to native terrain.
    -- Scale in the same logical coordinate space as the chart; never mutate
    -- Minimap or any native pin. Called only by the reversible OOC lease.
    function Overlay:SetControllerPresentationScale(factor)
        if not unlocked() or not number(factor,1,1.25) then return false end
        if self.root and ((self.presentationScale or 1)~=factor or self.presentationScalePending) then
            self.presentationScalePending=true
            local ok,value=pcall(self.root.SetScale,self.root,factor)
            if not ok or not ordinary(value) or value==false then return false end
            self.presentationScalePending=false
        end
        self.presentationScale=factor
        return true
    end
    function Overlay:Build()
        if self.built then return end
        assert(not self.root,"prior partial setup")
        local root=CreateFrame("Frame",nil,UIParent)
        self.nativeMap=Minimap
        self.root=root;root:Hide();root:SetAllPoints(Minimap)
        if (self.presentationScale or 1)~=1 then
            assert(unlocked())
            local value=root:SetScale(self.presentationScale)
            assert(ordinary(value) and value~=false)
        end
        root:EnableMouse(false);root:EnableMouseWheel(false)
        root:SetFrameStrata(OVERLAY_STRATA)
        if type(root.SetFixedFrameStrata)=="function" then root:SetFixedFrameStrata(true) end
        root:SetFrameLevel(FIELD_LEVEL)
        if type(root.SetFixedFrameLevel)=="function" then root:SetFixedFrameLevel(true) end
        self.layerPolicy="independent-high-terrain-anchor"
        self.field={};self.fieldActive={};self.fieldFree={};self.buttons={};self.perimeterLines={}
        self.fieldReady=pcall(function()
            local artPolicy=Logres.Theme.minimapQuestField
            assert(type(artPolicy)=="table" and type(artPolicy.texture)=="string")
            local pin=CreateFrame("Frame",nil,root)
            self.fieldRoot=pin;pin:SetSize(1,1);pin:SetPoint("CENTER",root,"CENTER",0,0)
            pin:SetAlpha(FIELD_OPACITY)
            pin:EnableMouse(false);pin:EnableMouseWheel(false)
            pin:SetFrameStrata(OVERLAY_STRATA)
            if type(pin.SetFixedFrameStrata)=="function" then pin:SetFixedFrameStrata(true) end
            pin:SetFrameLevel(REGION_LEVEL)
            if type(pin.SetFixedFrameLevel)=="function" then pin:SetFixedFrameLevel(true) end
            -- Allocate only one texture initially; subsequent nonempty cells
            -- lazily acquire an owned texture, at most FIELD_CAP in total.
            self.fieldFree[1]=self:NewFieldArt()
        end)
        self.perimeterReady=self.fieldReady and type(self.fieldRoot.CreateLine)=="function"
        self.markerClickReady=true
        self.markerReady=pcall(function()
        for i=1,PIN_CAP do
            local button=CreateFrame("Button",nil,root)
            self.buttons[i]=button;button:Hide();button:EnableMouse(false);button:EnableMouseWheel(false)
            button:SetFrameStrata(OVERLAY_STRATA)
            if type(button.SetFixedFrameStrata)=="function" then button:SetFixedFrameStrata(true) end
            button:SetFrameLevel(MARKER_LEVEL)
            if type(button.SetFixedFrameLevel)=="function" then button:SetFixedFrameLevel(true) end
            button:SetSize(PIN_SIZE,PIN_SIZE);button:RegisterForClicks("LeftButtonUp")
            -- Analogous to Questie's explicit right-button passthrough.
            -- An unavailable/refused capability leaves the art noninteractive.
            if type(button.SetPassThroughButtons)=="function" then
                local ok,value=pcall(button.SetPassThroughButtons,button,"RightButton")
                if not ok or not ordinary(value) or value==false then self.markerClickReady=false end
            else self.markerClickReady=false end
            local art=button:CreateTexture(nil,"OVERLAY",nil,0)
            art:SetAllPoints(button);art:SetTexture(Logres.Theme.mediaRoot.."Compass\\compass_quest_destination.tga")
            button.art=art
            button:SetScript("OnClick",function(b)
                local ok=pcall(self.Click,self,b)
                if not ok then self.focusResult="focus-call-failed" end
            end)
            button:SetScript("OnEnter",function(b)
                pcall(function()
                if not b.choices or not GameTooltip then return end
                local choice=nextChoice(b.choices,self:FocusedID())
                if not choice then return end
                local hint=#b.choices>1 and "Click: focus next overlapping quest" or "Click: focus quest"
                b.hoverQuestID=choice.questID
                if Logres.QuestHover then
                    Logres.QuestHover:Show(b,"ANCHOR_RIGHT",choice.questID,choice.name or ("Quest "..choice.questID),nil,hint)
                else
                    GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
                    GameTooltip:SetText(choice.name or ("Quest "..choice.questID))
                    GameTooltip:AddLine(hint,0.94,0.84,0.62)
                    GameTooltip:Show()
                end
                end)
            end)
            button:SetScript("OnLeave",function(b) pcall(hideTooltip,b) end)
        end
        end)
        -- Independent optional artwork; no new interactive frame or native pin access.
        self.connectorReady=self.markerReady and pcall(function()
            local layer=CreateFrame("Frame",nil,root)
            layer:Hide();layer:EnableMouse(false);layer:EnableMouseWheel(false);layer:SetAllPoints(root)
            layer:SetFrameStrata(OVERLAY_STRATA);layer:SetFrameLevel(MARKER_LEVEL)
            for _,button in ipairs(self.buttons) do
                local line=layer:CreateLine(nil,"ARTWORK")
                line:Hide();button.turnInLine=line
                -- The exact Forever line API also exposes its own hit rect.
                -- Disable region input where exposed, not only the parent frame.
                if type(line.EnableMouse)=="function" then line:EnableMouse(false) end
                if type(line.EnableMouseWheel)=="function" then line:EnableMouseWheel(false) end
                line:SetHitRectThickness(0)
                line:SetThickness(1.2);line:SetColorTexture(0.80,0.64,0.38,0.85)
                assert(type(line.SetStartPoint)=="function" and type(line.SetEndPoint)=="function")
            end
            layer:Show()
        end)
        self.territoryLines={}
        self.territoryReady=pcall(function()
            local layer=CreateFrame("Frame",nil,root)
            self.territoryRoot=layer;layer:SetAllPoints(root)
            layer:EnableMouse(false);layer:EnableMouseWheel(false)
            layer:SetFrameStrata(OVERLAY_STRATA);layer:SetFrameLevel(MARKER_LEVEL)
            if type(layer.SetFixedFrameLevel)=="function" then layer:SetFixedFrameLevel(true) end
            assert(type(layer.CreateLine)=="function")
        end)
        self:BuildTerritoryHover()
        -- Existing pennon stays unchanged; optional low-key radial focus halo.
        self.focusHaloReady=self.markerReady and pcall(function()
            for _,button in ipairs(self.buttons) do
                local halo=button:CreateTexture(nil,"ARTWORK",nil,0)
                button.focusHalo=halo;halo:Hide()
                if type(halo.EnableMouse)=="function" then halo:EnableMouse(false) end
                if type(halo.EnableMouseWheel)=="function" then halo:EnableMouseWheel(false) end
                halo:SetPoint("CENTER",button,"CENTER");halo:SetSize(24,24)
                local loaded=halo:SetTexture(Logres.Theme.mediaRoot.."Compass\\minimap_quest_region.tga")
                assert(ordinary(loaded) and loaded~=false)
                halo:SetVertexColor(0.92,0.74,0.40,0.44)
                halo:SetBlendMode("ADD")
            end
        end)
        if not self.focusHaloReady then
            for _,button in ipairs(self.buttons) do if button.focusHalo then button.focusHalo:Hide() end end
        end
        -- Each optional presentation capability fails independently.
        if not self.fieldReady then for _,art in ipairs(self.field) do art:Hide() end end
        if not self.markerReady then
            self.markerClickReady=false
            for _,b in ipairs(self.buttons) do b:EnableMouse(false);b:Hide() end
        end
        -- This frame has no artwork or hit region. Its finite lease drives
        -- moving-map transforms; it never mutates Blizzard layout or polls DB.
        self.driver=CreateFrame("Frame",nil,UIParent)
        self.driver:EnableMouse(false);self.driver:Hide()
        self.driver:SetScript("OnEvent",function(_,event,addonName)
            local ok=pcall(function()
            if event=="ADDON_LOADED" then
                if ordinary(addonName) and addonName=="Questie" then
                    -- Foreign pins remain owned by their addon. Our accepted
                    -- marker membership and guarded focus do not depend on it.
                    self.questieState="loaded-or-loading";self.markerDirty=true
                end
            elseif event=="USER_WAYPOINT_UPDATED" or event=="GROUP_ROSTER_UPDATE"
                or event=="PLAYER_DEAD" or event=="PLAYER_ALIVE" or event=="PLAYER_UNGHOST" then
                self:InvalidateDetails()
            elseif event=="SUPER_TRACKING_CHANGED" or event=="MODIFIER_STATE_CHANGED" then
                self.markerDirty=true
                if event=="MODIFIER_STATE_CHANGED" then
                    local click=self:CanClick()==true
                    for _,b in ipairs(self.buttons) do
                        b:EnableMouse(b.choices~=nil and click)
                        if not click then hideTooltip(b) end
                    end
                end
            elseif event=="PLAYER_REGEN_DISABLED" then
                -- No invisible click targets, even before the next draw.
                self.markerDirty=true;self.lastClickable=false
                for _,b in ipairs(self.buttons) do b:EnableMouse(false);hideTooltip(b) end
            elseif event=="PLAYER_REGEN_ENABLED" then
                self.dirty=true;self.markerDirty=true
            elseif event=="MINIMAP_UPDATE_ZOOM" then self:Clear("zoom-transition")
            else self.dirty=true;self:Clear("context-transition") end
            end)
            if not ok then self:Stop("trial-event-failed-open") end
        end)
        self.built=true
    end
    function Overlay:NewFieldArt()
        assert(#self.field<FIELD_CAP)
        local art=self.fieldRoot:CreateTexture(nil,"OVERLAY",nil,0)
        self.field[#self.field+1]=art;art:Hide()
        local loaded=art:SetTexture(Logres.Theme.minimapQuestField.texture)
        assert(ordinary(loaded) and loaded~=false)
        art:SetBlendMode("BLEND")
        if type(art.SetTexelSnappingBias)=="function" then art:SetTexelSnappingBias(0) end
        if type(art.SetSnapToPixelGrid)=="function" then art:SetSnapToPixelGrid(false) end
        return art
    end
    function Overlay:ClearPerimeter()
        for _,line in ipairs(self.perimeterLines or {}) do line:Hide() end
        self.perimeterSegments=0
    end
    function Overlay:DrawPerimeter(mesh,l,r,b,t)
        local count=0
        for _,edge in ipairs(mesh.perimeter) do
            local x1,y1,x2,y2=Regions:ClipPerimeter(edge,l+1,r-1,b+1,t-1)
            if x1 then
                count=count+1;assert(count<=PERIMETER_CAP)
                local line=self.perimeterLines[count]
                if not line then
                    line=self.fieldRoot:CreateLine(nil,"ARTWORK")
                    self.perimeterLines[count]=line;line:Hide()
                    if type(line.EnableMouse)=="function" then line:EnableMouse(false) end
                    if type(line.EnableMouseWheel)=="function" then line:EnableMouseWheel(false) end
                    line:SetHitRectThickness(0);line:SetThickness(.8)
                    line:SetColorTexture(.76,.56,.29,.44)
                end
                if line.fieldX1~=x1 or line.fieldY1~=y1 or line.fieldX2~=x2 or line.fieldY2~=y2 then
                    line:SetStartPoint("CENTER",self.fieldRoot,x1,y1)
                    line:SetEndPoint("CENTER",self.fieldRoot,x2,y2)
                    line.fieldX1,line.fieldY1,line.fieldX2,line.fieldY2=x1,y1,x2,y2
                end
                line:Show()
            end
        end
        for i=count+1,#self.perimeterLines do self.perimeterLines[i]:Hide() end
        self.perimeterSegments=count
    end
    function Overlay:DrawField(view,cache)
        local mesh=self.fieldMesh
        local offset=mesh and Regions:MeshOffset(mesh.view,view)
        if not offset then
            mesh=Regions:PrepareMesh(cache.model,view)
            offset=assert(Regions:MeshOffset(mesh.view,view))
            mesh.diamonds,mesh.perimeter=Regions:Diamonds(mesh)
            self.fieldMesh=mesh
            self.fieldRoot:SetSize(mesh.view.width,mesh.view.height)
            self.fieldRebuilds=(self.fieldRebuilds or 0)+1
        end
        if self.fieldOffsetX~=offset.x or self.fieldOffsetY~=offset.y then
            self.fieldRoot:ClearAllPoints()
            self.fieldRoot:SetPoint("CENTER",self.root,"CENTER",offset.x,offset.y)
            self.fieldOffsetX,self.fieldOffsetY=offset.x,offset.y
            self.fieldTranslations=(self.fieldTranslations or 0)+1
        end
        local l,r=-view.width/2-offset.x,view.width/2-offset.x
        local b,t=-view.height/2-offset.y,view.height/2-offset.y
        local tiles={}
        for i,tile in pairs(mesh.diamonds) do tiles[i]=Regions:ClipTile(tile,l,r,b,t) end
        local count,writes=0,0
        -- Release before acquire. The padded samples do not allocate art
        -- outside the visible square; only the clipped spans own textures.
        for i,art in pairs(self.fieldActive) do
            if not tiles[i] then
                art.fieldCode=nil;art:Hide();self.fieldActive[i]=nil
                self.fieldFree[#self.fieldFree+1]=art
            end
        end
        for i,tile in pairs(tiles) do
            local art=self.fieldActive[i]
            if not art then
                art=table.remove(self.fieldFree) or self:NewFieldArt()
                self.fieldActive[i]=art
            end
            if art.fieldLeft~=tile.left or art.fieldRight~=tile.right or art.fieldTop~=tile.top or art.fieldBottom~=tile.bottom then
                art:ClearAllPoints();art:SetSize(tile.right-tile.left,tile.top-tile.bottom)
                art:SetPoint("TOPLEFT",self.fieldRoot,"CENTER",tile.left,tile.top)
                art.fieldLeft,art.fieldRight,art.fieldTop,art.fieldBottom=tile.left,tile.right,tile.top,tile.bottom
                writes=writes+1
            end
            if art.fieldCode~=tile.code or art.fieldU0~=tile.u0 or art.fieldU1~=tile.u1
                or art.fieldV0~=tile.v0 or art.fieldV1~=tile.v1 then
                art:SetTexCoord(tile.u0,tile.u1,tile.v0,tile.v1)
                local _,red,green,blue,alpha=Regions:DiamondStyle(tile.code)
                art:SetVertexColor(red,green,blue);art:SetAlpha(alpha)
                art.fieldCode=tile.code;art.fieldU0,art.fieldU1,art.fieldV0,art.fieldV1=tile.u0,tile.u1,tile.v0,tile.v1
                art:Show();writes=writes+1
            end
            count=count+1
        end
        if self.perimeterReady then
            local ok=pcall(self.DrawPerimeter,self,mesh,l,r,b,t)
            if not ok then self.perimeterReady=false;self.perimeterFailures=(self.perimeterFailures or 0)+1;self:ClearPerimeter() end
        else self:ClearPerimeter() end
        local plans,cropped=Regions:Plan(cache.model,view)
        self.regions,self.peakDensity,self.croppedRegions,self.tiles=#plans,mesh.peak,cropped,count
        self.fieldTileWrites=(self.fieldTileWrites or 0)+writes
    end
    function Overlay:RefreshCache(view)
        local probe=Logres:GetModule("NavigationSourceProbe")
        local provider=Logres:GetModule("QuestieDBNearby")
        local cache=self.cache
        local revision=provider and provider.questGeographyRevision or 0
        local tracking=type(Logres.GetChartTrackingPolicy)=="function" and Logres:GetChartTrackingPolicy() or nil
        local includeTrivial=not tracking or tracking.includeTrivial~=false
        local rows=provider and provider.rows
        local state=provider and provider.state
        local reusable=not self.dirty and cache and cache.mapID==view.mapID and cache.instanceID==view.instanceID
            and cache.floorKey==view.floorKey and cache.mapWidth==view.mapWidth and cache.mapHeight==view.mapHeight
            and cache.revision==revision and cache.rows==rows and cache.state==state and cache.includeTrivial==includeTrivial
            and view.radius+math.sqrt((view.x-cache.x)^2+(view.y-cache.y)^2)<=cache.radius
        if reusable and view.combat and cache.pending then
            -- Never continue a pending eligibility batch in combat. Its
            -- ordinary accepted markers and objective geography remain valid
            -- for the same footprint/revision; no partial density is promoted.
            cache.pending=false;cache.batch=nil;cache.result.densityPending=false
            cache.result.densityBatchReason="combat-continuation-deferred"
            cache.densityReason="combat-continuation-deferred"
        end
        if reusable and not cache.pending then return cache end
        -- A finite pending generation advances on the existing leased driver.
        -- Keep the original query footprint and ordinary memo; a context,
        -- revision or coverage change drops the entire continuation.
        local batch,px,py,radius,x,y
        if reusable then
            batch,px,py,radius,x,y=cache.batch,cache.playerX,cache.playerY,cache.radius,cache.x,cache.y
        else
            self:Clear("source-refresh")
            batch,px,py,radius,x,y={},view.playerX,view.playerY,view.radius+MARGIN,view.x,view.y
        end
        -- An invalidated or out-of-footprint chart may take one fresh,
        -- bounded read-only source pass in combat, never a continuation.
        if view.combat then batch=nil end
        self.dirty=false;self.generation=(self.generation or 0)+1
        local result={mapID=view.mapID,playerX=px,playerY=py,mapWidth=view.mapWidth,mapHeight=view.mapHeight,radius=radius}
        local scratch={currentMapID=view.mapID,playerX=px,playerY=py,
            mapWidth=view.mapWidth,mapHeight=view.mapHeight,viewRadius=radius,secretSkipCount=0,failureCount=0,densityBatch=batch,captureTurnInPlacement=true,includeTrivial=includeTrivial}
        self.queryCount=(self.queryCount or 0)+1
        local model,accepted=probe:CaptureQuestDensityEvidence(scratch,result)
        local territory=reusable and cache.territory or nil
        if not reusable and type(probe.ReadObjectiveTerritories)=="function" then
            local ok,value=pcall(probe.ReadObjectiveTerritories,probe,view.mapID,accepted or {},{x=x,y=y,mapWidth=view.mapWidth,mapHeight=view.mapHeight,radius=radius})
            territory=ok and value or {status="read-failed",regions={},points=0,checked=0,withheld=0}
        end
        local qualified=result.densityPending~=true and result.densityStatus=="home-zone-index" and result.densityMapStatus=="ordinary-list"
            and result.densityLineStatus=="ordinary-list" and result.densityLimited==false and result.densityFailures==0
        local budgetSubset=result.densityBudgetSubset==true and result.densityStatus=="query-partial"
            and result.densityBatchReason=="bounded-limit" and result.densityPending==false
            and result.densityLimited==true and result.densityFailures==0
            and result.densityMapStatus=="ordinary-list" and result.densityLineStatus=="ordinary-list"
            and model and model.status=="chart-candidate"
        if view.combat and result.densityPending==true then
            result.densityPending=false;result.densityBatchReason="combat-continuation-deferred"
        end
        cache={mapID=view.mapID,instanceID=view.instanceID,floorKey=view.floorKey,mapWidth=view.mapWidth,mapHeight=view.mapHeight,
            revision=revision,rows=rows,state=state,includeTrivial=includeTrivial,x=x,y=y,playerX=px,playerY=py,radius=result.radius,generation=self.generation,
            pending=result.densityPending==true,batch=result.densityPending==true and batch or nil,
            model=(qualified or budgetSubset) and model or nil,accepted=accepted or {},result=result,territory=territory,
            densityReason=qualified and "qualified-home-zone" or budgetSubset and "qualified-budget-subset"
                or (result.densityBatchReason=="combat-continuation-deferred" and "combat-continuation-deferred"
                    or result.densityPending==true and "withheld-bounded-continuation" or "withheld-incomplete-source")}
        if cache.model and not Regions:Validate(cache.model) then
            cache.model=nil;cache.densityReason="region-model-invalid"
        end
        self.cache=cache
        return cache
    end
    function Overlay:UpdateTurnInRows(view,cache)
        local focus=Logres.QuestFocus
        local turnIns=focus and type(focus.ReadTurnInRows)=="function"
            and focus:ReadTurnInRows(view.mapID,view.surfaceScope=="instance-local-map") or nil
        if not cache.nativeAccepted then cache.nativeAccepted=cache.accepted end
        if cache.turnInRows==turnIns then return end
        cache.turnInRows=turnIns
        cache.accepted,cache.turnInAdded=cache.nativeAccepted,0
        if turnIns then cache.accepted,cache.turnInAdded=focus:MergeTurnInRows(cache.nativeAccepted,turnIns) end
        self.markerDirty=true
    end
    function Overlay:Draw(view,cache)
        self:UpdateTurnInRows(view,cache)
        view.generation=cache.generation
        local previous=self.lastDraw
        local focused=self:FocusedID()
        local click=self:CanClick()==true
        local geometryChanged=not previous or previous.generation~=view.generation or previous.radius~=view.radius
            or previous.width~=view.width or previous.height~=view.height or previous.rotating~=view.rotating
            or math.abs(view.x-previous.x)+math.abs(view.y-previous.y)>view.radius/view.width
            or (view.rotating and math.abs(view.facing-previous.facing)>0.005)
        if not geometryChanged and not self.markerDirty and self.lastFocus==focused and self.lastClickable==click then return end
        self.presented=true
        if geometryChanged then
            if self.fieldReady and cache.model then
                local ok=pcall(self.DrawField,self,view,cache)
                if not ok then self.fieldReady=false;self.fieldFailures=(self.fieldFailures or 0)+1 end
            end
            if not self.fieldReady or not cache.model then
                for _,art in ipairs(self.field) do art.fieldCode=nil;art:Hide() end
                self.fieldActive={};self.fieldFree={}
                for _,art in ipairs(self.field) do self.fieldFree[#self.fieldFree+1]=art end
                self.fieldMesh=nil;self:ClearPerimeter()
                self.regions,self.peakDensity,self.croppedRegions,self.tiles=0,0,0,0
            end
            self.lastDraw=view
        else view=previous end
        if self.territoryReady and cache.territory then
            local ok=pcall(self.DrawTerritory,self,cache.territory.regions,view,focused)
            if not ok then
                self:ClearTerritory();self.territoryReady=false
                self.territoryRenderReason="render-refused"
            end
        else self:ClearTerritory() end
        local groups=self.markerReady and self:GroupMarkers(cache.accepted,view) or {}
        if self.connectorReady then self:PlaceTurnIns(groups,view) end
        -- Prepare artwork first. Any connector failure rolls back all offsets
        -- in this draw without withdrawing the original clickable markers.
        local offsets=0
        if self.connectorReady then
            for i,g in ipairs(groups) do
                if g.direction then
                    if self:DrawTurnInConnector(self.buttons[i],g) then offsets=offsets+1
                    else self.connectorReady=false;break end
                end
            end
        end
        if not self.connectorReady then self.turnInDirections=nil;offsets=0 end
        self.offsetMarkers=offsets
        self.detailReservations={}
        local overlaps=0
        for i,b in ipairs(self.buttons) do
            local g=groups[i]
            if g then
                local displaced=self.connectorReady and g.direction
                self.detailReservations[#self.detailReservations+1]={x=displaced and g.displayX or g.x,y=displaced and g.displayY or g.y}
                if not displaced and b.turnInLine then b.turnInLine:Hide() end
                if b.hoverQuestID then
                    local hover=nextChoice(g.choices,focused)
                    if not hover or hover.questID~=b.hoverQuestID then hideTooltip(b) end
                end
                b.choices=g.choices;b:ClearAllPoints();b:SetPoint("CENTER",self.root,"CENTER",
                    displaced and g.displayX or g.x,displaced and g.displayY or g.y)
                local selected=false
                for _,row in ipairs(g.choices) do if row.questID==focused then selected=true end end
                b.art:SetVertexColor(1,selected and 0.94 or 0.77,selected and 0.68 or 0.37,selected and 1 or 0.82)
                if b.focusHalo then
                    local x,y=displaced and g.displayX or g.x,displaced and g.displayY or g.y
                    if self.focusHaloReady and selected and math.abs(x)<=view.width/2-12 and math.abs(y)<=view.height/2-12 then b.focusHalo:Show()
                    else b.focusHalo:Hide() end
                end
                b:EnableMouse(click);if not click then hideTooltip(b) end;b:Show()
                if #g.choices>1 then overlaps=overlaps+1 end
            else
                if b.turnInLine then b.turnInLine:Hide() end
                if b.focusHalo then b.focusHalo:Hide() end
                b.choices=nil;b:EnableMouse(false);b:Hide();hideTooltip(b)
            end
        end
        self.markerDirty=false;self.lastFocus=focused;self.lastClickable=click
        self.markers,self.overlapGroups=#groups,overlaps
        self.renderCount=(self.renderCount or 0)+1
        self.reason=view.surfaceScope;self.root:Show()
        if Logres.ControllerChartFocus then Logres.ControllerChartFocus:ValidateSelection() end
    end
    function Overlay:Tick()
        self.ordinaryIndoor=false
        local ok=pcall(function()
            local view,why,ordinaryIndoor=self:Context()
            self.ordinaryIndoor=ordinaryIndoor==true
            if not view then
                if self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(nil,why,ordinaryIndoor) end
                self.view=nil;self.cache=nil;self.dirty=true;self:Clear(why);return
            end
            if ordinaryIndoor then
                local access=Logres:GetModule("NativeAccess")
                local trial=access and access.blipTrial
                -- Never draw over an unrelated scale trial or a pending
                -- native restore. Preserve the recovery callback, if any.
                if not access or (trial and (not trial.clean or trial.pending)) then
                    self.view=nil;self.cache=nil;self.dirty=true;self:Clear("indoor-trial-stock-not-ready");return
                end
            end
            if view.surfaceScope=="instance-local-map" then
                local access=Logres:GetModule("NativeAccess")
                -- Preserve every native group/quest/encounter blip in instances.
                if access and access.blipTrial then
                    if self.cleanBlipOwner and not access.blipTrial.pending then self.cleanBlipOwner:UpdateCleanBlipView(view) end
                    if access.blipTrial then
                        self.view=nil;self.cache=nil;self.dirty=true;self:Clear("instance-stock-restore-pending");return
                    end
                end
            end
            if self.view and self.view.combat and not view.combat then self.dirty=true end
            self.view=view
            local cache=self:RefreshCache(view)
            self:Draw(view,cache)
            if self.cleanBlipOwner then self.cleanBlipOwner:UpdateCleanBlipView(view)
            elseif ordinaryIndoor then self:UpdateDetails(view,false) end
        end)
        if not ok then
            self.queryFailures=(self.queryFailures or 0)+1
            self:Stop("trial-failed-open")
        end
    end
    function Overlay:Start(shellRoot)
        if self.running then return end
        self.ordinaryIndoor=false
        if not unlocked() then
            local access=Logres:GetModule("NativeAccess")
            if not self.built or not access or not access.CanStartPreparedOverlay
                or not access:CanStartPreparedOverlay(shellRoot) then self.reason="start-deferred";return end
        end
        local ok=pcall(function()
            assert(ordinary(Minimap) and Minimap and read(Minimap.IsProtected,Minimap)==false and read(Minimap.IsForbidden,Minimap)==false)
            self:Build()
            self.shellRoot=shellRoot
            self.questieState=self:QuestieState()
            for _,event in ipairs({"ADDON_LOADED","QUEST_LOG_UPDATE","QUEST_ACCEPTED","QUEST_REMOVED","QUEST_TURNED_IN","QUESTLINE_UPDATE",
                "AREA_POIS_UPDATED","SUPER_TRACKING_CHANGED","MINIMAP_UPDATE_ZOOM","PLAYER_MAP_CHANGED","ZONE_CHANGED_NEW_AREA",
                "ZONE_CHANGED","ZONE_CHANGED_INDOORS","PLAYER_ENTERING_WORLD","PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","MODIFIER_STATE_CHANGED","ADDON_RESTRICTION_STATE_CHANGED",
                "USER_WAYPOINT_UPDATED","GROUP_ROSTER_UPDATE","PLAYER_DEAD","PLAYER_ALIVE","PLAYER_UNGHOST"}) do
                local registered,result=pcall(self.driver.RegisterEvent,self.driver,event)
                assert(registered and ordinary(result) and result~=false)
            end
            self.running=true;self.dirty=true;self.elapsed=0
            self.driver:SetScript("OnUpdate",function(_,elapsed)
                self.elapsed=self.elapsed+elapsed
                if self.elapsed>=MOTION_INTERVAL then self.elapsed=self.elapsed%MOTION_INTERVAL;self:Tick() end
            end)
            self.driver:Show();self:Tick()
        end)
        if not ok then self:Stop("trial-setup-unavailable") end
    end
    function Overlay:GetDebugStatus()
        local v,c=self.view or {},self.cache or {}
        local d=c.result or {}
        local hoverReady,hoverShows=0,0
        local territoryHoverShows=0
        for _,frame in ipairs(self.territoryHoverFrames or {}) do territoryHoverShows=territoryHoverShows+(frame.chartHoverShows or 0) end
        for _,pin in ipairs(self.detailPins or {}) do
            if pin.chartHoverReady then hoverReady=hoverReady+1 end
            hoverShows=hoverShows+(pin.chartHoverShows or 0)
        end
        return {running=self.running==true,reason=self.reason or "inactive",mapID=v.mapID,instanceID=v.instanceID,
            combatPresentation=v.combat==true and self.presented==true,markerInputEnabled=self.presented==true and self.lastClickable==true,
            surfaceScope=v.surfaceScope,zoom=v.zoom,radius=v.radius,
            projectionReason=self.projectionReason,projectionMapID=self.projectionMapID,projectionMapType=self.projectionMapType,projectionInstanceID=self.projectionInstanceID,
            indoorTrialWanted=self.indoorTrialWanted==true,
            indoorTrialActive=v.surfaceScope=="indoor-zone-comparison" and self.presented==true,
            indoorTrialCueShown=v.surfaceScope=="indoor-zone-comparison" and self.cleanBlipOwner~=nil
                and self.cleanBlipOwner.blipTrial~=nil and self.cleanBlipOwner.blipTrial.clean==true
                and self.cleanBlipOwner.blipTrial.pending~=true or false,
            densityReason=self.fieldReady==false and "field-capability-unavailable" or c.densityReason or d.densityStatus,
            densitySource=d.densityStatus,acceptedSource=d.densityMapStatus,markerReady=self.markerReady==true,
            densityNativeRows=d.densityNativeRows,densityProviderRows=d.densityProviderRows,
            densityChecks=d.densityChecks,densityLimited=d.densityLimited,densityVetoed=d.densityVetoed,
            densityTotalChecks=d.densityTotalChecks,densityPasses=d.densityPasses,densityPending=d.densityPending,densityBatchReason=d.densityBatchReason,densityBudgetSubset=d.densityBudgetSubset,
            densityCompletenessReason=d.densityCompletenessReason,densityLocalHistoryIncomplete=d.densityLocalHistoryIncomplete,
            densityWithheld=d.densityWithheld,densityFailures=d.densityFailures,densityLineStatus=d.densityLineStatus,
            objectIndexStatus=d.objectIndexStatus,objectIndexedRows=d.objectIndexedRows,
            objectIndexWithheld=d.objectIndexWithheld,objectQualifiedRows=d.objectQualifiedRows,objectModelStatus=d.objectModelStatus,
            objectChecked=d.objectChecked,objectLimited=d.objectLimited,objectDeferred=d.objectDeferred,objectWithheld=d.objectWithheld,objectFailures=d.objectFailures,
            nearestObjectID=d.nearestObjectID,nearestObjectQuestID=d.nearestObjectQuestID,nearestObjectReason=d.nearestObjectReason,
            fieldReady=self.fieldReady==true,playerX=v.playerX,playerY=v.playerY,
            questieState=self.questieState,markerReason=self.markerReady==false and "marker-capability-unavailable"
                or self.markerClickReady==false and "right-click-pass-through-unavailable"
                or (c.turnInAdded or 0)>0 and "shared-turn-in-fallback" or "native-accepted-source",
            markerClickReady=self.markerClickReady==true,
            renderPolicy="merged-gaussian-diamond-perimeter",
            perimeterReady=self.perimeterReady==true,perimeterSegments=self.perimeterSegments or 0,
            perimeterFailures=self.perimeterFailures or 0,perimeterPool=#(self.perimeterLines or {}),
            layerPolicy=self.layerPolicy,
            overlayStrata=self.root and read(self.root.GetFrameStrata,self.root),
            overlayLevel=self.root and read(self.root.GetFrameLevel,self.root),
            overlayShown=self.root and read(self.root.IsShown,self.root),
            markerStrata=self.buttons and self.buttons[1] and read(self.buttons[1].GetFrameStrata,self.buttons[1]),
            markerLevel=self.buttons and self.buttons[1] and read(self.buttons[1].GetFrameLevel,self.buttons[1]),
            cells=c.model and #c.model.cells or 0,tiles=self.tiles or 0,regions=self.regions or 0,
            peakDensity=self.peakDensity or 0,croppedRegions=self.croppedRegions or 0,
            fieldGrid=FIELD_GRID,fieldMeshGrid=FIELD_MESH,fieldMotionInterval=MOTION_INTERVAL,
            fieldRebuilds=self.fieldRebuilds or 0,fieldTranslations=self.fieldTranslations or 0,fieldTileWrites=self.fieldTileWrites or 0,
            fieldPool=#(self.field or {}),fieldFailures=self.fieldFailures or 0,
            acceptedRows=#(c.accepted or {}),turnInAdded=c.turnInAdded or 0,markers=self.markers or 0,overlapGroups=self.overlapGroups or 0,
            connectorReady=self.connectorReady==true,offsetMarkers=self.offsetMarkers or 0,
            territoryReady=self.territoryReady==true,territorySource=c.territory and c.territory.status,
            territoryChecked=c.territory and c.territory.checked,territoryWithheld=c.territory and c.territory.withheld,
            territoryRegions=c.territory and #c.territory.regions or 0,territoryPoints=c.territory and c.territory.points or 0,
            territoryLastWithheld=c.territory and c.territory.lastWithheld,territoryStrokes=self.territoryStrokes or 0,
            territoryHoverReady=self.territoryHoverReady==true,territoryHoverCount=self.territoryHoverCount or 0,
            territoryHoverShows=territoryHoverShows,
            territoryRenderReason=self.territoryRenderReason,territoryDecisions=c.territory and c.territory.decisions,
            territoryLogStatus=c.territory and c.territory.logStatus,
            territoryProjected=self.territoryProjection and self.territoryProjection.projected or 0,
            territoryProjectionRejected=self.territoryProjection and self.territoryProjection.rejected or 0,
            territoryOffscreen=self.territoryProjection and self.territoryProjection.offscreen or 0,
            territoryVisibleSupports=self.territoryProjection and self.territoryProjection.visible or 0,focusHaloReady=self.focusHaloReady==true,
            queryCount=self.queryCount or 0,renderCount=self.renderCount or 0,queryFailures=self.queryFailures or 0,
            focusAttempts=self.focusAttempts or 0,focusQuestID=self.focusQuestID,focusResult=self.focusResult,
            detailReady=self.detailReady==true,detailCount=self.detailCount or 0,detailLiveCount=self.detailLiveCount or 0,
            detailServiceCount=self.detailServiceCount or 0,detailEdgeCount=self.detailEdgeCount or 0,
            detailMailboxCount=self.detailMailboxCount or 0,detailMailboxOffsetCount=self.detailMailboxOffsetCount or 0,
            detailArtCount=self.detailArtCount or 0,detailArtFallbackCount=self.detailArtFallbackCount or 0,
            detailCorpseShown=self.detailCorpseShown==true,detailCorpseArt=self.detailCorpseArt==true,
            detailCorpseDistance=self.detailCorpseDistance,detailCorpseEdge=self.detailCorpseEdge==true,
            detailWaypointShown=self.detailWaypointShown==true,detailWaypointArt=self.detailWaypointArt==true,
            detailWaypointEdge=self.detailWaypointEdge==true,detailWaypointEdgeConflict=self.detailWaypointEdgeConflict==true,
            detailHoverReadyCount=hoverReady,detailHoverShows=hoverShows,
            detailServiceCollisionOffsetCount=self.detailServiceCollisionOffsetCount or 0,
            detailServiceCollisionOmittedCount=self.detailServiceCollisionOmittedCount or 0,
            detailReason=self.detailReason or "inactive",detailServiceReason=self.detailServiceReason or "inactive"}
    end
    -- P0603: explicit, modifier-held waypoint input. The native terrain
    -- retains its scripts and all unmodified input. Never use a stale pixel
    -- or synthetic waypoint as navigation authority.
    local function waypointModifier()
        return unlocked() and read(IsControlKeyDown)==true
            and ordinaryFalse(IsAltKeyDown) and ordinaryFalse(IsShiftKeyDown)
    end
    local function waypointRuleAllows()
        local rule=Enum and Enum.GameRule and Enum.GameRule.WorldMapTrackingPinDisabled
        return number(rule,0,1000000) and rule%1==0
            and read(C_GameRules and C_GameRules.IsGameRuleActive,rule)==false
    end
    local function waypointView(shell)
        if not waypointModifier() or not shell.CanWaypointInput or not shell:CanWaypointInput()
            or not Overlay.running or not Overlay.presented or Overlay.shellRoot~=shell.root
            or not Overlay.root or read(Overlay.root.IsVisible,Overlay.root)~=true then return nil end
        if type(ChatEdit_GetActiveWindow)=="function" then
            local ok,w=pcall(ChatEdit_GetActiveWindow)
            if not ok or not ordinary(w) or w~=nil then return nil end
        end
        local view=Overlay:Context()
        local prior=Overlay.lastDraw
        if not view or not prior or view.surfaceScope~="outdoor-zone-trial" or view.combat~=false
            or not shell:CanWaypointInput(view)
            or view.mapID~=prior.mapID or view.instanceID~=prior.instanceID or view.floorKey~=prior.floorKey
            or view.zoom~=prior.zoom or view.radius~=prior.radius or view.rotating~=prior.rotating
            or view.width~=prior.width or view.height~=prior.height
            or view.mapWidth~=prior.mapWidth or view.mapHeight~=prior.mapHeight
            or (view.x-prior.x)^2+(view.y-prior.y)^2>25
            or (view.rotating and math.abs(view.facing-prior.facing)>0.05) then return nil end
        view.generation=prior.generation
        return view
    end
    local function waypointSample(shell)
        local view=waypointView(shell)
        if not view or not waypointRuleAllows() then return nil end
        local ok,px,py=pcall(GetCursorPosition)
        local center,cx,cy=pcall(Overlay.root.GetCenter,Overlay.root)
        local scale=read(Overlay.root.GetEffectiveScale,Overlay.root)
        if not ok or not center or not number(px,-100000,100000) or not number(py,-100000,100000)
            or not number(cx,-100000,100000) or not number(cy,-100000,100000)
            or not number(scale,.001,100) then return nil end
        local target=Logres.MinimapProjection:Unproject(view,px/scale-cx,py/scale-cy)
        if not target then return nil end
        return {px=px,py=py,target=target,view=view,scale=scale,cx=cx,cy=cy}
    end
    local function constructedWaypointXY(point)
        if not ordinary(point) or (type(point)~="table" and type(point)~="userdata") then return nil end
        local ok,id,x,y=pcall(function()
            local id=point.uiMapID
            local pos=point.position
            if not ordinary(id) or not ordinary(pos) or not pos then return end
            local x,y=pos:GetXY()
            return id,x,y
        end)
        if ok and number(id,1,1000000) and id%1==0 and number(x,0,1) and number(y,0,1) then return id,x,y end
    end
    -- P0604: native readback is not the constructed UiMapPoint. Use the
    -- same map-position accessor as the chart and compass readers, never
    -- inspect the existing point.position or clear before replacement.
    local function nativeWaypointXY(point)
        if not ordinary(point) or (type(point)~="table" and type(point)~="userdata") then
            return nil,nil,nil,"map"
        end
        local id=read(function() return point.uiMapID end)
        if not number(id,1,1000000) or id%1~=0 then return nil,nil,nil,"map" end
        local pos=read(C_Map.GetUserWaypointPositionForMap,id)
        if not ordinary(pos) or (type(pos)~="table" and type(pos)~="userdata") then
            return nil,nil,nil,"position"
        end
        local ok,x,y=pcall(function() return pos:GetXY() end)
        if not ok or not number(x,0,1) or not number(y,0,1) then return nil,nil,nil,"position" end
        return id,x,y
    end
    local function waypointApply(target,button)
        if not waypointModifier() or not waypointRuleAllows() or type(C_Map)~="table"
            or type(C_Map.GetUserWaypoint)~="function" then return "waypoint-capability-unavailable" end
        local ok,previous=pcall(C_Map.GetUserWaypoint)
        if not ok or not ordinary(previous) then return "waypoint-source-unverified" end
        if previous~=nil then
            local previousID,_,_,reason=nativeWaypointXY(previous)
            if not previousID then return "waypoint-source-"..reason.."-unverified" end
        end
        if button=="RightButton" then
            if previous==nil then return "waypoint-already-clear" end
            if type(C_Map.ClearUserWaypoint)~="function" then return "waypoint-clear-unavailable" end
            local called=pcall(C_Map.ClearUserWaypoint)
            if not called then return "waypoint-clear-refused" end
            local known,after=pcall(C_Map.GetUserWaypoint)
            if known and ordinary(after) and after==nil then return "waypoint-cleared" end
            return "waypoint-clear-unconfirmed"
        end
        if button~="LeftButton" or read(C_Map.CanSetUserWaypointOnMap,target.mapID)~=true
            or type(C_Map.SetUserWaypoint)~="function" or type(UiMapPoint)~="table" then
            return "waypoint-place-unavailable"
        end
        local point=read(UiMapPoint.CreateFromCoordinates,target.mapID,target.x,target.y)
        local id,x,y=constructedWaypointXY(point)
        if id~=target.mapID or math.abs(x-target.x)>1e-6 or math.abs(y-target.y)>1e-6 then
            return "waypoint-point-unverified"
        end
        local called,result=pcall(C_Map.SetUserWaypoint,point)
        if not called or not ordinary(result) or result~=true then return "waypoint-place-refused" end
        local known,after=pcall(C_Map.GetUserWaypoint)
        local newID,nx,ny
        if known then newID,nx,ny=nativeWaypointXY(after) end
        if newID==id and math.abs(nx-x)<=1e-5 and math.abs(ny-y)<=1e-5 then return "waypoint-placed" end
        return "waypoint-place-unconfirmed"
    end
    function Preview:CancelWaypointInput()
        self.waypointGesture=nil;self.waypointInputActive=false
        if Overlay.waypointShell==self then Overlay.waypointShell=nil end
        if self.waypointInput then self.waypointInput:Hide() end
    end
    function Preview:BuildWaypointInput()
        if self.waypointInput then return self.waypointInputReady==true end
        if self.waypointInputFailed or not self.liveGeometry then return false end
        local ok=pcall(function()
            local frame=CreateFrame("Button",nil,self.root)
            self.waypointInput=frame;frame:Hide()
            frame:SetAllPoints(Overlay.root)
            frame:SetFrameStrata("HIGH");frame:SetFrameLevel(80)
            if type(frame.SetFixedFrameStrata)=="function" then frame:SetFixedFrameStrata(true) end
            if type(frame.SetFixedFrameLevel)=="function" then frame:SetFixedFrameLevel(true) end
            frame:EnableMouse(true);frame:EnableMouseWheel(false)
            frame:SetMouseClickEnabled(true);frame:SetMouseMotionEnabled(true)
            frame:SetPropagateMouseClicks(false);frame:SetPropagateMouseMotion(false)
            assert(read(frame.IsMouseClickEnabled,frame)==true and read(frame.IsMouseMotionEnabled,frame)==true)
            local label=frame:CreateFontString(nil,"OVERLAY",Logres.Theme.activeQuest.ambientFont)
            label:SetPoint("TOP",frame,"TOP",0,-8)
            label:SetTextColor(1,.88,.62,1)
            label:SetText("Waypoint  |  Left: place   Right: clear")
            self.waypointInputLabel=label
            for _,edge in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
                local line=frame:CreateTexture(nil,"OVERLAY")
                line:SetColorTexture(.94,.78,.45,1)
                local horizontal=edge=="TOP" or edge=="BOTTOM"
                line:SetPoint(horizontal and edge.."LEFT" or "TOP"..edge,frame,horizontal and edge.."LEFT" or "TOP"..edge,0,0)
                line:SetPoint(horizontal and edge.."RIGHT" or "BOTTOM"..edge,frame,horizontal and edge.."RIGHT" or "BOTTOM"..edge,0,0)
                if horizontal then line:SetHeight(2) else line:SetWidth(2) end
            end
            frame:SetScript("OnHide",function() self.waypointGesture=nil;self.waypointInputActive=false end)
            frame:SetScript("OnMouseDown",function(_,button)
                self.waypointGesture=nil
                if read(frame.IsVisible,frame)~=true or not ordinary(button) or (button~="LeftButton" and button~="RightButton") then return end
                local called,sample=pcall(waypointSample,self)
                if called and sample then sample.button=button;self.waypointGesture=sample end
            end)
            frame:SetScript("OnMouseUp",function(_,button)
                local first=self.waypointGesture;self.waypointGesture=nil
                if not first or read(frame.IsVisible,frame)~=true or not ordinary(button) or first.button~=button then return end
                local called,result=pcall(function()
                    local last=waypointSample(self)
                    if not last or (last.px-first.px)^2+(last.py-first.py)^2>=16
                        or last.scale~=first.scale or last.cx~=first.cx or last.cy~=first.cy
                        or last.view.mapID~=first.view.mapID or last.view.instanceID~=first.view.instanceID
                        or last.view.floorKey~=first.view.floorKey or last.view.generation~=first.view.generation
                        or last.view.zoom~=first.view.zoom or last.view.radius~=first.view.radius
                        or last.view.rotating~=first.view.rotating or last.view.width~=first.view.width or last.view.height~=first.view.height
                        or last.view.mapWidth~=first.view.mapWidth or last.view.mapHeight~=first.view.mapHeight
                        or (last.view.x-first.view.x)^2+(last.view.y-first.view.y)^2>25
                        or (last.view.rotating and math.abs(last.view.facing-first.view.facing)>0.05) then
                        return "waypoint-gesture-cancelled" end
                    self.waypointAttempts=(self.waypointAttempts or 0)+1
                    return waypointApply(last.target,button)
                end)
                self.waypointResult=called and result or "waypoint-gesture-failed"
                if self.waypointResult=="waypoint-placed" or self.waypointResult=="waypoint-cleared" then
                    label:SetText(self.waypointResult=="waypoint-placed" and "Waypoint placed" or "Waypoint cleared")
                elseif self.waypointResult=="waypoint-already-clear" then label:SetText("No waypoint to clear")
                else label:SetText("Waypoint unavailable  |  Use world map") end
            end)
        end)
        self.waypointInputReady=ok;self.waypointInputFailed=not ok
        if not ok then self:CancelWaypointInput() end
        return ok
    end
    function Preview:UpdateWaypointInput()
        local ok,eligible=pcall(function()
            if not waypointView(self) or not waypointRuleAllows() or self.dragging
                or (self.moveOverlay and self.moveOverlay:IsShown()) then return false end
            if self.waypointInput and self.waypointInput:IsShown() then return true end
            -- Never take over a native gesture already in progress.
            return type(IsMouseButtonDown)=="function" and read(IsMouseButtonDown,"LeftButton")==false
                and read(IsMouseButtonDown,"RightButton")==false
        end)
        if not ok or not eligible or not self:BuildWaypointInput() then self:CancelWaypointInput();return end
        if not self.waypointInput:IsShown() then
            self.waypointInputLabel:SetText("Waypoint  |  Left: place   Right: clear")
            self.waypointInput:Show();Overlay.waypointShell=self;self.waypointInputActive=true
        end
    end

    -- P0573: independent detail layer, shared geographic projection and
    -- existing leased motion driver. No native pin reads or new ticker.
    local DETAIL_CAP, SERVICE_CAP, DETAIL_SAMPLE_TICKS=24,18,6
    local SERVICE_LABEL={flight="F",inn="I",repair="R",vendor="V",trainer="T",banker="B",
        auction="A",stable="St",battle="Pv",mailbox="M",classTrainer="Ct",professionTrainer="Pt",healer="H",guide="G",tabard="Tb",petition="Pe",
        barber="Ba",reforge="Rf",transmog="Tm"}
    local SERVICE_TITLE={A="Auctioneer",B="Banker",Pv="Battlemaster",I="Innkeeper",M="Mailbox",
        Ct="Class trainer",Pt="Profession trainer",R="Repair",St="Stable master",F="Flight master",G="Guide",
        V="Vendor",T="Trainer",H="Healer",Tb="Tabard",Pe="Petition",Ba="Barber",Rf="Reforge",Tm="Transmogrifier"}
    local function detailTooltip(pin)
        local row=pin.detailRow
        if not row then return end
        if row.kind=="service" then
            local title=SERVICE_TITLE[row.label]
            if not title then return end
            if row.name and row.name~="Unknown NPC" then return row.name,{title} end
            return title,{}
        end
        local title=row.kind=="waypoint" and "Waypoint" or row.kind=="corpse" and "Corpse"
            or row.kind=="party" and ("Party member "..row.label:sub(2))
        local lines={}
        if row.kind=="corpse" and number(row.distance,0,1000000) then
            lines[#lines+1]=string.format("Distance: %.0f yd",row.distance)
        end
        if row.edge then lines[#lines+1]="Direction only - outside chart" end
        return title,lines
    end
    local DETAIL_STYLE={waypoint={.94,.84,.62},corpse={.92,.91,.85},party={.58,.86,.79},service={.83,.73,.51}}
    -- P0602: one authored waypoint texture, with a proportional chart footprint.
    local waypointStyle=Logres.Theme.compass and Logres.Theme.compass.manualWaypoint or {}
    local WAYPOINT_W,WAYPOINT_H=waypointStyle.chartWidth or 18,waypointStyle.chartHeight or 28
    local function detailSize(kind)
        if kind=="waypoint" then return math.max(20,WAYPOINT_W),WAYPOINT_H end
        return 20,16
    end
    local function checked(fn,...)
        if type(fn)~="function" then return false end
        local ok,v=pcall(fn,...)
        if not ok or not ordinary(v) then return false end
        return true,v
    end
    local function detailXY(v)
        if not ordinary(v) or (type(v)~="table" and type(v)~="userdata") then return end
        local ok,x,y=pcall(function() return v:GetXY() end)
        if ok and number(x,0,1) and number(y,0,1) then return x,y end
    end
    local function addDetail(rows,kind,label,v)
        local x,y=detailXY(v)
        if x==nil then return false end
        rows[#rows+1]={kind=kind,label=label,x=x,y=y}
        return true
    end
    function Overlay:ReadLiveDetails(view)
        local rows={}
        if type(C_Map)~="table" then return nil,"detail-map-api-unavailable" end
        local ok,wp=checked(C_Map.GetUserWaypoint)
        if not ok then return nil,"detail-waypoint-unreadable" end
        if wp~=nil then
            if type(wp)~="table" and type(wp)~="userdata" then return nil,"detail-waypoint-unreadable" end
            local mapOK,map=checked(function() return wp.uiMapID end)
            if not mapOK or not number(map,1,1000000) or map%1~=0 then return nil,"detail-waypoint-map-unreadable" end
            if map==view.mapID then
                local posOK,pos=checked(C_Map.GetUserWaypointPositionForMap,view.mapID)
                if not posOK or not addDetail(rows,"waypoint","W",pos) then return nil,"detail-waypoint-position-unreadable" end
            end
        end
        local deadOK,dead=checked(UnitIsDeadOrGhost,"player")
        if not deadOK or type(dead)~="boolean" then return nil,"detail-death-state-unreadable" end
        if dead then
            local posOK,pos=checked(C_DeathInfo and C_DeathInfo.GetCorpseMapPosition,view.mapID)
            if not posOK or not addDetail(rows,"corpse","C",pos) then return nil,"detail-corpse-position-unreadable" end
        end
        local raidOK,raid=checked(IsInRaid)
        local groupOK,group=checked(IsInGroup)
        if not raidOK or type(raid)~="boolean" or not groupOK or type(group)~="boolean" then
            return nil,"detail-group-state-unreadable"
        end
        -- Audited 71139/71309/71346/71427 map API documents player and PARTY members only.
        if raid then return nil,"detail-raid-stock-required" end
        if group then
            local countOK,count=checked(GetNumSubgroupMembers)
            if not countOK or not number(count,1,4) or count%1~=0 then return nil,"detail-party-count-unreadable" end
            for i=1,count do
                local unit="party"..i
                local existsOK,exists=checked(UnitExists,unit)
                local onlineOK,online=checked(UnitIsConnected,unit)
                if not existsOK or exists~=true or not onlineOK or type(online)~="boolean" then
                    return nil,"detail-party-state-unreadable"
                end
                if online then
                    local mapOK,map=checked(C_Map.GetBestMapForUnit,unit)
                    if not mapOK or not number(map,1,1000000) or map%1~=0 then return nil,"detail-party-map-unreadable" end
                    if map==view.mapID then
                        local posOK,pos=checked(C_Map.GetPlayerMapPosition,view.mapID,unit)
                        if not posOK or not addDetail(rows,"party","P"..i,pos) then return nil,"detail-party-position-unreadable" end
                    end
                end
            end
        end
        return rows,"ordinary-live-details"
    end
    function Overlay:ReadChartServices(view)
        local provider=Logres:GetModule("QuestieDBNearby")
        local cache=self.cache
        if not provider or type(provider.QueryChartServices)~="function" or not cache
            or type(Logres.GetPreferences)~="function" or type(Logres.GetAmbientNPCPolicy)~="function" then
            return {},"service-index-unavailable"
        end
        local prefs=Logres:GetPreferences()
        local prev=self.detailServiceCache
        if prev and prev.generation==cache.generation and prev.rows==provider.serviceRows
            and prev.status==provider.serviceStatus and prev.revision==prefs.revision
            and prev.mailboxes==provider.mailboxRows and prev.objectStatus==provider.objectIndexStatus then
            return prev.result.rows,prev.result.status
        end
        local policy=type(Logres.GetChartTrackingPolicy)=="function" and Logres:GetChartTrackingPolicy() or Logres:GetAmbientNPCPolicy()
        local ok,result=pcall(provider.QueryChartServices,provider,view.mapID,cache.x,cache.y,
            view.mapWidth,view.mapHeight,cache.radius,policy.enabled)
        if not ok or type(result)~="table" or type(result.rows)~="table" then return {},"service-query-failed" end
        self.detailServiceCache={generation=cache.generation,rows=provider.serviceRows,status=provider.serviceStatus,
            revision=prefs.revision,mailboxes=provider.mailboxRows,objectStatus=provider.objectIndexStatus,result=result}
        return result.rows,result.status
    end
    function Overlay:ClearDetails(reason)
        for _,pin in ipairs(self.detailPins or {}) do
            hideChartMarkerTooltip(pin);pin:Hide();pin.leader:Hide();pin.detailRow=nil
        end
        self.detailLive=nil;self.detailServiceCache=nil;self.detailServices=nil;self.detailSampleTicks=0
        self.detailDrawView=nil;self.detailDrawReservations=nil
        self.detailCount=0;self.detailLiveCount=0;self.detailServiceCount=0;self.detailEdgeCount=0
        self.detailMailboxCount=0;self.detailMailboxOffsetCount=0
        self.detailArtCount=0;self.detailArtFallbackCount=0
        self.detailCorpseShown=false;self.detailCorpseArt=false;self.detailCorpseDistance=nil;self.detailCorpseEdge=false
        self.detailWaypointShown=false;self.detailWaypointArt=false;self.detailWaypointEdge=false;self.detailWaypointEdgeConflict=false
        self.detailServiceCollisionOffsetCount=0;self.detailServiceCollisionOmittedCount=0
        self.detailReason=reason or "inactive";self.detailServiceReason="inactive"
        if Logres.ControllerChartFocus then Logres.ControllerChartFocus:ValidateSelection() end
    end
    function Overlay:InvalidateDetails()
        -- Immediately discard data from the old group, life or waypoint state.
        self:ClearDetails("detail-event-invalidated")
    end
    function Overlay:BuildDetails()
        if self.detailReady~=nil then return self.detailReady end
        self.detailPins={}
        self.detailReady=pcall(function()
            for i=1,DETAIL_CAP do
                local pin=CreateFrame("Frame",nil,self.root)
                pin:Hide();pin:EnableMouse(false);pin:EnableMouseWheel(false)
                pin:SetSize(20,16);pin:SetFrameStrata(OVERLAY_STRATA);pin:SetFrameLevel(MARKER_LEVEL+1)
                if type(pin.SetFixedFrameStrata)=="function" then pin:SetFixedFrameStrata(true) end
                if type(pin.SetFixedFrameLevel)=="function" then pin:SetFixedFrameLevel(true) end
                local bg=pin:CreateTexture(nil,"ARTWORK")
                local ok=bg:SetTexture("Interface\\Buttons\\WHITE8X8")
                assert(ordinary(ok) and ok~=false)
                bg:SetAllPoints(pin);bg:SetVertexColor(.16,.13,.09,.86)
                pin.bg=bg
                -- Optional authored art. An unavailable asset must not remove
                -- a previously usable abbreviation or fail the live lease.
                local policy=Logres.Theme.minimapServiceArt
                if policy then
                    pin.artAvailable=pcall(function()
                        pin.art=pin:CreateTexture(nil,"ARTWORK",nil,1)
                        pin.art:Hide();pin.art:SetAllPoints(pin)
                        local loaded=pin.art:SetTexture(policy.texture)
                        assert(ordinary(loaded) and loaded~=false)
                        assert(type(pin.art.SetTexCoord)=="function")
                    end)
                end
                -- A separate atlas texture avoids disturbing the service-art
                -- UVs on pooled pins. The compass uses this same tombstone.
                pin.corpseArtAvailable=pcall(function()
                    pin.corpseArt=pin:CreateTexture(nil,"OVERLAY",nil,1)
                    pin.corpseArt:Hide();pin.corpseArt:SetSize(16,20)
                    pin.corpseArt:SetPoint("CENTER",pin,"CENTER",0,0)
                    local loaded=pin.corpseArt:SetAtlas("Navigation-Tombstone-Icon")
                    assert(ordinary(loaded) and loaded~=false)
                end)
                -- Same engraved asset as Compass.lua. The waypoint role
                -- gets its own footprint when the pooled detail pin is bound.
                pin.waypointArtAvailable=pcall(function()
                    local style=Logres.Theme.compass
                    local texture=style and style.assets and style.assets.manualWaypoint
                    assert(type(texture)=="string" and #texture>0)
                    pin.waypointArt=pin:CreateTexture(nil,"OVERLAY",nil,1)
                    pin.waypointArt:Hide();pin.waypointArt:SetSize(WAYPOINT_W,WAYPOINT_H)
                    pin.waypointArt:SetPoint("CENTER",pin,"CENTER",0,0)
                    local loaded=pin.waypointArt:SetTexture(texture)
                    assert(ordinary(loaded) and loaded~=false)
                    pin.waypointArt:SetAlpha(.95)
                end)
                pin.label=pin:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
                pin.label:SetAllPoints(pin)
                pin.leader=self.root:CreateLine(nil,"ARTWORK")
                pin.leader:Hide();pin.leader:SetThickness(1);pin.leader:SetHitRectThickness(0)
                if type(pin.leader.EnableMouse)=="function" then pin.leader:EnableMouse(false) end
                if type(pin.leader.EnableMouseWheel)=="function" then pin.leader:EnableMouseWheel(false) end
                prepareChartMarkerHover(pin,detailTooltip)
                self.detailPins[i]=pin
            end
        end)
        if not self.detailReady then self:ClearDetails("detail-art-unavailable") end
        return self.detailReady
    end
    -- Presentation only: the row label remains the existing semantic token.
    -- On failure keep the previous text/plate; never claim a missing symbol
    -- as a successfully rendered art replacement.
    function Overlay:ApplyDetailArt(pin,row)
        local policy=Logres.Theme.minimapServiceArt
        local coords=row.kind=="service" and policy and policy.coords[row.label]
        local shown=false
        if pin.corpseArt then pin.corpseArt:Hide() end
        if pin.waypointArt then pin.waypointArt:Hide() end
        if row.kind=="waypoint" and pin.waypointArtAvailable then
            shown=pcall(function()
                local value=pin.waypointArt:Show()
                assert(ordinary(value) and value~=false)
            end)
            if not shown then pin.waypointArt:Hide();pin.waypointArtAvailable=false end
            if pin.art then pin.art:Hide() end
        elseif row.kind=="corpse" and pin.corpseArtAvailable then
            shown=pcall(function()
                local value=pin.corpseArt:Show()
                assert(ordinary(value) and value~=false)
            end)
            if not shown then pin.corpseArt:Hide();pin.corpseArtAvailable=false end
            if pin.art then pin.art:Hide() end
        elseif coords and pin.artAvailable then
            local ok=pcall(function()
                pin.art:SetTexCoord(coords[1],coords[2],coords[3],coords[4])
                pin.art:Show()
            end)
            if ok then shown=true else pin.artAvailable=false end
        end
        if shown then
            pin.bg:Hide();pin.label:Hide()
        else
            if pin.art then pin.art:Hide() end
            pin.bg:Show();pin.label:Show()
        end
        pin.detailArtShown=shown
        pin.detailArtFallback=not shown and (row.kind=="waypoint" or row.kind=="corpse" or (coords~=nil and coords~=false))
    end
    function Overlay:PlanDetails(view,live,services)
        local used={{x=0,y=0,w=24,h=24}}
        for _,point in ipairs(self.detailReservations or {}) do
            used[#used+1]={x=point.x,y=point.y,w=20,h=20}
        end
        local result,liveCount,serviceCount,edges,missing={},0,0,0,0
        local deferred,collisionOffsets,collisionOmitted={},0,0
        local hw,hh=view.width/2-11,view.height/2-9
        if hw<=0 or hh<=0 then return result,0,0,0,#live end
        local function overlaps(p,x,y,w,h)
            return math.abs(p.x-x)<(p.w+(w or 20))/2+2 and math.abs(p.y-y)<(p.h+(h or 16))/2+2
        end
        local function free(x,y,w,h)
            if math.abs(x)>view.width/2-w/2-1 or math.abs(y)>view.height/2-h/2-1 then return false end
            for _,p in ipairs(used) do
                if overlaps(p,x,y,w,h) then return false end
            end
            return true
        end
        local function add(row,kind,label,retry)
            if #result>=DETAIL_CAP then return false end
            local p=Logres.MinimapProjection:Project(view,{mapID=view.mapID,instanceID=view.instanceID,
                floorKey=view.floorKey,generation=view.generation,x=row.x*view.mapWidth,y=row.y*view.mapHeight})
            if not p then if kind~="service" then missing=missing+1 end;return end
            local w,h=detailSize(kind)
            local hw,hh=view.width/2-w/2-1,view.height/2-h/2-1
            if hw<=0 or hh<=0 then if kind~="service" then missing=missing+1 end;return end
            local ax,ay=p.x,p.y
            local edge=false
            if math.abs(ax)>hw or math.abs(ay)>hh then
                if kind~="waypoint" and kind~="corpse" then return end
                local factor=math.min(hw/math.max(math.abs(ax),.001),hh/math.max(math.abs(ay),.001))
                ax,ay=ax*factor,ay*factor;edge=true
            end
            local x,y=ax,ay
            local edgeConflict=false
            -- A directional waypoint is not a local POI. Keep its true edge
            -- bearing continuous instead of selecting a different 24-unit
            -- offset each time a quest/corpse reservation crosses its path.
            -- Higher-priority pins remain above it; later details reserve it.
            if kind=="waypoint" and edge then
                edgeConflict=not free(x,y,w,h)
            elseif not free(x,y,w,h) then
                -- P0576 retains immediate central-cue displacement. P0579
                -- defers service-only conflicts until all direct anchors have
                -- had a chance. Quest/live reservations still veto optional
                -- noncentral hints; never move a higher-priority marker.
                if kind=="service" and not overlaps(used[1],ax,ay) then
                    for _,reservation in ipairs(used) do
                        if reservation.kind~="service" and overlaps(reservation,ax,ay) then return false end
                    end
                    if not retry then
                        deferred[#deferred+1]={row=row,label=label}
                        return false
                    end
                end
                local found=false
                local step=kind=="waypoint" and 32 or 24
                for _,offset in ipairs({{0,step},{step,0},{0,-step},{-step,0},{step,step},{step,-step},{-step,step},{-step,-step}}) do
                    local dx,dy=ax+offset[1],ay+offset[2]
                    if free(dx,dy,w,h) then x,y,found=dx,dy,true;break end
                end
                if not found then
                    if kind~="service" then missing=missing+1 end
                    return
                end
            end
            used[#used+1]={x=x,y=y,w=w,h=h,kind=kind}
            -- Carry ordinary historical identity for hover only; placement unchanged.
            local name=kind=="service" and ordinary(row.name) and type(row.name)=="string"
                and #row.name>0 and #row.name<=128 and row.name or nil
            local distance
            if kind=="corpse" and number(view.playerX,0,1) and number(view.playerY,0,1)
                and number(view.mapWidth,1,1000000) and number(view.mapHeight,1,1000000) then
                local dx,dy=(row.x-view.playerX)*view.mapWidth,(row.y-view.playerY)*view.mapHeight
                distance=math.sqrt(dx*dx+dy*dy)
            end
            result[#result+1]={kind=kind,label=label,x=x,y=y,ax=ax,ay=ay,edge=edge,name=name,distance=distance,edgeConflict=edgeConflict,sourceX=row.x,sourceY=row.y,mapID=view.mapID}
            if kind=="service" then serviceCount=serviceCount+1 else liveCount=liveCount+1 end
            if edge then edges=edges+1 end
            return true
        end
        for _,row in ipairs(live) do if row.kind=="corpse" then add(row,row.kind,row.label) end end
        for _,row in ipairs(live) do if row.kind~="corpse" then add(row,row.kind,row.label) end end
        for _,row in ipairs(services) do
            if serviceCount>=SERVICE_CAP then break end
            local label=SERVICE_LABEL[row.kind]
            if label then add(row,"service",label) end
        end
        -- Provider order is deterministic within its cached result. Keep the
        -- same eight offsets and cap; deferred hints cannot crowd out direct
        -- placements or turn a full optional pool into a live failure.
        for _,candidate in ipairs(deferred) do
            if serviceCount<SERVICE_CAP and add(candidate.row,"service",candidate.label,true) then
                collisionOffsets=collisionOffsets+1
            else
                collisionOmitted=collisionOmitted+1
            end
        end
        return result,liveCount,serviceCount,edges,missing,collisionOffsets,collisionOmitted
    end
    function Overlay:UpdateDetails(view,force)
        if not self:BuildDetails() then return false,"detail-art-unavailable" end
        if not view or not self.cache or not self.presented then self:ClearDetails("detail-context-unavailable");return false,self.detailReason end
        self.detailSampleTicks=(self.detailSampleTicks or 0)+1
        local sampled=force or not self.detailLive or self.detailMap~=view.mapID or self.detailSampleTicks>=DETAIL_SAMPLE_TICKS
        if sampled then
            local rows,reason=self:ReadLiveDetails(view)
            if not rows then self:ClearDetails(reason);return false,reason end
            self.detailLive=rows;self.detailMap=view.mapID;self.detailSampleTicks=0
            self.detailServices,self.detailServiceReason=self:ReadChartServices(view)
        end
        local last=self.detailDrawView
        if not sampled and last and last.generation==view.generation and last.x==view.x and last.y==view.y
            and last.radius==view.radius and last.width==view.width and last.height==view.height
            and last.rotating==view.rotating and (not view.rotating or last.facing==view.facing)
            and self.detailDrawReservations==self.detailReservations then return true,self.detailReason end
        local plan,nLive,nService,nEdge,missing,nCollision,nOmitted=self:PlanDetails(view,self.detailLive,self.detailServices or {})
        if missing>0 then self:ClearDetails("detail-live-placement-unavailable");return false,self.detailReason end
        local ok=pcall(function()
            for i,pin in ipairs(self.detailPins) do
                local row=plan[i]
                local prior=pin.detailRow
                if row and (not prior or prior.kind~=row.kind or prior.label~=row.label or prior.x~=row.x or prior.y~=row.y
                    or prior.ax~=row.ax or prior.ay~=row.ay or prior.edge~=row.edge or prior.name~=row.name or prior.distance~=row.distance
                    or prior.sourceX~=row.sourceX or prior.sourceY~=row.sourceY or prior.mapID~=row.mapID) then
                    if prior and (prior.kind~=row.kind or prior.label~=row.label or prior.name~=row.name or prior.edge~=row.edge) then
                        hideChartMarkerTooltip(pin)
                    end
                    local c=DETAIL_STYLE[row.kind]
                    pin:ClearAllPoints();pin:SetPoint("CENTER",self.root,"CENTER",row.x,row.y)
                    pin.label:SetText(row.label);pin.label:SetTextColor(c[1],c[2],c[3],1)
                    if not prior or prior.kind~=row.kind or prior.edge~=row.edge then
                        pin:SetSize(detailSize(row.kind))
                        -- Only the owned edge cue may share a higher-priority
                        -- reservation; keep quest and corpse pins above it.
                        pin:SetFrameLevel(row.kind=="waypoint" and row.edge and MARKER_LEVEL-1 or MARKER_LEVEL+1)
                    end
                    if not prior or prior.kind~=row.kind or prior.label~=row.label then self:ApplyDetailArt(pin,row) end
                    if row.ax~=row.x or row.ay~=row.y then
                        pin.leader:SetColorTexture(c[1],c[2],c[3],.85)
                        pin.leader:SetStartPoint("CENTER",self.root,row.ax,row.ay)
                        pin.leader:SetEndPoint("CENTER",self.root,row.x,row.y);pin.leader:Show()
                    else pin.leader:Hide() end
                    pin.detailRow=row;pin:Show()
                elseif not row and prior then hideChartMarkerTooltip(pin);pin:Hide();pin.leader:Hide();pin.detailRow=nil end
            end
        end)
        if not ok then self:ClearDetails("detail-render-refused");self.detailReady=false;return false,self.detailReason end
        self.detailDrawView={generation=view.generation,x=view.x,y=view.y,radius=view.radius,width=view.width,height=view.height,
            rotating=view.rotating,facing=view.facing}
        self.detailDrawReservations=self.detailReservations
        self.detailCount=#plan;self.detailLiveCount=nLive;self.detailServiceCount=nService;self.detailEdgeCount=nEdge
        self.detailServiceCollisionOffsetCount=nCollision or 0;self.detailServiceCollisionOmittedCount=nOmitted or 0
        self.detailMailboxCount=0;self.detailMailboxOffsetCount=0
        self.detailArtCount=0;self.detailArtFallbackCount=0
        self.detailCorpseShown=false;self.detailCorpseArt=false;self.detailCorpseDistance=nil;self.detailCorpseEdge=false
        self.detailWaypointShown=false;self.detailWaypointArt=false;self.detailWaypointEdge=false;self.detailWaypointEdgeConflict=false
        for i,row in ipairs(plan) do
            local pin=self.detailPins[i]
            if pin.detailArtShown then self.detailArtCount=self.detailArtCount+1 end
            if pin.detailArtFallback then self.detailArtFallbackCount=self.detailArtFallbackCount+1 end
            if row.kind=="waypoint" then
                self.detailWaypointShown=true;self.detailWaypointArt=pin.detailArtShown==true;self.detailWaypointEdge=row.edge==true
                self.detailWaypointEdgeConflict=row.edgeConflict==true
            end
            if row.kind=="corpse" then
                self.detailCorpseShown=true;self.detailCorpseArt=pin.detailArtShown==true
                self.detailCorpseDistance=row.distance;self.detailCorpseEdge=row.edge==true
            end
            if row.kind=="service" and row.label==SERVICE_LABEL.mailbox then
                self.detailMailboxCount=self.detailMailboxCount+1
                if row.ax~=row.x or row.ay~=row.y then self.detailMailboxOffsetCount=self.detailMailboxOffsetCount+1 end
            end
        end
        if Logres.ControllerChartFocus then Logres.ControllerChartFocus:ValidateSelection() end
        self.detailReason="ordinary-live-details"
        return true,self.detailReason
    end
end

return Preview
