local _, Logres = ...

local compassStyle =
    (Logres.Theme and Logres.Theme.compass) or {}
local compassAssets = compassStyle.assets or {}
local compassLabels = compassStyle.labels or {}
local labelContrast = compassStyle.labelContrast or {}
local cardinalShadow = labelContrast.cardinalShadow or { 0.02, 0.02, 0.02, 0.95 }
local intercardinalShadow = labelContrast.intercardinalShadow or { 0.02, 0.02, 0.02, 0.91 }
local labelShadowOffset = labelContrast.shadowOffset or { 1, -1 }
local baselineStyle = compassStyle.baseline or {}
local centerStyle = compassStyle.center or {}
local tickStyle = compassStyle.ticks or {}
local cardinalTickStyle = tickStyle.cardinal or {}
local intercardinalTickStyle = tickStyle.intercardinal or {}
local manualWaypointStyle = compassStyle.manualWaypoint or {}
local questStyle = compassStyle.questDestination or {}
local poiStyle = compassStyle.localPOI or {}
-- A color-only hierarchy for the existing 9x9 POI texture.
-- Quest-giver gold requires a quest-linked row, never service history alone.
local poiPalette = compassStyle.poiPalette or {}
local questGiverTint = poiPalette.questGiver or { 1.00, 0.86, 0.42 }
local otherPoiTint = poiPalette.other or { 0.62, 0.63, 0.60 }
local trackingStyle = compassStyle.tracking or {}
-- These are only possible historical service sites, not live tracking blips.
local SERVICE_MARKER_STYLE = {
    flight = { role = "flight", r = 0.52, g = 0.66, b = 0.72 },
    inn = { role = "inn", r = 0.72, g = 0.62, b = 0.48 },
    repair = { role = "repair", r = 0.56, g = 0.64, b = 0.56 },
    vendor = { role = "vendor", r = 0.66, g = 0.63, b = 0.51 },
    trainer = { role = "profession", r = 0.59, g = 0.55, b = 0.69 },
    banker = { role = "banker", r = 0.72, g = 0.65, b = 0.47 },
    auction = { role = "auction", r = 0.70, g = 0.53, b = 0.51 },
    stable = { role = "stable", r = 0.53, g = 0.65, b = 0.55 },
    battle = { role = "battleground", r = 0.68, g = 0.50, b = 0.51 },
    healer = { role = "spirit healer", r = 0.57, g = 0.69, b = 0.68 },
    guide = { role = "spirit guide", r = 0.52, g = 0.66, b = 0.69 },
    tabard = { role = "tabard", r = 0.67, g = 0.54, b = 0.66 },
    petition = { role = "petition", r = 0.59, g = 0.62, b = 0.53 },
    barber = { role = "barber", r = 0.68, g = 0.53, b = 0.64 },
    reforge = { role = "reforge", r = 0.55, g = 0.61, b = 0.70 },
    transmog = { role = "transmog", r = 0.59, g = 0.54, b = 0.71 },
}

-- Local POI size conveys distance, unlike the separate long-range quest lane.
-- Never move a glyph's bearing for depth or inspect Blizzard presentation.
local function nearbySizeScale(distance, cap)
    if type(distance) ~= "number" or type(cap) ~= "number" or cap <= 0 then return 1 end
    return math.max(0.74, math.min(1.30, 1.30 - (distance / cap) * 0.56))
end

local UPDATE_INTERVAL = 0.05
local WAYPOINT_UPDATE_INTERVAL = 0.15
local COMPASS_WIDTH = compassStyle.width or 400
local COMPASS_HEIGHT = compassStyle.height or 54
local TAPE_WIDTH = compassStyle.tapeWidth or 360
local TAPE_Y = compassStyle.tapeY or -4
local VISIBLE_HALF_ANGLE = compassStyle.visibleHalfAngle or 100
local EDGE_FADE_START = compassStyle.edgeFadeStart or 78
local PIXELS_PER_DEGREE = TAPE_WIDTH / (VISIBLE_HALF_ANGLE * 2)
local MARKER_GAP = 3

-- True bearings stay fixed on the horizontal tape. One marker claims each
-- occupied interval; other source rows remain available to stock navigation.
local function reserveMarkerBearing(x, width, occupied)
    for index = 1, #occupied do
        local used = occupied[index]
        if math.abs(x - used.x) < (width + used.width) / 2 + MARKER_GAP then
            return false
        end
    end
    occupied[#occupied + 1] = { x = x, width = width }
    return true
end

local BASELINE_HEIGHT = baselineStyle.height or 8
local CENTER_WIDTH = centerStyle.width or 8
local CENTER_HEIGHT = centerStyle.height or 24

local CARDINAL_TICK_WIDTH = cardinalTickStyle.width or 7
local CARDINAL_TICK_HEIGHT = cardinalTickStyle.height or 16
local CARDINAL_LABEL_GAP = cardinalTickStyle.labelGap or 3

local INTERCARDINAL_TICK_WIDTH = intercardinalTickStyle.width or 5
local INTERCARDINAL_TICK_HEIGHT = intercardinalTickStyle.height or 11
local INTERCARDINAL_LABEL_GAP = intercardinalTickStyle.labelGap or 3

local MANUAL_WIDTH = manualWaypointStyle.width or 12
local MANUAL_HEIGHT = manualWaypointStyle.height or 20
local MANUAL_ALPHA = manualWaypointStyle.alpha or 0.95
-- A separate death-only, read-only navigation source; no user waypoint edits.
local CORPSE_WIDTH, CORPSE_HEIGHT, CORPSE_ALPHA = 18, 22, 0.96
local CORPSE_EDGE_MARGIN = 7
local MANUAL_FOCUS_ANGLE = manualWaypointStyle.focusAngle or 8
local MANUAL_FOCUS_SCALE = manualWaypointStyle.focusScale or 1.07
local MANUAL_DEPTH_CLOSE_RADIUS_FACTOR =
    manualWaypointStyle.depthCloseRadiusFactor or 0.50
local MANUAL_DEPTH_NEAR_RADIUS_FACTOR =
    manualWaypointStyle.depthNearRadiusFactor or 1.00
local MANUAL_DEPTH_MEDIUM_RADIUS_FACTOR =
    manualWaypointStyle.depthMediumRadiusFactor or 4.00
local MANUAL_DEPTH_FAR_RADIUS_FACTOR =
    manualWaypointStyle.depthFarRadiusFactor or 8.00
local MANUAL_DEPTH_CLOSE_SCALE =
    manualWaypointStyle.depthCloseScale or 1.20
local MANUAL_DEPTH_NEAR_SCALE =
    manualWaypointStyle.depthNearScale or 1.05
local MANUAL_DEPTH_MEDIUM_SCALE =
    manualWaypointStyle.depthMediumScale or 0.85
local MANUAL_DEPTH_FAR_SCALE =
    manualWaypointStyle.depthFarScale or 0.70
local MANUAL_RENDER_SCALE_MIN =
    manualWaypointStyle.renderScaleMin or 0.70
local MANUAL_RENDER_SCALE_MAX =
    manualWaypointStyle.renderScaleMax or 1.28

local CARDINAL_LABEL_COLOR =
    labelContrast.cardinal or compassLabels.cardinal or { 0.94, 0.84, 0.62, 0.96 }
local INTERCARDINAL_LABEL_COLOR =
    labelContrast.intercardinal or compassLabels.intercardinal or { 0.72, 0.68, 0.60, 0.82 }

local DIRECTIONS = {
    { label = "N", degrees = 0, cardinal = true },
    { label = "NE", degrees = 45, cardinal = false },
    { label = "E", degrees = 90, cardinal = true },
    { label = "SE", degrees = 135, cardinal = false },
    { label = "S", degrees = 180, cardinal = true },
    { label = "SW", degrees = 225, cardinal = false },
    { label = "W", degrees = 270, cardinal = true },
    { label = "NW", degrees = 315, cardinal = false },
}

local function isSecret(value)
    if type(issecretvalue) ~= "function" then
        return false
    end

    local ok, result = pcall(issecretvalue, value)
    return ok and result or false
end

-- P0480: ordinary native unit tokens can establish live NPC presence without
-- selecting a target. Nameplate tokens are observed by lifecycle events only;
-- no global nameplate/soft-target settings are changed by Logres. Never store
-- a raw GUID or use secret-capable values as table keys.
local visibleNameplateUnits = {}

-- The provider still has only X/Y. A live, matching template ID with an
-- ordinary native range result permits the existing 3/4yd center hysteresis,
-- but does NOT provide a verified exact 3D distance or floor. Missing or
-- restricted native data remains map-only, not an automatic center claim.
local function readNearbyNPCIDs()
    local ids, proofSources, refused = {}, {}, {}
    local getGUID, inRange = _G.UnitGUID, _G.CheckInteractDistance
    local combatGate = _G.InCombatLockdown
    if type(getGUID) ~= "function" or type(inRange) ~= "function"
        or type(combatGate) ~= "function" then return ids, proofSources, refused end
    -- Retain P0477's conservative restricted-call combat gate.
    local lockOK, locked = pcall(combatGate)
    if not lockOK or isSecret(locked) or locked ~= false then
        return ids, proofSources, refused
    end
    local function consider(unit, source)
        local guidOK, guid = pcall(getGUID, unit)
        if guidOK and not isSecret(guid) and type(guid) == "string" then
            local raw = string.match(guid,
                "^Creature%-[^%-]+%-[^%-]+%-[^%-]+%-[^%-]+%-(%d+)%-")
            local id = raw and tonumber(raw)
            if id and id > 0 then
                local rangeOK, close = pcall(inRange, unit, 3)
                if rangeOK and not isSecret(close) and close == true then
                    if not ids[id] then proofSources[id] = source end
                    ids[id] = true
                    refused[id] = nil
                elseif rangeOK and not isSecret(close) and close == false and not ids[id] then
                    refused[id] = true
                end
            end
        end
    end
    -- softinteract is a native proximity-selected NPC without a hard target.
    -- It is optional and depends on the user's existing client settings.
    for _, unit in ipairs({"softinteract", "npc", "mouseover", "target"}) do
        consider(unit, unit)
    end
    -- Only event-observed nameplates; avoid an unconditional 40-token sweep
    -- on the existing 0.15s compass update. Neither nameplates nor unit
    -- identity reads are forced when the client has not exposed a token.
    if type(visibleNameplateUnits) == "table" then
        for unit in pairs(visibleNameplateUnits) do
            consider(unit, "nameplate")
        end
    end
    return ids, proofSources, refused
end

-- P0482: probable compass-only arrival uses 2/3yd hysteresis; native
-- confirmed arrival retains 3/4yd. Both are planar map-distance policies,
-- never an assertion of actual 3D proximity or floor. No client reads here.
local function chooseNPCArrivalLock(candidates, previous, mapID)
    local held, best
    local holdLimit = previous and previous.source == "native" and 4 or 3
    for _, item in ipairs(candidates) do
        if item.arrivalKey and not item.arrivalRejected and type(item.name) == "string" and item.name ~= ""
            and type(item.distance) == "number" and item.distance >= 0 then
            if previous and previous.mapID == mapID
                and previous.key == item.arrivalKey and item.distance < holdLimit then
                held = item
            end
            local nativeArrival = item.liveProof == true
            local canAcquire = (nativeArrival and item.distance <= 3)
                or (not nativeArrival and item.distance <= 2 and item.arrivalMagnitude <= 8)
            if canAcquire then
                if not best or (nativeArrival and best.liveProof ~= true)
                    or (item.liveProof == best.liveProof and (
                        item.distance < best.distance or (item.distance == best.distance
                            and item.arrivalKey < best.arrivalKey))) then
                    best = item
                end
            end
        end
    end
    local selected = held or best
    if not selected then return nil, nil, previous and "released" or "none" end
    -- A fresh positive native observation can promote an already-held
    -- estimate, but losing the token does not demote a native lock.
    local source = selected.liveProof == true and "native"
        or held and previous.source or "compass-estimate"
    return selected, {key=selected.arrivalKey, mapID=mapID, source=source,
        npcID=selected.npcID}, held and "held" or "acquired"
end

-- A focus label may format only already-sanitized, same-map yard values.
-- An unknown map basis never becomes an estimated or fabricated number.
local function ordinaryFocusedDistance(distance)
    if isSecret(distance) then return nil end
    if type(distance) ~= "number" or distance ~= distance
        or distance < 0 or distance == math.huge then return nil end
    return distance
end

-- Presentation-only identity formatting. Names originate in ordinary native /
-- optional provider rows; missing, secret or empty names never become "nil".
-- A bracketed role describes the source's type, NOT current availability.
local function focusedIdentity(name, role)
    if isSecret(name) or isSecret(role) then return nil end
    if type(name) ~= "string" or type(role) ~= "string"
        or not string.find(name, "%S") then return nil end
    return name .. " [" .. role .. "]"
end

-- Both the inert art fixture and live focused candidates use this renderer.
local function showFocusedMarkerLabel(label, name, distance, magnitude)
    local yards = ordinaryFocusedDistance(distance)
    local text = yards and (tostring(math.floor(yards + 0.5)) .. " yd")
        or "distance unavailable"
    label:SetText(name .. " - " .. text)
    local fade = 1 - math.min(8, math.abs(magnitude)) / 8
    label:SetAlpha(fade * fade)
    label:Show()
    return yards
end

-- Provider coordinates are horizontal-only. Keep the accepted label style;
-- withhold an unproven point-blank yard number rather than changing the
-- entire compass vocabulary or appending an approximation prefix.
local function showProviderMapLabel(label, name, distance, magnitude, liveProof)
    local yards = ordinaryFocusedDistance(distance)
    if liveProof or (yards and yards >= 4) then
        return showFocusedMarkerLabel(label, name, yards, magnitude)
    end
    label:SetText(name)
    local fade = 1 - math.min(8, math.abs(magnitude)) / 8
    label:SetAlpha(fade * fade)
    label:Show()
    return nil
end

local function normalizeRelativeDegrees(value)
    return ((value + 180) % 360) - 180
end

local function headingFromFacing(facing)
    return (360 - math.deg(facing)) % 360
end

local function edgeFadeForMagnitude(magnitude)
    if magnitude <= EDGE_FADE_START then
        return 1
    end

    if magnitude >= VISIBLE_HALF_ANGLE then
        return 0
    end

    return math.max(
        0,
        (VISIBLE_HALF_ANGLE - magnitude)
            / (VISIBLE_HALF_ANGLE - EDGE_FADE_START)
    )
end

local function manualWaypointScaleForMagnitude(magnitude)
    if magnitude >= MANUAL_FOCUS_ANGLE then
        return 1
    end

    local focus =
        1 - (magnitude / MANUAL_FOCUS_ANGLE)

    return 1 + focus * (MANUAL_FOCUS_SCALE - 1)
end

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function interpolateDepthScale(
    ratio,
    startRatio,
    endRatio,
    startScale,
    endScale
)
    local span = endRatio - startRatio

    if span <= 0 then
        return startScale
    end

    local progress = (ratio - startRatio) / span
    return startScale + progress * (endScale - startScale)
end

local function manualWaypointDepthScaleForDistance(distanceYards, viewRadiusYards)
    if type(distanceYards) ~= "number"
        or type(viewRadiusYards) ~= "number"
        or viewRadiusYards <= 0
    then
        return 1, nil, nil
    end

    local ratio = distanceYards / viewRadiusYards

    if ratio <= MANUAL_DEPTH_CLOSE_RADIUS_FACTOR then
        return MANUAL_DEPTH_CLOSE_SCALE, "close", ratio
    end

    if ratio <= MANUAL_DEPTH_NEAR_RADIUS_FACTOR then
        return interpolateDepthScale(
            ratio,
            MANUAL_DEPTH_CLOSE_RADIUS_FACTOR,
            MANUAL_DEPTH_NEAR_RADIUS_FACTOR,
            MANUAL_DEPTH_CLOSE_SCALE,
            MANUAL_DEPTH_NEAR_SCALE
        ), "near", ratio
    end

    if ratio <= MANUAL_DEPTH_MEDIUM_RADIUS_FACTOR then
        return interpolateDepthScale(
            ratio,
            MANUAL_DEPTH_NEAR_RADIUS_FACTOR,
            MANUAL_DEPTH_MEDIUM_RADIUS_FACTOR,
            MANUAL_DEPTH_NEAR_SCALE,
            MANUAL_DEPTH_MEDIUM_SCALE
        ), "medium", ratio
    end

    if ratio <= MANUAL_DEPTH_FAR_RADIUS_FACTOR then
        return interpolateDepthScale(
            ratio,
            MANUAL_DEPTH_MEDIUM_RADIUS_FACTOR,
            MANUAL_DEPTH_FAR_RADIUS_FACTOR,
            MANUAL_DEPTH_MEDIUM_SCALE,
            MANUAL_DEPTH_FAR_SCALE
        ), "far", ratio
    end

    return MANUAL_DEPTH_FAR_SCALE, "far", ratio
end

local function readVectorXY(value)
    if value == nil then
        return nil, nil, "position-unavailable"
    end

    if isSecret(value) then
        return nil, nil, "position-secret"
    end

    local x
    local y

    if type(value.GetXY) == "function" then
        local ok
        ok, x, y = pcall(value.GetXY, value)

        if not ok then
            return nil, nil, "position-getxy-failed"
        end
    else
        x = value.x
        y = value.y
    end

    if isSecret(x) or isSecret(y) then
        return nil, nil, "position-component-secret"
    end

    if type(x) ~= "number" or type(y) ~= "number" then
        return nil, nil, "position-component-invalid"
    end

    return x, y, nil
end

local Compass = Logres:RegisterModule("Compass", {
    OnInitialize = function(self)
        self.moduleEnabled = false
        self.policyEligible = false
        self.immersionEnabled = false
        self.context = "unknown"

        self.facingAPIAvailable = type(GetPlayerFacing) == "function"
        self.facingAvailable = false
        self.presentationActive = false
        self.headingDegrees = nil
    self.arrivalHeadingSamples = {}
    self.arrivalHeadingMapID = nil

        self.waypointAPIAvailable = false
        self.waypointEventRegistered = false
        self.waypointSourcePresent = false
        self.waypointBearingAvailable = false
        self.waypointBearingDegrees = nil
        self.waypointRelativeDegrees = nil
        self.waypointMarkerShown = false
        self.waypointMapID = nil
        self.waypointSourceMapID = nil
        self.waypointDistanceAPIAvailable = false
        self.waypointDistanceAvailable = false
        self.waypointDistanceYards = nil
        self.waypointViewRadiusAPIAvailable = false
        self.waypointViewRadiusAvailable = false
        self.waypointViewRadiusYards = nil
        self.waypointDistanceRadiusRatio = nil
        self.waypointDepthBand = nil
        self.waypointDepthScale = 1
        self.waypointRenderScale = nil
        self.waypointElapsed = 0
        self.corpseAPIAvailable = false
        self.corpseEventRegistered = false
        self.corpseSourcePresent = false
        self.corpseMarkerShown = false
        self.corpseBearingDegrees = nil
        self.corpseRelativeDegrees = nil
        self.corpseMapID = nil
        self.corpseDistanceYards = nil
        self.corpseEdgeCued = false
        self.corpseMarkerOffset = nil
        self.corpseSampleCount = 0
        self.corpseSecretDeferrals = 0
        self.lastCorpseReason = "initialize"
        self.lastWaypointDistanceReason = "initialize"
        self.lastWaypointDistanceError = nil
        self.lastWaypointDepthReason = "initialize"
        self.lastWaypointDepthError = nil
        self.lastWaypointReason = "initialize"
        self.lastWaypointError = nil

        self.artworkPreview = false
        self.artworkPreviewShown = false
        self.availableQuestPoiShown = 0
        self.availableQuestPoiCandidates = 0
        self.serviceNearCenteredCandidates = 0
        self.serviceNearProofSoftInteract = 0
        self.serviceNearProofNameplate = 0
        self.serviceNearProofOther = 0
        self.nameplateEventRegistered = false
        self.serviceNearUnverifiedHidden = 0
        self.providerNearUnverifiedHidden = 0
        self.serviceNearMapOnlyCandidates = 0
        self.serviceNearMapOnlyShown = 0
        self.providerNearMapOnlyCandidates = 0
        self.serviceNearMapFallbackShown = false
        self.serviceNearBearings = {}
        self.serviceBearingMapID = nil
        self.serviceNearBearingHeld = 0
        self.availableQuestPoiReason = "initialize"
        self.focusedMarkerKind = nil
        self.focusedMarkerDistanceAvailable = false
        self.focusedMarkerDistanceYards = nil
        self.questDestinationShown = 0
        self.questDestinationCandidates = 0
        self.questTurnInFallbackCandidates = 0
        self.trackingShown = 0
        self.trackingCandidates = 0
        self.dbServiceCandidateShown = 0
        self.dbServiceCandidateCount = 0
        self.dbServiceStatus = "not-started"
        self.poiSizeShown = 0
        self.dbHistoricalQuestExcluded = 0
        self.poiCollisionHiddenCount = 0
        self.poiSizeMin = nil
        self.poiSizeMax = nil
        self.updateActive = false
        self.elapsed = 0
        self.lastReason = "initialize"
        self.lastError = nil

        local frame = CreateFrame("Frame", "LogresCompassFrame", UIParent)
        frame:SetSize(COMPASS_WIDTH, COMPASS_HEIGHT)
        frame:SetPoint("TOP", UIParent, "TOP", 0, -48)
        Logres.Layout.Bind(frame, "navigation", "TOP", "TOP")
        frame:SetFrameStrata("BACKGROUND")
        frame:EnableMouse(false)
        frame:Hide()

        local baseline = frame:CreateTexture(nil, "BACKGROUND")
        baseline:SetSize(TAPE_WIDTH, BASELINE_HEIGHT)
        baseline:SetPoint("CENTER", frame, "CENTER", 0, TAPE_Y)
        baseline:SetTexture(compassAssets.baseline)

        local center = frame:CreateTexture(nil, "OVERLAY")
        center:SetSize(CENTER_WIDTH, CENTER_HEIGHT)
        center:SetPoint("BOTTOM", frame, "CENTER", 0, TAPE_Y)
        center:SetTexture(compassAssets.center)

        local waypointMarker = frame:CreateTexture(nil, "OVERLAY")
        waypointMarker:SetSize(MANUAL_WIDTH, MANUAL_HEIGHT)
        waypointMarker:SetTexture(compassAssets.manualWaypoint)
        waypointMarker:SetAlpha(MANUAL_ALPHA)
        waypointMarker:Hide()

        local corpseMarker = frame:CreateTexture(nil, "OVERLAY")
        corpseMarker:SetSize(CORPSE_WIDTH, CORPSE_HEIGHT)
        local atlasOK = false
        if type(corpseMarker.SetAtlas) == "function" then
            atlasOK = pcall(corpseMarker.SetAtlas, corpseMarker,
                "Navigation-Tombstone-Icon")
        end
        if not atlasOK then
            corpseMarker:SetTexture(compassAssets.corpseFallback or compassAssets.manualWaypoint)
            corpseMarker:SetVertexColor(0.77, 0.82, 0.94, 1)
        end
        corpseMarker:SetAlpha(CORPSE_ALPHA)
        corpseMarker:Hide()

        self.frame = frame
        self.baseline = baseline
        self.centerMarker = center
        self.waypointMarker = waypointMarker
        self.corpseMarker = corpseMarker
        -- Three inert role glyphs: no invented world positions. The same
        -- tape reservation helper places these and all live candidate roles.
        self.artworkPreviewMarkers = {}
        local roles = {
            { "questDestination", compassAssets.questDestination, questStyle, "CENTER", 0, TAPE_Y },
            { "localPOI", compassAssets.localPOI, poiStyle, "CENTER", -75, TAPE_Y },
            { "tracking", compassAssets.tracking, trackingStyle, "CENTER", 113, TAPE_Y },
        }
        self.artworkPreviewRoles = roles
        for index = 1, #roles do
            local role = roles[index]
            local glyph = frame:CreateTexture(nil, "OVERLAY")
            glyph:SetTexture(role[2])
            glyph:SetSize(role[3].width or 9, role[3].height or 9)
            glyph:SetPoint(role[4], frame, "CENTER", role[5], role[6])
            glyph:SetAlpha(role[3].alpha or 0.90)
            glyph:Hide()
            self.artworkPreviewMarkers[role[1]] = glyph
        end
        local previewCaption = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        previewCaption:SetPoint("TOP", frame, "BOTTOM", 0, -2)
        previewCaption:SetText("COMPASS ART PREVIEW · NOT LIVE NAVIGATION")
        previewCaption:SetTextColor(0.84, 0.73, 0.56, 0.90)
        previewCaption:Hide()
        self.artworkPreviewCaption = previewCaption
        -- P0220: live, source-backed *local POI* glyphs; no new controls or
        -- use of the Blizzard map canvas or its protected pin presentation.
        self.availableQuestPoiMarkers = {}
        for index = 1, 8 do
            local glyph = frame:CreateTexture(nil, "OVERLAY")
            glyph:SetTexture(compassAssets.localPOI)
            glyph:SetSize(poiStyle.width or 9, poiStyle.height or 9)
            glyph:SetAlpha(poiStyle.alpha or 0.90)
            glyph:Hide()
            self.availableQuestPoiMarkers[index] = glyph
        end
        local poiFocus = frame:CreateFontString(
            nil, "OVERLAY", "GameFontHighlightSmall"
        )
        poiFocus:SetPoint("TOP", frame, "CENTER", 0, -15)
        poiFocus:SetTextColor(0.94, 0.86, 0.69, 0.95)
        poiFocus:SetShadowColor(0.01, 0.01, 0.01, 0.95)
        poiFocus:SetShadowOffset(1, -1)
        poiFocus:Hide()
        self.availableQuestPoiFocus = poiFocus
        -- Independent finite service pool: flight masters qualify even if an
        -- NPC has NEVER offered a quest and the quest POI pool is full.
        self.serviceMarkers = {}
        for index = 1, 32 do
            local glyph = frame:CreateTexture(nil, "OVERLAY")
            glyph:SetTexture(compassAssets.localPOI)
            glyph:SetSize(poiStyle.width or 9, poiStyle.height or 9)
            glyph:SetAlpha((poiStyle.alpha or 0.90) * 0.65)
            glyph:Hide()
            self.serviceMarkers[index] = glyph
        end
        self.questDestinationMarkers = {}
        for index=1,4 do
            local glyph=frame:CreateTexture(nil,"OVERLAY")
            glyph:SetTexture(compassAssets.questDestination)
            glyph:SetSize(questStyle.width or 14,questStyle.height or 22)
            glyph:SetAlpha(questStyle.alpha or 0.95)
            glyph:Hide()
            self.questDestinationMarkers[index]=glyph
        end
        self.trackingMarkers = {}
        for index=1,4 do
            local glyph=frame:CreateTexture(nil,"OVERLAY")
            glyph:SetTexture(compassAssets.tracking)
            glyph:SetSize(trackingStyle.width or 8,trackingStyle.height or 8)
            glyph:SetAlpha(trackingStyle.alpha or 0.86)
            glyph:Hide()
            self.trackingMarkers[index]=glyph
        end
        self.directionWidgets = {}

        for index = 1, #DIRECTIONS do
            local definition = DIRECTIONS[index]

            local tick = frame:CreateTexture(nil, "ARTWORK")

            if definition.cardinal then
                tick:SetSize(
                    CARDINAL_TICK_WIDTH,
                    CARDINAL_TICK_HEIGHT
                )
                tick:SetTexture(compassAssets.cardinalTick)
            else
                tick:SetSize(
                    INTERCARDINAL_TICK_WIDTH,
                    INTERCARDINAL_TICK_HEIGHT
                )
                tick:SetTexture(compassAssets.intercardinalTick)
            end

            local label = frame:CreateFontString(
                nil,
                "OVERLAY",
                definition.cardinal
                    and "GameFontNormal"
                    or "GameFontHighlightSmall"
            )
            label:SetText(definition.label)

            local labelColor =
                definition.cardinal
                and CARDINAL_LABEL_COLOR
                or INTERCARDINAL_LABEL_COLOR

            label:SetTextColor(
                labelColor[1],
                labelColor[2],
                labelColor[3],
                labelColor[4]
            )
            -- Shadow changes glyph legibility only; tick bearings, placement,
            -- fade math and screen-space geometry remain untouched.
            local shadowColor =
                definition.cardinal and cardinalShadow or intercardinalShadow
            label:SetShadowColor(
                shadowColor[1], shadowColor[2],
                shadowColor[3], shadowColor[4]
            )
            label:SetShadowOffset(
                labelShadowOffset[1], labelShadowOffset[2]
            )

            self.directionWidgets[index] = {
                definition = definition,
                tick = tick,
                label = label,
            }
        end

        local waypointEventFrame = CreateFrame("Frame")
        local registered = pcall(
            waypointEventFrame.RegisterEvent,
            waypointEventFrame,
            "USER_WAYPOINT_UPDATED"
        )

        self.waypointEventRegistered = registered and true or false

        waypointEventFrame:SetScript("OnEvent", function(_, event)
            if not self.moduleEnabled or not self.policyEligible then
                return
            end

            self:RefreshWaypointBearing(event)
        end)

        self.waypointEventFrame = waypointEventFrame

        -- Death events only resample the addon-owned corpse cue. Ghost travel
        -- otherwise shares the existing 0.15s compass destination sampler.
        local corpseEventFrame = CreateFrame("Frame")
        local corpseRegistered = true
        for _, event in ipairs({"PLAYER_DEAD", "PLAYER_ALIVE",
                "PLAYER_UNGHOST", "PLAYER_ENTERING_WORLD"}) do
            local ok = pcall(corpseEventFrame.RegisterEvent, corpseEventFrame, event)
            corpseRegistered = corpseRegistered and ok
        end
        self.corpseEventRegistered = corpseRegistered
        corpseEventFrame:SetScript("OnEvent", function(_, event)
            if not self.moduleEnabled or not self.policyEligible then return end
            self:RefreshCorpseBearing(event)
            self:RefreshAvailableQuestPOIs(event)
        end)
        self.corpseEventFrame = corpseEventFrame

        -- Read-only lifecycle; do not inspect or mutate Blizzard nameplates.
        local nameplateFrame = CreateFrame("Frame")
        local addedOK = pcall(nameplateFrame.RegisterEvent,
            nameplateFrame, "NAME_PLATE_UNIT_ADDED")
        local removedOK = pcall(nameplateFrame.RegisterEvent,
            nameplateFrame, "NAME_PLATE_UNIT_REMOVED")
        self.nameplateEventRegistered = addedOK and removedOK
        nameplateFrame:SetScript("OnEvent", function(_, event, unit)
            if isSecret(unit) or type(unit) ~= "string" then return end
            local index = tonumber(string.match(unit, "^nameplate(%d+)$"))
            if not index or index < 1 or index > 40 then return end
            if event == "NAME_PLATE_UNIT_ADDED" then
                visibleNameplateUnits[unit] = true
            elseif event == "NAME_PLATE_UNIT_REMOVED" then
                visibleNameplateUnits[unit] = nil
            end
        end)
        self.nameplateEventFrame = nameplateFrame

        self.motionDriver = CreateFrame("Frame", nil, UIParent)
        self.motionDriver:Show()
        self.onUpdateHandler = function(_, elapsed)
            self:OnUpdate(elapsed)
        end
    end,

    OnEnable = function(self)
        self.moduleEnabled = true

        self:SubscribeState(function()
            self:ReconcilePolicy("state")
        end)

        self:SubscribePreferences(function()
            self:ReconcilePolicy("preference")
        end)
        self:OwnCleanup(Logres:SubscribeAmbientNPCPreferences(function()
            self:RefreshAvailableQuestPOIs("ambient-preference")
        end))

        self:ReconcilePolicy("enable")
    end,

    OnDisable = function(self)
        self.moduleEnabled = false
        self.policyEligible = false
        self:SetUpdateActive(false)
        self.artworkPreview = false
        self:ClearWaypointPresentation("module-disabled")
        self:ClearCorpsePresentation("module-disabled")
        self:ClearPresentation("module-disabled")
        self.serviceNearBearings = {}
        self.serviceBearingMapID = nil
    end,
})

function Compass:UpdateArtworkPreview()
    local shown = self.artworkPreview == true
        and self.policyEligible == true
        and self.presentationActive == true
    if self.artworkPreviewShown == shown then
        return
    end
    self.artworkPreviewShown = shown
    local occupied = {}
    for _, role in ipairs(self.artworkPreviewRoles) do
        local glyph = self.artworkPreviewMarkers[role[1]]
        local free = reserveMarkerBearing(role[5], role[3].width or 9, occupied)
        if free then
            glyph:ClearAllPoints()
            glyph:SetPoint("CENTER", self.frame, "CENTER", role[5], TAPE_Y)
        end
        glyph:SetShown(shown and free)
    end
    self.artworkPreviewCaption:SetShown(shown)
    if shown then
        -- Synthetic yards on the same real text widget and formatting path.
        showFocusedMarkerLabel(self.availableQuestPoiFocus,
            "Quest destination [quest]", 125, 0)
    else
        self.availableQuestPoiFocus:Hide()
    end
end

-- Source and eligibility are handled by NavigationSourceProbe. Compass
-- consumes only ordinary, addon-owned snapshots; a heading/POI marker is
-- never reconstructed from Blizzard secret/protected view-state objects.
function Compass:ClearAvailableQuestPOIs(reason)
    self.npcArrivalLock = nil
    self.npcArrivalLockActive = false
    self.npcArrivalLockSource = "none"
    self.npcArrivalLockTransition = reason or "cleared"
    self.npcArrivalLockNPCID = nil
    self.npcArrivalLockMapDistanceYards = nil
    self.npcArrivalLockRendered = false
    self.availableQuestPoiShown = 0
    self.availableQuestPoiCandidates = 0
    self.serviceNearCenteredCandidates = 0
    self.serviceNearProofSoftInteract = 0
    self.serviceNearProofNameplate = 0
    self.serviceNearProofOther = 0
    self.serviceNearUnverifiedHidden = 0
    self.providerNearUnverifiedHidden = 0
    self.serviceNearMapOnlyCandidates = 0
    self.serviceNearMapOnlyShown = 0
    self.providerNearMapOnlyCandidates = 0
    self.serviceNearMapFallbackShown = false
    self.serviceNearBearingHeld = 0
    self.availableQuestPoiReason = reason or "source-unavailable"
    self.dbNearbyStatus = "unavailable"
    self.dbNearbyCount = 0
    self.dbCandidateShown = 0
    self.dbServiceStatus = "unavailable"
    self.dbServiceCandidateCount = 0
    self.dbServiceCandidateShown = 0
    self.poiSizeShown = 0
    self.dbHistoricalQuestExcluded = 0
    self.dbNativeOfferCount = 0
    self.nativeCurrentQuestOffers = nil
    self.dbConfirmedQuestCandidates = 0
    self.dbEligibilityQuestCandidates = 0
    self.dbDualRoleServiceSuppressed = 0
    self.npcArrivalRotationRecovered = false
    self.poiCollisionHiddenCount = 0
    self.poiSizeMin = nil
    self.poiSizeMax = nil
    self.questDestinationShown = 0
    self.questDestinationCandidates = 0
    self.questTurnInFallbackCandidates = 0
    self.focusedQuestID = nil
    self.focusedQuestDistanceYards = nil
    self.focusedQuestRenderScale = nil
    self.focusedQuestDepthBand = nil
    self.focusedMarkerKind = nil
    self.focusedMarkerDistanceAvailable = false
    self.focusedMarkerDistanceYards = nil
    self.trackingShown = 0
    self.trackingCandidates = 0
    for _, pool in ipairs({self.availableQuestPoiMarkers,self.questDestinationMarkers,self.trackingMarkers,self.serviceMarkers}) do
        for index=1,#pool do pool[index]:Hide() end
    end
    if self.artworkPreview ~= true then
        self.availableQuestPoiFocus:Hide()
    end
end

function Compass:RefreshAvailableQuestPOIs(reason)
    local previousNPCArrival = self.npcArrivalLock
    self:ClearAvailableQuestPOIs("source-unavailable")
    if not self.policyEligible or not self.presentationActive
        or type(self.headingDegrees) ~= "number"
        or self.artworkPreview == true then return end
    local source = Logres:GetModule("NavigationSourceProbe")
    if not source or source.moduleEnabled ~= true
        or type(source.currentMapID) ~= "number"
        or type(source.mapWidth) ~= "number"
        or type(source.mapHeight) ~= "number"
        or source.mapWidth <= 0 or source.mapHeight <= 0
        or type(source.availableQuestRows) ~= "table"
    then self.availableQuestPoiReason = "source-not-ready"; return end
    if not C_Map or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function"
    then self.availableQuestPoiReason = "map-api-unavailable"; return end
    local okMap,mapID=pcall(C_Map.GetBestMapForUnit,"player")
    if not okMap or isSecret(mapID) or type(mapID)~="number"
        or mapID~=source.currentMapID
    then self.availableQuestPoiReason="map-mismatch-or-secret"; return end
    local okPlayer,position=pcall(C_Map.GetPlayerMapPosition,mapID,"player")
    if not okPlayer then self.availableQuestPoiReason="player-position-call-failed"; return end
    local px,py,vectorError=readVectorXY(position)
    if vectorError then self.availableQuestPoiReason=vectorError; return end
    local radius
    if C_Minimap and type(C_Minimap.GetViewRadius)=="function" then
        local okRadius, value=pcall(C_Minimap.GetViewRadius)
        if okRadius and not isSecret(value) and type(value)=="number"
            and value>0 then radius=value end
    end
    local ambient = Logres.GetAmbientNPCPolicy and Logres:GetAmbientNPCPolicy()
        or {radius = 50, enabled = {}}
    local localPOIs,majorQuests,tracked={},{},{}
    local services={}
    -- SourceProbe sampled a non-secret, ordinary super-track ID. A missing
    -- focus is not permission to silently choose the nearest other quest.
    local focusedQuestID = source.superTrackedQuestID
    if type(focusedQuestID) ~= "number" or focusedQuestID <= 0 then
        focusedQuestID = nil
    end
    self.focusedQuestID = focusedQuestID
    -- QuestieDB records historical quest starts, never current NPC offers.
    -- Only already-sanitized native current-map quest-start candidates may
    -- corroborate an optional provider location. No native APIs are read here.
    local nativeCurrentQuestOffers = {}
    if type(source.questMapRows) == "table" then
        for index = 1, #source.questMapRows do
            local row = source.questMapRows[index]
            if type(row) == "table" and row.role == "poi"
                and type(row.questID) == "number" and row.questID > 0 then
                nativeCurrentQuestOffers[row.questID] = true
            end
        end
    end
    for index = 1, #source.availableQuestRows do
        local row = source.availableQuestRows[index]
        if type(row) == "table" and row.eligible == true
            and type(row.questID) == "number" and row.questID > 0 then
            nativeCurrentQuestOffers[row.questID] = true
        end
    end
    for _ in pairs(nativeCurrentQuestOffers) do
        self.dbNativeOfferCount = (self.dbNativeOfferCount or 0) + 1
    end
    self.nativeCurrentQuestOffers = nativeCurrentQuestOffers
    local previousNearQuest = self.nearQuestCenterKeys or {}
    -- A map transition cannot reuse headings from the prior zone. Retain
    -- this local inside the provider-candidate decision scope.
    local arrivalHeadings = self.arrivalHeadingMapID == mapID
        and (self.arrivalHeadingSamples or {}) or {}
    self.arrivalHeadingMapID = mapID
    self.arrivalHeadingSamples = {self.headingDegrees}
    local nearQuestCenterKeys = {}
    -- Hold only an already-observed provider world bearing inside the
    -- unreliable 4-yard planar radius, never a live unit token or elevation.
    local priorServiceBearings = self.serviceBearingMapID == mapID
        and (self.serviceNearBearings or {}) or {}
    local nextServiceBearings = {}
    self.serviceNearBearingHeld = 0
    -- Read only ordinary, live unit identity/range; no retained unit tokens.
    local nearbyLiveNPCIDs, nearbyProofSources, nearbyRefusedNPCIDs = readNearbyNPCIDs()
    nearbyRefusedNPCIDs = nearbyRefusedNPCIDs or {}
    self.serviceNearCenteredCandidates = 0
    self.serviceNearProofSoftInteract = 0
    self.serviceNearProofNameplate = 0
    self.serviceNearProofOther = 0
    self.serviceNearUnverifiedHidden = 0
    self.providerNearUnverifiedHidden = 0
    self.serviceNearMapOnlyCandidates = 0
    self.serviceNearMapOnlyShown = 0
    self.providerNearMapOnlyCandidates = 0
    self.serviceNearMapFallbackShown = false
    self.dbConfirmedQuestCandidates = 0
    self.dbEligibilityQuestCandidates = 0
    self.dbDualRoleServiceSuppressed = 0
    self.npcArrivalRotationRecovered = false
    local seenQuest={}
    local function add(row,role,key)
        if type(row)~="table" then return end
        local ambientNPC = role == "service" or (role == "poi"
            and type(row.questID) == "number" and row.questID > 0)
        if ambientNPC and ambient.enabled[role == "service" and row.serviceKind or "quest"] == false then
            return
        end
        local dx,dy
        if row.potential == true then
            -- Provider canonical-map positions have already been compared to
            -- the player in that same canonical map's world-yard frame.
            if type(row.dxYards)~="number" or type(row.dyYards)~="number" then return end
            dx,dy=row.dxYards,row.dyYards
        else
            if type(row.x)~="number" or type(row.y)~="number"
                or row.x<0 or row.x>1 or row.y<0 or row.y>1 then return end
            dx=(row.x-px)*source.mapWidth
            dy=(row.y-py)*source.mapHeight
        end
        local distance=math.sqrt(dx*dx+dy*dy)
        local cap=ambientNPC and ambient.radius
            or (radius and (role=="quest" and radius*8 or radius))
        if not cap or distance>cap then return end
        -- Native quest/POI markers retain their accepted 3/4yd hysteresis.
        -- QuestieDB NPC spawn positions are planar. A 2D radius cannot prove
        -- the NPC isn't on another floor, even when it reads 0-3 yards.
        local questLinked = role=="quest" or (type(row.questID)=="number" and row.questID>0)
        local nearKey = tostring(role) .. ":" .. tostring(key)
        local wasNear = previousNearQuest[nearKey] == true
        local serviceNPC = role == "service"
            and not isSecret(row.npcID)
            and type(row.npcID) == "number" and row.npcID > 0
        local providerNPC = row.potential == true
            and not isSecret(row.npcID)
            and type(row.npcID) == "number" and row.npcID > 0
        local liveProof = providerNPC and nearbyLiveNPCIDs[row.npcID] == true
        local uncertainNearNPC = providerNPC and distance < 4 and not liveProof
        if uncertainNearNPC then
            -- Retain this X/Y observation without declaring a live NPC or a
            -- verified floor. P0477's early return made close service NPCs
            -- disappear altogether in session 159 incidents 16476-16482.
            self.providerNearMapOnlyCandidates = self.providerNearMapOnlyCandidates + 1
            if serviceNPC then
                self.serviceNearMapOnlyCandidates = self.serviceNearMapOnlyCandidates + 1
            end
        end
        local centered = questLinked and not uncertainNearNPC and row.historicalTurnIn~=true
            and (distance<=3 or (wasNear and distance<4))
        if serviceNPC and liveProof
            and (distance<=3 or (wasNear and distance<4)) then
            centered = true
            self.serviceNearCenteredCandidates = self.serviceNearCenteredCandidates + 1
            local proof = nearbyProofSources[row.npcID]
            if proof == "softinteract" then
                self.serviceNearProofSoftInteract = self.serviceNearProofSoftInteract + 1
            elseif proof == "nameplate" then
                self.serviceNearProofNameplate = self.serviceNearProofNameplate + 1
            else
                self.serviceNearProofOther = self.serviceNearProofOther + 1
            end
        end
        if centered then nearQuestCenterKeys[nearKey] = true end
        local bearing=(math.deg(math.atan2(dx,-dy))+360)%360
        local arrivalMagnitude = math.abs(normalizeRelativeDegrees(bearing-self.headingDegrees))
        local rotationRecovered = false
        if providerNPC and not liveProof and distance <= 2 then
            -- All angles are addon-owned samples; bounded sweeps only. Never
            -- use a hidden frame state, assumed floor or previous zone.
            local lastHeading
            for sampleIndex=1,#arrivalHeadings do
                local sample = arrivalHeadings[sampleIndex]
                if type(sample) == "number" then
                    local sampled = math.abs(normalizeRelativeDegrees(bearing - sample))
                    if sampled <= 8 and sampled < arrivalMagnitude then
                        arrivalMagnitude, rotationRecovered = sampled, true
                    end
                    if lastHeading then
                        local swept = normalizeRelativeDegrees(sample - lastHeading)
                        local from = normalizeRelativeDegrees(bearing - lastHeading)
                        if math.abs(swept) <= 60 and math.abs(swept) > 8
                            and ((swept > 0 and from >= 0 and from <= swept)
                                or (swept < 0 and from <= 0 and from >= swept)) then
                            arrivalMagnitude, rotationRecovered = 0, true
                        end
                    end
                    lastHeading = sample
                end
            end
        end
        if serviceNPC and uncertainNearNPC then
            local held = priorServiceBearings[nearKey]
            if type(held) == "number" and held >= 0 and held < 360 then
                bearing = held
                self.serviceNearBearingHeld = self.serviceNearBearingHeld + 1
            end
            nextServiceBearings[nearKey] = bearing
        end
        local relative=normalizeRelativeDegrees(bearing-self.headingDegrees)
        if centered then relative=0 end
        local magnitude=math.abs(relative)
        if magnitude>VISIBLE_HALF_ANGLE then
            -- A prior lock survives facing changes only for its exact spawn.
            local priorKey = providerNPC and not isSecret(row.sourceX) and not isSecret(row.sourceY)
                and type(row.sourceX) == "number" and type(row.sourceY) == "number"
                and nearKey .. ":" .. tostring(row.sourceX) .. ":" .. tostring(row.sourceY)
            local priorHoldLimit = previousNPCArrival
                and previousNPCArrival.source == "native" and 4 or 3
            if not (previousNPCArrival and previousNPCArrival.mapID == mapID
                and previousNPCArrival.key == priorKey and distance < priorHoldLimit) then return end
        end
        local serviceStyle = role=="service" and SERVICE_MARKER_STYLE[row.serviceKind] or nil
        if role=="service" and not serviceStyle then return end
        local identityRole = serviceStyle and serviceStyle.role
            or (role == "tracking" and "tracking")
            or (questLinked and "quest") or "point of interest"
        local candidate={distance=distance,relative=relative,magnitude=magnitude,
            x=relative*PIXELS_PER_DEGREE,
            name=focusedIdentity(row.name, identityRole),
            potential=row.potential == true, sortKey=tostring(key), ambientNPC=ambientNPC,
            mapOnly=providerNPC, liveProof=liveProof, uncertainNear=uncertainNearNPC,
            arrivalMagnitude=arrivalMagnitude, rotationRecovered=rotationRecovered,
            currentQuestOffer=role=="poi" and type(row.questID)=="number"
                and type(self.nativeCurrentQuestOffers)=="table"
                and self.nativeCurrentQuestOffers[row.questID]==true
                or row.providerEligible == true,
            kind=role, serviceKind=role=="service" and row.serviceKind or nil,
            questGiver=role=="poi" and questLinked}
        -- A cached historical finisher is planar evidence, not native arrival proof.
        if row.historicalTurnIn==true then candidate.mapOnly=true end
        -- Only real provider spawn coordinates form an arrival identity.
        -- Unknown/secret/missing source positions do not acquire a latch.
        if providerNPC and not isSecret(row.sourceX) and not isSecret(row.sourceY)
            and type(row.sourceX) == "number" and type(row.sourceY) == "number"
            and row.sourceX >= 0 and row.sourceX <= 1
            and row.sourceY >= 0 and row.sourceY <= 1 then
            candidate.arrivalKey = nearKey .. ":" .. tostring(row.sourceX)
                .. ":" .. tostring(row.sourceY)
            candidate.npcID = row.npcID
            candidate.arrivalRejected = nearbyRefusedNPCIDs[row.npcID] == true and not liveProof
        end
        if role=="quest" then majorQuests[#majorQuests+1]=candidate
        elseif role=="tracking" then tracked[#tracked+1]=candidate
        elseif role=="service" then services[#services+1]=candidate
        else localPOIs[#localPOIs+1]=candidate end
        return true
    end
    -- QuestPOIMapInfo.isQuestStart is authoritative only with ordinary
    -- accepted/completed state already validated by NavigationSourceProbe.
    if type(source.questMapRows)=="table" then
        local mapRows=source.questMapRows
        local focus=Logres.QuestFocus
        if focus and type(focus.ReadTurnInRows)=="function" then
            local turnIns=focus:ReadTurnInRows(mapID,self.context=="instance")
            mapRows=focus:MergeTurnInRows(mapRows,turnIns)
        end
        for index=1,#mapRows do
            local row=mapRows[index]
            if row.role=="poi" or (
                row.role=="quest" and row.questID==focusedQuestID
                and focusedQuestID ~= nil
            ) then
                if add(row,row.role,"map"..tostring(row.questID)) then
                    seenQuest[row.questID]=true
                    if row.role=="quest" and row.readyForTurnIn==true and row.source then
                        self.questTurnInFallbackCandidates=self.questTurnInFallbackCandidates+1
                    end
                end
            end
        end
    end
    -- Earlier quest-line feed remains a fallback, deduped by quest ID.
    for index=1,#source.availableQuestRows do
        local row=source.availableQuestRows[index]
        if row.eligible==true and type(row.questID)=="number"
            and not seenQuest[row.questID] then
            if add(row,"poi","line"..tostring(row.questID)) then
                seenQuest[row.questID]=true
            end
        end
    end
    if type(source.areaPoiRows)=="table" then
        for index=1,#source.areaPoiRows do
            local row=source.areaPoiRows[index]
            add(row,"poi","area"..tostring(row.id or index))
        end
    end
    if type(source.vignetteRows)=="table" then
        for index=1,#source.vignetteRows do
            local row=source.vignetteRows[index]
            add(row,row.role=="tracking" and "tracking" or "poi","vignette"..tostring(index))
        end
    end
    -- Existing native positioned points always take precedence over a
    -- historical QuestieDB candidate in the finite eight-glyph pool.
    local db = Logres:GetModule("QuestieDBNearby")
    if db and db.moduleEnabled == true and type(db.GetNearbyRows) == "function" then
        local dbRows, dbStatus, serviceRows = db:GetNearbyRows(mapID,px,py,source.mapWidth,source.mapHeight,nativeCurrentQuestOffers)
        self.dbNearbyStatus = dbStatus
        self.dbServiceStatus = db.serviceStatus or "unavailable"
        self.dbDualRoleServiceSuppressed = db.serviceQuestDuplicates or 0
        local confirmedQuestNPCs = {}
        if type(dbRows) == "table" then
            self.dbNearbyCount = #dbRows
            for index=1,#dbRows do
                local row=dbRows[index]
                if type(row) == "table" and type(row.npcID)=="number" then
                    local firstConfirmed, unseenConfirmed
                    if type(row.questIDs) == "table" then
                        for qi=1,math.min(#row.questIDs,32) do
                            local qid = row.questIDs[qi]
                            if type(qid)=="number" and nativeCurrentQuestOffers[qid] == true then
                                if not firstConfirmed then firstConfirmed = qid end
                                if not seenQuest[qid] then unseenConfirmed = qid; break end
                            end
                        end
                    end
                    -- The row is Logres-owned per-refresh data, never the
                    -- QuestieDB provider's read-only source table.
                    row.questID = unseenConfirmed or firstConfirmed or row.questID
                    if nativeCurrentQuestOffers[row.questID] == true then
                        confirmedQuestNPCs[row.npcID] = true
                        self.dbConfirmedQuestCandidates = self.dbConfirmedQuestCandidates + 1
                        if not seenQuest[row.questID]
                            and add(row,"poi","db"..tostring(row.npcID)) then
                            seenQuest[row.questID]=true
                        end
                    elseif row.providerEligible == true and type(row.questID)=="number"
                        and row.questID > 0 then
                        -- Independently checked player-state requirements;
                        -- do not relabel this as a native map offer.
                        confirmedQuestNPCs[row.npcID] = true
                        self.dbEligibilityQuestCandidates = self.dbEligibilityQuestCandidates + 1
                        if not seenQuest[row.questID]
                            and add(row,"poi","eligible"..tostring(row.npcID)) then
                            seenQuest[row.questID]=true
                        end
                    else
                        self.dbHistoricalQuestExcluded = self.dbHistoricalQuestExcluded + 1
                    end
                end
            end
        end
        if type(serviceRows) == "table" then
            for index=1,#serviceRows do
                local row=serviceRows[index]
                if type(row)=="table" and type(row.npcID)=="number" then
                    if confirmedQuestNPCs[row.npcID] then
                        self.dbDualRoleServiceSuppressed = self.dbDualRoleServiceSuppressed + 1
                    else
                        add(row,"service","service"..tostring(row.npcID))
                    end
                end
            end
        end
    end
    -- P0481: select once after gathering, so provider order cannot steal focus.
    local arrivalCandidates = {}
    for _, pool in ipairs({services, localPOIs}) do
        for _, item in ipairs(pool) do arrivalCandidates[#arrivalCandidates + 1] = item end
    end
    local arrival, lock, transition = chooseNPCArrivalLock(
        arrivalCandidates, previousNPCArrival, mapID)
    self.npcArrivalLock = lock
    self.npcArrivalLockActive = lock ~= nil
    self.npcArrivalLockSource = lock and lock.source or "none"
    self.npcArrivalLockTransition = transition
    self.npcArrivalLockNPCID = lock and lock.npcID or nil
    self.npcArrivalLockMapDistanceYards = arrival and arrival.distance or nil
    if arrival then
        arrival.relative, arrival.magnitude, arrival.x = 0, 0, 0
        arrival.arrivalLocked = true
        self.npcArrivalRotationRecovered = arrival.rotationRecovered == true
        -- First within its existing family; native quest/waypoint priority stays.
        for _, pool in ipairs({services, localPOIs}) do
            for index, item in ipairs(pool) do
                if item == arrival then
                    table.remove(pool, index)
                    table.insert(pool, 1, item)
                    break
                end
            end
        end
    end
    -- Replace, do not accumulate, per-refresh near-center/bearing history.
    self.nearQuestCenterKeys = nearQuestCenterKeys
    self.serviceNearBearings = nextServiceBearings
    self.serviceBearingMapID = mapID
    local function nearestFirst(a,b)
        if a.arrivalLocked ~= b.arrivalLocked then return a.arrivalLocked == true end
        if a.potential ~= b.potential then return b.potential == true end
        if a.distance==b.distance then return a.sortKey < b.sortKey end
        return a.distance < b.distance
    end
    table.sort(localPOIs,nearestFirst)
    table.sort(majorQuests,nearestFirst)
    table.sort(tracked,nearestFirst)
    -- Service rows retain bounded provider order: flight, inn, repair.
    self.dbServiceCandidateCount = #services
    self.availableQuestPoiCandidates=#localPOIs
    self.questDestinationCandidates=#majorQuests
    self.trackingCandidates=#tracked
    self.availableQuestPoiReason="ordinary-positioned-candidates"
    local occupied = {}
    if self.corpseMarkerShown and type(self.corpseMarkerOffset) == "number" then
        reserveMarkerBearing(self.corpseMarkerOffset, CORPSE_WIDTH, occupied)
    end
    if self.waypointMarkerShown and type(self.waypointRelativeDegrees) == "number" then
        local waypointWidth = MANUAL_WIDTH * (self.waypointRenderScale or 1)
        reserveMarkerBearing(self.waypointRelativeDegrees * PIXELS_PER_DEGREE,
            waypointWidth, occupied)
    end
    local closestFocus=nil
    local focusDegrees=8
    local function paint(items,pool,roleStyle,role)
        local rendered = 0
        for index = 1, #items do
            if rendered >= #pool then break end
            local candidate = items[index]
            local scale, band
            if role == "quest" then
                -- Preserve the approved distance scaling and exact source bearing.
                scale, band = manualWaypointDepthScaleForDistance(candidate.distance, radius)
                scale = clamp(scale, MANUAL_RENDER_SCALE_MIN, MANUAL_RENDER_SCALE_MAX)
            else
                local cap = candidate.ambientNPC and ambient.radius or radius
                scale = nearbySizeScale(candidate.distance, cap)
            end
            local markerWidth = (role == "quest" and (roleStyle.width or 10)
                or (roleStyle.width or 9)) * scale
            if not reserveMarkerBearing(candidate.x, markerWidth, occupied) then
                -- Hidden for tape declutter, not absent from navigation source.
                self.poiCollisionHiddenCount = self.poiCollisionHiddenCount + 1
            else
                rendered = rendered + 1
                local glyph = pool[rendered]
                -- P0508: the old brown art multiplied away P0507's gold tint.
                -- Swap only addon-owned RGB art; both new sprites carry the
                -- original source alpha mask, so shape and bounds are identical.
                -- Select on every reuse to prevent a pooled quest/service tint
                -- leaking into a later marker of the other category.
                if role == "service" then
                    glyph:SetTexture(compassAssets.servicePOI or compassAssets.localPOI)
                elseif role == "poi" and candidate.questGiver then
                    glyph:SetTexture(compassAssets.questGiverPOI or compassAssets.localPOI)
                elseif role == "poi" then
                    glyph:SetTexture(compassAssets.localPOI)
                end
                glyph:ClearAllPoints()
                glyph:SetPoint("CENTER", self.frame, "CENTER", candidate.x, TAPE_Y)
                if role == "quest" then
                    glyph:SetSize((roleStyle.width or 10)*scale,
                        (roleStyle.height or 18)*scale)
                    self.focusedQuestDistanceYards = candidate.distance
                    self.focusedQuestRenderScale = scale
                    self.focusedQuestDepthBand = band
                else
                    glyph:SetSize((roleStyle.width or 9)*scale,
                        (roleStyle.height or 9)*scale)
                    self.poiSizeShown = self.poiSizeShown + 1
                    self.poiSizeMin = math.min(self.poiSizeMin or scale, scale)
                    self.poiSizeMax = math.max(self.poiSizeMax or scale, scale)
                end
                if role == "service" then
                    local style = SERVICE_MARKER_STYLE[candidate.serviceKind]
                    glyph:SetVertexColor(style.r, style.g, style.b, 1)
                elseif role == "poi" then
                    local tint = candidate.questGiver and questGiverTint or otherPoiTint
                    glyph:SetVertexColor(tint[1], tint[2], tint[3], 1)
                end
                glyph:SetAlpha((roleStyle.alpha or 0.90)
                    * edgeFadeForMagnitude(candidate.magnitude)
                    * (candidate.potential and 0.55 or 1))
                glyph:Show()
                if role=="quest" then self.questDestinationShown=self.questDestinationShown+1
                elseif role=="tracking" then self.trackingShown=self.trackingShown+1
                elseif role=="service" then
                    self.dbServiceCandidateShown=self.dbServiceCandidateShown+1
                    if candidate.uncertainNear then
                        self.serviceNearMapOnlyShown=self.serviceNearMapOnlyShown+1
                    end
                else
                    self.availableQuestPoiShown=self.availableQuestPoiShown+1
                    if candidate.potential then self.dbCandidateShown=self.dbCandidateShown+1 end
                end
                if candidate.arrivalLocked then
                    self.npcArrivalLockRendered = true
                    if type(candidate.name) == "string"
                        and not (closestFocus and closestFocus.currentQuestOffer == true
                            and candidate.currentQuestOffer ~= true) then
                        closestFocus = candidate
                    end
                elseif not closestFocus or not closestFocus.arrivalLocked then
                    -- Original nearest-marker behavior outside an arrival lock.
                    if candidate.magnitude<=focusDegrees and type(candidate.name)=="string"
                        and (not closestFocus or candidate.distance<closestFocus.distance) then
                        closestFocus=candidate
                    end
                end
            end
        end
    end
    paint(majorQuests,self.questDestinationMarkers,questStyle,"quest")
    paint(localPOIs,self.availableQuestPoiMarkers,poiStyle,"poi")
    paint(services,self.serviceMarkers,poiStyle,"service")
    paint(tracked,self.trackingMarkers,trackingStyle,"tracking")
    -- The explicitly visible user waypoint shares angular focus without
    -- borrowing unrelated POI or quest distances. Its world-yard value is
    -- already checked by RefreshWaypointDistance against the source map.
    local manualRelative = self.waypointRelativeDegrees
    if self.waypointMarkerShown and type(manualRelative) == "number"
        and math.abs(manualRelative) <= focusDegrees
        and (not closestFocus or math.abs(manualRelative) < closestFocus.magnitude) then
        closestFocus = {
            name = "Waypoint [waypoint]", kind = "waypoint",
            magnitude = math.abs(manualRelative),
            distance = self.waypointDistanceAvailable and self.waypointDistanceYards or nil,
        }
    end
    -- In corpse-recovery mode the body is the only priority focus when the
    -- player is facing it; ordinary quest/POI focus remains otherwise.
    if self.corpseMarkerShown and type(self.corpseRelativeDegrees) == "number"
        and math.abs(self.corpseRelativeDegrees) <= focusDegrees then
        closestFocus = {
            name = "Your body [corpse]", kind = "corpse",
            magnitude = math.abs(self.corpseRelativeDegrees),
            distance = self.corpseDistanceYards,
        }
    end
    if closestFocus then
        local focusedYards
        if closestFocus.mapOnly then
            focusedYards = showProviderMapLabel(self.availableQuestPoiFocus,
                closestFocus.name, closestFocus.distance,
                closestFocus.magnitude, closestFocus.liveProof)
        else
            focusedYards = showFocusedMarkerLabel(self.availableQuestPoiFocus,
                closestFocus.name, closestFocus.distance, closestFocus.magnitude)
        end
        self.focusedMarkerKind = closestFocus.kind
        self.focusedMarkerDistanceAvailable = focusedYards ~= nil
        self.focusedMarkerDistanceYards = focusedYards
    end
end

function Compass:SetArtworkPreview(enabled)
    self.artworkPreview = enabled == true
    self:UpdateArtworkPreview()
    return true, self.artworkPreview and "preview-on" or "preview-off"
end

function Compass:SetUpdateActive(enabled)
    enabled = enabled and true or false

    if self.updateActive == enabled then
        return
    end

    self.updateActive = enabled
    self.elapsed = 0
    self.waypointElapsed = 0

    if enabled then
        self.motionDriver:SetScript("OnUpdate", self.onUpdateHandler)
    else
        self.motionDriver:SetScript("OnUpdate", nil)
    end
end

function Compass:SetWaypointMarkerShown(shown)
    shown = shown and true or false

    self.waypointMarkerShown = shown

    if shown then
        self.waypointMarker:Show()
    else
        self.waypointMarker:Hide()
    end
end

function Compass:ClearWaypointDepth(reason, errorText)
    self.waypointViewRadiusAvailable = false
    self.waypointViewRadiusYards = nil
    self.waypointDistanceRadiusRatio = nil
    self.waypointDepthBand = nil
    self.waypointDepthScale = 1
    self.waypointRenderScale = nil
    self.lastWaypointDepthReason = reason or "depth-unavailable"
    self.lastWaypointDepthError = errorText
end

function Compass:ClearWaypointDistance(reason, errorText)
    self.waypointDistanceAvailable = false
    self.waypointDistanceYards = nil
    self:ClearWaypointDepth(reason or "distance-unavailable", errorText)
    self.lastWaypointDistanceReason = reason or "distance-unavailable"
    self.lastWaypointDistanceError = errorText
end

function Compass:ClearWaypointPresentation(reason, errorText)
    self.waypointSourcePresent = false
    self.waypointBearingAvailable = false
    self.waypointBearingDegrees = nil
    self.waypointRelativeDegrees = nil
    self.waypointMapID = nil
    self.waypointSourceMapID = nil
    self:ClearWaypointDistance(reason or "waypoint-unavailable")
    self.lastWaypointReason = reason or "waypoint-unavailable"
    self.lastWaypointError = errorText
    self:SetWaypointMarkerShown(false)
end

function Compass:SetCorpseMarkerShown(shown)
    self.corpseMarkerShown = shown == true
    if self.corpseMarkerShown then
        self.corpseMarker:Show()
    else
        self.corpseMarker:Hide()
    end
end

function Compass:ClearCorpsePresentation(reason)
    self.corpseSourcePresent = false
    self.corpseBearingDegrees = nil
    self.corpseRelativeDegrees = nil
    self.corpseMapID = nil
    self.corpseDistanceYards = nil
    self.corpseEdgeCued = false
    self.corpseMarkerOffset = nil
    self.lastCorpseReason = reason or "corpse-unavailable"
    self:SetCorpseMarkerShown(false)
end

function Compass:ClearPresentation(reason, errorText)
    self.facingAvailable = false
    self.presentationActive = false
    self.headingDegrees = nil
    self.arrivalHeadingSamples = {}
    self.arrivalHeadingMapID = nil
    self.waypointRelativeDegrees = nil
    self.lastReason = reason or "unavailable"
    self.lastError = errorText
    self:SetWaypointMarkerShown(false)
    self:ClearCorpsePresentation(reason or "presentation-unavailable")
    self:ClearAvailableQuestPOIs("presentation-unavailable")
    self:UpdateArtworkPreview()
    self.frame:Hide()
end

function Compass:RefreshWaypointDistance(
    mapID,
    waypointSourceMapID,
    playerX,
    playerY,
    destinationX,
    destinationY
)
    self.waypointDistanceAPIAvailable =
        C_Map ~= nil
        and type(C_Map.GetMapWorldSize) == "function"
    self.waypointViewRadiusAPIAvailable =
        C_Minimap ~= nil
        and type(C_Minimap.GetViewRadius) == "function"

    self:ClearWaypointDistance("distance-unavailable")

    if not self.waypointDistanceAPIAvailable then
        self:ClearWaypointDistance(
            "distance-api-unavailable",
            "GetMapWorldSize unavailable"
        )
        return false
    end

    if type(mapID) ~= "number"
        or type(waypointSourceMapID) ~= "number"
    then
        self:ClearWaypointDistance("distance-map-unavailable")
        return false
    end

    if waypointSourceMapID ~= mapID then
        self:ClearWaypointDistance("distance-map-mismatch")
        return false
    end

    if type(playerX) ~= "number"
        or type(playerY) ~= "number"
        or type(destinationX) ~= "number"
        or type(destinationY) ~= "number"
    then
        self:ClearWaypointDistance(
            "distance-position-invalid",
            "ordinary position inputs unavailable"
        )
        return false
    end

    local sizeOK, width, height = pcall(C_Map.GetMapWorldSize, mapID)

    if not sizeOK then
        self:ClearWaypointDistance(
            "distance-map-size-call-failed",
            "GetMapWorldSize call failed"
        )
        return false
    end

    if isSecret(width) or isSecret(height) then
        self:ClearWaypointDistance("distance-map-size-secret")
        return false
    end

    if type(width) ~= "number"
        or type(height) ~= "number"
        or width <= 0
        or height <= 0
    then
        self:ClearWaypointDistance(
            "distance-map-size-invalid",
            "GetMapWorldSize returned invalid dimensions"
        )
        return false
    end

    local dxYards = (destinationX - playerX) * width
    local dyYards = (destinationY - playerY) * height
    local distanceYards =
        math.sqrt(dxYards * dxYards + dyYards * dyYards)

    if type(distanceYards) ~= "number"
        or distanceYards ~= distanceYards
        or distanceYards < 0
    then
        self:ClearWaypointDistance(
            "distance-invalid",
            "distance arithmetic returned invalid result"
        )
        return false
    end

    self.waypointDistanceAvailable = true
    self.waypointDistanceYards = distanceYards
    self.lastWaypointDistanceReason = "distance-available"
    self.lastWaypointDistanceError = nil

    if not self.waypointViewRadiusAPIAvailable then
        self:ClearWaypointDepth(
            "view-radius-api-unavailable",
            "GetViewRadius unavailable"
        )
        return true
    end

    local radiusOK, viewRadiusYards = pcall(C_Minimap.GetViewRadius)

    if not radiusOK then
        self:ClearWaypointDepth(
            "view-radius-call-failed",
            "GetViewRadius call failed"
        )
        return true
    end

    if isSecret(viewRadiusYards) then
        self:ClearWaypointDepth("view-radius-secret")
        return true
    end

    if type(viewRadiusYards) ~= "number"
        or viewRadiusYards <= 0
    then
        self:ClearWaypointDepth(
            "view-radius-invalid",
            "GetViewRadius returned invalid yards"
        )
        return true
    end

    local depthScale, band, ratio =
        manualWaypointDepthScaleForDistance(
            distanceYards,
            viewRadiusYards
        )

    self.waypointViewRadiusAvailable = true
    self.waypointViewRadiusYards = viewRadiusYards
    self.waypointDistanceRadiusRatio = ratio
    self.waypointDepthBand = band
    self.waypointDepthScale = depthScale
    self.lastWaypointDepthReason = "depth-available"
    self.lastWaypointDepthError = nil
    return true
end

function Compass:UpdateTape(headingDegrees)
    for index = 1, #self.directionWidgets do
        local widget = self.directionWidgets[index]
        local offset = normalizeRelativeDegrees(
            widget.definition.degrees - headingDegrees
        )
        local magnitude = math.abs(offset)

        if magnitude <= VISIBLE_HALF_ANGLE then
            local x = offset * PIXELS_PER_DEGREE
            local fade = edgeFadeForMagnitude(magnitude)
            local labelGap =
                widget.definition.cardinal
                and CARDINAL_LABEL_GAP
                or INTERCARDINAL_LABEL_GAP

            widget.tick:ClearAllPoints()
            widget.tick:SetPoint(
                "CENTER",
                self.frame,
                "CENTER",
                x,
                TAPE_Y
            )
            widget.tick:SetAlpha(fade)
            widget.tick:Show()

            widget.label:ClearAllPoints()
            widget.label:SetPoint(
                "BOTTOM",
                widget.tick,
                "TOP",
                0,
                labelGap
            )
            widget.label:SetAlpha(fade)
            widget.label:Show()
        else
            widget.tick:Hide()
            widget.label:Hide()
        end
    end
end

function Compass:UpdateWaypointMarker()
    self:SetWaypointMarkerShown(false)
    self.waypointRelativeDegrees = nil
    self.waypointRenderScale = nil

    if not self.presentationActive
        or type(self.headingDegrees) ~= "number"
        or not self.waypointBearingAvailable
        or type(self.waypointBearingDegrees) ~= "number"
    then
        return
    end

    local relative = normalizeRelativeDegrees(
        self.waypointBearingDegrees - self.headingDegrees
    )

    self.waypointRelativeDegrees = relative

    local magnitude = math.abs(relative)

    if magnitude > VISIBLE_HALF_ANGLE then
        return
    end

    local x = relative * PIXELS_PER_DEGREE
    local edgeAlpha =
        MANUAL_ALPHA * edgeFadeForMagnitude(magnitude)
    local angularScale =
        manualWaypointScaleForMagnitude(magnitude)
    local depthScale =
        type(self.waypointDepthScale) == "number"
        and self.waypointDepthScale
        or 1
    local scale = clamp(
        angularScale * depthScale,
        MANUAL_RENDER_SCALE_MIN,
        MANUAL_RENDER_SCALE_MAX
    )

    self.waypointRenderScale = scale

    self.waypointMarker:ClearAllPoints()
    self.waypointMarker:SetPoint(
        "BOTTOM",
        self.frame,
        "CENTER",
        x,
        TAPE_Y
    )
    self.waypointMarker:SetSize(
        MANUAL_WIDTH * scale,
        MANUAL_HEIGHT * scale
    )
    self.waypointMarker:SetAlpha(edgeAlpha)

    self:SetWaypointMarkerShown(true)
end

function Compass:UpdateCorpseMarker()
    self:SetCorpseMarkerShown(false)
    self.corpseRelativeDegrees = nil
    self.corpseEdgeCued = false
    self.corpseMarkerOffset = nil
    if not self.presentationActive or not self.corpseSourcePresent
        or type(self.headingDegrees) ~= "number"
        or type(self.corpseBearingDegrees) ~= "number" then return end

    local relative = normalizeRelativeDegrees(
        self.corpseBearingDegrees - self.headingDegrees)
    local clipped = math.abs(relative) > VISIBLE_HALF_ANGLE - CORPSE_EDGE_MARGIN
    -- An off-tape body uses an explicit edge cue, not an invented bearing.
    local displayed = clamp(relative,
        -VISIBLE_HALF_ANGLE + CORPSE_EDGE_MARGIN,
        VISIBLE_HALF_ANGLE - CORPSE_EDGE_MARGIN)
    local x = displayed * PIXELS_PER_DEGREE
    self.corpseRelativeDegrees = relative
    self.corpseEdgeCued = clipped
    self.corpseMarkerOffset = x
    self.corpseMarker:ClearAllPoints()
    self.corpseMarker:SetPoint("BOTTOM", self.frame, "CENTER", x, TAPE_Y)
    self.corpseMarker:SetAlpha(clipped and 0.74 or CORPSE_ALPHA)
    self:SetCorpseMarkerShown(true)
end

function Compass:RefreshWaypointBearing(reason)
    self.waypointAPIAvailable =
        C_Map ~= nil
        and type(C_Map.GetBestMapForUnit) == "function"
        and type(C_Map.GetPlayerMapPosition) == "function"
        and type(C_Map.GetUserWaypoint) == "function"
        and type(C_Map.GetUserWaypointPositionForMap) == "function"
        and type(math.atan2) == "function"

    self.waypointDistanceAPIAvailable =
        C_Map ~= nil
        and type(C_Map.GetMapWorldSize) == "function"
    self.waypointViewRadiusAPIAvailable =
        C_Minimap ~= nil
        and type(C_Minimap.GetViewRadius) == "function"

    if not self.policyEligible then
        self:ClearWaypointPresentation(reason or "policy-ineligible")
        return false
    end

    if not self.waypointAPIAvailable then
        self:ClearWaypointPresentation(
            "waypoint-api-unavailable",
            "required waypoint API unavailable"
        )
        return false
    end

    local waypointOK, waypoint = pcall(C_Map.GetUserWaypoint)

    if not waypointOK then
        self:ClearWaypointPresentation(
            "waypoint-call-failed",
            "GetUserWaypoint call failed"
        )
        return false
    end

    if isSecret(waypoint) then
        self:ClearWaypointPresentation("waypoint-secret")
        return false
    end

    if waypoint == nil then
        self:ClearWaypointPresentation("waypoint-absent")
        return true
    end

    self.waypointSourcePresent = true
    self.waypointSourceMapID = nil
    self:ClearWaypointDistance("distance-source-pending")

    local waypointMapOK, rawWaypointSourceMapID = pcall(function()
        return waypoint.uiMapID
    end)

    if not waypointMapOK then
        self:ClearWaypointDistance(
            "waypoint-map-read-failed",
            "waypoint uiMapID read failed"
        )
    elseif isSecret(rawWaypointSourceMapID) then
        self:ClearWaypointDistance("waypoint-map-secret")
    elseif type(rawWaypointSourceMapID) == "number" then
        self.waypointSourceMapID = rawWaypointSourceMapID
    else
        self:ClearWaypointDistance(
            "waypoint-map-invalid",
            "waypoint uiMapID unavailable or invalid"
        )
    end

    local mapOK, mapID = pcall(C_Map.GetBestMapForUnit, "player")

    if not mapOK then
        self:ClearWaypointPresentation(
            "player-map-call-failed",
            "GetBestMapForUnit call failed"
        )
        return false
    end

    if isSecret(mapID) then
        self:ClearWaypointPresentation("player-map-secret")
        return false
    end

    if type(mapID) ~= "number" then
        self:ClearWaypointPresentation("player-map-unavailable")
        return false
    end

    local playerOK, playerPosition = pcall(
        C_Map.GetPlayerMapPosition,
        mapID,
        "player"
    )

    if not playerOK then
        self:ClearWaypointPresentation(
            "player-position-call-failed",
            "GetPlayerMapPosition call failed"
        )
        return false
    end

    local playerX, playerY, playerError =
        readVectorXY(playerPosition)

    if playerError then
        self:ClearWaypointPresentation(playerError)
        return false
    end

    local destinationOK, destinationPosition = pcall(
        C_Map.GetUserWaypointPositionForMap,
        mapID
    )

    if not destinationOK then
        self:ClearWaypointPresentation(
            "waypoint-position-call-failed",
            "GetUserWaypointPositionForMap call failed"
        )
        return false
    end

    local destinationX, destinationY, destinationError =
        readVectorXY(destinationPosition)

    if destinationError then
        self:ClearWaypointPresentation(destinationError)
        return false
    end

    local dx = destinationX - playerX
    local dy = destinationY - playerY

    if dx == 0 and dy == 0 then
        self:ClearWaypointPresentation("waypoint-coincident")
        return true
    end

    local bearingDegrees =
        (math.deg(math.atan2(dx, -dy)) + 360) % 360

    self.waypointSourcePresent = true
    self.waypointBearingAvailable = true
    self.waypointBearingDegrees = bearingDegrees
    self.waypointMapID = mapID
    self.lastWaypointReason = reason or "waypoint-refresh"
    self.lastWaypointError = nil

    if type(self.waypointSourceMapID) == "number" then
        self:RefreshWaypointDistance(
            mapID,
            self.waypointSourceMapID,
            playerX,
            playerY,
            destinationX,
            destinationY
        )
    end

    self:UpdateWaypointMarker()
    return true
end

-- Death/map API outputs are secret-capable. Only a positively classified
-- ordinary result may be inspected, compared or formatted in addon Lua.
local function corpseValueOrdinary(value)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, value)
    return ok and secret == false
end

-- The Blizzard world map is the authority for the corpse's current
-- location. No last-known corpse point, user waypoint, or map pin is created.
function Compass:RefreshCorpseBearing(reason)
    self.corpseSampleCount = self.corpseSampleCount + 1
    self.corpseAPIAvailable = type(C_DeathInfo) == "table"
        and type(C_DeathInfo.GetCorpseMapPosition) == "function"
    if not self.policyEligible then
        self:ClearCorpsePresentation("policy-ineligible")
        return false
    end
    if type(issecretvalue) ~= "function"
        or type(UnitIsDeadOrGhost) ~= "function" then
        self:ClearCorpsePresentation("death-state-api-unavailable")
        return false
    end
    local deadOK, isDead = pcall(UnitIsDeadOrGhost, "player")
    if not deadOK or not corpseValueOrdinary(isDead)
        or type(isDead) ~= "boolean" then
        self.corpseSecretDeferrals = self.corpseSecretDeferrals + 1
        self:ClearCorpsePresentation("death-state-unreadable")
        return false
    end
    if not isDead then
        self:ClearCorpsePresentation("player-alive")
        return true
    end
    if not self.corpseAPIAvailable or not C_Map
        or type(C_Map.GetBestMapForUnit) ~= "function"
        or type(C_Map.GetPlayerMapPosition) ~= "function"
        or type(math.atan2) ~= "function" then
        self:ClearCorpsePresentation("corpse-api-unavailable")
        return false
    end
    local mapOK, mapID = pcall(C_Map.GetBestMapForUnit, "player")
    if not mapOK or not corpseValueOrdinary(mapID)
        or type(mapID) ~= "number"
        or mapID <= 0 or mapID ~= math.floor(mapID) then
        self:ClearCorpsePresentation("corpse-map-unavailable")
        return false
    end
    local playerOK, playerPosition = pcall(C_Map.GetPlayerMapPosition,
        mapID, "player")
    local corpseOK, corpsePosition = pcall(
        C_DeathInfo.GetCorpseMapPosition, mapID)
    if not playerOK or not corpseOK then
        self:ClearCorpsePresentation("corpse-position-call-failed")
        return false
    end
    if not corpseValueOrdinary(playerPosition)
        or not corpseValueOrdinary(corpsePosition) then
        self.corpseSecretDeferrals = self.corpseSecretDeferrals + 1
        self:ClearCorpsePresentation("corpse-position-unreadable")
        return false
    end
    local sourceOK, px, py, sourceError = pcall(readVectorXY, playerPosition)
    local targetOK, cx, cy, targetError = pcall(readVectorXY, corpsePosition)
    if not sourceOK or not targetOK or sourceError or targetError then
        self:ClearCorpsePresentation("corpse-position-unavailable")
        return false
    end
    for _, component in ipairs({px, py, cx, cy}) do
        if not corpseValueOrdinary(component)
            or type(component) ~= "number" or component ~= component
            or component < 0 or component > 1 then
            self:ClearCorpsePresentation("corpse-coordinates-invalid")
            return false
        end
    end
    local dx, dy = cx - px, cy - py
    self.corpseBearingDegrees =
        (math.deg(math.atan2(dx, -dy)) + 360) % 360
    self.corpseSourcePresent = true
    self.corpseMapID = mapID
    self.corpseDistanceYards = nil
    if type(C_Map.GetMapWorldSize) == "function" then
        local sizeOK, width, height = pcall(C_Map.GetMapWorldSize, mapID)
        if sizeOK and corpseValueOrdinary(width)
            and corpseValueOrdinary(height)
            and type(width) == "number" and type(height) == "number"
            and width > 0 and height > 0
            and width < 10000000 and height < 10000000 then
            self.corpseDistanceYards =
                math.sqrt((dx * width)^2 + (dy * height)^2)
        end
    end
    self.lastCorpseReason = reason or "corpse-refresh"
    self:UpdateCorpseMarker()
    return true
end

function Compass:RefreshHeading(reason)
    if not self.policyEligible then
        self:ClearPresentation(reason or "policy-ineligible")
        return false
    end

    self.facingAPIAvailable = type(GetPlayerFacing) == "function"

    if not self.facingAPIAvailable then
        self:ClearPresentation(
            "facing-api-unavailable",
            "GetPlayerFacing unavailable"
        )
        return false
    end

    local ok, facing = pcall(GetPlayerFacing)

    if not ok then
        self:ClearPresentation(
            "facing-call-failed",
            "GetPlayerFacing call failed"
        )
        return false
    end

    if isSecret(facing) then
        self:ClearPresentation("facing-secret")
        return false
    end

    if facing == nil then
        self:ClearPresentation("facing-unavailable")
        return false
    end

    if type(facing) ~= "number" then
        self:ClearPresentation("facing-invalid")
        return false
    end

    local headingDegrees = headingFromFacing(facing)

    self:UpdateTape(headingDegrees)

    self.facingAvailable = true
    self.presentationActive = true
    self.headingDegrees = headingDegrees
    -- Reuse the existing 0.05s heading cadence to avoid skipping a nearby
    -- NPC while the 0.15s marker sampler waits. Only ordinary headings.
    local samples = self.arrivalHeadingSamples or {}
    samples[#samples + 1] = headingDegrees
    if #samples > 4 then table.remove(samples, 1) end
    self.arrivalHeadingSamples = samples
    self.lastReason = reason or "heading-refresh"
    self.lastError = nil

    self:UpdateWaypointMarker()
    self:UpdateCorpseMarker()
    self.frame:Show()
    self:UpdateArtworkPreview()
    return true
end

function Compass:ReconcilePolicy(reason)
    local preferences = Logres:GetPreferences()
    local state = Logres:GetState()

    self.immersionEnabled = preferences.immersionEnabled == true
    self.context = state.context

    self.policyEligible =
        self.moduleEnabled == true
        and self.immersionEnabled == true
        and (self.context == "world" or self.context == "instance")

    if not self.policyEligible then
        self:SetUpdateActive(false)

        if not self.moduleEnabled then
            self:ClearWaypointPresentation("module-disabled")
            self:ClearPresentation("module-disabled")
        elseif not self.immersionEnabled then
            self:ClearWaypointPresentation("immersion-off")
            self:ClearPresentation("immersion-off")
        else
            local contextReason = "context-" .. tostring(self.context)
            self:ClearWaypointPresentation(contextReason)
            self:ClearPresentation(contextReason)
        end

        return
    end

    -- World and instance contexts use the same ordinary-source gates.
    -- If a sample is temporarily unavailable, keep the throttled sampler alive
    -- so capability can recover without inventing heading or waypoint state.
    self:SetUpdateActive(true)
    self:RefreshHeading(reason or "policy")
    self:RefreshWaypointBearing(reason or "policy")
    self:RefreshCorpseBearing(reason or "policy")
    self:RefreshAvailableQuestPOIs(reason or "policy")
end

function Compass:OnUpdate(elapsed)
    if not self.policyEligible then
        return
    end

    self.elapsed = self.elapsed + elapsed
    self.waypointElapsed = self.waypointElapsed + elapsed

    if self.elapsed >= UPDATE_INTERVAL then
        self.elapsed = self.elapsed % UPDATE_INTERVAL
        self:RefreshHeading("onupdate")
    end

    if self.waypointElapsed >= WAYPOINT_UPDATE_INTERVAL then
        self.waypointElapsed =
            self.waypointElapsed % WAYPOINT_UPDATE_INTERVAL
        self:RefreshWaypointBearing("onupdate")
        self:RefreshCorpseBearing("onupdate")
        self:RefreshAvailableQuestPOIs("onupdate")
        if Logres.QuestFocus then pcall(Logres.QuestFocus.Pulse,Logres.QuestFocus) end
    end
end

function Compass:GetDebugStatus()
    return {
        moduleEnabled = self.moduleEnabled == true,
        rootReady = self.frame ~= nil,
        rootShown = self.frame ~= nil and self.frame:IsShown() or false,
        directionCount = #self.directionWidgets,
        artworkPreview = self.artworkPreview == true,
        artworkPreviewShown = self.artworkPreviewShown == true,
        availableQuestPoiShown = self.availableQuestPoiShown,
        availableQuestPoiCandidates = self.availableQuestPoiCandidates,
        npcArrivalLockActive = self.npcArrivalLockActive == true,
        npcArrivalLockSource = self.npcArrivalLockSource or "none",
        npcArrivalLockTransition = self.npcArrivalLockTransition or "none",
        npcArrivalLockNPCID = self.npcArrivalLockNPCID,
        npcArrivalLockMapDistanceYards = self.npcArrivalLockMapDistanceYards,
        npcArrivalLockRendered = self.npcArrivalLockRendered == true,
        serviceNearCenteredCandidates = self.serviceNearCenteredCandidates,
        serviceNearProofSoftInteract = self.serviceNearProofSoftInteract,
        serviceNearProofNameplate = self.serviceNearProofNameplate,
        serviceNearProofOther = self.serviceNearProofOther,
        nameplateEventRegistered = self.nameplateEventRegistered == true,
        serviceNearUnverifiedHidden = self.serviceNearUnverifiedHidden,
        providerNearUnverifiedHidden = self.providerNearUnverifiedHidden,
        serviceNearMapOnlyCandidates = self.serviceNearMapOnlyCandidates,
        serviceNearMapOnlyShown = self.serviceNearMapOnlyShown,
        providerNearMapOnlyCandidates = self.providerNearMapOnlyCandidates,
        serviceNearMapFallbackShown = self.serviceNearMapFallbackShown == true,
        serviceNearBearingHeld = self.serviceNearBearingHeld,
        availableQuestPoiReason = self.availableQuestPoiReason,
        dbNearbyStatus = self.dbNearbyStatus,
        dbNearbyCount = self.dbNearbyCount,
        dbCandidateShown = self.dbCandidateShown,
        dbHistoricalQuestExcluded = self.dbHistoricalQuestExcluded,
        dbNativeOfferCount = self.dbNativeOfferCount,
        dbConfirmedQuestCandidates = self.dbConfirmedQuestCandidates,
        dbEligibilityQuestCandidates = self.dbEligibilityQuestCandidates,
        dbDualRoleServiceSuppressed = self.dbDualRoleServiceSuppressed,
        npcArrivalRotationRecovered = self.npcArrivalRotationRecovered == true,
        dbServiceStatus = self.dbServiceStatus,
        dbServiceCandidateCount = self.dbServiceCandidateCount,
        dbServiceCandidateShown = self.dbServiceCandidateShown,
        poiSizeShown = self.poiSizeShown,
        poiCollisionHiddenCount = self.poiCollisionHiddenCount,
        poiSizeMin = self.poiSizeMin,
        poiSizeMax = self.poiSizeMax,
        questDestinationShown = self.questDestinationShown,
        questDestinationCandidates = self.questDestinationCandidates,
        questTurnInFallbackCandidates = self.questTurnInFallbackCandidates,
        focusedQuestID = self.focusedQuestID,
        focusedQuestDistanceYards = self.focusedQuestDistanceYards,
        focusedQuestRenderScale = self.focusedQuestRenderScale,
        focusedQuestDepthBand = self.focusedQuestDepthBand,
        focusedMarkerKind = self.focusedMarkerKind,
        focusedMarkerDistanceAvailable = self.focusedMarkerDistanceAvailable == true,
        focusedMarkerDistanceYards = self.focusedMarkerDistanceYards,
        trackingShown = self.trackingShown,
        trackingCandidates = self.trackingCandidates,

        immersionEnabled = self.immersionEnabled == true,
        context = self.context,
        policyEligible = self.policyEligible == true,

        facingAPIAvailable = self.facingAPIAvailable == true,
        facingAvailable = self.facingAvailable == true,
        updateActive = self.updateActive == true,

        presentationActive = self.presentationActive == true,
        headingDegrees = self.headingDegrees,

        corpseAPIAvailable = self.corpseAPIAvailable == true,
        corpseEventRegistered = self.corpseEventRegistered == true,
        corpseSourcePresent = self.corpseSourcePresent == true,
        corpseMarkerShown = self.corpseMarkerShown == true,
        corpseBearingDegrees = self.corpseBearingDegrees,
        corpseRelativeDegrees = self.corpseRelativeDegrees,
        corpseMapID = self.corpseMapID,
        corpseDistanceYards = self.corpseDistanceYards,
        corpseEdgeCued = self.corpseEdgeCued == true,
        corpseSampleCount = self.corpseSampleCount,
        corpseSecretDeferrals = self.corpseSecretDeferrals,
        lastCorpseReason = self.lastCorpseReason,
        waypointAPIAvailable = self.waypointAPIAvailable == true,
        waypointEventRegistered = self.waypointEventRegistered == true,
        waypointSourcePresent = self.waypointSourcePresent == true,
        waypointBearingAvailable = self.waypointBearingAvailable == true,
        waypointBearingDegrees = self.waypointBearingDegrees,
        waypointRelativeDegrees = self.waypointRelativeDegrees,
        waypointMarkerReady = self.waypointMarker ~= nil,
        waypointMarkerShown = self.waypointMarkerShown == true,
        waypointMapID = self.waypointMapID,
        waypointSourceMapID = self.waypointSourceMapID,
        waypointDistanceAPIAvailable = self.waypointDistanceAPIAvailable == true,
        waypointDistanceAvailable = self.waypointDistanceAvailable == true,
        waypointDistanceYards = self.waypointDistanceYards,
        waypointViewRadiusAPIAvailable = self.waypointViewRadiusAPIAvailable == true,
        waypointViewRadiusAvailable = self.waypointViewRadiusAvailable == true,
        waypointViewRadiusYards = self.waypointViewRadiusYards,
        waypointDistanceRadiusRatio = self.waypointDistanceRadiusRatio,
        waypointDepthBand = self.waypointDepthBand,
        waypointDepthScale = self.waypointDepthScale,
        waypointRenderScale = self.waypointRenderScale,
        lastWaypointDistanceReason = self.lastWaypointDistanceReason,
        lastWaypointDistanceError = self.lastWaypointDistanceError,
        lastWaypointDepthReason = self.lastWaypointDepthReason,
        lastWaypointDepthError = self.lastWaypointDepthError,
        lastWaypointReason = self.lastWaypointReason,
        lastWaypointError = self.lastWaypointError,

        lastReason = self.lastReason,
        lastError = self.lastError,
    }
end
