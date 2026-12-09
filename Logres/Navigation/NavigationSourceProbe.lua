local _, Logres = ...

local MAX_TRACKING_TYPES = 48
local MAX_AREA_POIS = 24
local MAX_AVAILABLE_QUEST_LINES = 24
local MAX_QUEST_MAP_ROWS = 32
local MAX_VIGNETTES = 24
local ERROR_TEXT_LIMIT = 96

local Probe = Logres:RegisterModule("NavigationSourceProbe", {
    autoEnable = true,
})

local EVENTS = {
    "MINIMAP_UPDATE_TRACKING",
    "AREA_POIS_UPDATED",
    "SUPER_TRACKING_CHANGED",
    "SUPER_TRACKING_PATH_UPDATED",
    "QUESTLINE_UPDATE",
    "QUEST_LOG_UPDATE",
    "VIGNETTES_UPDATED",
    "VIGNETTE_MINIMAP_UPDATED",
    "PLAYER_MAP_CHANGED",
    "PLAYER_ENTERING_WORLD",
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

local function truncateText(value)
    if #value <= ERROR_TEXT_LIMIT then
        return value
    end

    return value:sub(1, ERROR_TEXT_LIMIT - 3) .. "..."
end

local function safeErrorText(value)
    if isSecret(value) then
        return "secret-error"
    end

    if value == nil then
        return "unknown-error"
    end

    local valueType = type(value)

    if valueType ~= "string" then
        return valueType .. "-error"
    end

    return truncateText(value)
end

local function boolText(value)
    if value == nil then
        return "-"
    end

    return value and "true" or "false"
end

local function numberText(value)
    if type(value) ~= "number" then
        return "-"
    end

    return string.format("%.2f", value)
end

local function ordinaryField(owner, value, expectedType, label)
    if isSecret(value) then
        owner.secretSkipCount = owner.secretSkipCount + 1
        owner.lastSecret = label
        return nil, "secret"
    end

    if value == nil then
        return nil, "absent"
    end

    if expectedType and type(value) ~= expectedType then
        owner.failureCount = owner.failureCount + 1
        owner.lastFailure = label .. ":unexpected-" .. type(value)
        return nil, "invalid"
    end

    return value, "ordinary"
end

local function call(owner, label, api, ...)
    if type(api) ~= "function" then
        owner.failureCount = owner.failureCount + 1
        owner.lastFailure = label .. ":api-unavailable"
        return false, nil
    end

    local ok, a, b, c = pcall(api, ...)

    if not ok then
        owner.failureCount = owner.failureCount + 1
        owner.lastFailure = label .. ":" .. safeErrorText(a)
        return false, nil
    end

    return true, a, b, c
end

local function readVector(owner, label, value)
    local vector, state = ordinaryField(owner, value, nil, label)

    if state ~= "ordinary" then
        return nil, nil, state
    end

    local getXY = vector.GetXY

    if type(getXY) ~= "function" then
        owner.failureCount = owner.failureCount + 1
        owner.lastFailure = label .. ":GetXY-unavailable"
        return nil, nil, "invalid"
    end

    local ok, x, y = pcall(getXY, vector)

    if not ok then
        owner.failureCount = owner.failureCount + 1
        owner.lastFailure = label .. ":" .. safeErrorText(x)
        return nil, nil, "invalid"
    end

    local ordinaryX, stateX =
        ordinaryField(owner, x, "number", label .. ".x")
    local ordinaryY, stateY =
        ordinaryField(owner, y, "number", label .. ".y")

    if stateX ~= "ordinary" or stateY ~= "ordinary" then
        return nil, nil, stateX ~= "ordinary" and stateX or stateY
    end

    return ordinaryX, ordinaryY, "ordinary"
end

local function apiPresence()
    return {
        secretChecker = hasSecretChecker(),
        trackingCount =
            C_Minimap
            and type(C_Minimap.GetNumTrackingTypes) == "function"
            or false,
        trackingInfo =
            C_Minimap
            and type(C_Minimap.GetTrackingInfo) == "function"
            or false,
        trackingFilter =
            C_Minimap
            and type(C_Minimap.GetTrackingFilter) == "function"
            or false,
        viewRadius =
            C_Minimap
            and type(C_Minimap.GetViewRadius) == "function"
            or false,
        minimapMap =
            C_Minimap
            and type(C_Minimap.GetUiMapID) == "function"
            or false,
        bestMap =
            C_Map
            and type(C_Map.GetBestMapForUnit) == "function"
            or false,
        playerPosition =
            C_Map
            and type(C_Map.GetPlayerMapPosition) == "function"
            or false,
        mapWorldSize =
            C_Map
            and type(C_Map.GetMapWorldSize) == "function"
            or false,
        areaPoiList =
            C_AreaPoiInfo
            and type(C_AreaPoiInfo.GetAreaPOIForMap) == "function"
            or false,
        areaPoiInfo =
            C_AreaPoiInfo
            and type(C_AreaPoiInfo.GetAreaPOIInfo) == "function"
            or false,
        superAnything =
            C_SuperTrack
            and type(C_SuperTrack.IsSuperTrackingAnything) == "function"
            or false,
        superQuest =
            C_SuperTrack
            and type(C_SuperTrack.IsSuperTrackingQuest) == "function"
            or false,
        superUser =
            C_SuperTrack
            and type(C_SuperTrack.IsSuperTrackingUserWaypoint) == "function"
            or false,
        superQuestID =
            C_SuperTrack
            and type(C_SuperTrack.GetSuperTrackedQuestID) == "function"
            or false,
        navigation =
            C_Navigation
            and type(C_Navigation.GetNextWaypointForMap) == "function"
            or false,
        questWaypoint =
            C_QuestLog
            and type(C_QuestLog.GetNextWaypoint) == "function"
            or false,
        questWaypointMap =
            C_QuestLog
            and type(C_QuestLog.GetNextWaypointForMap) == "function"
            or false,
        -- Optional P0220 source; excluded from the established requiredAPIReady gate.
        availableQuestLines = C_QuestLine
            and type(C_QuestLine.GetAvailableQuestLines) == "function" or false,
        questLineRequest = C_QuestLine
            and type(C_QuestLine.RequestQuestLinesForMap) == "function" or false,
        questMapPOIs = C_QuestLog
            and type(C_QuestLog.GetQuestsOnMap) == "function" or false,
        vignetteList = C_VignetteInfo
            and type(C_VignetteInfo.GetVignettes) == "function" or false,
        vignetteInfo = C_VignetteInfo
            and type(C_VignetteInfo.GetVignetteInfo) == "function" or false,
        vignettePosition = C_VignetteInfo
            and type(C_VignetteInfo.GetVignettePosition) == "function" or false,
        questOnQuest = C_QuestLog
            and type(C_QuestLog.IsOnQuest) == "function" or false,
        questCompleted = C_QuestLog
            and type(C_QuestLog.IsQuestFlaggedCompleted) == "function" or false,
    }
end

local function apiReady(api)
    return api.secretChecker
        and api.trackingCount
        and api.trackingInfo
        and api.trackingFilter
        and api.viewRadius
        and api.minimapMap
        and api.bestMap
        and api.playerPosition
        and api.mapWorldSize
        and api.areaPoiList
        and api.areaPoiInfo
        and api.superAnything
        and api.superQuest
        and api.superUser
        and api.superQuestID
        and api.navigation
        and api.questWaypoint
        and api.questWaypointMap
end

function Probe:ResetCaptureState(reason)
    self.lastReason = reason
    self.failureCount = 0
    self.secretSkipCount = 0
    self.lastFailure = nil
    self.lastSecret = nil

    self.currentMapID = nil
    self.minimapMapID = nil
    self.minimapMapStatus = "not-sampled"
    self.playerX = nil
    self.playerY = nil
    self.mapWidth = nil
    self.mapHeight = nil
    self.viewRadius = nil

    self.trackingCount = nil
    self.trackingScanned = 0
    self.trackingActive = 0
    self.trackingTruncated = false
    self.trackingRows = {}

    self.areaPoiScanned = 0
    self.areaPoiOrdinary = 0
    self.areaPoiWithinRadius = 0
    self.areaPoiTruncated = false
    self.areaPoiRows = {}

    self.availableQuestAPIAvailable = false
    self.availableQuestReason = "not-sampled"
    self.availableQuestScanned = 0
    self.availableQuestPositioned = 0
    self.availableQuestNearby = 0
    self.availableQuestCapReached = false
    self.availableQuestRows = {}
    self.nativeForceStatus = "not-read"
    self.nativeTaskStatus = "not-read"
    self.nativeHubStatus = "not-read"
    self.nativeForceScanned = 0
    self.nativeTaskScanned = 0
    self.nativeHubScanned = 0
    self.nativeOfferNearby = 0
    self.nativeHubNearby = 0
    self.questMapRows = {}
    self.questMapScanned = 0
    self.questMapNearby = 0
    self.questMapAccepted = 0
    self.questMapStatus = "not-read"
    self.vignetteRows = {}
    self.vignetteScanned = 0
    self.vignetteNearby = 0
    self.vignetteStatus = "not-read"

    self.superTrackingAnything = nil
    self.superTrackingQuest = nil
    self.superTrackingUserWaypoint = nil
    self.superTrackedQuestID = nil

    self.navigationAvailable = false
    self.navigationX = nil
    self.navigationY = nil
    self.navigationDescription = nil
    self.navigationDistanceYards = nil

    self.questWaypointAvailable = false
    self.questWaypointMapID = nil
    self.questWaypointX = nil
    self.questWaypointY = nil
    self.questWaypointDistanceYards = nil

    self.questWaypointForMapAvailable = false
    self.questWaypointForMapX = nil
    self.questWaypointForMapY = nil
    self.questWaypointForMapDistanceYards = nil
end

function Probe:ReadMap()
    local okMap, mapID = call(
        self,
        "C_Map.GetBestMapForUnit",
        C_Map and C_Map.GetBestMapForUnit,
        "player"
    )

    if okMap then
        self.currentMapID =
            ordinaryField(self, mapID, "number", "currentMapID")
    end

    local okMini, minimapMapID = call(
        self,
        "C_Minimap.GetUiMapID",
        C_Minimap and C_Minimap.GetUiMapID
    )

    if okMini then
        self.minimapMapID, self.minimapMapStatus =
            ordinaryField(self, minimapMapID, "number", "minimapMapID")
    else
        self.minimapMapID = nil
        self.minimapMapStatus = C_Minimap and type(C_Minimap.GetUiMapID) == "function"
            and "call-failed" or "api-unavailable"
    end

    local okRadius, radius = call(
        self,
        "C_Minimap.GetViewRadius",
        C_Minimap and C_Minimap.GetViewRadius
    )

    if okRadius then
        self.viewRadius =
            ordinaryField(self, radius, "number", "viewRadius")
    end

    if type(self.currentMapID) ~= "number" then
        return
    end

    local okPlayer, playerPosition = call(
        self,
        "C_Map.GetPlayerMapPosition",
        C_Map and C_Map.GetPlayerMapPosition,
        self.currentMapID,
        "player"
    )

    if okPlayer then
        self.playerX, self.playerY =
            readVector(self, "playerPosition", playerPosition)
    end

    local okSize, width, height = call(
        self,
        "C_Map.GetMapWorldSize",
        C_Map and C_Map.GetMapWorldSize,
        self.currentMapID
    )

    if okSize then
        self.mapWidth =
            ordinaryField(self, width, "number", "mapWidth")
        self.mapHeight =
            ordinaryField(self, height, "number", "mapHeight")
    end
end

-- P0542: independent, original projection math. The inputs are ordinary
-- chart-local east/south world yards, not native pin/frame coordinates.
-- No client geometry is certified merely because this calculation succeeds.
local Projection = {}
Logres.MinimapProjection = Projection

local function projectionOrdinary(v)
    if type(issecretvalue) ~= "function" then return false end
    local ok, secret = pcall(issecretvalue, v)
    return ok and secret == false
end
local function finite(v)
    return projectionOrdinary(v) and type(v) == "number" and v == v
        and v > -math.huge and v < math.huge
end
local function projectionID(v, minimum)
    return finite(v) and v >= minimum and v == math.floor(v)
end

-- P0610: exact native local-map identity, not an instance-type whitelist.
-- Dungeon/Micro maps and Zone maps (e.g. PvP instances) may be usable.
-- Never promote a parent continent, instance ID or an ambiguous map to a floor.
local function instanceLocalMap(map, info)
    if not projectionID(map,1) or not projectionOrdinary(info) or type(info)~="table"
        or not projectionID(info.mapID,1) or info.mapID~=map
        or not projectionID(info.mapType,0) then return false end
    local kind=info.mapType
    return kind==3 or kind==4 or kind==5
end

function Projection:Project(view, point)
    if not projectionOrdinary(view) or type(view) ~= "table"
        or not projectionOrdinary(point) or type(point) ~= "table" then
        return nil, "invalid-context"
    end
    -- A future overlay must establish these identities separately; map ID
    -- alone, native map art and provider spawn history do not prove a floor.
    if not projectionID(view.mapID, 1) or not projectionID(point.mapID, 1)
        or not projectionID(view.instanceID, 0) or not projectionID(point.instanceID, 0)
        or not projectionOrdinary(view.floorKey) or type(view.floorKey) ~= "string"
        or view.floorKey == "" or not projectionOrdinary(point.floorKey)
        or type(point.floorKey) ~= "string"
        or not projectionID(view.generation, 1) or not projectionID(point.generation, 1)
        or point.mapID ~= view.mapID or point.instanceID ~= view.instanceID
        or point.floorKey ~= view.floorKey or point.generation ~= view.generation then
        return nil, "context-mismatch-or-unknown"
    end
    if not finite(view.x) or not finite(view.y) or not finite(point.x) or not finite(point.y)
        or not finite(view.radius) or view.radius <= 0
        or not finite(view.width) or view.width <= 0
        or not finite(view.height) or view.height <= 0
        or not projectionOrdinary(view.rotating) or type(view.rotating) ~= "boolean"
        or not projectionOrdinary(view.shape)
        or (view.shape ~= "SQUARE" and view.shape ~= "ROUND") then
        return nil, "invalid-geometry"
    end
    local dx, dy = point.x - view.x, point.y - view.y
    if view.rotating then
        if not finite(view.facing) then return nil, "heading-unavailable" end
        local c, s = math.cos(view.facing), math.sin(view.facing)
        dx, dy = dx*c - dy*s, dx*s + dy*c
    end
    local u, v = dx/view.radius, dy/view.radius
    if not finite(u) or not finite(v) then return nil, "invalid-offset" end
    local inside = view.shape == "SQUARE" and math.max(math.abs(u), math.abs(v)) <= 1
        or view.shape == "ROUND" and u*u + v*v <= 1
    local x, y = u*view.width/2, -v*view.height/2
    if not finite(x) or not finite(y) then return nil, "invalid-offset" end
    -- Do not float/clamp offscreen points; callers own footprint clipping.
    return {x=x, y=y, inside=inside, u=u, v=v}, "projected"
end

-- P0603: inverse of the existing yard-space projection. The caller must
-- supply the freshly qualified, same-generation chart view. No clamping.
function Projection:Unproject(view, x, y)
    if not self:Project(view,view) or not finite(x) or not finite(y)
        or not finite(view.mapWidth) or view.mapWidth<=0
        or not finite(view.mapHeight) or view.mapHeight<=0 then
        return nil,"invalid-geometry"
    end
    local u,v=2*x/view.width,-2*y/view.height
    if math.max(math.abs(u),math.abs(v))>1
        or (view.shape=="ROUND" and u*u+v*v>1) then return nil,"outside-chart" end
    local dx,dy=u*view.radius,v*view.radius
    if view.rotating then
        local c,s=math.cos(view.facing),math.sin(view.facing)
        dx,dy=dx*c+dy*s,-dx*s+dy*c
    end
    local mx,my=(view.x+dx)/view.mapWidth,(view.y+dy)/view.mapHeight
    if not finite(mx) or not finite(my) or mx<0 or mx>1 or my<0 or my>1 then
        return nil,"outside-map"
    end
    return {mapID=view.mapID,x=mx,y=my},"unprojected"
end

-- A manual geometry sample, separate from the normal Compass capture and
-- its counters. Compare native world-vector axis deltas to map world size;
-- the HBD convention is native vector X=north, Y=west. Never guess a floor,
-- use a fallback zoom table or promote this result into a render lease.
function Probe:CaptureMinimapProjection(emit)
    return self:ReadMinimapProjection(emit, true)
end

-- Shared ordinary view read; only the explicit diagnostic captures query evidence.
function Probe:ReadMinimapProjection(emit, diagnostic)
    local result = {reason="not-sampled", alignment="UNVERIFIED", floorEvidence="UNVERIFIED",
        mapIdentityEvidence="UNVERIFIED", densityStatus="not-sampled"}
    if diagnostic then
        self.minimapProjectionSample = result
        self.minimapProjectionCount = (self.minimapProjectionCount or 0) + 1
        result.sample = self.minimapProjectionCount
    end
    local function finish(reason)
        result.reason = reason
        if emit then
            local fields = {"sample","sampleTime","build","reason","alignment","floorEvidence","mapID","minimapMapID","mapType",
                "parentMapID","playerX","playerY","mapWidth","mapHeight","radius","zoom","requestedZoom",
                "rotating","facing","terrainWidth","terrainHeight","shape","worldToken",
                "instanceID","eastNorth","eastWest","southNorth","southWest","playerResidual",
                "geographyStatus","geographyRows","geographyCachedEligible","geographyUnknown",
                "minimapMapStatus","mapIdentityEvidence","densityStatus","densityNativeRows","densityAcceptedRows","densityProviderRows","densityChecks","densityLimited","densityVetoed","densityWithheld","densityFailures",
                "densityMapStatus","densityLineStatus","densityCells","densityCenterAlpha"}
            for _, key in ipairs(fields) do
                emit("Logres minimap projection " .. key .. "=" .. tostring(result[key]))
            end
        end
        return result
    end
    local scratch = {secretSkipCount=0, failureCount=0}
    local mapReadOK = pcall(Probe.ReadMap, scratch)
    result.minimapMapStatus = scratch.minimapMapStatus or "not-sampled"
    for _, key in ipairs({"currentMapID","minimapMapID","playerX","playerY","mapWidth","mapHeight","viewRadius"}) do
        if finite(scratch[key]) then
            local target = key == "currentMapID" and "mapID" or key == "viewRadius" and "radius" or key
            result[target] = scratch[key]
        end
    end
    local function sample(fn, kind, ...)
        if type(fn) ~= "function" then return nil end
        local ok, value = pcall(fn, ...)
        if not ok or not projectionOrdinary(value) or type(value) ~= kind then return nil end
        if kind == "number" and not finite(value) then return nil end
        return value
    end
    local access = Logres:GetModule("NativeAccess")
    local intent = access and access.GetLiveProjectionIntent and access:GetLiveProjectionIntent()
    if intent then
        result.terrainWidth, result.terrainHeight, result.shape = intent.width, intent.height, intent.shape
        result.requestedZoom = intent.zoom
    end
    result.sampleTime = sample(time, "number") or sample(GetServerTime, "number")
    result.build = sample(function() local _, build = GetBuildInfo(); return build end,"string")
    result.zoom = sample(function() return Minimap:GetZoom() end,"number")
    local rotate = C_CVar and C_CVar.GetCVarBool or GetCVarBool
    result.rotating = sample(rotate, "boolean", "rotateMinimap")
    result.facing = sample(GetPlayerFacing, "number")
    if projectionID(result.mapID,1) then
        local info = sample(C_Map and C_Map.GetMapInfo, "table", result.mapID)
        if info then
            if projectionID(info.mapType,0) then result.mapType = info.mapType end
            if projectionID(info.parentMapID,0) then result.parentMapID = info.parentMapID end
            result.instanceLocalMap=instanceLocalMap(result.mapID,info)
        end
        local provider = Logres:GetModule("QuestieDBNearby")
        if diagnostic and provider and provider.GetQuestGeographySnapshot then
            local geography = provider:GetQuestGeographySnapshot(result.mapID)
            result.geographyStatus = geography.status
            result.geographyRows = #geography.rows
            result.geographyCachedEligible = geography.cachedEligible
            result.geographyUnknown = geography.unknown
        end
    end
    if not intent then return finish("live-lease-unavailable") end
    if not mapReadOK then return finish("map-read-failed") end
    if result.shape ~= "SQUARE" then return finish("shape-unverified") end
    if not projectionID(result.mapID,1)
        or not projectionID(result.zoom,0) or result.zoom ~= result.requestedZoom
        or not finite(result.playerX) or result.playerX < 0 or result.playerX > 1
        or not finite(result.playerY) or result.playerY < 0 or result.playerY > 1
        or not finite(result.mapWidth) or result.mapWidth < 10
        or not finite(result.mapHeight) or result.mapHeight < 10
        or not finite(result.radius) or result.radius <= 0
        or result.rotating == nil or (result.rotating and not finite(result.facing)) then
        return finish("map-or-view-unavailable")
    end
    -- A missing optional minimap map ID is not a map mismatch. Permit only
    -- an absent ordinary value or missing method to reach world corroboration.
    -- Restricted, invalid and failed reads are not evidence of absence.
    if result.minimapMapStatus == "ordinary" then
        if not projectionID(result.minimapMapID,1) then return finish("minimap-map-invalid") end
        if result.mapID ~= result.minimapMapID then return finish("minimap-map-mismatch") end
    elseif result.minimapMapStatus ~= "api-unavailable" and result.minimapMapStatus ~= "absent" then
        return finish("minimap-map-unverified")
    end
    -- This independent diagnostic can establish quest data availability even
    -- when world position corroboration subsequently fails. No live rendering.
    if diagnostic then
        local densityOK = pcall(Probe.CaptureQuestDensityEvidence,self,scratch,result)
        if not densityOK then result.densityStatus="diagnostic-failed" end
    end
    if type(CreateVector2D) ~= "function" or not C_Map or type(C_Map.GetWorldPosFromMapPos) ~= "function" then
        return finish("world-conversion-unavailable")
    end
    local function world(x,y)
        local ok, token, vector = pcall(function()
            return C_Map.GetWorldPosFromMapPos(result.mapID, CreateVector2D(x,y))
        end)
        if not ok or not projectionID(token,0) then return end
        local vectorOK,n,w = pcall(readVector,scratch,"projection.world",vector)
        if vectorOK and finite(n) and finite(w) then return token,n,w end
    end
    local px, py = result.playerX, result.playerY
    -- Ten-yard signed probes, kept inside normalized map bounds.
    local sx = px + 10/result.mapWidth <= 1 and 10 or -10
    local sy = py + 10/result.mapHeight <= 1 and 10 or -10
    local token,n,w = world(px,py)
    local et,en,ew = world(px+sx/result.mapWidth,py)
    local st,sn,sw = world(px,py+sy/result.mapHeight)
    if token == nil or token ~= et or token ~= st then return finish("world-conversion-inconsistent") end
    result.worldToken=token
    result.eastNorth,result.eastWest=(en-n)/sx,(ew-w)/sx
    result.southNorth,result.southWest=(sn-n)/sy,(sw-w)/sy
    if math.abs(result.eastNorth)>0.05 or math.abs(result.eastWest+1)>0.05
        or math.abs(result.southNorth+1)>0.05 or math.abs(result.southWest)>0.05 then
        return finish("world-axis-unverified")
    end
    if type(UnitPosition) ~= "function" then return finish("player-world-unavailable") end
    local ok, pn, pw, _, instance = pcall(UnitPosition,"player")
    if not ok or not finite(pn) or not finite(pw) or not projectionID(instance,0) then
        return finish("player-world-unavailable")
    end
    result.instanceID = instance
    result.playerResidual = math.sqrt((pn-n)^2+(pw-w)^2)
    if instance ~= token or result.playerResidual > 5 then return finish("player-world-mismatch") end
    result.mapIdentityEvidence = result.minimapMapStatus == "ordinary"
        and "matched-minimap-map" or "world-corroborated-without-minimap-id"
    -- This is a capability sample, not a floor or landmark alignment PASS.
    return finish("ordinary-world-basis-candidate")
end

-- P0543: independent, non-rendering density model in stable map-chart yards.
-- These are candidate data, not proven floor/landmark alignment. The live
-- renderer must still establish compatible world context and clipping.
local Density = {}
Logres.QuestOpportunityDensity = Density
local DENSITY_CELL, DENSITY_SIGMA, DENSITY_CAP = 32, 45, 128

function Density:Build(map,width,height,px,py,radius,providerRows,nativeRows)
    local result={cells={},status="invalid-chart"}
    if not projectionID(map,1) or not finite(width) or not finite(height)
        or width<=0 or height<=0 or not finite(px) or not finite(py)
        or px<0 or px>1 or py<0 or py>1 or not finite(radius) or radius<=0
        or not projectionOrdinary(providerRows) or type(providerRows)~="table"
        or not projectionOrdinary(nativeRows) or type(nativeRows)~="table" then return result end
    local groups, nativeIDs, questGroups = {},{},{}
    local function add(row,key,id)
        if not projectionID(id,1) or not finite(row.x) or not finite(row.y)
            or row.x<0 or row.x>1 or row.y<0 or row.y>1 then return end
        local cx,cy=math.floor(row.x*width/DENSITY_CELL),math.floor(row.y*height/DENSITY_CELL)
        local cellKey=cx..":"..cy
        local group=groups[key] or {cells={},ids={}}
        groups[key]=group
        group.cells[cellKey]={x=(cx+0.5)*DENSITY_CELL,y=(cy+0.5)*DENSITY_CELL}
        group.ids[id]=true
        local owners=questGroups[id] or {}
        owners[key]=true;questGroups[id]=owners
    end
    for i=1,math.min(#nativeRows,56) do
        local row=nativeRows[i]
        if projectionOrdinary(row) and type(row)=="table" and projectionID(row.questID,1)
            and finite(row.x) and finite(row.y) and row.x>=0 and row.x<=1 and row.y>=0 and row.y<=1 then
            nativeIDs[row.questID]=true
            add(row,"quest:"..row.questID,row.questID)
        end
    end
    -- Independent typed identities: an object ID and an NPC ID can coincide.
    -- Keep each original source cap; the combined field still has cap128.
    local npcRows, objectRows=0,0
    for i=1,math.min(#providerRows,2048) do
        local row=providerRows[i]
        if projectionOrdinary(row) and type(row)=="table" and projectionID(row.mapID,1) and row.mapID==map
            and projectionOrdinary(row.npcID) and projectionOrdinary(row.objectID)
            and projectionOrdinary(row.questIDs) and type(row.questIDs)=="table" then
            local key
            if row.objectID==nil and projectionID(row.npcID,1) and npcRows<1024 then
                npcRows=npcRows+1;key="npc:"..row.npcID
            elseif row.npcID==nil and projectionID(row.objectID,1) and objectRows<1024 then
                objectRows=objectRows+1;key="object:"..row.objectID
            end
            if key then
                for j=1,math.min(#row.questIDs,32) do
                    local id=row.questIDs[j]
                    if projectionID(id,1) and not nativeIDs[id] then add(row,key,id) end
                end
            end
        end
    end
    local function count(t) local n=0;for _ in pairs(t) do n=n+1 end;return n end
    local function keys(t) local out={};for k in pairs(t) do out[#out+1]=k end;table.sort(out);return out end
    local cells={}
    local reach=radius*math.sqrt(2)+3*DENSITY_SIGMA
    for _,key in ipairs(keys(groups)) do
        local group=groups[key]
        local sum,largest=0,0
        for _,id in ipairs(keys(group.ids)) do
            local share=1/count(questGroups[id]);sum=sum+share;largest=math.max(largest,share)
        end
        -- One NPC weight, modest distinct-quest increment, split alternatives.
        local weight=math.min(1.5,largest+0.2*(sum-largest))/count(group.cells)
        for _,cellKey in ipairs(keys(group.cells)) do
            local cell=group.cells[cellKey]
            if math.abs(cell.x-px*width)<=reach and math.abs(cell.y-py*height)<=reach then
                local entry=cells[cellKey] or {x=cell.x,y=cell.y,weight=0}
                entry.weight=math.min(1.5,entry.weight+weight);cells[cellKey]=entry
            end
        end
    end
    for _,key in ipairs(keys(cells)) do result.cells[#result.cells+1]=cells[key] end
    table.sort(result.cells,function(a,b)
        local ad=(a.x-px*width)^2+(a.y-py*height)^2
        local bd=(b.x-px*width)^2+(b.y-py*height)^2
        if ad~=bd then return ad<bd end
        if a.x~=b.x then return a.x<b.x end
        return a.y<b.y
    end)
    result.status=#result.cells>DENSITY_CAP and "model-partial" or "chart-candidate"
    for i=#result.cells,DENSITY_CAP+1,-1 do result.cells[i]=nil end
    return result
end

function Density:Opacity(model,x,y)
    if not projectionOrdinary(model) or type(model)~="table" or not finite(x) or not finite(y)
        or not projectionOrdinary(model.cells) or type(model.cells)~="table" then return nil end
    local total=0
    for i=1,math.min(#model.cells,DENSITY_CAP) do
        local cell=model.cells[i]
        if not projectionOrdinary(cell) or type(cell)~="table" or not finite(cell.x) or not finite(cell.y)
            or not finite(cell.weight) or cell.weight<0 or cell.weight>1.5 then return nil end
        local d2=(x-cell.x)^2+(y-cell.y)^2
        if d2<=(3*DENSITY_SIGMA)^2 then total=total+cell.weight*math.exp(-d2/(2*DENSITY_SIGMA^2)) end
    end
    return 0.28*(1-math.exp(-0.8*total))
end

local function proximityRead(fn,...)
    if type(fn)~="function" then return nil,false end
    local ok,v=pcall(fn,...)
    if ok and projectionOrdinary(v) then return v,true end
    return nil,false
end
local function hoverText(value,limit)
    if projectionOrdinary(value) and type(value)=="string" and #value>0 and #value<=limit
        and not value:find("[%c|]") then return value end
end
local function readObjectiveGroups(log,id)
    local list=proximityRead(log.GetQuestObjectives,id)
    if type(list)~="table" then return nil,"live-objectives-unavailable",{} end
    local reason,hoverObjectives=nil,{}
    local groups,open,n={},0,0
    for key,row in pairs(list) do
        n=n+1
        if n>8 or not projectionID(key,1) or key>8 or not projectionOrdinary(row) or type(row)~="table" then reason="live-objective-shape";break end
        if not projectionOrdinary(row.type) then reason="live-objective-secret";break end
        local group=row.type=="monster" and 1 or row.type=="object" and 2 or row.type=="item" and 3 or nil
        if not group then reason="live-objective-kind";break end
        if not projectionOrdinary(row.finished) or type(row.finished)~="boolean"
            or not projectionID(row.numRequired,1) or not projectionID(row.numFulfilled,0)
            or (row.finished==false and row.numFulfilled>=row.numRequired) then reason="live-progress-unverified";break end
        local state=groups[group] or {total=0,open=0,rows={}};groups[group]=state;state.total=state.total+1
        -- Optional identity evidence only. Unreadable text does not
        -- invalidate an otherwise ordinary wholly-open kind.
        local label,labelReason
        if not projectionOrdinary(row.text) then labelReason="text-secret"
        elseif type(row.text)~="string" or #row.text>256 then labelReason="text-shape"
        else
            local name,fulfilled,required=row.text:match("^(.+):%s*(%d+)%s*/%s*(%d+)$")
            -- QuestieLib documents Forever's leading counter layout
            -- ("0/1 Wolf slain"). Both complete layouts must agree
            -- with the independent structured live progress.
            if not name then fulfilled,required,name=row.text:match("^%s*(%d+)%s*/%s*(%d+)%s+(.+)$") end
            if name then name=name:match("^%s*(.-)%s*$") end
            if name and #name>0 and #name<=160 and #fulfilled<=12 and #required<=12
                and tonumber(fulfilled)==row.numFulfilled and tonumber(required)==row.numRequired then label=name
            else labelReason="text-format" end
        end
        state.rows[#state.rows+1]={label=label,finished=row.finished,labelReason=labelReason}
        if row.finished==false then
            state.open=state.open+1;open=open+1
            if hoverText(label,160) then hoverObjectives[key]=label..": "..row.numFulfilled.."/"..row.numRequired end
        end
    end
    if not reason then
        if n~=#list then reason="live-objective-shape"
        elseif open==0 then reason="no-unfinished-objectives"
        end
    end
    if reason then return nil,reason,hoverObjectives end
    return groups,nil,hoverObjectives
end

-- Zone-wide ranking uses the same validated progress identity as hatching,
-- without the local radius, minimum-two-spawn, or 16-region display budget.
function Probe:ReadProximityQuest(map,id,native)
    local log=C_QuestLog
    if not log or not projectionID(id,1) or not projectionID(map,1) then return nil,"source-unavailable" end
    local on,ready=proximityRead(log.IsOnQuest,id),proximityRead(log.ReadyForTurnIn,id)
    if on~=true or type(ready)~="boolean" then return nil,"acceptance-or-progress-unverified" end
    local provider=Logres:GetModule("QuestieDBNearby")
    local groups,why
    if ready then groups={} else groups,why=readObjectiveGroups(log,id) end
    if not groups then return nil,why end
    if ready and native and native[id] then return native[id],"native-turn-in",true end
    if provider and type(provider.ReadObjectiveTerritory)=="function" then
        local ok,points,reason=pcall(provider.ReadObjectiveTerritory,provider,map,id,groups,nil,4096,
            ready and "zone-turn-in" or "zone-proximity")
        if ok and points then return points,reason,ready end
        why=ok and reason or "provider-read-failed"
    end
    -- A documented native next-waypoint is a destination, not a guessed
    -- spawn or an available-quest map pin. Accept only exact current map.
    if type(log.GetNextWaypoint)=="function" then
        local ok,m,x,y=pcall(log.GetNextWaypoint,id)
        if ok and projectionID(m,1) and m==map and finite(x) and finite(y) and x>=0 and x<=1 and y>=0 and y<=1 and (x~=0 or y~=0) then
            return {{x=x,y=y}},ready and "native-turn-in-waypoint" or "native-next-waypoint",ready,why
        end
    end
    -- The map-scoped API supplies coordinates in the requested exact map.
    -- It is a documented navigation destination, not a historical spawn.
    if ready and type(log.GetNextWaypointForMap)=="function" then
        local ok,x,y=pcall(log.GetNextWaypointForMap,id,map)
        if ok and finite(x) and finite(y) and x>=0 and x<=1 and y>=0 and y<=1 and (x~=0 or y~=0) then
            return {{x=x,y=y}},"native-turn-in-map-waypoint",true,why
        end
    end
    return nil,why or "destination-unverified",ready
end

function Probe:ReadProximityNativeDestinations(map)
    local log=C_QuestLog
    local rows=log and proximityRead(log.GetQuestsOnMap,map)
    local result={}
    if type(rows)~="table" then return result end
    local count=0
    for key,row in pairs(rows) do
        count=count+1
        if count>128 or not projectionID(key,1) or key>128 or not projectionOrdinary(row) or type(row)~="table" then return {} end
        if projectionID(row.questID,1) and projectionID(row.mapID,1) and row.mapID==map
            and projectionOrdinary(row.isQuestStart) and row.isQuestStart==false
            and finite(row.x) and finite(row.y) and row.x>=0 and row.x<=1 and row.y>=0 and row.y<=1
            and (row.x~=0 or row.y~=0) then
            local list=result[row.questID] or {};result[row.questID]=list
            list[#list+1]={x=row.x,y=row.y}
        end
    end
    if count~=#rows then return {} end
    return result
end

function Probe:ReadProximityContext()
    local map=proximityRead(C_Map and C_Map.GetBestMapForUnit,"player")
    local instanced=proximityRead(IsInInstance)
    if not projectionID(map,1) or type(instanced)~="boolean" then return nil end
    local info=proximityRead(C_Map.GetMapInfo,map)
    local zone=Enum and Enum.UIMapType and Enum.UIMapType.Zone
    if instanced then
        if not instanceLocalMap(map,info) then return nil end
    elseif not projectionID(zone,0) or type(info)~="table" or not projectionID(info.mapType,0) or info.mapType~=zone then return nil end
    local pos=proximityRead(C_Map.GetPlayerMapPosition,map,"player")
    if type(pos)~="table" and type(pos)~="userdata" then return nil end
    local ok,x,y=pcall(function() return pos:GetXY() end)
    local sized,w,h=pcall(C_Map.GetMapWorldSize,map)
    if not ok or not sized or not finite(x) or not finite(y) or x<0 or x>1 or y<0 or y>1
        or not finite(w) or not finite(h) or w<=0 or h<=0 then return nil end
    return {map=map,x=x,y=y,w=w,h=h,instanced=instanced}
end

-- P0560: independent accepted-log membership, ordinary live objective state,
-- and local historical geography. Never infer a quest's identity from a map pin.
function Probe:ReadObjectiveTerritories(map,accepted,footprint)
    local result={status="unavailable",regions={},checked=0,withheld=0,points=0,decisions={},logStatus="unavailable"}
    local provider=Logres:GetModule("QuestieDBNearby")
    local log=C_QuestLog
    if not provider or type(provider.ReadObjectiveTerritory)~="function" or not log
        or type(log.GetQuestObjectives)~="function" or type(log.ReadyForTurnIn)~="function"
        or type(log.IsOnQuest)~="function" then return result end
    local function read(fn,...)
        if type(fn)~="function" then return nil,false end
        local ok,v=pcall(fn,...)
        if ok and projectionOrdinary(v) then return v,true end
        return nil,false
    end
    local ids,seen,decisions,acceptedNames={},{},{},{}
    local function add(id)
        if projectionID(id,1) and not seen[id] then seen[id]=true;ids[#ids+1]=id end
    end
    -- Preserve accepted-map priority, then supplement from ordinary quest-log
    -- IDs. Headers are nil/0; no map POI is required for objective geography.
    for _,row in ipairs(accepted) do
        add(row.questID)
        if projectionID(row.questID,1) then acceptedNames[row.questID]=hoverText(row.name,160) or acceptedNames[row.questID] end
    end
    local count=read(log.GetNumQuestLogEntries)
    if projectionID(count,0) and count<=128 and type(log.GetQuestIDForLogIndex)=="function" then
        result.logStatus="ordinary-log"
        for index=1,count do
            local id,ok=read(log.GetQuestIDForLogIndex,index)
            if ok and (id==nil or id==0 or projectionID(id,1)) then add(id)
            else result.logStatus="partial-log" end
        end
    end
    result.status="historical-partial"
    for _,id in ipairs(ids) do
        if result.checked>=32 then result.status="bounded-partial";break end
        result.checked=result.checked+1
        local points,reason,identityDetail
        local hoverObjectives={}
        local on,ready=read(log.IsOnQuest,id),read(log.ReadyForTurnIn,id)
        if on~=true then reason="acceptance-unverified"
        elseif ready~=false then reason=ready==true and "ready-for-turn-in" or "turn-in-unverified"
        elseif #result.regions>=16 or result.points>126 then reason="generation-budget"
        else
            local groups,groupReason,hover=readObjectiveGroups(log,id)
            hoverObjectives=hover
            if not groups then reason=groupReason
            else
                local ok,p,r,detail=pcall(provider.ReadObjectiveTerritory,provider,map,id,groups,footprint,math.min(64,128-result.points))
                if ok then points,reason,identityDetail=p,r,detail else reason="provider-read-failed" end
            end
        end
        if points and result.points+#points<=128 then
            local objectives={}
            for i=1,8 do if hoverObjectives[i] then objectives[#objectives+1]=hoverObjectives[i] end end
            local name=hoverText(read(log.GetTitleForQuestID,id),160) or acceptedNames[id]
            result.regions[#result.regions+1]={questID=id,points=points,name=name,objectives=objectives}
            result.points=result.points+#points
        else
            result.withheld=result.withheld+1
            result.lastWithheld=reason or "generation-budget"
        end
        local decision=id..":"..(reason or "generation-budget")..(points and ":"..#points or "")
        -- Fixed reason codes only, never objective text or private values.
        if type(identityDetail)=="string" and #decision+#identityDetail+1<=72 then decision=decision..":"..identityDetail end
        decisions[#decisions+1]=decision
    end
    result.decisions=decisions
    return result
end

-- P0575: native trivial classification applies only to already-qualified
-- available opportunities. Unknown classification preserves existing eligible
-- coverage; never converts an unknown/unqualified quest into an offer.
function Probe:FilterChartTrivial(providerRows,nativeRows)
    local memo={}
    local function keep(id)
        if not projectionID(id,1) then return false end
        if memo[id]==nil then
            local fn=C_QuestLog and C_QuestLog.IsQuestTrivial
            local ok,value=pcall(fn,id)
            memo[id]=not (ok and projectionOrdinary(value) and value==true)
        end
        return memo[id]
    end
    local rows,native={},{}
    for i=1,math.min(#nativeRows,56) do
        local row=nativeRows[i]
        if projectionOrdinary(row) and type(row)=="table" and keep(row.questID) then native[#native+1]=row end
    end
    for i=1,math.min(#providerRows,2048) do
        local row=providerRows[i]
        if projectionOrdinary(row) and type(row)=="table" and projectionOrdinary(row.questIDs) and type(row.questIDs)=="table" then
            local ids={}
            for j=1,math.min(#row.questIDs,32) do
                local id=row.questIDs[j];if keep(id) then ids[#ids+1]=id end
            end
            if #ids>0 then rows[#rows+1]={mapID=row.mapID,npcID=row.npcID,objectID=row.objectID,x=row.x,y=row.y,questIDs=ids} end
        end
    end
    return rows,native
end

function Probe:CaptureQuestDensityEvidence(scratch,result)
    -- Fresh sanitized source reads on a scratch owner. Set the existing
    -- request-map latch to prohibit a quest-line request from this read-only action.
    scratch.DistanceYards=Probe.DistanceYards
    scratch.RequestAvailableQuestLinesForCurrentMap=Probe.RequestAvailableQuestLinesForCurrentMap
    scratch.questLineRequestMapID=scratch.currentMapID
    scratch.availableQuestRows={};scratch.availableQuestScanned=0
    scratch.availableQuestPositioned=0;scratch.availableQuestNearby=0
    scratch.questMapRows={};scratch.questMapScanned=0;scratch.questMapNearby=0;scratch.questMapAccepted=0
    local mapOK=pcall(Probe.ReadQuestMapPOIs,scratch)
    local lineOK=pcall(Probe.ReadAvailableQuestLines,scratch)
    local nativeRows,nativeIDs={},{}
    local function offer(row)
        if projectionID(row.questID,1) and finite(row.x) and finite(row.y)
            and row.x>=0 and row.x<=1 and row.y>=0 and row.y<=1 then
            nativeRows[#nativeRows+1]=row;nativeIDs[row.questID]=true
        end
    end
    if mapOK then
        for _,row in ipairs(scratch.questMapRows) do if row.role=="poi" then offer(row) end end
    end
    if lineOK then
        for _,row in ipairs(scratch.availableQuestRows) do if row.eligible==true then offer(row) end end
    end
    result.densityMapStatus=mapOK and scratch.questMapStatus or "read-failed"
    result.densityLineStatus=lineOK and scratch.availableQuestReason or "read-failed"
    result.densityNativeRows=#nativeRows
    result.densityAcceptedRows=mapOK and scratch.questMapAccepted or nil
    local provider=Logres:GetModule("QuestieDBNearby")
    local query={status="provider-unavailable",rows={},checked=0,limited=false,vetoed=0,withheld=0,failures=0}
    if provider and provider.QueryQuestGeography then
        local reach=result.radius*math.sqrt(2)+3*DENSITY_SIGMA+DENSITY_CELL
        local ok,value=pcall(provider.QueryQuestGeography,provider,result.mapID,result.playerX,result.playerY,
            result.mapWidth,result.mapHeight,reach,nativeIDs,scratch.densityBatch)
        if ok then query=value else query.status="provider-query-failed" end
    end
    result.densityStatus=query.status
    result.densityProviderRows=#query.rows;result.densityChecks=query.checked
    result.densityLimited=query.limited;result.densityVetoed=query.vetoed
    result.densityTotalChecks=query.totalChecked or query.checked
    result.densityPasses=query.passes or 1
    result.densityPending=query.pending==true and result.densityMapStatus=="ordinary-list" and result.densityLineStatus=="ordinary-list"
    result.densityBatchReason=query.batchReason
    result.densityBudgetSubset=query.budgetSubset==true and scratch.densityBatch~=nil
        and result.densityStatus=="query-partial" and result.densityBatchReason=="bounded-limit"
        and result.densityMapStatus=="ordinary-list" and result.densityLineStatus=="ordinary-list"
        and result.densityLimited==true and query.failures==0 and not result.densityPending
    result.densityCompletenessReason=query.completenessReason
    result.densityLocalHistoryIncomplete=query.localHistoryIncomplete
    result.densityWithheld=query.withheld;result.densityFailures=query.failures
    result.objectIndexStatus=query.objectIndexStatus;result.objectIndexedRows=query.objectIndexedRows
    result.objectIndexWithheld=query.objectIndexWithheld;result.objectQualifiedRows=query.objectRows
    result.objectChecked=query.objectChecked;result.objectLimited=query.objectLimited
    result.objectDeferred=query.objectDeferred==true
    result.objectWithheld=query.objectWithheld;result.objectFailures=query.objectFailures
    result.nearestObjectID=query.nearestObjectID;result.nearestObjectQuestID=query.nearestObjectQuestID
    result.nearestObjectReason=query.nearestObjectReason
    local eligibleRows=query.rows
    if scratch.includeTrivial==false and not result.densityPending then
        eligibleRows,nativeRows=Probe:FilterChartTrivial(eligibleRows,nativeRows)
    end
    local model
    if result.densityPending then model={status="pending",cells={}}
    else
        local rows=eligibleRows
        if result.densityBudgetSubset then
            rows={}
            for _,row in ipairs(eligibleRows) do if row.npcID then rows[#rows+1]=row end end
        end
        model=Density:Build(result.mapID,result.mapWidth,result.mapHeight,result.playerX,result.playerY,
            result.radius,rows,nativeRows)
    end
    -- A new optional object feed must not erase the previously usable NPC
    -- field if combined density exceeds the existing geographic cap.
    if not result.densityBudgetSubset and model.status=="model-partial" and (query.objectRows or 0)>0 then
        local npcOnly={}
        for _,row in ipairs(eligibleRows) do if row.npcID then npcOnly[#npcOnly+1]=row end end
        model=Density:Build(result.mapID,result.mapWidth,result.mapHeight,result.playerX,result.playerY,
            result.radius,npcOnly,nativeRows)
        result.objectModelStatus="object-model-cap-npc-fallback"
    end
    result.densityCells=#model.cells
    -- Aggregate only; no exact giver location or model is exported or rendered.
    result.densityCenterAlpha=Density:Opacity(model,result.playerX*result.mapWidth,result.playerY*result.mapHeight)
    if model.status=="model-partial" then result.densityStatus="model-partial" end
    if model.status~="chart-candidate" then result.densityBudgetSubset=false end
    local accepted={}
    if mapOK then
        for _,row in ipairs(scratch.questMapRows) do
            if row.role=="quest" and projectionID(row.questID,1) and finite(row.x) and finite(row.y)
                and row.x>=0 and row.x<=1 and row.y>=0 and row.y<=1 then accepted[#accepted+1]=row end
        end
    end
    -- Private ordinary model; diagnostic caller ignores the return values.
    return model,accepted
end

function Probe:DistanceYards(x, y)
    if type(x) ~= "number"
        or type(y) ~= "number"
        or type(self.playerX) ~= "number"
        or type(self.playerY) ~= "number"
        or type(self.mapWidth) ~= "number"
        or type(self.mapHeight) ~= "number"
        or self.mapWidth <= 0
        or self.mapHeight <= 0
    then
        return nil
    end

    local dx = (x - self.playerX) * self.mapWidth
    local dy = (y - self.playerY) * self.mapHeight
    return math.sqrt(dx * dx + dy * dy)
end

function Probe:ReadTracking()
    local okCount, rawCount = call(
        self,
        "C_Minimap.GetNumTrackingTypes",
        C_Minimap and C_Minimap.GetNumTrackingTypes
    )

    if not okCount then
        return
    end

    local count, state =
        ordinaryField(self, rawCount, "number", "trackingCount")

    if state ~= "ordinary" then
        return
    end

    count = math.max(0, math.floor(count))
    self.trackingCount = count
    self.trackingScanned = math.min(count, MAX_TRACKING_TYPES)
    self.trackingTruncated = count > MAX_TRACKING_TYPES

    for index = 1, self.trackingScanned do
        local row = { index = index }

        local okInfo, info = call(
            self,
            "C_Minimap.GetTrackingInfo",
            C_Minimap and C_Minimap.GetTrackingInfo,
            index
        )

        if okInfo then
            local ordinaryInfo, infoState =
                ordinaryField(self, info, nil, "trackingInfo")

            if infoState == "ordinary" then
                row.name =
                    ordinaryField(
                        self,
                        ordinaryInfo.name,
                        "string",
                        "trackingInfo.name"
                    )
                row.active =
                    ordinaryField(
                        self,
                        ordinaryInfo.active,
                        "boolean",
                        "trackingInfo.active"
                    )
                row.kind =
                    ordinaryField(
                        self,
                        ordinaryInfo.type,
                        "string",
                        "trackingInfo.type"
                    )
                row.subType =
                    ordinaryField(
                        self,
                        ordinaryInfo.subType,
                        "number",
                        "trackingInfo.subType"
                    )
                row.spellID =
                    ordinaryField(
                        self,
                        ordinaryInfo.spellID,
                        "number",
                        "trackingInfo.spellID"
                    )

                if row.active == true then
                    self.trackingActive = self.trackingActive + 1
                end
            end
        end

        local okFilter, filter = call(
            self,
            "C_Minimap.GetTrackingFilter",
            C_Minimap and C_Minimap.GetTrackingFilter,
            index
        )

        if okFilter then
            local ordinaryFilter, filterState =
                ordinaryField(self, filter, nil, "trackingFilter")

            if filterState == "ordinary" then
                row.filterID =
                    ordinaryField(
                        self,
                        ordinaryFilter.filterID,
                        "number",
                        "trackingFilter.filterID"
                    )
                row.filterSpellID =
                    ordinaryField(
                        self,
                        ordinaryFilter.spellID,
                        "number",
                        "trackingFilter.spellID"
                    )
            end
        end

        self.trackingRows[#self.trackingRows + 1] = row
    end
end

function Probe:ReadAreaPOIs()
    if type(self.currentMapID) ~= "number" then
        return
    end

    local okList, ids = call(
        self,
        "C_AreaPoiInfo.GetAreaPOIForMap",
        C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIForMap,
        self.currentMapID
    )

    if not okList then
        return
    end

    local ordinaryIDs, listState =
        ordinaryField(self, ids, nil, "areaPoiIDs")

    if listState ~= "ordinary" then
        return
    end

    for index = 1, MAX_AREA_POIS do
        local rawID = ordinaryIDs[index]

        if isSecret(rawID) then
            self.secretSkipCount = self.secretSkipCount + 1
            self.lastSecret = "areaPoiID"
        elseif rawID == nil then
            return
        elseif type(rawID) ~= "number" then
            self.failureCount = self.failureCount + 1
            self.lastFailure = "areaPoiID:unexpected-" .. type(rawID)
            return
        else
            self.areaPoiScanned = self.areaPoiScanned + 1

            local okInfo, info = call(
                self,
                "C_AreaPoiInfo.GetAreaPOIInfo",
                C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIInfo,
                self.currentMapID,
                rawID
            )

            if okInfo then
                local ordinaryInfo, infoState =
                    ordinaryField(self, info, nil, "areaPoiInfo")

                if infoState == "ordinary" then
                    local row = { id = rawID }
                    row.name =
                        ordinaryField(
                            self,
                            ordinaryInfo.name,
                            "string",
                            "areaPoiInfo.name"
                        )
                    row.x, row.y =
                        readVector(
                            self,
                            "areaPoiInfo.position",
                            ordinaryInfo.position
                        )

                    if type(row.x) == "number"
                        and type(row.y) == "number"
                    then
                        self.areaPoiOrdinary =
                            self.areaPoiOrdinary + 1
                        row.distanceYards =
                            self:DistanceYards(row.x, row.y)

                        if type(row.distanceYards) == "number"
                            and type(self.viewRadius) == "number"
                            and self.viewRadius >= 0
                            and row.distanceYards <= self.viewRadius
                        then
                            row.withinViewRadius = true
                            self.areaPoiWithinRadius =
                                self.areaPoiWithinRadius + 1
                        else
                            row.withinViewRadius = false
                        end
                    end

                    self.areaPoiRows[#self.areaPoiRows + 1] = row
                end
            end
        end
    end

    self.areaPoiTruncated = true
end

-- One explicit source request after an ordinary empty quest-line list.
-- The current map is already ordinary-field validated by ReadMap. This is
-- NOT a recurring refresh, source scrape or request to move the native UI.
function Probe:RequestAvailableQuestLinesForCurrentMap()
    if self.questLineRequestMapID == self.currentMapID then
        return
    end
    if type(self.currentMapID) ~= "number" then
        return
    end
    local api = apiPresence()
    if not api.questLineRequest then
        self.questLineRequestStatus = "api-unavailable"
        return
    end
    self.questLineRequestMapID = self.currentMapID
    self.questLineRequestAttemptCount = self.questLineRequestAttemptCount + 1
    local ok, errorText = pcall(C_QuestLine.RequestQuestLinesForMap, self.currentMapID)
    if ok then
        self.questLineRequestStatus = "requested-awaiting-source"
        self.questLineRequestError = nil
    else
        self.questLineRequestStatus = "request-call-failed"
        self.questLineRequestError = safeErrorText(errorText)
    end
end

-- Optional read-only capability probe. Quest-line positions are NOT assumed
-- to cover every quest giver; Compass only renders qualified source-backed rows.
function Probe:ReadAvailableQuestLines()
    local api = apiPresence()
    self.availableQuestAPIAvailable =
        api.availableQuestLines and api.questOnQuest and api.questCompleted

    if not self.availableQuestAPIAvailable then
        self.availableQuestReason = "optional-api-unavailable"
        return
    end
    if type(self.currentMapID) ~= "number" then
        self.availableQuestReason = "current-map-unavailable"
        return
    end

    -- Observe a list; only request once if the ordinary list is empty.
    local ok, rawList = pcall(
        C_QuestLine.GetAvailableQuestLines, self.currentMapID
    )
    if not ok then
        self.availableQuestReason = "quest-lines-call-unavailable"
        return
    end
    local lines, state = ordinaryField(
        self, rawList, "table", "availableQuestLines"
    )
    if state ~= "ordinary" then
        self.availableQuestReason = "quest-lines-" .. state
        return
    end
    self.availableQuestReason = "ordinary-list"

    for index = 1, MAX_AVAILABLE_QUEST_LINES do
        local rawRow = lines[index]
        if isSecret(rawRow) then
            self.secretSkipCount = self.secretSkipCount + 1
            self.lastSecret = "availableQuestLine"
        elseif rawRow == nil then
            if index == 1 then
                self:RequestAvailableQuestLinesForCurrentMap()
            end
            return
        elseif type(rawRow) ~= "table" then
            self.availableQuestReason = "invalid-row"
            return
        else
            self.availableQuestScanned = self.availableQuestScanned + 1
            local readOK, questID, questName, x, y, hidden, inProgress =
                pcall(function()
                    return rawRow.questID, rawRow.questName,
                        rawRow.x, rawRow.y,
                        rawRow.isHidden, rawRow.inProgress
                end)
            if not readOK then
                self.availableQuestReason = "row-field-unavailable"
            else
                local row = { index = index }
                row.questID = ordinaryField(self, questID, "number", "availableQuest.questID")
                row.name = ordinaryField(self, questName, "string", "availableQuest.questName")
                row.x = ordinaryField(self, x, "number", "availableQuest.x")
                row.y = ordinaryField(self, y, "number", "availableQuest.y")
                row.hidden = ordinaryField(self, hidden, "boolean", "availableQuest.isHidden")
                row.inProgress = ordinaryField(
                    self, inProgress, "boolean", "availableQuest.inProgress"
                )

                -- Check known quest-log state instead of assuming every map
                -- quest-line pin represents an unaccepted quest.
                if type(row.questID) == "number" and row.questID > 0 then
                    local onOK, rawOnQuest = pcall(C_QuestLog.IsOnQuest, row.questID)
                    if onOK then
                        row.onQuest = ordinaryField(
                            self, rawOnQuest, "boolean", "availableQuest.onQuest"
                        )
                    end
                    local completeOK, rawCompleted = pcall(
                        C_QuestLog.IsQuestFlaggedCompleted, row.questID
                    )
                    if completeOK then
                        row.completed = ordinaryField(
                            self, rawCompleted, "boolean", "availableQuest.completed"
                        )
                    end
                end

                if type(row.x) == "number"
                    and type(row.y) == "number"
                    and row.x == row.x and row.y == row.y
                    and row.x >= 0 and row.x <= 1
                    and row.y >= 0 and row.y <= 1
                then
                    row.distanceYards = self:DistanceYards(row.x, row.y)
                    if type(row.distanceYards) == "number" then
                        self.availableQuestPositioned =
                            self.availableQuestPositioned + 1
                    end
                end
                -- Requires ordinary explicit eligibility and real local radius.
                row.eligible = row.onQuest == false and row.completed == false
                    and row.hidden == false and row.inProgress ~= true
                row.withinViewRadius = row.eligible
                    and type(row.distanceYards) == "number"
                    and type(self.viewRadius) == "number"
                    and self.viewRadius > 0
                    and row.distanceYards <= self.viewRadius or false
                if row.withinViewRadius then
                    self.availableQuestNearby = self.availableQuestNearby + 1
                end
                self.availableQuestRows[#self.availableQuestRows + 1] = row
            end
        end
    end
    self.availableQuestCapReached = true
end

function Probe:ReadSuperTracking()
    local okAnything, anything = call(
        self,
        "C_SuperTrack.IsSuperTrackingAnything",
        C_SuperTrack and C_SuperTrack.IsSuperTrackingAnything
    )

    if okAnything then
        self.superTrackingAnything =
            ordinaryField(
                self,
                anything,
                "boolean",
                "superTrackingAnything"
            )
    end

    local okQuest, isQuest = call(
        self,
        "C_SuperTrack.IsSuperTrackingQuest",
        C_SuperTrack and C_SuperTrack.IsSuperTrackingQuest
    )

    if okQuest then
        self.superTrackingQuest =
            ordinaryField(
                self,
                isQuest,
                "boolean",
                "superTrackingQuest"
            )
    end

    local okUser, isUser = call(
        self,
        "C_SuperTrack.IsSuperTrackingUserWaypoint",
        C_SuperTrack and C_SuperTrack.IsSuperTrackingUserWaypoint
    )

    if okUser then
        self.superTrackingUserWaypoint =
            ordinaryField(
                self,
                isUser,
                "boolean",
                "superTrackingUserWaypoint"
            )
    end

    local okQuestID, questID = call(
        self,
        "C_SuperTrack.GetSuperTrackedQuestID",
        C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID
    )

    if okQuestID then
        self.superTrackedQuestID =
            ordinaryField(
                self,
                questID,
                "number",
                "superTrackedQuestID"
            )
    end
end

function Probe:ReadNavigation()
    if type(self.currentMapID) ~= "number" then
        return
    end

    local okNav, x, y, description = call(
        self,
        "C_Navigation.GetNextWaypointForMap",
        C_Navigation and C_Navigation.GetNextWaypointForMap,
        self.currentMapID
    )

    if okNav then
        local ordinaryX, stateX =
            ordinaryField(self, x, "number", "navigation.x")
        local ordinaryY, stateY =
            ordinaryField(self, y, "number", "navigation.y")
        local ordinaryDescription =
            ordinaryField(
                self,
                description,
                "string",
                "navigation.description"
            )

        if stateX == "ordinary" and stateY == "ordinary" then
            self.navigationAvailable = true
            self.navigationX = ordinaryX
            self.navigationY = ordinaryY
            self.navigationDescription = ordinaryDescription
            self.navigationDistanceYards =
                self:DistanceYards(ordinaryX, ordinaryY)
        end
    end

    if self.superTrackingQuest ~= true
        or type(self.superTrackedQuestID) ~= "number"
        or self.superTrackedQuestID <= 0
    then
        return
    end

    local questID = self.superTrackedQuestID
    local okQuest, questMapID, qx, qy = call(
        self,
        "C_QuestLog.GetNextWaypoint",
        C_QuestLog and C_QuestLog.GetNextWaypoint,
        questID
    )

    if okQuest then
        local ordinaryMap, mapState =
            ordinaryField(
                self,
                questMapID,
                "number",
                "questWaypoint.mapID"
            )
        local ordinaryX, stateX =
            ordinaryField(self, qx, "number", "questWaypoint.x")
        local ordinaryY, stateY =
            ordinaryField(self, qy, "number", "questWaypoint.y")

        if mapState == "ordinary"
            and stateX == "ordinary"
            and stateY == "ordinary"
        then
            self.questWaypointAvailable = true
            self.questWaypointMapID = ordinaryMap
            self.questWaypointX = ordinaryX
            self.questWaypointY = ordinaryY

            if ordinaryMap == self.currentMapID then
                self.questWaypointDistanceYards =
                    self:DistanceYards(ordinaryX, ordinaryY)
            end
        end
    end

    local okQuestMap, mqx, mqy = call(
        self,
        "C_QuestLog.GetNextWaypointForMap",
        C_QuestLog and C_QuestLog.GetNextWaypointForMap,
        questID,
        self.currentMapID
    )

    if okQuestMap then
        local ordinaryX, stateX =
            ordinaryField(
                self,
                mqx,
                "number",
                "questWaypointForMap.x"
            )
        local ordinaryY, stateY =
            ordinaryField(
                self,
                mqy,
                "number",
                "questWaypointForMap.y"
            )

        if stateX == "ordinary" and stateY == "ordinary" then
            self.questWaypointForMapAvailable = true
            self.questWaypointForMapX = ordinaryX
            self.questWaypointForMapY = ordinaryY
            self.questWaypointForMapDistanceYards =
                self:DistanceYards(ordinaryX, ordinaryY)
        end
    end
end

-- Public quest map rows have a quest-start bit and positioned map coordinates.
-- Do not confuse the quest-start role with an accepted/current quest destination.
function Probe:ReadQuestMapPOIs()
    if type(self.currentMapID) ~= "number" or not C_QuestLog
        or type(C_QuestLog.GetQuestsOnMap) ~= "function" then
        self.questMapStatus = "optional-api-unavailable"
        return
    end
    local ok, raw = pcall(C_QuestLog.GetQuestsOnMap, self.currentMapID)
    if not ok then self.questMapStatus = "call-failed"; return end
    local rows, state = ordinaryField(self, raw, "table", "questMap.list")
    if state ~= "ordinary" then
        self.questMapStatus = "list-" .. state
        return
    end
    self.questMapStatus = "ordinary-list"
    for index=1,MAX_QUEST_MAP_ROWS do
        local rawRow = rows[index]
        if isSecret(rawRow) then
            self.secretSkipCount = self.secretSkipCount + 1
            self.lastSecret = "questMap.row"
        elseif rawRow == nil then
            return
        elseif type(rawRow) == "table" then
            self.questMapScanned = self.questMapScanned + 1
            local questID = ordinaryField(self, rawRow.questID, "number", "questMap.id")
            local mapID = ordinaryField(self, rawRow.mapID, "number", "questMap.map")
            local x = ordinaryField(self, rawRow.x, "number", "questMap.x")
            local y = ordinaryField(self, rawRow.y, "number", "questMap.y")
            local start = ordinaryField(self, rawRow.isQuestStart, "boolean", "questMap.isQuestStart")
            if questID and mapID == self.currentMapID and x and y
                and x>=0 and x<=1 and y>=0 and y<=1 and start ~= nil
            then
                local onQuest = nil
                local completed = nil
                if C_QuestLog.IsOnQuest and C_QuestLog.IsQuestFlaggedCompleted then
                    local okOn, valueOn = pcall(C_QuestLog.IsOnQuest, questID)
                    local okDone, valueDone = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
                    -- Preserve ordinary false. and/or would discard the very
                    -- negative facts needed to qualify an unaccepted offer.
                    if okOn then onQuest = ordinaryField(self, valueOn, "boolean", "questMap.onQuest") end
                    if okDone then completed = ordinaryField(self, valueDone, "boolean", "questMap.completed") end
                end
                local role = nil
                if start == true and onQuest == false and completed == false then
                    role = "poi"
                elseif start == false and onQuest == true then
                    role = "quest"
                end
                if role then
                    local row = { questID=questID, x=x, y=y, role=role }
                    -- P0554: optional live presentation fact, never a native pin visibility claim.
                    if role == "quest" and self.captureTurnInPlacement == true
                        and type(C_QuestLog.ReadyForTurnIn) == "function" then
                        local readyOK, ready = pcall(C_QuestLog.ReadyForTurnIn, questID)
                        if readyOK and hasSecretChecker() then
                            local classified, restricted = pcall(issecretvalue, ready)
                            if classified and restricted == false and type(ready) == "boolean" and ready == true then
                                row.readyForTurnIn = true
                            end
                        end
                    end
                    row.distanceYards = self:DistanceYards(x,y)
                    local maxRadius = role == "quest" and 8 or 1
                    if type(row.distanceYards) == "number"
                        and type(self.viewRadius) == "number" and self.viewRadius > 0
                        and row.distanceYards <= self.viewRadius * maxRadius
                    then
                        self.questMapNearby = self.questMapNearby + 1
                        row.nearby = true
                    end
                    if role == "quest" then self.questMapAccepted = self.questMapAccepted + 1 end
                    if C_QuestLog.GetTitleForQuestID
                        and type(C_QuestLog.GetTitleForQuestID) == "function" then
                        local okName, name = pcall(C_QuestLog.GetTitleForQuestID, questID)
                        if okName then
                            row.name = ordinaryField(self,name,"string","questMap.name")
                        end
                    end
                    self.questMapRows[#self.questMapRows+1] = row
                end
            end
        end
    end
    self.questMapStatus = "row-cap-reached"
end

-- Vignette coordinates are distinct from minimap tracking flags.
-- Only ordinary, currently minimap-visible and living vignettes are eligible.
function Probe:ReadVignettes()
    if not C_VignetteInfo or type(C_VignetteInfo.GetVignettes) ~= "function"
        or type(C_VignetteInfo.GetVignetteInfo) ~= "function"
        or type(C_VignetteInfo.GetVignettePosition) ~= "function"
        or type(self.currentMapID) ~= "number"
    then self.vignetteStatus="optional-api-unavailable"; return end
    local ok, raw = pcall(C_VignetteInfo.GetVignettes)
    if not ok then self.vignetteStatus="call-failed"; return end
    local ids,state = ordinaryField(self,raw,"table","vignette.list")
    if state~="ordinary" then self.vignetteStatus="list-"..state; return end
    self.vignetteStatus="ordinary-list"
    for index=1,MAX_VIGNETTES do
        local rawID = ids[index]
        if isSecret(rawID) then
            self.secretSkipCount = self.secretSkipCount + 1
            self.lastSecret = "vignette.guid"
        elseif rawID == nil then return
        elseif type(rawID) == "string" then
            self.vignetteScanned = self.vignetteScanned + 1
            local okInfo, rawInfo = pcall(C_VignetteInfo.GetVignetteInfo, rawID)
            if okInfo then
                local info,infoState=ordinaryField(self,rawInfo,"table","vignette.info")
                if infoState=="ordinary" then
                    local onMinimap = ordinaryField(self,info.onMinimap,"boolean","vignette.onMinimap")
                    local isDead = ordinaryField(self,info.isDead,"boolean","vignette.dead")
                    if onMinimap==true and isDead==false then
                        local okPos,position=pcall(C_VignetteInfo.GetVignettePosition,rawID,self.currentMapID)
                        if okPos then
                            local x,y=readVector(self,"vignette.position",position)
                            if x and y and x>=0 and x<=1 and y>=0 and y<=1 then
                                local row={ id=index, x=x,y=y, role="poi" }
                                row.name = ordinaryField(self,info.name,"string","vignette.name")
                                local kind = ordinaryField(self,info.type,"number","vignette.type")
                                -- Only a known native treasure classification uses tracking glyphs.
                                if kind and Enum and Enum.VignetteType
                                    and type(Enum.VignetteType.Treasure)=="number"
                                    and kind==Enum.VignetteType.Treasure then
                                    row.role="tracking"
                                end
                                row.distanceYards=self:DistanceYards(x,y)
                                if type(row.distanceYards)=="number"
                                    and type(self.viewRadius)=="number"
                                    and self.viewRadius>0
                                    and row.distanceYards<=self.viewRadius then
                                    row.nearby=true
                                    self.vignetteNearby=self.vignetteNearby+1
                                end
                                self.vignetteRows[#self.vignetteRows+1]=row
                            end
                        end
                    end
                end
            end
        end
    end
    self.vignetteStatus="row-cap-reached"
end

-- P0225: public, current-map position feeds also used by Blizzard map providers.
-- This does not enumerate the engine's minimap tracking blips.
local MAX_NATIVE_OFFER_ROWS = 24
local MAX_NATIVE_QUEST_HUBS = 16

function Probe:ReadNativeOfferFeeds()
    if type(self.currentMapID) ~= "number" or self.currentMapID <= 0 then
        self.nativeOfferStatus = "map-unavailable"
        return
    end
    local mapID = self.currentMapID
    local seen = {}
    for index = 1, #self.availableQuestRows do
        local questID = self.availableQuestRows[index].questID
        if type(questID) == "number" then seen[questID] = true end
    end
    for index = 1, #self.questMapRows do
        local questID = self.questMapRows[index].questID
        if type(questID) == "number" then seen[questID] = true end
    end

    local function candidate(questID, x, y, name, source, hidden, inProgress)
        if isSecret(questID) or isSecret(x) or isSecret(y) or isSecret(name)
            or isSecret(hidden) or isSecret(inProgress) then return end
        if type(questID) ~= "number"
            or questID <= 0 or seen[questID] then return end
        if type(x) ~= "number" or type(y) ~= "number"
            or x ~= x or y ~= y
            or x < 0 or x > 1 or y < 0 or y > 1 then return end
        if hidden ~= false or inProgress ~= false then return end
        if not C_QuestLog or type(C_QuestLog.IsOnQuest) ~= "function"
            or type(C_QuestLog.IsQuestFlaggedCompleted) ~= "function" then return end
        local okOn, rawOn = pcall(C_QuestLog.IsOnQuest, questID)
        local okDone, rawDone = pcall(C_QuestLog.IsQuestFlaggedCompleted, questID)
        if not okOn or not okDone or isSecret(rawOn) or isSecret(rawDone)
            or rawOn ~= false or rawDone ~= false then return end
        local distance = self:DistanceYards(x, y)
        if type(distance) ~= "number" or distance ~= distance
            or type(self.viewRadius) ~= "number" or self.viewRadius <= 0
            or distance > self.viewRadius then return end
        seen[questID] = true
        local row = {
            questID = questID, x = x, y = y,
            eligible = true, onQuest = false, completed = false,
            hidden = false, inProgress = false, withinViewRadius = true,
            distanceYards = distance, source = source,
        }
        if type(name) == "string" then row.name = name end
        self.availableQuestRows[#self.availableQuestRows + 1] = row
        self.nativeOfferNearby = self.nativeOfferNearby + 1
    end

    self.nativeForceStatus = "api-unavailable"
    if C_QuestLine and type(C_QuestLine.GetForceVisibleQuests) == "function"
        and type(C_QuestLine.GetQuestLineInfo) == "function" then
        local ok, rawIDs = pcall(C_QuestLine.GetForceVisibleQuests, mapID)
        if ok and not isSecret(rawIDs) and type(rawIDs) == "table" then
            self.nativeForceStatus = "ordinary-list"
            for index = 1, MAX_NATIVE_OFFER_ROWS do
                local questID = rawIDs[index]
                if isSecret(questID) then
                    self.secretSkipCount = self.secretSkipCount + 1
                    self.lastSecret = "forceVisible.questID"
                elseif questID == nil then break
                elseif type(questID) == "number" then
                    self.nativeForceScanned = self.nativeForceScanned + 1
                    local okInfo, info = pcall(C_QuestLine.GetQuestLineInfo, questID, mapID)
                    if okInfo and not isSecret(info) and type(info) == "table" then
                        local okFields, x, y, title, hidden, active, startMapID, start =
                            pcall(function()
                                return info.x, info.y, info.questName, info.isHidden,
                                    info.inProgress, info.startMapID, info.isQuestStart
                            end)
                        if okFields and not isSecret(startMapID)
                            and (startMapID == nil or startMapID == mapID)
                            and not isSecret(start) and start == true
                            and not isSecret(hidden) and not isSecret(active) then
                            candidate(questID, x, y, title, "force-visible", hidden, active)
                        end
                    end
                end
            end
        else
            self.nativeForceStatus = "empty-or-restricted"
        end
    end

    self.nativeTaskStatus = "api-unavailable"
    if C_TaskQuest and type(C_TaskQuest.GetQuestsOnMap) == "function" then
        local ok, rawRows = pcall(C_TaskQuest.GetQuestsOnMap, mapID)
        if ok and not isSecret(rawRows) and type(rawRows) == "table" then
            self.nativeTaskStatus = "ordinary-list"
            for index = 1, MAX_NATIVE_OFFER_ROWS do
                local info = rawRows[index]
                if isSecret(info) then
                    self.secretSkipCount = self.secretSkipCount + 1
                    self.lastSecret = "taskQuest.row"
                elseif info == nil then break
                elseif type(info) == "table" then
                    local okFields, questID, x, y, start, sourceMap =
                        pcall(function()
                            return info.questID, info.x, info.y,
                                info.isQuestStart, info.mapID
                        end)
                    if okFields and not isSecret(start) and start == true
                        and not isSecret(sourceMap) and sourceMap == mapID then
                        self.nativeTaskScanned = self.nativeTaskScanned + 1
                        local title
                        if C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function"
                            and not isSecret(questID) and type(questID) == "number" then
                            local titleOK, value = pcall(C_QuestLog.GetTitleForQuestID, questID)
                            if titleOK and not isSecret(value) then title = value end
                        end
                        candidate(questID, x, y, title, "task-start", false, false)
                    end
                end
            end
        else
            self.nativeTaskStatus = "empty-or-restricted"
        end
    end

    self.nativeHubStatus = "api-unavailable"
    if C_AreaPoiInfo and type(C_AreaPoiInfo.GetQuestHubsForMap) == "function"
        and type(C_AreaPoiInfo.GetAreaPOIInfo) == "function" then
        local ok, rawIDs = pcall(C_AreaPoiInfo.GetQuestHubsForMap, mapID)
        if ok and not isSecret(rawIDs) and type(rawIDs) == "table" then
            self.nativeHubStatus = "ordinary-list"
            local hubSeen = {}
            for index = 1, #self.areaPoiRows do
                local id = self.areaPoiRows[index].id
                if type(id) == "number" then hubSeen[id] = true end
            end
            for index = 1, MAX_NATIVE_QUEST_HUBS do
                local id = rawIDs[index]
                if isSecret(id) then
                    self.secretSkipCount = self.secretSkipCount + 1
                    self.lastSecret = "questHub.id"
                elseif id == nil then break
                elseif type(id) == "number" and not hubSeen[id] then
                    self.nativeHubScanned = self.nativeHubScanned + 1
                    local okInfo, info = pcall(C_AreaPoiInfo.GetAreaPOIInfo, mapID, id)
                    if okInfo and not isSecret(info) and type(info) == "table" then
                        local okFields, position, name = pcall(function()
                            return info.position, info.name
                        end)
                        if okFields and not isSecret(name) then
                            local x, y, state = readVector(self, "questHub.position", position)
                            if state == "ordinary" and x >= 0 and x <= 1
                                and y >= 0 and y <= 1 then
                                local distance = self:DistanceYards(x, y)
                                if type(distance) == "number" and distance == distance
                                    and type(self.viewRadius) == "number"
                                    and self.viewRadius > 0
                                    and distance <= self.viewRadius then
                                    hubSeen[id] = true
                                    self.areaPoiRows[#self.areaPoiRows + 1] = {
                                        id = id, name = type(name) == "string" and name or nil,
                                        x = x, y = y, distanceYards = distance,
                                        withinViewRadius = true, source = "quest-hub",
                                    }
                                    self.nativeHubNearby = self.nativeHubNearby + 1
                                end
                            end
                        end
                    end
                end
            end
        else
            self.nativeHubStatus = "empty-or-restricted"
        end
    end
end

function Probe:Capture(reason)
    self.captureCount = self.captureCount + 1
    self:ResetCaptureState(reason)

    self:ReadMap()
    self:ReadTracking()
    self:ReadAreaPOIs()
    self:ReadQuestMapPOIs()
    self:ReadVignettes()
    self:ReadAvailableQuestLines()
    self:ReadNativeOfferFeeds()
    self:ReadSuperTracking()
    self:ReadNavigation()

    return self:GetDebugStatus()
end

function Probe:CaptureManual()
    self.manualCount = self.manualCount + 1
    return self:Capture("manual")
end

function Probe:GetDiagnosticLines()
    local lines = {
        string.format(
            "map=%s minimapMap=%s player=%s,%s worldSize=%s,%s viewRadius=%s",
            tostring(self.currentMapID or "-"),
            tostring(self.minimapMapID or "-"),
            numberText(self.playerX),
            numberText(self.playerY),
            numberText(self.mapWidth),
            numberText(self.mapHeight),
            numberText(self.viewRadius)
        ),
        string.format(
            "tracking=count:%s scanned:%s active:%s truncated:%s",
            tostring(self.trackingCount or "-"),
            tostring(self.trackingScanned),
            tostring(self.trackingActive),
            boolText(self.trackingTruncated)
        ),
        string.format(
            "areaPOI=scanned:%s positioned:%s withinRadius:%s truncated:%s",
            tostring(self.areaPoiScanned),
            tostring(self.areaPoiOrdinary),
            tostring(self.areaPoiWithinRadius),
            boolText(self.areaPoiTruncated)
        ),
        string.format(
            "questMap=scanned:%s rolesAccepted:%s near:%s status:%s vignettes=scanned:%s near:%s status:%s",
            tostring(self.questMapScanned), tostring(self.questMapAccepted),
            tostring(self.questMapNearby), tostring(self.questMapStatus),
            tostring(self.vignetteScanned), tostring(self.vignetteNearby),
            tostring(self.vignetteStatus)
        ),
        string.format(
            "availableQuestLines=api:%s reason:%s scanned:%s positioned:%s nearbyUnaccepted:%s capReached:%s",
            boolText(self.availableQuestAPIAvailable),
            tostring(self.availableQuestReason),
            tostring(self.availableQuestScanned),
            tostring(self.availableQuestPositioned),
            tostring(self.availableQuestNearby),
            boolText(self.availableQuestCapReached)
        ),
        string.format(
            "questLineRequest=api:%s attempts:%s map:%s status:%s eventCount:%s error:%s",
            boolText(apiPresence().questLineRequest),
            tostring(self.questLineRequestAttemptCount),
            tostring(self.questLineRequestMapID or "-"),
            tostring(self.questLineRequestStatus),
            tostring(self.eventCounts.QUESTLINE_UPDATE or 0),
            tostring(self.questLineRequestError or "-")
        ),
        string.format(
            "nativeFeeds=force:%s/%s task:%s/%s hub:%s/%s nearbyOffers:%s nearbyHubs:%s",
            tostring(self.nativeForceStatus), tostring(self.nativeForceScanned),
            tostring(self.nativeTaskStatus), tostring(self.nativeTaskScanned),
            tostring(self.nativeHubStatus), tostring(self.nativeHubScanned),
            tostring(self.nativeOfferNearby), tostring(self.nativeHubNearby)
        ),
        string.format(
            "super=anything:%s quest:%s userWaypoint:%s questID:%s navigation:%s navDistance:%s questWaypoint:%s/%s questDistance:%s/%s",
            boolText(self.superTrackingAnything),
            boolText(self.superTrackingQuest),
            boolText(self.superTrackingUserWaypoint),
            tostring(self.superTrackedQuestID or "-"),
            boolText(self.navigationAvailable),
            numberText(self.navigationDistanceYards),
            boolText(self.questWaypointAvailable),
            boolText(self.questWaypointForMapAvailable),
            numberText(self.questWaypointDistanceYards),
            numberText(self.questWaypointForMapDistanceYards)
        ),
        string.format(
            "secretSkips=%s failures=%s lastSecret=%s lastFailure=%s",
            tostring(self.secretSkipCount),
            tostring(self.failureCount),
            tostring(self.lastSecret or "-"),
            tostring(self.lastFailure or "-")
        ),
    }

    for index = 1, #self.trackingRows do
        local row = self.trackingRows[index]
        lines[#lines + 1] = string.format(
            "tracking[%s] active=%s name=%s type=%s subType=%s filterID=%s spellID=%s/%s",
            tostring(row.index),
            boolText(row.active),
            tostring(row.name or "-"),
            tostring(row.kind or "-"),
            tostring(row.subType or "-"),
            tostring(row.filterID or "-"),
            tostring(row.spellID or "-"),
            tostring(row.filterSpellID or "-")
        )
    end

    for index = 1, #self.areaPoiRows do
        local row = self.areaPoiRows[index]
        lines[#lines + 1] = string.format(
            "areaPOI[%s] id=%s source=%s name=%s pos=%s,%s distance=%s withinRadius=%s",
            tostring(index),
            tostring(row.id),
            tostring(row.source or "area"),
            tostring(row.name or "-"),
            numberText(row.x),
            numberText(row.y),
            numberText(row.distanceYards),
            boolText(row.withinViewRadius)
        )
    end

    for index=1,#self.questMapRows do
        local row=self.questMapRows[index]
        lines[#lines+1]=string.format(
            "questMap[%s] quest=%s role=%s name=%s pos=%s,%s distance=%s near=%s",
            tostring(index),tostring(row.questID),tostring(row.role),
            tostring(row.name or "-"),numberText(row.x),numberText(row.y),
            numberText(row.distanceYards),boolText(row.nearby))
    end
    for index=1,#self.vignetteRows do
        local row=self.vignetteRows[index]
        lines[#lines+1]=string.format(
            "vignette[%s] role=%s name=%s pos=%s,%s distance=%s near=%s",
            tostring(index),tostring(row.role),tostring(row.name or "-"),
            numberText(row.x),numberText(row.y),numberText(row.distanceYards),
            boolText(row.nearby))
    end
    for index = 1, #self.availableQuestRows do
        local row = self.availableQuestRows[index]
        lines[#lines + 1] = string.format(
            "availableQuestLine[%s] source=%s quest=%s name=%s pos=%s,%s onQuest=%s completed=%s hidden=%s inProgress=%s eligible=%s distance=%s nearby=%s",
            tostring(row.index), tostring(row.source or "quest-line"), tostring(row.questID or "-"),
            tostring(row.name or "-"), numberText(row.x), numberText(row.y),
            boolText(row.onQuest), boolText(row.completed),
            boolText(row.hidden), boolText(row.inProgress),
            boolText(row.eligible), numberText(row.distanceYards),
            boolText(row.withinViewRadius)
        )
    end

    return lines
end

function Probe:GetDebugStatus()
    local api = apiPresence()

    return {
        moduleEnabled = self.moduleEnabled == true,
        eventFrameReady = self.eventFrame ~= nil,
        secretCheckerAvailable = api.secretChecker,
        requiredAPIReady = apiReady(api),

        minimapTrackingRegistered =
            self.eventRegistration.MINIMAP_UPDATE_TRACKING == true,
        areaPoisRegistered =
            self.eventRegistration.AREA_POIS_UPDATED == true,
        superTrackingRegistered =
            self.eventRegistration.SUPER_TRACKING_CHANGED == true,
        superTrackingPathRegistered =
            self.eventRegistration.SUPER_TRACKING_PATH_UPDATED == true,
        questLogRegistered =
            self.eventRegistration.QUEST_LOG_UPDATE == true,
        playerMapRegistered =
            self.eventRegistration.PLAYER_MAP_CHANGED == true,
        enteringWorldRegistered =
            self.eventRegistration.PLAYER_ENTERING_WORLD == true,

        minimapTrackingEvents =
            self.eventCounts.MINIMAP_UPDATE_TRACKING or 0,
        areaPoisEvents =
            self.eventCounts.AREA_POIS_UPDATED or 0,
        superTrackingEvents =
            self.eventCounts.SUPER_TRACKING_CHANGED or 0,
        superTrackingPathEvents =
            self.eventCounts.SUPER_TRACKING_PATH_UPDATED or 0,
        questLogEvents =
            self.eventCounts.QUEST_LOG_UPDATE or 0,
        playerMapEvents =
            self.eventCounts.PLAYER_MAP_CHANGED or 0,
        enteringWorldEvents =
            self.eventCounts.PLAYER_ENTERING_WORLD or 0,

        captureCount = self.captureCount,
        manualCount = self.manualCount,
        lastReason = self.lastReason,
        failureCount = self.failureCount,
        secretSkipCount = self.secretSkipCount,
        lastFailure = self.lastFailure,
        lastSecret = self.lastSecret,

        currentMapID = self.currentMapID,
        minimapMapID = self.minimapMapID,
        playerPositionAvailable =
            type(self.playerX) == "number"
            and type(self.playerY) == "number",
        mapWorldSizeAvailable =
            type(self.mapWidth) == "number"
            and type(self.mapHeight) == "number",
        viewRadius = self.viewRadius,

        trackingCount = self.trackingCount,
        trackingScanned = self.trackingScanned,
        trackingActive = self.trackingActive,
        trackingTruncated = self.trackingTruncated,

        areaPoiScanned = self.areaPoiScanned,
        areaPoiOrdinary = self.areaPoiOrdinary,
        areaPoiWithinRadius = self.areaPoiWithinRadius,
        areaPoiTruncated = self.areaPoiTruncated,

        availableQuestAPIAvailable = self.availableQuestAPIAvailable,
        availableQuestReason = self.availableQuestReason,
        availableQuestScanned = self.availableQuestScanned,
        availableQuestPositioned = self.availableQuestPositioned,
        availableQuestNearby = self.availableQuestNearby,
        availableQuestCapReached = self.availableQuestCapReached,
        questMapScanned = self.questMapScanned,
        questMapAccepted = self.questMapAccepted,
        questMapNearby = self.questMapNearby,
        questMapStatus = self.questMapStatus,
        vignetteScanned = self.vignetteScanned,
        vignetteNearby = self.vignetteNearby,
        vignetteStatus = self.vignetteStatus,
        nativeForceStatus = self.nativeForceStatus,
        nativeTaskStatus = self.nativeTaskStatus,
        nativeHubStatus = self.nativeHubStatus,
        nativeForceScanned = self.nativeForceScanned,
        nativeTaskScanned = self.nativeTaskScanned,
        nativeHubScanned = self.nativeHubScanned,
        nativeOfferNearby = self.nativeOfferNearby,
        nativeHubNearby = self.nativeHubNearby,
        questLineRequestAvailable = api.questLineRequest,
        questLineRequestAttemptCount = self.questLineRequestAttemptCount,
        questLineRequestMapID = self.questLineRequestMapID,
        questLineRequestStatus = self.questLineRequestStatus,
        questLineRequestError = self.questLineRequestError,

        superTrackingAnything = self.superTrackingAnything,
        superTrackingQuest = self.superTrackingQuest,
        superTrackingUserWaypoint = self.superTrackingUserWaypoint,
        superTrackedQuestID = self.superTrackedQuestID,

        navigationAvailable = self.navigationAvailable,
        navigationDistanceYards = self.navigationDistanceYards,
        questWaypointAvailable = self.questWaypointAvailable,
        questWaypointForMapAvailable =
            self.questWaypointForMapAvailable,
        questWaypointDistanceYards =
            self.questWaypointDistanceYards,
        questWaypointForMapDistanceYards =
            self.questWaypointForMapDistanceYards,
    }
end

function Probe:OnInitialize()
    self.moduleEnabled = false
    self.captureCount = 0
    self.manualCount = 0
    self.questLineRequestMapID = nil
    self.questLineRequestAttemptCount = 0
    self.questLineRequestStatus = "not-requested"
    self.questLineRequestError = nil
    self.eventCounts = {}
    self.eventRegistration = {}
    self:ResetCaptureState("initialize")

    local eventFrame = CreateFrame("Frame")

    for index = 1, #EVENTS do
        local event = EVENTS[index]
        self.eventCounts[event] = 0
        self.eventRegistration[event] = pcall(
            eventFrame.RegisterEvent,
            eventFrame,
            event
        )
    end

    eventFrame:SetScript("OnEvent", function(_, event)
        if self.moduleEnabled ~= true then
            return
        end

        self.eventCounts[event] =
            (self.eventCounts[event] or 0) + 1

        self:Capture(event)
    end)

    self.eventFrame = eventFrame
end

function Probe:OnEnable()
    self.moduleEnabled = true
    self:Capture("enable")
end

function Probe:OnDisable()
    self.moduleEnabled = false
end
