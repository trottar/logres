local _, Logres = ...

-- P0230: zone-selecting, bounded QuestieDB NPC quest-start candidates.
-- Database spawns are historical possibilities, never confirmed quest offers.
local Nearby = Logres:RegisterModule("QuestieDBNearby", { autoEnable = true })
local LOCAL_RADIUS_YARDS = 50
local IDS_PER_FRAME = 96
local MAX_SPAWNS_PER_NPC = 32
local MAX_QUEST_IDS_PER_NPC = 32
-- Chart history is independent of the compass cap; the query still spends
-- at most 64 new eligibility checks per pass, four passes per generation.
local MAX_GEOGRAPHY_QUEST_IDS_PER_NPC = 256
local MAX_QUEST_ELIGIBILITY_CHECKS_PER_REFRESH = 16
local MAX_QUEST_ELIGIBILITY_CACHE = 2048
local MAX_CACHED_SPAWNS = 1024
local MAX_OBJECT_CACHED_SPAWNS = 1024
local MAX_OBJECT_ELIGIBILITY_CHECKS = 32
local MAX_NEARBY = 8
local MAX_MAP_PARENT_DEPTH = 12
-- Service roles are source flags, NOT dependent on any historical quest.
-- One category per NPC, in preferred order; no fixed numeric bit values.
local SERVICE_ROLES = {
    { kind = "flight", flag = "FLIGHT_MASTER" },
    { kind = "inn", flag = "INNKEEPER" },
    { kind = "repair", flag = "REPAIR" },
    -- Discovery mode: enable every supported *service* enum role, even when
    -- Blizzard minimap tracking for that type is off. No generic gossip pins.
    { kind = "vendor", flag = "VENDOR" },
    { kind = "trainer", flag = "TRAINER" },
    { kind = "banker", flag = "BANKER" },
    { kind = "auction", flag = "AUCTIONEER" },
    { kind = "stable", flag = "STABLEMASTER" },
    { kind = "battle", flag = "BATTLEMASTER" },
    { kind = "healer", flag = "SPIRIT_HEALER" },
    { kind = "guide", flag = "SPIRIT_GUIDE" },
    { kind = "tabard", flag = "TABARD_DESIGNER" },
    { kind = "petition", flag = "PETITIONER" },
    { kind = "barber", flag = "BARBER" },
    { kind = "reforge", flag = "ARCANE_REFORGER" },
    { kind = "transmog", flag = "TRANSMOGRIFIER" },
}
local MAX_SERVICE_SPAWNS_PER_NPC = 16
local MAX_SERVICE_CACHED_SPAWNS = 8192 -- zone-wide safety bound; no per-role pre-distance cap
local MAX_NEARBY_SERVICES = 32
local MAX_NEARBY_PER_SERVICE_KIND = 2

local function ordinary(value, kind)
    if type(issecretvalue) ~= "function" then return nil end
    local ok, secret = pcall(issecretvalue, value)
    if not ok or secret ~= false then return nil end
    if kind and type(value) ~= kind then return nil end
    return value
end

local function number(value)
    value = ordinary(value, "number")
    if not value or value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

local function read(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    return ok and ordinary(value) or nil
end

-- P0484: independent, deliberately conservative quest eligibility. QuestieDB
-- describes historical quest records; these checks use current *player* facts.
-- Conditional data that Logres cannot prove still fails closed. No 3D NPC
-- inference, protected widget inspection, hidden quest API or ticker.
local function validQuestID(id)
    id = number(id)
    return id and id > 0 and id == math.floor(id) and id or nil
end

local function readBoolean(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, result = pcall(fn, ...)
    if not ok then return nil end
    -- Unlike the provider's nonboolean read helper, false is a real result.
    return ordinary(result, "boolean")
end

-- P0575: verified QuestieDB 1.1.10 Forever titles, not inferred from NPC names.
-- Unknown, localized-without-raw, and ambiguous titles stay generic trainers.
local CLASS_TRAINERS = { ["Warrior Trainer"]=true,["Priest Trainer"]=true,["Hunter Trainer"]=true,
    ["Rogue Trainer"]=true,["Mage Trainer"]=true,["Warlock Trainer"]=true,["Druid Trainer"]=true,
    ["Paladin Trainer"]=true,["Shaman Trainer"]=true,["Pet Trainer"]=true,["Portal Trainer"]=true }
local PROFESSION_TRAINERS = {}
for _, title in ipairs({"Herbalism Trainer","First Aid Trainer","Mining Trainer","Skinning Trainer",
    "Cooking Trainer","Fishing Trainer","Alchemy Trainer","Engineering Trainer","Enchanting Trainer",
    "Leatherworking Trainer","Tailoring Trainer","Fisherman","Herbalist","Skinner","Cook","Miner",
    "Superior Herbalist","Superior Cook","Apprentice Herbalist","Superior Fisherman","Physician",
    "Trauma Surgeon","Master Shadoweave Tailor","Master Gnome Engineer","Master Goblin Engineer",
    "Master Dragonscale Leatherworker","Master Elemental Leatherworker","Master Tribal Leatherworker",
    "Tribal Leatherworking Trainer","Expert Leathercrafter","Journeyman Alchemist Trainer",
    "Master Leatherworking Trainer","Fishing Trainer & Supplies","Armorsmith","Weaponsmith"}) do
    PROFESSION_TRAINERS[title]=true
end
for _, craft in ipairs({"Leatherworker","Blacksmith","Tailor","Alchemist","Engineer","Enchanter"}) do
    for _, rank in ipairs({"Journeyman","Expert","Artisan","Master"}) do
        PROFESSION_TRAINERS[rank.." "..craft]=true
    end
end
local function canonicalTitle(db,id,field)
    -- GetRaw is documented base data without localization. On enUS also
    -- accept the composed exact title, which includes corrections/new IDs.
    if read(_G.GetLocale)=="enUS" then
        local title=ordinary(read(db[field],id),"string")
        if title then return title end
    end
    return ordinary(read(db.GetRaw,id,field),"string")
end
local function chartTrainerKind(npc,id)
    local title=canonicalTitle(npc,id,"subName")
    if CLASS_TRAINERS[title] then return "classTrainer" end
    if PROFESSION_TRAINERS[title] then return "professionTrainer" end
    return "trainer"
end

local function questState(questID)
    local log = _G.C_QuestLog
    if not log or type(log.IsOnQuest) ~= "function"
        or type(log.IsQuestFlaggedCompleted) ~= "function" then
        return nil, nil
    end
    return readBoolean(log.IsOnQuest, questID),
        readBoolean(log.IsQuestFlaggedCompleted, questID)
end

local function containsBit(mask, bit)
    return number(mask) and number(bit) and bit > 0
        and math.floor(mask / bit) % 2 == 1
end

local function checkIDArray(ids, predicate, mode)
    if ids == nil then return true end
    if type(ids) ~= "table" or #ids > 32 then return false end
    -- An ordinary empty relationship list imposes no restriction.
    if #ids == 0 then return true end
    local found = false
    for i=1,#ids do
        local id = validQuestID(ids[i])
        if not id then return false end
        local value = predicate(id)
        if value == nil then return false end
        if mode == "all" and not value then return false end
        if value then found = true end
    end
    return mode == "all" or found
end

-- P0510: every *distinctly classified* QuestSort holiday is checked by the
-- realm calendar. QuestSort -22 is only "Seasonal": it does not identify
-- which holiday, so a DB-only offer cannot be inferred from any active event.
-- Nonseasonal records are unaffected and observed native offers remain first.
-- Titles are the only portable current-day calendar identity on our Forever
-- source path; numeric eventID values disagree among game implementations.
local HOLIDAY_QUEST_SORT = {
    [-21] = "hallows-end", [-41] = "day-of-the-dead",
    [-364] = "darkmoon-faire", [-366] = "lunar-festival",
    [-369] = "midsummer", [-370] = "brewfest",
    [-374] = "noblegarden", [-375] = "pilgrims-bounty",
    [-376] = "love-is-in-the-air", [-378] = "childrens-week",
}
local HOLIDAY_BY_TITLE = {
    hallowsend = "hallows-end", dayofthedead = "day-of-the-dead",
    darkmoonfaire = "darkmoon-faire",
    darkmoonfaireelwynn = "darkmoon-faire",
    darkmoonfairemulgore = "darkmoon-faire",
    darkmoonfaireterokkar = "darkmoon-faire",
    darkmoonfaireterokkarforest = "darkmoon-faire",
    lunarfestival = "lunar-festival",
    midsummer = "midsummer", midsummerfirefestival = "midsummer",
    brewfest = "brewfest", noblegarden = "noblegarden",
    pilgrimsbounty = "pilgrims-bounty", loveisintheair = "love-is-in-the-air",
    childrensweek = "childrens-week",
    -- The following holidays have no distinct QuestSort in our provider.
    -- They must not satisfy a *different* holiday's category.
    feastofwinterveil = "winter-veil", winterveil = "winter-veil",
    harvestfestival = "harvest-festival",
    worldofwarcraftanniversary = "anniversary", wowanniversary = "anniversary",
}
local function holidayTitleKey(title)
    title = ordinary(title, "string")
    if not title or #title > 128 then return nil end
    -- Only supported English aliases are accepted: no guesses from a
    -- different HOLIDAY record or an arbitrary user calendar entry.
    local simple = title:lower():gsub("[^%a%d]", "")
    local name = HOLIDAY_BY_TITLE[simple]
    if name then return name end
    return nil
end

local function calendarHolidayActive(required)
    local clock = ordinary(_G.C_DateAndTime, "table")
    local cal = ordinary(_G.C_Calendar, "table")
    if not clock or not cal or type(clock.GetCurrentCalendarTime) ~= "function"
        or type(cal.GetNumDayEvents) ~= "function"
        or type(cal.GetDayEvent) ~= "function" then
        return nil, "holiday-calendar-unavailable"
    end
    local now = ordinary(read(clock.GetCurrentCalendarTime), "table")
    local day = now and number(now.monthDay)
    if not day or day ~= math.floor(day) or day < 1 or day > 31 then
        return nil, "holiday-date-unavailable"
    end
    local n = number(read(cal.GetNumDayEvents, 0, day))
    if not n or n < 0 or n > 64 or n ~= math.floor(n) then
        return nil, "holiday-calendar-incomplete"
    end
    for index = 1, n do
        local event = ordinary(read(cal.GetDayEvent, 0, day, index), "table")
        if not event then return nil, "holiday-calendar-incomplete" end
        local eventType = ordinary(event.calendarType, "string")
        if not eventType then return nil, "holiday-calendar-incomplete" end
        if eventType == "HOLIDAY" then
            local title = ordinary(event.title, "string")
            if not title then return nil, "holiday-calendar-incomplete" end
            if holidayTitleKey(title) == required then
                return true, "holiday-active:" .. required
            end
        end
    end
    return false, "holiday-inactive:" .. required
end

-- A day change must not retain yesterday's eligibility from the bounded
-- per-quest cache. This is sampled only when that cache is consulted; no
-- added timer or Blizzard calendar mutation is required.
local function calendarDayKey()
    local clock = ordinary(_G.C_DateAndTime, "table")
    local now = clock and ordinary(read(clock.GetCurrentCalendarTime), "table")
    local year = now and number(now.year)
    local month = now and number(now.month)
    local day = now and number(now.monthDay)
    if not year or year < 2000 or year > 9999 or year ~= math.floor(year)
        or not month or month < 1 or month > 12 or month ~= math.floor(month)
        or not day or day < 1 or day > 31 or day ~= math.floor(day) then
        return nil
    end
    return year * 10000 + month * 100 + day
end

local function independentlyEligible(questID)
    local db = ordinary(_G.QuestDB, "table")
    local lib = ordinary(_G.LibQuestieDB, "table")
    if not db or type(db.Get) ~= "function" or not lib
        or type(lib.RequireContract) ~= "function" then
        return false, "quest-data-unavailable"
    end
    if not read(db.Get, questID, "name") then
        return false, "quest-record-missing"
    end
    local onQuest, completed = questState(questID)
    if onQuest == nil or completed == nil then
        return false, "native-quest-status-unavailable"
    end
    if onQuest or completed then return false, "already-active-or-complete" end
    local level = number(read(_G.UnitLevel, "player"))
    if not level or level <= 0 then return false, "player-level-unavailable" end
    -- QuestieDB has sparse optional fields. A successful, ordinary nil is an
    -- absent restriction, while a failed call or secret-capable result is
    -- UNKNOWN and must not authorize a quest marker.
    local function fact(key)
        local ok, value = pcall(db.Get, questID, key)
        if not ok or type(issecretvalue) ~= "function" then return nil, false end
        local classified, secret = pcall(issecretvalue, value)
        if not classified or secret ~= false then return nil, false end
        return value, true
    end
    local function optionalNumber(key)
        local value, known = fact(key)
        if not known then return nil, false end
        if value == nil then return 0, true end
        return number(value), number(value) ~= nil
    end
    local requiredLevel, requiredKnown = optionalNumber("requiredLevel")
    local maxLevel, maxKnown = optionalNumber("requiredMaxLevel")
    if not requiredKnown or not maxKnown then return false, "level-data-unavailable" end
    if (requiredLevel > 0 and level < requiredLevel)
        or (maxLevel > 0 and level > maxLevel) then
        return false, "level-requirement"
    end

    local races, racesKnown = optionalNumber("requiredRaces")
    local classes, classesKnown = optionalNumber("requiredClasses")
    if not racesKnown or not classesKnown then return false, "mask-data-unavailable" end
    if races > 0 then
        if read(lib.RequireContract, 3) ~= true then return false, "race-contract-unavailable" end
        local e = ordinary(lib.Enum, "table")
        local masks = e and ordinary(e.raceMaskById, "table")
        local ok, _, _, rawID = pcall(_G.UnitRace, "player")
        local id = ok and number(rawID) or nil
        local bit = masks and id and number(masks[id])
        if not bit then return false, "race-unavailable" end
        if not containsBit(races, bit) then return false, "wrong-race" end
    end
    if classes > 0 then
        if read(lib.RequireContract, 4) ~= true then return false, "class-contract-unavailable" end
        local e = ordinary(lib.Enum, "table")
        local classKeys = e and ordinary(e.classKeys, "table")
        local ok, _, rawToken = pcall(_G.UnitClass, "player")
        local token = ok and ordinary(rawToken, "string") or nil
        local bit = classKeys and token and number(classKeys[token])
        if not bit then return false, "class-unavailable" end
        if not containsBit(classes, bit) then return false, "wrong-class" end
    end
    local function completedQuest(id)
        local _, done = questState(id)
        return done
    end
    local function activeQuest(id)
        local active = questState(id)
        return active
    end
    local function activeOrCompletedQuest(id)
        local active, done = questState(id)
        if active == nil or done == nil then return nil end
        return active or done
    end
    local group, groupKnown = fact("preQuestGroup")
    local single, singleKnown = fact("preQuestSingle")
    if not groupKnown or not singleKnown then return false, "prerequisite-read-unavailable" end
    if not checkIDArray(group, completedQuest, "all")
        or not checkIDArray(single, completedQuest, "any") then
        return false, "missing-prerequisite"
    end
    local exclusives, exclusiveKnown = fact("exclusiveTo")
    if not exclusiveKnown then return false, "exclusive-read-unavailable" end
    if exclusives ~= nil and not checkIDArray(exclusives, function(id)
        local active = activeOrCompletedQuest(id)
        if active == nil then return nil end
        return not active
    end, "all") then return false, "exclusive-quest-state" end
    for _, spec in ipairs({
        {"parentQuest", activeQuest, false},
        {"nextQuestInChain", activeOrCompletedQuest, true},
        {"availableUntilCompleted", completedQuest, true},
        {"availableStartingWith", activeOrCompletedQuest, false},
        {"disabledByQuest", activeQuest, true},
        {"breadcrumbForQuestId", activeOrCompletedQuest, true},
    }) do
        local value, known = optionalNumber(spec[1])
        if not known then return false, "chain-data-unavailable" end
        if value ~= 0 then
            if not validQuestID(value) then return false, "invalid-chain-id" end
            local state = spec[2](value)
            if state == nil or state == spec[3] then
                return false, "chain-condition-" .. spec[1]
            end
        end
    end
    -- These requirements need additional verified player/session context.
    -- No general quest marker can be asserted from their historical data.
    for _, name in ipairs({"requiredSkill", "requiredMinRep", "requiredMaxRep",
        "requiredRanks"}) do
        local value, known = fact(name)
        if not known then return false, "conditional-read-" .. name end
        if value ~= nil then
            -- An explicitly empty ranks list is also unrestricted; other
            -- populated conditional requirements are not modeled here.
            if name ~= "requiredRanks" or type(value) ~= "table"
                or #value ~= 0 then
                return false, "conditional-" .. name
            end
        end
    end
    for _, name in ipairs({"requiredSpell", "requiredSpecialization"}) do
        local value, known = optionalNumber(name)
        if not known or value ~= 0 then
            return false, "conditional-" .. name
        end
    end
    local flags, flagsKnown = optionalNumber("specialFlags")
    if not flagsKnown or flags ~= 0 then return false, "conditional-special-flags" end
    -- QuestFlags encode ordinary quest *features* as well as restrictions.
    -- Common Classic bits such as SHARABLE (8) are not proof of a conditional
    -- offer and must not exclude a presently eligible quest. Deny any bit
    -- whose ordinary, non-eligibility meaning has not been corroborated,
    -- including recurring (daily/weekly), unavailable, and auto-accept flags.
    local questFlags, questFlagsKnown = optionalNumber("questFlags")
    if not questFlagsKnown then return false, "conditional-quest-flags" end
    if questFlags < 0 or questFlags ~= math.floor(questFlags) then
        return false, "conditional-quest-flags"
    end
    local remainingFlags = questFlags
    for _, bit in ipairs({1, 2, 4, 8, 32, 64, 256, 512}) do
        if math.floor(questFlags / bit) % 2 == 1 then
            remainingFlags = remainingFlags - bit
        end
    end
    if remainingFlags ~= 0 then return false, "conditional-quest-flags" end
    local category, categoryKnown = optionalNumber("zoneOrSort")
    if not categoryKnown then return false, "quest-category-unavailable" end
    local requiredHoliday = HOLIDAY_QUEST_SORT[category]
    if requiredHoliday then
        -- A current-day matching holiday is required for DB-only inference.
        -- GetNearbyRows promotes ordinary native offers before this path.
        local active, reason = calendarHolidayActive(requiredHoliday)
        if active ~= true then return false, reason end
    elseif category == -22 then
        -- "Seasonal" alone does not say which holiday. Requiring only any
        -- active holiday could show Winter Veil during Lunar Festival.
        -- Keep native current-offer priority rather than guessing.
        return false, "seasonal-holiday-identity-unknown"
    end
    return true, "player-requirements-satisfied"
end

-- P0504: exact NPC *observed* without native available offers. This is
-- a temporary negative fact about this player/session, never a QuestieDB
-- history edit. All progression/zone invalidations reopen eligibility.
local function currentOrdinaryNPCID()
    if type(_G.UnitGUID) ~= "function" then return nil end
    local guid = read(_G.UnitGUID, "npc")
    guid = ordinary(guid, "string")
    if not guid then return nil end
    local raw = guid:match("^Creature%-[^%-]+%-[^%-]+%-[^%-]+%-[^%-]+%-(%d+)%-")
    local id = raw and tonumber(raw)
    return id and id > 0 and id == math.floor(id) and id or nil
end

function Nearby:ObserveNativeAvailableQuests(event)
    if not self.moduleEnabled then return end
    local id = currentOrdinaryNPCID()
    if not id then return end
    local absent
    if event == "GOSSIP_SHOW" then
        local api = ordinary(_G.C_GossipInfo, "table")
        local fn = api and api.GetAvailableQuests
        if type(fn) == "function" then
            local ok, rows = pcall(fn)
            rows = ok and ordinary(rows, "table") or nil
            if rows then
                local okFirst, first = pcall(function() return rows[1] end)
                if okFirst and ordinary(first) ~= nil then
                    absent = false
                elseif okFirst and first == nil then
                    absent = true
                end
            end
        end
    elseif event == "QUEST_GREETING" then
        local fn = _G.GetNumAvailableQuests
        if type(fn) == "function" then
            local ok, value = pcall(fn)
            value = ok and number(value) or nil
            if value and value >= 0 and value <= 24
                and value == math.floor(value) then
                absent = value == 0
            end
        end
    end
    if absent == nil then return end
    self.observedNoOfferNPCIDs = self.observedNoOfferNPCIDs or {}
    local priorVeto = self.observedNoOfferNPCIDs[id] == true
    self.observedNoOfferNPCIDs[id] = absent or nil
    if priorVeto ~= absent then
        self.questGeographyRevision = (self.questGeographyRevision or 0) + 1
    end
    self.observedNoOfferLastNPCID = id
    self.observedNoOfferLastReason = absent and event .. "-no-offers"
        or event .. "-has-offers"
end

function Nearby:InvalidateEligibility(reason)
    self.questGeographyRevision = (self.questGeographyRevision or 0) + 1
    self.observedNoOfferNPCIDs = {}
    self.observedNoOfferLastReason = "invalidated-" .. tostring(reason or "unknown")
    self.questEligibilityCache = {}
    self.questEligibilityCacheCount = 0
    self.questEligibilityLastInvalidation = reason or "initialize"
end

function Nearby:EligibilityForQuest(questID)
    questID = validQuestID(questID)
    if not questID then return false, "invalid-quest-id" end
    local today = calendarDayKey()
    if today and self.questEligibilityCalendarDay
        and today ~= self.questEligibilityCalendarDay then
        self:InvalidateEligibility("calendar-day-changed")
    end
    if today then self.questEligibilityCalendarDay = today end
    if type(self.questEligibilityCache) ~= "table" then
        self:InvalidateEligibility("implicit")
    end
    self.questEligibilityChecksThisRefresh = self.questEligibilityChecksThisRefresh or 0
    local cached = self.questEligibilityCache[questID]
    if cached then return cached[1], cached[2] end
    if self.questEligibilityChecksThisRefresh >= MAX_QUEST_ELIGIBILITY_CHECKS_PER_REFRESH
        or self.questEligibilityCacheCount >= MAX_QUEST_ELIGIBILITY_CACHE then
        self.questEligibilityLimited = true
        return false, "bounded-check-limit"
    end
    self.questEligibilityChecksThisRefresh = self.questEligibilityChecksThisRefresh + 1
    local allowed, reason = independentlyEligible(questID)
    self.questEligibilityCache[questID] = {allowed, reason}
    self.questEligibilityCacheCount = self.questEligibilityCacheCount + 1
    return allowed, reason
end

-- QuestieDB publishes canonical Forever UiMapID -> AreaID data as a Lua
-- source string. Only parse numeric pairs: never execute third-party source.
local function readAreaMap(lib)
    local support = ordinary(lib.Support, "table")
    local get = support and support.Get
    local zones = read(get, "ZoneDB")
    zones = ordinary(zones, "table")
    local private = zones and ordinary(zones.private, "table")
    local source = private and ordinary(private.uiMapIdToAreaId, "string")
    if not source or not source:match("^%s*return%s*{") then
        return nil
    end
    local result, count = {}, 0
    for map, area in source:gmatch("%[(%d+)%]%s*=%s*(%d+)") do
        map, area = tonumber(map), tonumber(area)
        if map and area and map > 0 and area > 0 and not result[map] then
            result[map] = area
            count = count + 1
        end
    end
    return count >= 40 and result or nil, count
end

-- Retain ordinary map ancestry for diagnosis. The provider's supported
-- canonical mappings remain the *only* authority for accepting an AreaID.
-- Never guess an AreaID from continent/floor similarity or native pin state.
local function getCurrentZone(mapping)
    local mapApi = _G.C_Map
    if not mapApi or type(mapApi.GetBestMapForUnit) ~= "function" then
        return nil, nil, "map-api-unavailable", nil, "api-unavailable"
    end
    local current = number(read(mapApi.GetBestMapForUnit, "player"))
    if not current then
        return nil, nil, "current-map-unavailable", nil, "current-unavailable"
    end
    local leaf, chain, seen = current, {}, {}
    local stop = "depth-limit"
    for _ = 1, MAX_MAP_PARENT_DEPTH do
        chain[#chain + 1] = tostring(current) -- already ordinary number
        if mapping[current] then
            return current, mapping[current], nil, leaf,
                table.concat(chain, ">")
        end
        if seen[current] then stop = "cycle"; break end
        seen[current] = true
        local info = ordinary(read(mapApi.GetMapInfo, current), "table")
        if not info then stop = "map-info-unavailable"; break end
        local parent = number(info.parentMapID)
        if not parent or parent <= 0 then
            stop = "no-parent"
            break
        end
        if parent == current then stop = "self-parent"; break end
        current = parent
    end
    return nil, nil, "map-not-in-provider-zone-table", leaf,
        table.concat(chain, ">") .. ":" .. stop
end

-- P0597: a read-only provider capability, not a nearby-index lookup.
-- The journal may need a destination across the world while this index is
-- still scanning or the current indoor map lacks a mapping.
function Nearby:GetCraftJournalContext()
    local lib=ordinary(_G.LibQuestieDB,"table")
    if not self.moduleEnabled or not lib or read(lib.RequireContract,4)~=true then return nil end
    local mode=ordinary(lib.readMode,"string")
    local flavor
    if mode=="baked" then
        local addon=_G.C_AddOns
        flavor=read(addon and addon.GetAddOnMetadata or _G.GetAddOnMetadata,"QuestieDB","X-Flavor")
    elseif mode=="source" then
        local info=ordinary(lib.flavor,"table")
        flavor=info and ordinary(info.name,"string")
    end
    if flavor~="Forever" then return nil end
    local mapping=readAreaMap(lib)
    if not mapping then return nil end
    local _,area=getCurrentZone(mapping)
    return {mapping=mapping,currentArea=area}
end

function Nearby:StopIndex()
    if self.frame then self.frame:SetScript("OnUpdate", nil) end
    self.scanning = false
    self.ids = nil
    self.npc = nil
    self.objectReader, self.objectIDs = nil, nil
end

function Nearby:ResetObjectIndex(reason)
    self.objectRows = {}
    self.mailboxRows = {}
    self.mailboxTruncated = false
    self.objectIndexStatus = reason
    self.objectScanned, self.objectIDCount = 0, 0
    self.objectTruncated, self.objectWithheld = false, 0
end

function Nearby:Unavailable(reason)
    self:StopIndex()
    self:ResetObjectIndex(reason)
    self.complete = false
    self.geographyHistoryTracked, self.geographyHistoryTruncated, self.geographyHistoryUnlocated = false, false, false
    self.geographyExpandedNPCs = 0
    self.rows = {}
    self.serviceRows = {}
    self.serviceEnabled = false
    self.serviceStatus = reason
    self.serviceNearby = 0
    self.serviceNearbyKinds = 0
    self.serviceCrossZoneNPCs, self.serviceCrossZoneSpawns = 0, 0
    self.mapID = nil
    self.areaID = nil
    self.areaMapping = nil
    self.scanned, self.idCount, self.zoneNPCs, self.questNPCs, self.nearbyCount = 0, 0, 0, 0, 0
    self.state = reason
end

-- P0517: provider health is independent of map and eligibility. Use ordinary
-- values only, including both IsAddOnLoaded results (loading is not loaded).
local function providerHealth()
    local addon = _G.C_AddOns
    local health = {registered = "unknown", loaded = "unknown", loading = "unknown",
        loadable = "unknown", enabled = "unknown", contract = "unknown"}
    if addon and type(addon.GetAddOnInfo) == "function" then
        local ok, name, _, _, loadable, reason = pcall(addon.GetAddOnInfo, "QuestieDB")
        if ok then
            name = ordinary(name, "string")
            health.registered = name == "QuestieDB" and "yes" or "unknown"
            loadable = ordinary(loadable, "boolean")
            health.loadable = loadable == true and "yes" or loadable == false and "no" or "unknown"
            health.infoReason = ordinary(reason, "string")
        end
    end
    if addon and type(addon.IsAddOnLoaded) == "function" then
        local ok, loading, loaded = pcall(addon.IsAddOnLoaded, "QuestieDB")
        if ok then
            loading, loaded = ordinary(loading, "boolean"), ordinary(loaded, "boolean")
            health.loading = loaded == true and "no" or (loading == true and loaded == false) and "yes"
                or loading == false and "no" or "unknown"
            health.loaded = loaded == true and "yes" or loaded == false and "no" or "unknown"
        end
    end
    local character = ordinary(read(_G.UnitName, "player"), "string")
    if addon and character and health.registered == "yes" then
        local enabled = number(read(addon.GetAddOnEnableState, "QuestieDB", character))
        health.enabled = enabled == 0 and "no" or (enabled == 1 or enabled == 2) and "yes" or "unknown"
    end
    local metadata = addon and addon.GetAddOnMetadata or _G.GetAddOnMetadata
    health.version = ordinary(read(metadata, "QuestieDB", "Version"), "string")
    health.flavor = ordinary(read(metadata, "QuestieDB", "X-Flavor"), "string")
    health.mode = ordinary(read(metadata, "QuestieDB", "X-Mode"), "string")
    local lib = ordinary(_G.LibQuestieDB, "table")
    local npc = ordinary(_G.NpcDB, "table")
    health.library = lib and "present" or "unavailable"
    health.npc = npc and "present" or "unavailable"
    health.quest = ordinary(_G.QuestDB, "table") and "present" or "unavailable"
    if lib then
        health.contractVersion = number(lib.contractVersion)
        health.minContract = number(lib.minSupportedContract)
        if type(lib.RequireContract) == "function" then
            local ok, accepted, why = pcall(lib.RequireContract, 1)
            if ok then
                accepted = ordinary(accepted, "boolean")
                health.contract = accepted == true and "accepted" or accepted == false and "rejected" or "unknown"
                health.contractReason = ordinary(why, "string")
            else
                health.contract = "call-failed"
            end
        else
            health.contract = "missing-check"
        end
    end
    if health.library == "present" and health.npc == "present" and health.contract == "accepted" then
        health.reason = health.quest == "present" and "compatible" or "quest-reader-unavailable"
    elseif health.enabled == "no" then health.reason = "disabled"
    elseif health.registered ~= "yes" then health.reason = "registration-unverified"
    elseif health.loading == "yes" and health.loaded == "no" then health.reason = "loading"
    elseif health.loaded == "no" then health.reason = "not-loaded"
    elseif health.library ~= "present" then health.reason = "library-unavailable"
    elseif health.npc ~= "present" then health.reason = "npc-library-unavailable"
    else health.reason = "contract-" .. health.contract end
    return health
end

function Nearby:CaptureProviderHealth(reason)
    local health = providerHealth()
    self.providerHealth = health
    if self.providerLastReason ~= health.reason or self.providerLastVersion ~= health.version then
        self.providerLastReason, self.providerLastVersion = health.reason, health.version
        if type(Logres.TraceEvent) == "function" then
            Logres:TraceEvent("navigation", "questiedb-health", {
                reason = reason, result = health.reason, source = health.version})
        end
    end
    return health
end

-- Only once per UI session, at startup, for a positively enabled and loadable
-- registered addon. Never enable a disabled addon or bypass a load restriction.
function Nearby:TryProviderLoad()
    if self.providerStartupChecked then return end
    self.providerStartupChecked = true
    local health = self:CaptureProviderHealth("startup")
    if health.reason == "compatible" then return end
    local addon = _G.C_AddOns
    if not addon or type(addon.LoadAddOn) ~= "function" or health.registered ~= "yes"
        or health.enabled ~= "yes" or health.loadable ~= "yes"
        or health.loading ~= "no" or health.loaded ~= "no" then return end
    if type(_G.InCombatLockdown) ~= "function" or readBoolean(_G.InCombatLockdown) ~= false then return end
    self.providerLoadAttempted = true
    self.providerLoadInProgress = true
    local ok, loaded, reason = pcall(addon.LoadAddOn, "QuestieDB")
    self.providerLoadInProgress = false
    if ok then
        loaded = ordinary(loaded, "boolean")
        self.providerLoadResult = loaded == true and "loaded" or "refused-or-unknown"
        self.providerLoadReason = ordinary(reason, "string")
    else self.providerLoadResult = "call-failed" end
    self:CaptureProviderHealth("startup-load-result")
end

function Nearby:WarnProviderUnavailable()
    local health = self.providerHealth
    if not health then return end
    local problem
    if health.reason ~= "compatible" then problem = health.reason
    elseif self.state == "provider-unavailable-or-incompatible" or self.state == "forever-flavor-unverified" or self.state == "npc-reader-unavailable"
        or self.state == "provider-map-table-unavailable" or self.state == "npc-id-list-unavailable" then
        problem = self.state
    end
    if not problem then self.providerWarning = nil; return end
    if self.providerWarning == problem then return end
    self.providerWarning = problem
    print("|cffc9aa71Logres|r: Quest discovery limited (" .. problem
        .. "). Check QuestieDB in AddOns; /logres questiedbprobe.")
end

function Nearby:StartIndex(reason)
    if not self.moduleEnabled then return end
    self.lastTrigger = reason
    self.requestedMap = nil
    self.mapTrace = nil
    self.mappingEntries = 0
    self.resolutionFailure = nil
    self:CaptureProviderHealth(reason)
    local lib = ordinary(_G.LibQuestieDB, "table")
    local npc = ordinary(_G.NpcDB, "table")
    if not lib or not npc or type(lib.RequireContract) ~= "function"
        or read(lib.RequireContract, 1) ~= true then
        self:Unavailable("provider-unavailable-or-incompatible")
        return
    end
    local mode = ordinary(lib.readMode, "string")
    local flavor
    if mode == "baked" then
        local addon = _G.C_AddOns
        local metadata = addon and addon.GetAddOnMetadata or _G.GetAddOnMetadata
        flavor = read(metadata, "QuestieDB", "X-Flavor")
    elseif mode == "source" then
        local info = ordinary(lib.flavor, "table")
        flavor = info and ordinary(info.name, "string") or nil
    end
    if flavor ~= "Forever" then
        self:Unavailable("forever-flavor-unverified")
        return
    end
    if type(npc.GetAllIds) ~= "function" or type(npc.zoneID) ~= "function"
        or type(npc.questStarts) ~= "function" or type(npc.spawns) ~= "function"
        or type(npc.name) ~= "function" then
        self:Unavailable("npc-reader-unavailable")
        return
    end
    local mapping, count = readAreaMap(lib)
    self.mappingEntries = count or 0
    if not mapping then
        self:Unavailable("provider-map-table-unavailable")
        return
    end
    local map, area, failure, leaf, chain = getCurrentZone(mapping)
    self.requestedMap = leaf
    self.mapTrace = chain
    self.resolutionFailure = failure
    if not map then
        self:Unavailable(failure)
        return
    end
    if self.mapID == map and self.areaID == area
        and (self.complete or self.scanning) then return end
    self:StopIndex()
    -- Contract 1 preserves the proven quest-giver feed. Contract 4 only
    -- authorizes the additional NPC role flags and active-flavor enum.
    self.serviceEnabled = false
    self.serviceStatus = "contract4-unavailable"
    self.serviceRoleMasks = {}
    if type(npc.npcFlags) == "function" and read(lib.RequireContract, 4) == true then
        local enums = ordinary(lib.Enum, "table")
        local roles = enums and ordinary(enums.npcFlags, "table")
        if roles then
            for _, role in ipairs(SERVICE_ROLES) do
                local mask = number(roles[role.flag])
                if mask and mask > 0 and mask == math.floor(mask)
                    and mask < 2147483648 then
                    -- A single bit is required to avoid ambiguous category tests.
                    local check = mask
                    while check > 1 and check % 2 == 0 do check = check / 2 end
                    if check == 1 then self.serviceRoleMasks[role.kind] = mask end
                end
            end
            self.serviceEnabled = next(self.serviceRoleMasks) ~= nil
            self.serviceStatus = self.serviceEnabled and "indexing" or "service-masks-unavailable"
        else
            self.serviceStatus = "service-enum-unavailable"
        end
    end
    local ids = ordinary(read(npc.GetAllIds), "table")
    if not ids then self:Unavailable("npc-id-list-unavailable"); return end
    self.npc = npc
    self.ids = ids -- provider-owned read-only list; never modify.
    -- P0550: optional static quest-start objects, not NPCs or services.
    -- A separate finite phase of this same index driver starts after NPCs.
    self:ResetObjectIndex("object-reader-unavailable")
    local object = ordinary(_G.ObjectDB, "table")
    if object and type(object.GetAllIds) == "function"
        and type(object.questStarts) == "function" and type(object.spawns) == "function"
        and type(object.factionID) == "function" and type(object.waypoints) == "function" then
        local objectIDs = ordinary(read(object.GetAllIds), "table")
        if objectIDs then
            self.objectReader, self.objectIDs = object, objectIDs
            self.objectIDCount, self.objectIndexStatus = #objectIDs, "indexing"
        else self.objectIndexStatus = "object-id-list-unavailable" end
    end
    self.idCount = #ids
    self.scanIndex = 1
    self.scanned = 0
    self.zoneNPCs = 0
    self.questNPCs = 0
    self.questIDTruncated = false
    self.geographyHistoryTracked = true
    self.geographyHistoryTruncated = false
    self.geographyHistoryUnlocated = false
    self.geographyExpandedNPCs = 0
    self.truncated = false
    self.rows = {}
    self.serviceRows = {}
    self.serviceCategoryCached = {}
    for _, role in ipairs(SERVICE_ROLES) do self.serviceCategoryCached[role.kind] = 0 end
    self.serviceTruncated = false
    self.serviceCrossZoneNPCs = 0
    self.serviceCrossZoneSpawns = 0
    self.serviceNearby = 0
    self.serviceNearbyKinds = 0
    self.mapID = map
    self.areaID = area
    self.areaMapping = mapping
    self.complete = false
    self.scanning = true
    self.state = "indexing"
    self.lastTrigger = reason
    self.frame:SetScript("OnUpdate", function() self:ScanChunk() end)
end

function Nearby:ScanChunk()
    if not self.scanning or not self.moduleEnabled then return end
    if self.complete then
        local ok = pcall(self.ScanObjectChunk, self)
        if not ok then
            self:ResetObjectIndex("object-index-failed")
            self.questGeographyRevision = (self.questGeographyRevision or 0) + 1
            self:StopIndex()
        end
        return
    end
    local npc = self.npc
    local last = math.min(self.scanIndex + IDS_PER_FRAME - 1, self.idCount)
    for idx = self.scanIndex, last do
        self.scanned = self.scanned + 1
        local id = number(self.ids[idx])
        if id and id > 0 then
            local primaryArea = number(read(npc.zoneID, id))
            local homeZone = primaryArea == self.areaID
            if homeZone then self.zoneNPCs = self.zoneNPCs + 1 end
            -- Preserve the proven home-zone quest eligibility path. Services
            -- may have source-backed spawns outside their primary zone.
            local quests = homeZone and ordinary(read(npc.questStarts, id), "table") or nil
            local startQuestID = quests and number(quests[1])
            local questIDs, questSeen = {}, {}
            if quests then
                for qi = 1, MAX_QUEST_IDS_PER_NPC do
                    local qid = number(quests[qi])
                    if qid == nil then break end
                    if qid > 0 and qid == math.floor(qid) and not questSeen[qid] then
                        questSeen[qid] = true
                        questIDs[#questIDs + 1] = qid
                    end
                end
                if ordinary(quests[MAX_QUEST_IDS_PER_NPC + 1]) ~= nil then
                    self.questIDTruncated = true
                end
            end
            -- Preserve the compass's exact list and its truncation diagnostic.
            -- Read the independent chart history once in the finite index scan.
            local geographyIDs, geographySeen, historyComplete = {}, {}, true
            if quests then
                local count = #quests
                historyComplete = count <= MAX_GEOGRAPHY_QUEST_IDS_PER_NPC
                for qi = 1, math.min(count, MAX_GEOGRAPHY_QUEST_IDS_PER_NPC) do
                    local qid = validQuestID(quests[qi])
                    if not qid then historyComplete = false
                    elseif not geographySeen[qid] then
                        geographySeen[qid] = true
                        geographyIDs[#geographyIDs + 1] = qid
                    end
                end
                -- A malformed prefix must not silently lose a geographic NPC.
                if #geographyIDs > #questIDs then self.geographyExpandedNPCs = self.geographyExpandedNPCs + 1 end
                if not historyComplete then self.geographyHistoryTruncated = true end
            end
            local geographyLocated, geographySpawnUnknown = false, false
            if #questIDs > 0 then self.questNPCs = self.questNPCs + 1 end

            -- A service is a service regardless of the NPC's quest history.
            -- Only the optional v4 capability uses npcFlags; v1 quest indexing
            -- continues unchanged if that contract or enum is unavailable.
            local serviceKind, serviceKinds = nil, {}
            if self.serviceEnabled then
                local bits = number(read(npc.npcFlags, id))
                if bits and bits >= 0 and bits == math.floor(bits) then
                    for _, role in ipairs(SERVICE_ROLES) do
                        local mask = self.serviceRoleMasks[role.kind]
                        if mask and bits % (mask * 2) >= mask then
                            serviceKind = serviceKind or role.kind
                            serviceKinds[#serviceKinds + 1] = role.kind
                        end
                    end
                end
            end

            local trainerKind
            for _,kind in ipairs(serviceKinds) do
                if kind=="trainer" then trainerKind=chartTrainerKind(npc,id);break end
            end
            if #questIDs > 0 or serviceKind then
                local spawns = ordinary(read(npc.spawns, id), "table")
                local here = spawns and ordinary(spawns[self.areaID], "table")
                if here then
                    local name = ordinary(read(npc.name, id), "string") or "Unknown NPC"
                    local crossZoneCounted = false
                    for j = 1, MAX_SPAWNS_PER_NPC do
                        local row = ordinary(here[j], "table")
                        if not row then
                            if j <= #here then geographySpawnUnknown = true end
                            break
                        end
                        local x, y = number(row[1]), number(row[2])
                        if x and y and x >= 0 and x <= 100 and y >= 0 and y <= 100 then
                            -- Quest and service histories coexist in the index;
                            -- only the compass's native offer gate may promote
                            -- a historical quest row into an active glyph.
                            if #questIDs > 0 then
                                if #self.rows < MAX_CACHED_SPAWNS then
                                    self.rows[#self.rows + 1] = {
                                        x = x / 100, y = y / 100,
                                        npcID = id, name = name,
                                        questID = questIDs[1], questIDs = questIDs,
                                        geographyQuestIDs = geographyIDs, geographyHistoryComplete = historyComplete,
                                        potential = true,
                                    }
                                    geographyLocated = true
                                else
                                    self.truncated = true
                                end
                            end
                            if serviceKind and j <= MAX_SERVICE_SPAWNS_PER_NPC then
                                if #self.serviceRows < MAX_SERVICE_CACHED_SPAWNS then
                                    self.serviceRows[#self.serviceRows + 1] = {
                                        x = x / 100, y = y / 100,
                                        npcID = id, name = name,
                                        serviceKind = serviceKind, serviceKinds = serviceKinds,
                                        chartTrainerKind = trainerKind, potential = true,
                                    }
                                    for _, kind in ipairs(serviceKinds) do
                                        self.serviceCategoryCached[kind] = (self.serviceCategoryCached[kind] or 0) + 1
                                    end
                                    if primaryArea and not homeZone then
                                        self.serviceCrossZoneSpawns = (self.serviceCrossZoneSpawns or 0) + 1
                                        if not crossZoneCounted then
                                            self.serviceCrossZoneNPCs = (self.serviceCrossZoneNPCs or 0) + 1
                                            crossZoneCounted = true
                                        end
                                    end
                                else
                                    self.serviceTruncated = true
                                end
                            elseif serviceKind and j > MAX_SERVICE_SPAWNS_PER_NPC then
                                self.serviceTruncated = true
                            end
                        else geographySpawnUnknown = true end
                    end
                    if ordinary(here[MAX_SPAWNS_PER_NPC + 1], "table") then
                        if #questIDs > 0 then self.truncated = true end
                        if serviceKind then self.serviceTruncated = true end
                    end
                end
            end
            -- No reliable location means incompleteness cannot be localized.
            if (not historyComplete or #geographyIDs > 0 and #questIDs == 0)
                and (not geographyLocated or geographySpawnUnknown) then
                self.geographyHistoryUnlocated = true
            end
        end
    end
    self.scanIndex = last + 1
    if self.scanIndex <= self.idCount then return end
    self.complete = true
    self.state = self.truncated and "ready-partial" or "ready"
    if self.serviceEnabled then
        self.serviceStatus = self.serviceTruncated and "ready-partial" or "ready"
    end
    if self.objectIndexStatus == "indexing" then
        -- Publish existing NPC/service readiness now; objects publish once,
        -- on completion. No new driver or movement-triggered database scan.
        self.ids, self.npc = nil, nil
        return
    end
    self:StopIndex() -- finite build; no periodic polling.
end

-- Mailboxes share the existing finite object scan; never enter quest history.
-- Nonzero ordinary faction metadata is not a claim of player usability.
function Nearby:IndexChartMailbox(object,id)
    if canonicalTitle(object,id,"name")~="Mailbox" then return end
    local here=ordinary(read(object.spawns,id),"table")
    here=here and ordinary(here[self.areaID],"table")
    if not here then return end
    local ok,waypoints=pcall(object.waypoints,id)
    local secretOK,secret=pcall(issecretvalue,waypoints)
    if not ok or not secretOK or secret~=false or (waypoints~=nil and (type(waypoints)~="table" or next(waypoints)~=nil)) then return end
    if not number(read(object.factionID,id)) then return end
    if #here>MAX_SPAWNS_PER_NPC then self.mailboxTruncated=true end
    for i=1,math.min(#here,MAX_SPAWNS_PER_NPC) do
        local row=ordinary(here[i],"table")
        local x,y=row and number(row[1]),row and number(row[2])
        if row and x and y and x>=0 and x<=100 and y>=0 and y<=100 then
            local phaseOK,restricted=pcall(issecretvalue,row[3])
            if phaseOK and restricted==false and (row[3]==nil or number(row[3])==0) then
                if #self.mailboxRows>=256 then self.mailboxTruncated=true;return end
                self.mailboxRows[#self.mailboxRows+1]={objectID=id,x=x/100,y=y/100}
            end
        end
    end
end

function Nearby:ScanObjectChunk()
    if self.objectIndexStatus ~= "indexing" then self:StopIndex(); return end
    local object = self.objectReader
    local last = math.min(self.objectScanned + IDS_PER_FRAME, self.objectIDCount)
    local function known(fn, id)
        local ok, value = pcall(fn, id)
        if not ok or type(issecretvalue) ~= "function" then return nil, false end
        local classified, secret = pcall(issecretvalue, value)
        if not classified or secret ~= false then return nil, false end
        return value, true
    end
    for index = self.objectScanned + 1, last do
        local id = validQuestID(self.objectIDs[index])
        if id then
            self:IndexChartMailbox(object,id)
            local starts, startsKnown = known(object.questStarts, id)
            if not startsKnown or (starts ~= nil and type(starts) ~= "table") then
                self.objectTruncated = true
            elseif starts and #starts > 0 then
                local ids, seen = {}, {}
                for i = 1, math.min(#starts, MAX_QUEST_IDS_PER_NPC) do
                    local questID = validQuestID(starts[i])
                    if questID and not seen[questID] then ids[#ids+1]=questID;seen[questID]=true end
                end
                if #starts > MAX_QUEST_IDS_PER_NPC then self.objectTruncated = true end
                if #ids > 0 then
                    local spawns, spawnsKnown = known(object.spawns, id)
                    if not spawnsKnown or (spawns ~= nil and type(spawns) ~= "table") then
                        self.objectTruncated = true
                    else
                        local here = spawns and ordinary(spawns[self.areaID], "table")
                        if here then
                            -- Use actual area-keyed spawns, not the primary-zone
                            -- guess. A nonzero object faction mask, moving object,
                            -- or explicit unknown phase is not inferred available.
                            local faction, factionKnown = known(object.factionID, id)
                            local waypoints, waypointsKnown = known(object.waypoints, id)
                            local static = factionKnown and number(faction) == 0
                                and waypointsKnown and (waypoints == nil
                                    or (type(waypoints)=="table" and next(waypoints)==nil))
                            if not static then self.objectWithheld = self.objectWithheld + 1
                            else
                                if #here > MAX_SPAWNS_PER_NPC then self.objectTruncated = true end
                                for i=1,math.min(#here,MAX_SPAWNS_PER_NPC) do
                                    local row=ordinary(here[i], "table")
                                    local x,y,phase
                                    if row then x,y=number(row[1]),number(row[2]);phase=row[3] end
                                    local phaseKnown = row and ordinary(phase) ~= nil
                                    local absentPhase = false
                                    if row then
                                        local ok,secret = pcall(issecretvalue, phase)
                                        absentPhase = ok and secret == false and phase == nil
                                    end
                                    if x and y and x>=0 and x<=100 and y>=0 and y<=100
                                        and (absentPhase or (phaseKnown and number(phase)==0)) then
                                        if #self.objectRows < MAX_OBJECT_CACHED_SPAWNS then
                                            self.objectRows[#self.objectRows+1]={objectID=id,x=x/100,y=y/100,questIDs=ids}
                                        else self.objectTruncated=true end
                                    else self.objectWithheld = self.objectWithheld + 1 end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    self.objectScanned = last
    if last < self.objectIDCount then return end
    self.objectIndexStatus = self.objectTruncated and "ready-partial" or "ready"
    self.questGeographyRevision = (self.questGeographyRevision or 0) + 1
    self:StopIndex()
end

local function readVector(value)
    value = ordinary(value)
    if value == nil then return nil, nil end
    local x, y
    if type(value.GetXY) == "function" then
        local ok
        ok, x, y = pcall(value.GetXY, value)
        if not ok then return nil, nil end
    else
        x, y = value.x, value.y
    end
    return number(x), number(y)
end

-- P0542: expose the shared bounded geographic index before compass radius,
-- category and per-NPC quotas. Snapshot is diagnostic only: cache evidence
-- is not a live offer, and the home-zone index cannot prove floor coverage.
-- Never run eligibility checks, restart indexing or consume compass budget.
-- P0560: bounded local direct objective geography. These are historical spawn
-- supports, not native polygons, live mobs, or permission to suppress stock.
function Nearby:ReadObjectiveTerritory(map, questID, groups, footprint, pointLimit, scope)
    local zoneWide=scope=="zone-proximity" or scope=="zone-turn-in"
    local turnIn=scope=="zone-turn-in"
    local function known(fn, ...)
        if type(fn)~="function" or type(issecretvalue)~="function" then return nil,false end
        local ok,value=pcall(fn,...)
        if not ok then return nil,false end
        local classified,secret=pcall(issecretvalue,value)
        if not classified or secret~=false then return nil,false end
        return value,true
    end
    local function absentOrEmpty(value,ok)
        return ok and (value==nil or (type(value)=="table" and next(value)==nil))
    end
    if type(groups)~="table" or not validQuestID(questID) or not validQuestID(pointLimit) or pointLimit>(zoneWide and 4096 or 64)
        or not self.moduleEnabled or not self.areaMapping then return nil,"provider-unavailable" end
    local current,area,_,leaf=getCurrentZone(self.areaMapping)
    if current~=map or leaf~=map or current~=self.mapID or area~=self.areaID then return nil,"map-context-unverified" end
    local lib=ordinary(_G.LibQuestieDB,"table")
    local quest=lib and ordinary(lib.Quest,"table")
    if not quest or read(lib.RequireContract,1)~=true then return nil,"objective-contract-unavailable" end
    local mode=ordinary(lib.readMode,"string")
    local flavor
    if mode=="baked" then
        local addon=_G.C_AddOns
        flavor=read(addon and addon.GetAddOnMetadata or _G.GetAddOnMetadata,"QuestieDB","X-Flavor")
    elseif mode=="source" then
        local info=ordinary(lib.flavor,"table")
        flavor=info and ordinary(info.name,"string")
    end
    if flavor~="Forever" then return nil,"forever-flavor-unverified" end
    local npc,object=ordinary(lib.Npc,"table"),ordinary(lib.Object,"table")
    local sources,sourceKeys={},{}
    -- Direct drop lists are ID arrays, not individual objectives. A single
    -- item may legitimately have many distinct producers.
    local SOURCE_CAP=64
    local function addSource(entity,id,isObject)
        if not entity or not validQuestID(id) then return false end
        local key=(isObject and "o:" or "n:")..id
        if sourceKeys[key] then return true end
        if #sources>=SOURCE_CAP then return false end
        sourceKeys[key]=true;sources[#sources+1]={entity=entity,id=id,object=isObject}
        return true
    end
    local ambiguous,identified,identityDetail=false,false,nil
    if turnIn then
        local finishers,ok=known(quest.finishedBy,questID)
        if not ok or type(finishers)~="table" then return nil,"finisher-data-unavailable" end
        for key,ids in pairs(finishers) do
            if not validQuestID(key) or key>2 or not ordinary(ids,"table") then return nil,"finisher-shape-unknown" end
            local entity
            if key==1 then entity=npc else entity=object end
            local n=0
            for i,id in pairs(ids) do
                n=n+1
                if n>SOURCE_CAP or not validQuestID(i) or i>SOURCE_CAP or not addSource(entity,id,key==2) then return nil,"finisher-source-limit" end
            end
            if n~=#ids then return nil,"finisher-shape-unknown" end
        end
    else
        local extra,extraOK=known(quest.extraObjectives,questID)
        local trigger,triggerOK=known(quest.triggerEnd,questID)
        if not absentOrEmpty(extra,extraOK) or not absentOrEmpty(trigger,triggerOK) then return nil,"special-objective" end
        local objectives,ok=known(quest.objectives,questID)
        if not ok or type(objectives)~="table" then return nil,"objective-data-unavailable" end
        local function addItem(id)
            local item=ordinary(lib.Item,"table")
            if not item then return false,"item-contract-unavailable" end
            local nested,nestedOK=known(item.itemDrops,id)
            local vendors,vendorsOK=known(item.vendors,id)
            if not absentOrEmpty(nested,nestedOK) or not absentOrEmpty(vendors,vendorsOK) then return false,"item-indirect-source" end
            local function add(fn,entity,isObject)
                local ids,valid=known(fn,id)
                if not valid or (ids~=nil and type(ids)~="table") then return false,"item-source-shape" end
                if ids==nil then return true end
                if #ids>SOURCE_CAP then return false,"item-source-limit" end
                local count=0
                for key,value in pairs(ids) do
                    count=count+1
                    if count>SOURCE_CAP then return false,"item-source-limit" end
                    if not validQuestID(key) or key>SOURCE_CAP or not validQuestID(value) or not entity then return false,"item-source-shape" end
                    if not addSource(entity,value,isObject) then return false,"item-source-limit" end
                end
                if count~=#ids then return false,"item-source-shape" end
                return true
            end
            local added,why=add(item.npcDrops,npc,false)
            if not added then return false,why end
            added,why=add(item.objectDrops,object,true)
            if not added then return false,why end
            return true
        end
        for key,value in pairs(objectives) do
            if not number(key) or key%1~=0 or key<1 or key>6 then return nil,"objective-shape-unknown" end
            if key>3 then
                local classified,secret=pcall(issecretvalue,value)
                if not absentOrEmpty(value,classified and secret==false) then return nil,"special-objective" end
            end
        end
        -- A mixed-progress kind requires a full one-to-one correspondence.
        -- Match the ordinary progress-validated live label to the exact current
        -- provider name. The English monster suffix is a narrow known format.
        -- Never guess by index, substring, pluralization, icon, or required count.
        local function identifyOpen(group,list,state)
            local item=ordinary(lib.Item,"table")
            local entity
            if group==1 then entity=npc elseif group==2 then entity=object else entity=item end
            if not entity or type(state.rows)~="table" or #state.rows~=#list then return nil,"rows" end
            local locale=read(_G.GetLocale)
            local english=locale=="enUS" or locale=="enGB"
            local names,aliases,used,selected={},{},{},{}
            for i,tuple in ipairs(list) do
                local name,nameOK=known(entity.name,tuple[1])
                if not nameOK or type(name)~="string" or #name==0 or #name>160 then return nil,"name" end
                names[i]=name
                -- Tuple slot 2 is optional objective text, not an entity name.
                -- Source English text is an additional exact alias only on an
                -- English client; no inferred translation or partial matching.
                local classified,secret=pcall(issecretvalue,tuple[2])
                if not classified or secret~=false then return nil,"alias-secret" end
                local alias=tuple[2]
                if alias~=nil and (type(alias)~="string" or #alias>160) then return nil,"alias-shape" end
                if english and alias and #alias>0 then aliases[i]=alias end
            end
            for _,row in ipairs(state.rows) do
                if type(row.label)~="string" or type(row.finished)~="boolean" then return nil,row.labelReason or "label" end
                local found
                for i,name in ipairs(names) do
                    if row.label==name or (group==1 and english and row.label==name.." slain") or row.label==aliases[i] then
                        if found then return nil,"ambiguous" end
                        found=i
                    end
                end
                if not found then return nil,"no-match" end
                if used[found] then return nil,"duplicate" end
                used[found]=true
                if row.finished==false then selected[#selected+1]=list[found] end
            end
            if #selected~=state.open then return nil,"count" end
            return selected
        end
        -- Match counts by kind; icon metadata is never progress. A failed
        -- identity proof still withholds that kind while preserving other kinds.
        for group=1,3 do
            local state=groups[group]
            local raw=objectives[group]
            local classified,secret=pcall(issecretvalue,raw)
            if not classified or secret~=false or (raw~=nil and type(raw)~="table") then return nil,"objective-shape-unknown" end
            local list=raw or {}
            local n=0
            for key,tuple in pairs(list) do
                n=n+1
                if n>8 or not validQuestID(key) or key>8 or not ordinary(tuple,"table") or not validQuestID(tuple[1]) then return nil,"objective-shape-unknown" end
            end
            if n~=#list or n~=(state and state.total or 0) then return nil,"objective-type-count-mismatch" end
            if state and state.open>0 then
                local selected=list
                if state.open~=state.total then
                    local why
                    selected,why=identifyOpen(group,list,state)
                    if selected then identified=true else
                        ambiguous=true
                        identityDetail=identityDetail or ("g"..group.."-"..(why or "unknown"))
                    end
                end
                if selected then
                    for _,tuple in ipairs(selected) do
                        local id=validQuestID(tuple[1])
                        if group==1 then
                            if not addSource(npc,id,false) then return nil,"entity-source-limit" end
                        elseif group==2 then
                            if not addSource(object,id,true) then return nil,"entity-source-limit" end
                        else
                            local added,why=addItem(id)
                            if not added then return nil,why end
                        end
                    end
                end
            end
        end
    end
    if zoneWide and ambiguous then return nil,"mixed-progress-identity-unverified",identityDetail end
    if #sources==0 then return nil,ambiguous and "mixed-progress-identity-unverified" or "no-direct-sources",identityDetail end
    local cx,cy,w,h,reach=number(footprint and footprint.x),number(footprint and footprint.y),number(footprint and footprint.mapWidth),number(footprint and footprint.mapHeight),number(footprint and footprint.radius)
    if zoneWide then cx,cy,w,h,reach=0,0,1,1,1 end
    if not cx or not cy or not w or not h or not reach or w<=0 or h<=0 or reach<=0 then return nil,"local-footprint-unverified" end
    -- Circumscribe the leased square, allowing rotated views and the 24-yard
    -- footprint to reach the edge. Select only actual historical coordinates.
    local maxDistance=zoneWide and math.huge or (reach*math.sqrt(2)+24)^2
    local points,seen,count={}, {},0
    local spawnCap=#sources>16 and 4096 or 1024
    for _,source in ipairs(sources) do
        local entity,sourceID=source.entity,source.id
        if not entity then return nil,"entity-contract-unavailable" end
        if turnIn and not source.object then
            local faction=read(_G.UnitFactionGroup,"player")
            local friendly,friendlyOK=known(entity.friendlyToFaction,sourceID)
            local factionKey=faction=="Alliance" and "A" or faction=="Horde" and "H" or nil
            if not factionKey or not friendlyOK or (friendly~="AH" and friendly~=factionKey) then return nil,"finisher-faction-unverified" end
        end
        if source.object then
            local faction,factionOK=known(entity.factionID,sourceID)
            local waypoints,waypointsOK=known(entity.waypoints,sourceID)
            if not factionOK or number(faction)~=0 or not absentOrEmpty(waypoints,waypointsOK) then return nil,"object-context-unverified" end
        end
        local spawns,spawnOK=known(entity.spawns,sourceID)
        if not spawnOK or type(spawns)~="table" then return nil,"spawn-data-unavailable" end
        local raw=spawns[area]
        local classified,secret=pcall(issecretvalue,raw)
        if not classified or secret~=false or (raw~=nil and type(raw)~="table") then return nil,"spawn-context-unverified" end
        if raw then
            local localCount=0
            for key,row in pairs(raw) do
                count=count+1;localCount=localCount+1
                if count>spawnCap then return nil,"spawn-limit" end
                if not validQuestID(key) or key>spawnCap or not ordinary(row,"table") then return nil,"spawn-shape-unknown" end
                local x,y=number(row[1]),number(row[2])
                local phaseOK,phaseSecret=pcall(issecretvalue,row[3])
                if not x or not y or x<0 or x>100 or y<0 or y>100 or (x==0 and y==0)
                    or not phaseOK or phaseSecret~=false or (row[3]~=nil and number(row[3])~=0) then return nil,"spawn-context-unverified" end
                local keyXY=x..":"..y
                local u,v=x/100,y/100
                local distance=(u*w-cx)^2+(v*h-cy)^2
                if distance<=maxDistance and not seen[keyXY] then
                    seen[keyXY]=true;points[#points+1]={x=u,y=v,distance=distance}
                end
            end
            if localCount~=#raw then return nil,"spawn-shape-unknown" end
        end
    end
    if zoneWide then
        if #points==0 then return nil,"no-local-destination" end
        if #points>pointLimit then return nil,"zone-point-limit" end
        for _,point in ipairs(points) do point.distance=nil end
        return points,turnIn and "historical-turn-in" or "historical-zone-objectives"
    end
    if #points<2 then return nil,"insufficient-local-spawns",identityDetail end
    table.sort(points,function(a,b)
        if a.distance~=b.distance then return a.distance<b.distance end
        return a.x<b.x or (a.x==b.x and a.y<b.y)
    end)
    local limited=#points>pointLimit
    for i=#points,pointLimit+1,-1 do points[i]=nil end
    if #points<2 then return nil,"point-budget" end
    for _,point in ipairs(points) do point.distance=nil end
    return points,limited and "historical-local-subset" or ambiguous and "historical-partial-kind"
        or identified and "historical-identified-progress" or "historical-spawn-support",identityDetail
end

function Nearby:GetQuestGeographySnapshot(map)
    local result = {status="index-unavailable", rows={}, cachedEligible=0, unknown=0}
    map = number(map)
    if not map or map < 1 or map ~= math.floor(map) then
        result.status = "map-context-unverified"
        return result
    end
    if not self.moduleEnabled or not self.complete or not self.areaMapping then return result end
    local current, area, _, leaf = getCurrentZone(self.areaMapping)
    if not current or current ~= self.mapID or area ~= self.areaID or map ~= current or leaf ~= map then
        result.status = "map-context-unverified"
        return result
    end
    result.historyTracked = self.geographyHistoryTracked == true
    result.spawnTruncated = self.truncated == true
    result.historyUnlocated = self.geographyHistoryUnlocated == true
    result.status = (result.spawnTruncated or result.historyUnlocated or self.geographyHistoryTruncated
        or (self.questIDTruncated and not result.historyTracked)) and "index-partial" or "home-zone-index"
    result.mapID = current
    result.objectIndexStatus = self.objectIndexStatus or "object-reader-unavailable"
    result.objectIndexedRows = #(self.objectRows or {})
    result.objectIndexWithheld = self.objectWithheld or 0
    local day = calendarDayKey()
    local cacheCurrent = day ~= nil and day == self.questEligibilityCalendarDay
    for i=1,math.min(#self.rows,MAX_CACHED_SPAWNS) do
        local row = self.rows[i] -- only ordinary addon-owned index values
        local item = {mapID=current, npcID=row.npcID, x=row.x, y=row.y, questIDs={},
            source="QuestieDB", evidence="historical", alternativeKey=row.npcID,
            historyIncomplete=row.geographyHistoryComplete==false}
        local veto = cacheCurrent and self.observedNoOfferNPCIDs and self.observedNoOfferNPCIDs[row.npcID] == true
        if veto then item.evidence="native-visit-no-offers" end
        local ids=row.geographyQuestIDs or row.questIDs
        for j=1,math.min(#ids,MAX_GEOGRAPHY_QUEST_IDS_PER_NPC) do
            local id=ids[j]
            local cached=cacheCurrent and self.questEligibilityCache and self.questEligibilityCache[id]
            local status="unknown"
            if veto then status="vetoed"
            elseif cached then status=cached[1] == true and "cached-eligible" or "cached-rejected" end
            item.questIDs[#item.questIDs+1]={questID=id,status=status}
            if status=="cached-eligible" then result.cachedEligible=result.cachedEligible+1
            elseif status=="unknown" then result.unknown=result.unknown+1 end
        end
        result.rows[#result.rows+1]=item
    end
    -- Object rows are optional and published only when their finite index is
    -- complete; an incomplete/absent object capability never erases NPCs.
    if result.objectIndexStatus=="ready" or result.objectIndexStatus=="ready-partial" then
        for i=1,math.min(#self.objectRows,MAX_OBJECT_CACHED_SPAWNS) do
            local row=self.objectRows[i]
            local item={mapID=current,objectID=row.objectID,x=row.x,y=row.y,questIDs={},
                source="QuestieDB",evidence="historical-object"}
            for j=1,math.min(#row.questIDs,MAX_QUEST_IDS_PER_NPC) do
                local id=row.questIDs[j]
                local cached=cacheCurrent and self.questEligibilityCache and self.questEligibilityCache[id]
                local status=cached and (cached[1]==true and "cached-eligible" or "cached-rejected") or "unknown"
                item.questIDs[#item.questIDs+1]={questID=id,status=status}
                if status=="cached-eligible" then result.cachedEligible=result.cachedEligible+1
                elseif status=="unknown" then result.unknown=result.unknown+1 end
            end
            result.rows[#result.rows+1]=item
        end
    end
    return result
end

-- P0573: chart-specific historical service geography. Reuse the completed
-- provider index, never the compass's short-radius or role-quota selection.
-- These are historical service locations, not live units or tracked resources.
function Nearby:QueryChartServices(map, cx, cy, width, height, reach, enabled)
    local result={status="service-index-unavailable",rows={}}
    map,cx,cy,width,height,reach=number(map),number(cx),number(cy),number(width),number(height),number(reach)
    if not map or not cx or not cy or not width or not height or not reach
        or width<=0 or height<=0 or reach<=0 or type(enabled)~="table" then return result end
    local serviceReady=self.serviceEnabled and (self.serviceStatus=="ready" or self.serviceStatus=="ready-partial")
    local mailboxReady=self.objectIndexStatus=="ready" or self.objectIndexStatus=="ready-partial"
    if not self.moduleEnabled or not self.complete or not self.areaMapping
        or (not serviceReady and not (enabled.mailbox==true and mailboxReady)) then return result end
    local current,area,_,leaf=getCurrentZone(self.areaMapping)
    if current~=map or leaf~=map or current~=self.mapID or area~=self.areaID then
        result.status="service-map-unverified";return result
    end
    local hits={}
    local reach2=2*reach*reach -- include rotating square corners
    local chartSubtypes=enabled.classTrainer~=nil or enabled.professionTrainer~=nil
    local tracked={flight=true,inn=true,repair=true,banker=true,auction=true,stable=true,battle=true,classTrainer=true,professionTrainer=true}
    for i=1,serviceReady and math.min(#self.serviceRows,MAX_SERVICE_CACHED_SPAWNS) or 0 do
        local row=self.serviceRows[i] -- ordinary addon-owned index
        local kind,secondary
        for _,role in ipairs(row.serviceKinds or {row.serviceKind}) do
            local selected=role
            -- Old provider callers can still request generic trainer; only
            -- the new chart policy opts into the independent subtype flags.
            if role=="trainer" and chartSubtypes then
                selected=row.chartTrainerKind or "trainer"
            end
            local active=(selected==role and enabled[role]==true) or (selected~=role and enabled[selected]==true)
            if active then
                if not chartSubtypes or tracked[selected] then kind=selected;break end
                secondary=secondary or selected
            end
        end
        kind=kind or secondary
        if kind then
            local d2=(row.x*width-cx)^2+(row.y*height-cy)^2
            if d2<=reach2 then hits[#hits+1]={x=row.x,y=row.y,npcID=row.npcID,name=row.name,kind=kind,distance=d2} end
        end
    end
    if enabled.mailbox==true and mailboxReady then
        for _,row in ipairs(self.mailboxRows or {}) do
            local d2=(row.x*width-cx)^2+(row.y*height-cy)^2
            if d2<=reach2 then hits[#hits+1]={x=row.x,y=row.y,objectID=row.objectID,kind="mailbox",distance=d2} end
        end
    end
    table.sort(hits,function(a,b)
        if a.distance~=b.distance then return a.distance<b.distance end
        if (a.objectID~=nil)~=(b.objectID~=nil) then return a.objectID==nil end
        local aid,bid=a.npcID or a.objectID,b.npcID or b.objectID
        if aid~=bid then return aid<bid end
        if a.x~=b.x then return a.x<b.x end
        return a.y<b.y
    end)
    local seen,mailboxes,limited={},{},false
    for _,row in ipairs(hits) do
        local key=row.objectID and (row.x..":"..row.y) or nil
        if (key and not mailboxes[key]) or (not key and not seen[row.npcID]) then
            if #result.rows>=64 then limited=true;break end
            if key then mailboxes[key]=true else seen[row.npcID]=true end
            row.distance=nil;result.rows[#result.rows+1]=row
        end
    end
    result.status=(limited or self.serviceTruncated or self.mailboxTruncated or (enabled.mailbox==true and not mailboxReady) or #self.serviceRows>MAX_SERVICE_CACHED_SPAWNS)
        and "historical-service-subset" or "historical-service-index"
    return result
end

function Nearby:GetNearbyRows(map, px, py, width, height, currentQuestOffers)
    local policy = Logres.GetAmbientNPCPolicy and Logres:GetAmbientNPCPolicy()
        or {radius = LOCAL_RADIUS_YARDS, enabled = {}}
    local radius = policy.radius
    local enabled = policy.enabled
    self.ambientRadius = radius
    self.questCategoryFiltered, self.questRadiusExcluded = 0, 0
    self.serviceCategoryFiltered, self.serviceRadiusExcluded, self.serviceQuotaExcluded = 0, 0, 0
    self.serviceQuestDuplicates = 0
    self.serviceNearby = 0
    self.serviceNearbyKinds = 0
    self.nearbyCount = 0
    self.questEligibilityChecksThisRefresh = 0
    self.questEligibilityQualifiedNPCs = 0
    self.questEligibilityRejectedNPCs = 0
    self.questEligibilityLimited = false
    self.questEligibilityLastReason = "none"
    self.questEligibilityLastQuestID = nil
    self.questEligibilityLastNPCID = nil
    self.questEligibilityClosestRejectedNPCID = nil
    self.questEligibilityClosestRejectedQuestID = nil
    self.questEligibilityClosestRejectedReason = "none"
    self.questEligibilityFirstQualifiedNPCID = nil
    self.questEligibilityFirstQualifiedQuestID = nil
    if not self.complete or not self.mapID then return {}, self.state end
    -- A map transition invalidates old-zone presentation immediately, even
    -- before the registered map event has built the next zone's index.
    local current, currentArea = getCurrentZone(self.areaMapping)
    if current ~= self.mapID or currentArea ~= self.areaID then
        return {}, "map-changing"
    end
    -- On a subzone, project from the provider's canonical parent map using
    -- that map's own player position and world size, never mixed map frames.
    if map ~= self.mapID then
        local api = _G.C_Map
        if not api then return {}, "canonical-map-api-unavailable" end
        local position = read(api.GetPlayerMapPosition, self.mapID, "player")
        px, py = readVector(position)
        local getSize = api.GetMapWorldSize
        if type(getSize) ~= "function" then return {}, "canonical-world-size-unavailable" end
        local ok, w, h = pcall(getSize, self.mapID)
        width, height = ok and w or nil, ok and h or nil
    end
    px, py, width, height = number(px), number(py), number(width), number(height)
    if not px or not py or not width or not height or width <= 0 or height <= 0 then
        return {}, "position-unavailable"
    end
    local hits = {}
    for i = 1, #self.rows do
        local item = self.rows[i]
        local dx = (item.x - px) * width
        local dy = (item.y - py) * height
        local dist = math.sqrt(dx * dx + dy * dy)
        if enabled.quest == false then
            self.questCategoryFiltered = self.questCategoryFiltered + 1
        elseif dist > radius then
            self.questRadiusExcluded = self.questRadiusExcluded + 1
        else
            hits[#hits + 1] = {
                dxYards = dx, dyYards = dy, name = item.name,
                    sourceX = item.x, sourceY = item.y,
                npcID = item.npcID, questID = item.questID,
                questIDs = item.questIDs,
                distanceYards = dist, potential = true,
            }
        end
    end
    table.sort(hits, function(a,b)
        if a.distanceYards ~= b.distanceYards then return a.distanceYards < b.distanceYards end
        if a.npcID ~= b.npcID then return a.npcID < b.npcID end
        if a.sourceX ~= b.sourceX then return a.sourceX < b.sourceX end
        return a.sourceY < b.sourceY
    end)
    self.nearbyCount = #hits
    local unique, seen = {}, {}
    -- Preserve the original eight-NPC cap, but prevent eight *historical*
    -- NPCs from excluding a farther/currently native-confirmed giver.
    if type(currentQuestOffers) == "table" then
        for i=1,#hits do
            local row = hits[i]
            if not seen[row.npcID] then
                local ids = row.questIDs
                if type(ids) == "table" then
                    for qi=1,math.min(#ids,MAX_QUEST_IDS_PER_NPC) do
                        local id = ids[qi]
                        if type(id) == "number" and currentQuestOffers[id] == true then
                            seen[row.npcID] = true
                            unique[#unique + 1] = row
                            break
                        end
                    end
                end
                if #unique >= MAX_NEARBY then break end
            end
        end
    end
    -- Native positions/offer matches win first. For native-feed gaps, a
    -- separate player-state eligibility check may promote a QuestieDB NPC,
    -- but database history alone remains insufficient.
    if #unique < MAX_NEARBY then
        for i = 1, #hits do
            local row = hits[i]
            if not seen[row.npcID] then
                local ids = row.questIDs
                local confirmed
                local observedNoOffer = self.observedNoOfferNPCIDs
                    and self.observedNoOfferNPCIDs[row.npcID] == true
                if not observedNoOffer and type(ids) == "table" then
                    for qi=1,math.min(#ids,MAX_QUEST_IDS_PER_NPC) do
                        local id = ids[qi]
                        local allowed, reason = self:EligibilityForQuest(id)
                        self.questEligibilityLastReason = reason
                        self.questEligibilityLastQuestID = id
                        self.questEligibilityLastNPCID = row.npcID
                        if not allowed and self.questEligibilityClosestRejectedNPCID == nil then
                            self.questEligibilityClosestRejectedNPCID = row.npcID
                            self.questEligibilityClosestRejectedQuestID = id
                            self.questEligibilityClosestRejectedReason = reason
                        end
                        if allowed then confirmed = id; break end
                    end
                end
                if confirmed then
                    row.questID = confirmed
                    row.providerEligible = true
                    seen[row.npcID] = true
                    unique[#unique + 1] = row
                    self.questEligibilityQualifiedNPCs = self.questEligibilityQualifiedNPCs + 1
                    if self.questEligibilityFirstQualifiedNPCID == nil then
                        self.questEligibilityFirstQualifiedNPCID = row.npcID
                        self.questEligibilityFirstQualifiedQuestID = confirmed
                    end
                    if #unique >= MAX_NEARBY then break end
                else
                    self.questEligibilityRejectedNPCs = self.questEligibilityRejectedNPCs + 1
                    if observedNoOffer then
                        self.questEligibilityLastReason = "native-visit-no-offers"
                        self.questEligibilityLastNPCID = row.npcID
                    end
                end
            end
        end
    end
    -- Preserve the original discovery/diagnostic pool even when eligibility
    -- cannot be evaluated: Compass will continue to exclude unproven quests.
    if #unique < MAX_NEARBY then
        for i = 1, #hits do
            local row = hits[i]
            if not seen[row.npcID] then
                seen[row.npcID] = true
                unique[#unique + 1] = row
                if #unique >= MAX_NEARBY then break end
            end
        end
    end
    local serviceHits, roleHits = {}, {}
    if self.serviceEnabled then
        for i = 1, #self.serviceRows do
            local item = self.serviceRows[i]
            local dx = (item.x - px) * width
            local dy = (item.y - py) * height
            local dist = math.sqrt(dx * dx + dy * dy)
            if dist > radius then
                self.serviceRadiusExcluded = self.serviceRadiusExcluded + 1
            else
                local hit
                for _, kind in ipairs(item.serviceKinds or {item.serviceKind}) do
                    if enabled[kind] ~= false then
                        if not hit then
                            hit = {dxYards = dx, dyYards = dy, name = item.name,
                                sourceX = item.x, sourceY = item.y, npcID = item.npcID,
                                distanceYards = dist, potential = true}
                            serviceHits[#serviceHits + 1] = hit
                        end
                        local bucket = roleHits[kind]
                        if not bucket then bucket = {}; roleHits[kind] = bucket end
                        bucket[#bucket + 1] = hit
                    end
                end
                if not hit then self.serviceCategoryFiltered = self.serviceCategoryFiltered + 1 end
            end
        end
    end
    self.serviceNearby = #serviceHits
    local count = 0
    for _ in pairs(roleHits) do count = count + 1 end
    self.serviceNearbyKinds = count
    -- Preserve role priority, but find only the nearest two distinct NPCs
    -- per enabled role. No full sort of an arbitrarily crowded local bucket.
    local function nearest(a, b)
        if not b then return true end
        if a.distanceYards ~= b.distanceYards then return a.distanceYards < b.distanceYards end
        if a.npcID ~= b.npcID then return a.npcID < b.npcID end
        if a.sourceX ~= b.sourceX then return a.sourceX < b.sourceX end
        return a.sourceY < b.sourceY
    end
    local services, seenService = {}, {}
    -- Preserve confirmed-quest priority before consuming service slots.
    local qualified = {}
    for _, row in ipairs(unique) do
        if row.providerEligible == true then qualified[row.npcID] = true end
        if type(currentQuestOffers) == "table" then
            for _, qid in ipairs(row.questIDs or {}) do
                if currentQuestOffers[qid] == true then qualified[row.npcID] = true; break end
            end
        end
    end
    for _, role in ipairs(SERVICE_ROLES) do
        if #services >= MAX_NEARBY_SERVICES then break end
        local kind = role.kind
        local bucket = roleHits[kind]
        if bucket then
            for slot = 1, MAX_NEARBY_PER_SERVICE_KIND do
                if #services >= MAX_NEARBY_SERVICES then break end
                local best
                for _, row in ipairs(bucket) do
                    if not qualified[row.npcID] and not seenService[row.npcID] and nearest(row, best) then
                        best = row
                    end
                end
                if not best then break end
                seenService[best.npcID] = true
                best.serviceKind = kind
                services[#services + 1] = best
            end
        end
    end
    local quotaNPCs = {}
    for _, row in ipairs(serviceHits) do
        if not seenService[row.npcID] and not quotaNPCs[row.npcID] then
            quotaNPCs[row.npcID] = true
            if qualified[row.npcID] then
                self.serviceQuestDuplicates = self.serviceQuestDuplicates + 1
            else
                self.serviceQuotaExcluded = self.serviceQuotaExcluded + 1
            end
        end
    end
    return unique, self.state, services
end

-- P0543: explicit bounded geographic eligibility query, separate from the
-- compass presentation quota and cache. Reuse the same current-player rules.
-- No-offer observations remain a conservative veto. Native positioned offers
-- are represented by their native coordinates, not duplicated DB alternatives.
-- P0553: optional, caller-owned continuation for one live chart generation.
-- Preserve the 64 NPC / 32 object fresh-check limits per pass; finish at most
-- four passes. No persistent eligibility cache or new driver. P0556 admits
-- a terminal budget-only qualified subset; other partial sources stay refused.
local MAX_GEOGRAPHY_PASSES = 4
function Nearby:QueryQuestGeography(map, px, py, width, height, reach, nativeIDs, batch)
    local out = {status="query-unavailable",rows={},checked=0,limited=false,vetoed=0,withheld=0,failures=0,
        objectChecked=0,objectLimited=false,objectWithheld=0,objectFailures=0,objectRows=0}
    map,px,py,width,height,reach = number(map),number(px),number(py),number(width),number(height),number(reach)
    nativeIDs = ordinary(nativeIDs,"table")
    if not map or not px or not py or not width or not height or not reach or not nativeIDs
        or px<0 or px>1 or py<0 or py>1 or width<=0 or height<=0 or reach<=0 then return out end
    local snapshot = self:GetQuestGeographySnapshot(map)
    out.status = snapshot.status
    out.objectIndexStatus=snapshot.objectIndexStatus
    out.objectIndexedRows=snapshot.objectIndexedRows
    out.objectIndexWithheld=snapshot.objectIndexWithheld
    if snapshot.mapID ~= map then return out end
    -- Only incomplete histories intersecting this query's full coverage (the
    -- existing reach includes smoothing/cache margin) can block it. Global
    -- spawn truncation and unlocated histories cannot be localized safely.
    out.localHistoryIncomplete=0
    for _,row in ipairs(snapshot.rows) do
        if row.npcID and row.historyIncomplete and math.abs((row.x-px)*width)<=reach
            and math.abs((row.y-py)*height)<=reach then
            out.localHistoryIncomplete=out.localHistoryIncomplete+1
        end
    end
    if snapshot.spawnTruncated then out.completenessReason="spawn-index-truncated"
    elseif snapshot.historyUnlocated then out.completenessReason="history-location-unverified"
    elseif out.localHistoryIncomplete>0 then out.completenessReason="local-history-incomplete"
    elseif snapshot.historyTracked then
        snapshot.status="home-zone-index"
        out.completenessReason="local-history-complete"
    elseif snapshot.status=="home-zone-index" then out.completenessReason="legacy-complete-index"
    else out.completenessReason="history-completeness-unverified" end
    if snapshot.spawnTruncated or snapshot.historyUnlocated or out.localHistoryIncomplete>0 then
        snapshot.status="index-partial"
    end
    out.status=snapshot.status
    -- Only our private live chart passes this empty/owned table. Validate the
    -- entire generation before reusing any ordinary eligibility results.
    local day = batch and calendarDayKey()
    if batch then
        if batch.passes then
            local same = batch.day~=nil and batch.day==day and batch.revision==(self.questGeographyRevision or 0)
                and batch.rows==self.rows and batch.objectRows==self.objectRows and batch.state==self.state
                and batch.map==map and batch.px==px and batch.py==py and batch.width==width
                and batch.height==height and batch.reach==reach and snapshot.status=="home-zone-index"
                and batch.passes<MAX_GEOGRAPHY_PASSES
            for id in pairs(batch.nativeIDs) do if nativeIDs[id]~=true then same=false end end
            for id in pairs(nativeIDs) do if batch.nativeIDs[id]~=true then same=false end end
            if not same then
                out.status="query-partial";out.limited=true;out.batchReason="generation-invalidated"
                out.passes,out.totalChecked=batch.passes,batch.totalChecked
                return out
            end
        elseif day and snapshot.status=="home-zone-index" then
            batch.day,batch.revision,batch.rows,batch.objectRows,batch.state=day,self.questGeographyRevision or 0,self.rows,self.objectRows,self.state
            batch.map,batch.px,batch.py,batch.width,batch.height,batch.reach=map,px,py,width,height,reach
            batch.nativeIDs={};for id in pairs(nativeIDs) do batch.nativeIDs[id]=true end
            batch.passes,batch.totalChecked,batch.totalWithheld=0,0,0
            batch.memo,batch.reasons={},{}
        else
            out.batchReason=not day and "calendar-unavailable" or out.completenessReason
            batch=nil
        end
    end
    if batch then batch.passes=batch.passes+1 end
    -- Work nearest first, but retain all indexed alternatives for qualified
    -- NPC/quest pairs (including offscreen alternatives) in the returned model.
    local hits, memo, reasons, pairsByNPC, pairsByObject = {}, {}, {}, {}, {}
    if batch then memo,reasons=batch.memo,batch.reasons end
    for _,row in ipairs(snapshot.rows) do
        local dx,dy = (row.x-px)*width,(row.y-py)*height
        if math.abs(dx)<=reach and math.abs(dy)<=reach then
            hits[#hits+1] = {row=row,distance=dx*dx+dy*dy}
        end
    end
    table.sort(hits,function(a,b)
        -- Retain the preexisting NPC budget and priority. Object additions
        -- cannot starve a previously qualified NPC or erase its whole field.
        if (a.row.objectID~=nil)~=(b.row.objectID~=nil) then return a.row.objectID==nil end
        if a.distance~=b.distance then return a.distance<b.distance end
        local aid,bid=a.row.npcID or a.row.objectID,b.row.npcID or b.row.objectID
        if aid~=bid then return aid<bid end
        if a.row.x~=b.row.x then return a.row.x<b.row.x end
        return a.row.y<b.row.y
    end)
    for _,hit in ipairs(hits) do
        local row=hit.row
        if row.npcID and self.observedNoOfferNPCIDs and self.observedNoOfferNPCIDs[row.npcID] == true then
            out.vetoed=out.vetoed+1
        else
            for _,entry in ipairs(row.questIDs) do
                local id=validQuestID(entry.questID)
                if id and ordinary(nativeIDs[id],"boolean")~=true then
                    if memo[id]==nil then
                        if row.objectID then
                            -- Do not spend the independent object budget until
                            -- the NPC pass is complete. Native and shared IDs
                            -- still use the same memo, as in the one-shot path.
                            if batch and out.limited then
                                out.objectDeferred=true
                            elseif out.objectChecked>=MAX_OBJECT_ELIGIBILITY_CHECKS then out.objectLimited=true
                            else
                                out.objectChecked=out.objectChecked+1
                                local ok,allowed,reason=pcall(independentlyEligible,id)
                                memo[id]=ok and allowed==true
                                reasons[id]=ok and reason or "eligibility-call-failed"
                                if not memo[id] then out.objectWithheld=out.objectWithheld+1 end
                                if not ok then out.objectFailures=out.objectFailures+1 end
                            end
                        elseif out.checked>=64 then out.limited=true
                        else
                            out.checked=out.checked+1
                            local ok,allowed,reason=pcall(independentlyEligible,id)
                            memo[id]=ok and allowed==true
                            reasons[id]=ok and reason or "eligibility-call-failed"
                            if not memo[id] then out.withheld=out.withheld+1 end
                            if not ok then out.failures=out.failures+1 end
                        end
                    end
                    if row.objectID and not out.nearestObjectID then
                        out.nearestObjectID,out.nearestObjectQuestID=row.objectID,id
                        out.nearestObjectReason=reasons[id] or (out.objectDeferred and "npc-continuation-pending" or "object-budget-limited")
                    end
                    if memo[id]==true then
                        local byEntity,key=pairsByNPC,row.npcID
                        if row.objectID then byEntity,key=pairsByObject,row.objectID end
                        local qualified=byEntity[key] or {}
                        qualified[id]=true
                        byEntity[key]=qualified
                    end
                end
            end
        end
    end
    for _,row in ipairs(snapshot.rows) do
        local allowed=row.objectID and pairsByObject[row.objectID] or (row.npcID and pairsByNPC[row.npcID])
        if allowed then
            local ids={}
            for _,entry in ipairs(row.questIDs) do
                if allowed[entry.questID] then ids[#ids+1]=entry.questID end
            end
            if #ids>0 then
                out.rows[#out.rows+1]={mapID=map,npcID=row.npcID,objectID=row.objectID,x=row.x,y=row.y,questIDs=ids}
                if row.objectID then out.objectRows=out.objectRows+1 end
            end
        end
    end
    if out.limited or out.failures>0 then out.status="query-partial" end
    if batch then
        batch.totalChecked=batch.totalChecked+out.checked
        batch.totalWithheld=batch.totalWithheld+out.withheld
        out.totalChecked,out.withheld,out.passes=batch.totalChecked,batch.totalWithheld,batch.passes
        out.pending=out.limited and out.failures==0 and batch.passes<MAX_GEOGRAPHY_PASSES
        out.batchReason=out.failures>0 and "eligibility-failed" or out.pending and "bounded-continuation"
            or (out.limited and "bounded-limit" or "complete")
        -- This is NOT a complete index result. Only a verified, exhausted
        -- generation with positive qualified rows can authorize a subset.
        -- Do not admit pending, invalidated, failed, or unlocalized data.
        out.budgetSubset=out.limited and not out.pending and out.failures==0
            and snapshot.status=="home-zone-index" and batch.passes==MAX_GEOGRAPHY_PASSES
            and batch.totalChecked==64*MAX_GEOGRAPHY_PASSES
    end
    return out
end

function Nearby:GetDebugStatus()
    local health = self.providerHealth or {}
    return {
        providerHealth = health.reason or "not-sampled",
        providerRegistered = health.registered, providerLoaded = health.loaded,
        providerLoading = health.loading, providerEnabled = health.enabled,
        providerLoadable = health.loadable, providerInfoReason = health.infoReason,
        providerVersion = health.version, providerFlavor = health.flavor, providerMode = health.mode,
        providerLibrary = health.library, providerNpc = health.npc, providerQuest = health.quest,
        providerContract = health.contract, providerContractReason = health.contractReason,
        providerContractVersion = health.contractVersion, providerMinContract = health.minContract,
        providerLoadAttempted = self.providerLoadAttempted == true,
        providerLoadResult = self.providerLoadResult, providerLoadReason = self.providerLoadReason,
        providerWarning = self.providerWarning,

        state = self.state, map = self.mapID, area = self.areaID,
        requestedMap = self.requestedMap, mapTrace = self.mapTrace,
        mappingEntries = self.mappingEntries,
        resolutionFailure = self.resolutionFailure,
        lastTrigger = self.lastTrigger,
        complete = self.complete == true, scanned = self.scanned or 0,
        ids = self.idCount or 0, zoneNPCs = self.zoneNPCs or 0,
        questNPCs = self.questNPCs or 0, spawns = #self.rows,
        questIDTruncated = self.questIDTruncated == true,
        geographyExpandedNPCs = self.geographyExpandedNPCs or 0,
        geographyHistoryTruncated = self.geographyHistoryTruncated == true,
        geographyHistoryUnlocated = self.geographyHistoryUnlocated == true,
        eligibilityQualified = self.questEligibilityQualifiedNPCs or 0,
        eligibilityRejected = self.questEligibilityRejectedNPCs or 0,
        eligibilityLimited = self.questEligibilityLimited == true,
        eligibilityCache = self.questEligibilityCacheCount or 0,
        eligibilityChecks = self.questEligibilityChecksThisRefresh or 0,
        eligibilityLastReason = self.questEligibilityLastReason or "none",
        eligibilityLastQuestID = self.questEligibilityLastQuestID,
        eligibilityLastNPCID = self.questEligibilityLastNPCID,
        eligibilityClosestRejectedNPCID = self.questEligibilityClosestRejectedNPCID,
        eligibilityClosestRejectedQuestID = self.questEligibilityClosestRejectedQuestID,
        eligibilityClosestRejectedReason = self.questEligibilityClosestRejectedReason,
        eligibilityFirstQualifiedNPCID = self.questEligibilityFirstQualifiedNPCID,
        eligibilityFirstQualifiedQuestID = self.questEligibilityFirstQualifiedQuestID,
        eligibilityLastInvalidation = self.questEligibilityLastInvalidation,
        observedNoOfferLastNPCID = self.observedNoOfferLastNPCID,
        observedNoOfferLastReason = self.observedNoOfferLastReason,

        nearby = self.nearbyCount or 0, truncated = self.truncated == true,
        radius = self.ambientRadius or LOCAL_RADIUS_YARDS,
        questCategoryFiltered = self.questCategoryFiltered or 0,
        questRadiusExcluded = self.questRadiusExcluded or 0,
        serviceCategoryFiltered = self.serviceCategoryFiltered or 0,
        serviceRadiusExcluded = self.serviceRadiusExcluded or 0,
        serviceQuotaExcluded = self.serviceQuotaExcluded or 0,
        serviceQuestDuplicates = self.serviceQuestDuplicates or 0,
        serviceCrossZoneNPCs = self.serviceCrossZoneNPCs or 0,
        serviceCrossZoneSpawns = self.serviceCrossZoneSpawns or 0,
        serviceEnabled = self.serviceEnabled == true,
        serviceStatus = self.serviceStatus or "not-started",
        serviceCached = #(self.serviceRows or {}),
        serviceNearby = self.serviceNearby or 0,
        serviceNearbyKinds = self.serviceNearbyKinds or 0,
        serviceRoleCount = (function()
            local count = 0
            for _ in pairs(self.serviceRoleMasks or {}) do count = count + 1 end
            return count
        end)(),
        serviceFlightCached = self.serviceCategoryCached and self.serviceCategoryCached.flight or 0,
        serviceInnCached = self.serviceCategoryCached and self.serviceCategoryCached.inn or 0,
        serviceRepairCached = self.serviceCategoryCached and self.serviceCategoryCached.repair or 0,
        serviceTruncated = self.serviceTruncated == true,
        objectIndexStatus = self.objectIndexStatus or "not-started",
        objectIndexedRows = #(self.objectRows or {}),
        objectScanned = self.objectScanned or 0,
        objectIDCount = self.objectIDCount or 0,
        objectIndexWithheld = self.objectWithheld or 0,
        coverage = "provider-canonical-zone-quests-and-service-spawns",
    }
end

function Nearby:OnInitialize()
    self.moduleEnabled = false
    self.rows = {}
    self.state = "not-started"
    self:ResetObjectIndex("not-started")
    self:InvalidateEligibility("initialize")
    self.serviceRows = {}
    self.serviceStatus = "not-started"
    self.serviceEnabled = false
    self.serviceNearby = 0
    self.frame = CreateFrame("Frame")
    self.frame:RegisterEvent("ADDON_LOADED")
    self.frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    self.frame:RegisterEvent("PLAYER_MAP_CHANGED")
    self.frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    self.frame:RegisterEvent("GOSSIP_SHOW")
    self.frame:RegisterEvent("QUEST_GREETING")
    for _, event in ipairs({"QUEST_LOG_UPDATE", "QUEST_ACCEPTED", "QUEST_REMOVED",
        "QUEST_TURNED_IN", "PLAYER_LEVEL_UP", "UPDATE_FACTION",
        "SKILL_LINES_CHANGED", "SPELLS_CHANGED",
        "CALENDAR_UPDATE_EVENT_LIST"}) do
        self.frame:RegisterEvent(event)
    end
    self.frame:SetScript("OnEvent", function(_, event, addonName)
        if event == "ADDON_LOADED" then
            if ordinary(addonName, "string") == "QuestieDB" and self.moduleEnabled
                and not self.providerLoadInProgress then
                self:InvalidateEligibility(event)
                self:StartIndex(event)
                if self.providerWorldEntered then self:WarnProviderUnavailable() end
            end
            return
        end
        if event == "GOSSIP_SHOW" or event == "QUEST_GREETING" then
            self:ObserveNativeAvailableQuests(event)
            return
        end
        self:InvalidateEligibility(event)
        if self.moduleEnabled and (event == "PLAYER_ENTERING_WORLD"
            or event == "PLAYER_MAP_CHANGED" or event == "ZONE_CHANGED_NEW_AREA") then
            self:StartIndex(event)
            if event == "PLAYER_ENTERING_WORLD" then self.providerWorldEntered = true end
            if self.providerWorldEntered then self:WarnProviderUnavailable() end
        end
    end)
end

function Nearby:OnEnable()
    self.moduleEnabled = true
    self:TryProviderLoad()
    self:StartIndex("enable")
end

function Nearby:OnDisable()
    self:InvalidateEligibility("disabled")
    self.moduleEnabled = false
    self:StopIndex()
    self:ResetObjectIndex("disabled")
    self.complete = false
    self.geographyHistoryTracked, self.geographyHistoryTruncated, self.geographyHistoryUnlocated = false, false, false
    self.geographyExpandedNPCs = 0
    self.rows = {}
    self.serviceRows = {}
    self.serviceEnabled = false
    self.serviceNearby = 0
    self.serviceStatus = "disabled"
    self.state = "disabled"
end
