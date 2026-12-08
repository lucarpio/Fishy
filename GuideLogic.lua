local _, ns = ...

local GuideLogic = {}
ns.GuideLogic = GuideLogic

local fishZonesIndex = nil
local zoneByKeyIndex = nil

local function SafeLower(text)
    if type(text) ~= "string" then
        return ""
    end
    return string.lower(text)
end

local function Trim(text)
    if type(text) ~= "string" then
        return ""
    end
    return string.match(text, "^%s*(.-)%s*$") or ""
end

local function HasTag(tags, target)
    if type(tags) ~= "table" then
        return false
    end
    for _, t in ipairs(tags) do
        if t == target then
            return true
        end
    end
    return false
end

local function EnsureIndexes()
    if zoneByKeyIndex and fishZonesIndex then
        return
    end
    zoneByKeyIndex = {}
    fishZonesIndex = {}

    for _, zone in ipairs(ns.FISHING_ZONES or {}) do
        zoneByKeyIndex[zone.key] = zone

        local seenInZone = {}
        local function AddFishLink(fishKey, waterType)
            if not fishKey or not ns.FISH_CATALOG[fishKey] then
                return
            end
            fishZonesIndex[fishKey] = fishZonesIndex[fishKey] or {}
            local entry = seenInZone[fishKey]
            if not entry then
                entry = { zone = zone, isOpen = false, isPool = false }
                seenInZone[fishKey] = entry
                table.insert(fishZonesIndex[fishKey], entry)
            end
            if waterType == "open" then
                entry.isOpen = true
            elseif waterType == "pool" then
                entry.isPool = true
            end
        end

        for _, fKey in ipairs(zone.openWater or {}) do
            AddFishLink(fKey, "open")
        end
        for _, fKey in ipairs(zone.pools or {}) do
            AddFishLink(fKey, "pool")
        end
    end
end

function GuideLogic:GetZoneByKey(zoneKey)
    EnsureIndexes()
    return zoneByKeyIndex[zoneKey]
end

function GuideLogic:GetZonesForFish(fishKey)
    EnsureIndexes()
    return fishZonesIndex[fishKey] or {}
end

function GuideLogic:GetZoneDisplayName(zone)
    if not zone then
        return ""
    end
    local loc = ns.GetLocale()
    if zone.mapID and not zone.subZoneMatch then
        local mapInfo = ns.API.GetMapInfo(zone.mapID)
        if mapInfo and type(mapInfo.name) == "string" and mapInfo.name ~= "" then
            return mapInfo.name
        end
    end
    return zone[loc] or zone.en or zone.key
end

function GuideLogic:GetFishDisplayName(fish)
    if not fish then
        return ""
    end
    if fish.itemID then
        local clientName = ns.API.GetItemInfo(fish.itemID)
        if type(clientName) == "string" and clientName ~= "" then
            return clientName
        end
    end
    local loc = ns.GetLocale()
    return fish[loc] or fish.en or ""
end

function GuideLogic:GetFishIcon(fish)
    if not fish then
        return ns.ICONS.REEL_IN
    end
    if fish.itemID then
        local _, _, _, _, _, _, _, _, _, infoIcon = ns.API.GetItemInfo(fish.itemID)
        local tex = infoIcon or ns.API.GetItemIconByID(fish.itemID)
        if tex then
            return tex
        end
    end
    return fish.icon or ns.ICONS.REEL_IN
end

function GuideLogic:GetPlayerSnapshot()
    local fishRank, fishMax, fishMod = ns.Scanner:GetProfessionSkillInfo("fishing")
    local cookRank, cookMax, cookMod = ns.Scanner:GetProfessionSkillInfo("cooking")
    local bestPole, equippedPole = ns.Scanner:FindBestPole()
    local bestLure = ns.Scanner:FindBestLure()
    local hasLure, lureRemaining = ns.Scanner:HasActiveLure(0)

    local baseSkill = tonumber(fishRank) or 0
    local modifier = tonumber(fishMod) or 0
    -- Fallback when offline mocks or older APIs report modifier=0 despite an equipped pole
    if modifier == 0 and equippedPole and (equippedPole.bonus or 0) > 0 then
        modifier = equippedPole.bonus
    end

    local effectiveSkill = baseSkill + modifier
    local equippedBonus = (equippedPole and equippedPole.bonus) or 0
    local poleUpgradeBonus = 0
    if bestPole and not bestPole.isEquipped and (bestPole.bonus or 0) > equippedBonus then
        poleUpgradeBonus = bestPole.bonus - equippedBonus
    end
    local lureBonus = (bestLure and not hasLure) and (bestLure.bonus or 0) or 0
    local projectedSkill = effectiveSkill + poleUpgradeBonus + lureBonus

    return {
        fishingSkill = fishRank,
        fishingMax = fishMax,
        fishingMod = modifier,
        baseSkill = baseSkill,
        effectiveSkill = effectiveSkill,
        projectedSkill = projectedSkill,
        bestPole = bestPole,
        equippedPole = equippedPole,
        bestLure = bestLure,
        hasLure = hasLure,
        lureRemaining = lureRemaining or 0,
        lureBonus = lureBonus,
        poleUpgradeBonus = poleUpgradeBonus,
        cookingSkill = cookRank,
        cookingMax = cookMax,
        cookingMod = tonumber(cookMod) or 0,
        faction = ns.API.GetPlayerFaction(),
        mapID = ns.API.GetBestMapForUnit("player"),
        zoneName = ns.API.GetRealZoneText(),
        subZoneName = ns.API.GetSubZoneText(),
    }
end

function GuideLogic:IsFishUsefulForCooking(fish, cookingSkill)
    if type(cookingSkill) ~= "number" or not fish or not fish.cookingSkill then
        return false
    end
    local req = fish.cookingSkill.req or 1
    local maxUseful = fish.cookingSkill.maxUseful or 300
    return cookingSkill >= (req - 15) and cookingSkill <= maxUseful
end

function GuideLogic:EvaluateZone(zone, snapshot)
    snapshot = snapshot or self:GetPlayerSnapshot()
    local effective = snapshot.effectiveSkill or 0
    local projected = snapshot.projectedSkill or effective
    local minSkill = zone.minSkill or 1
    local noGetaway = zone.noGetaway or minSkill

    local status
    local statusText
    local color
    local neededBonus = math.max(0, noGetaway - effective)

    if effective >= noGetaway then
        status = "NO_GETAWAY"
        statusText = ns.L("STATUS_NO_GETAWAY")
        color = { 0.25, 0.95, 0.45 }
    elseif projected >= noGetaway then
        status = "LURE_READY"
        statusText = ns.L("STATUS_LURE_REACHES", neededBonus)
        color = { 0.25, 0.85, 1.00 }
    elseif projected >= minSkill then
        status = "SOME_GETAWAYS"
        statusText = ns.L("STATUS_SOME_GETAWAYS", noGetaway)
        color = { 1.00, 0.82, 0.18 }
    else
        status = "TOO_LOW"
        statusText = ns.L("STATUS_SKILL_TOO_LOW", minSkill)
        color = { 1.00, 0.32, 0.32 }
    end

    local cookingMatches = {}
    local seen = {}
    local function CheckList(list)
        for _, fKey in ipairs(list or {}) do
            if not seen[fKey] then
                seen[fKey] = true
                local fish = ns.FISH_CATALOG[fKey]
                if self:IsFishUsefulForCooking(fish, snapshot.cookingSkill) then
                    table.insert(cookingMatches, { key = fKey, fish = fish })
                end
            end
        end
    end
    CheckList(zone.openWater)
    CheckList(zone.pools)

    return {
        status = status,
        statusText = statusText,
        color = color,
        neededBonus = neededBonus,
        cookingMatches = cookingMatches,
        hasCookingSynergy = (#cookingMatches > 0),
    }
end

function GuideLogic:FindCurrentZone(mapID, zoneName, subZoneName)
    local lowerZone = SafeLower(Trim(zoneName))
    local lowerSub = SafeLower(Trim(subZoneName))

    -- Pass 1: subzone overrides (e.g. Jaguero Isle inside Stranglethorn Vale)
    if lowerSub ~= "" then
        for _, zone in ipairs(ns.FISHING_ZONES or {}) do
            if zone.subZoneMatch then
                for _, subPat in ipairs(zone.subZoneMatch) do
                    if string.find(lowerSub, SafeLower(subPat), 1, true) then
                        if not mapID or not zone.mapID or zone.mapID == mapID then
                            return zone
                        end
                    end
                end
            end
        end
    end

    -- Pass 2: exact uiMapID or altMapIDs
    if mapID then
        for _, zone in ipairs(ns.FISHING_ZONES or {}) do
            if not zone.subZoneMatch then
                if zone.mapID == mapID then
                    return zone
                end
                for _, altID in ipairs(zone.altMapIDs or {}) do
                    if altID == mapID then
                        return zone
                    end
                end
            end
        end
    end

    -- Pass 3: zone name / alias / live C_Map name match (covers WoW Forever custom maps)
    if lowerZone ~= "" then
        for _, zone in ipairs(ns.FISHING_ZONES or {}) do
            if not zone.subZoneMatch then
                if SafeLower(zone.en) == lowerZone or SafeLower(zone.es) == lowerZone then
                    return zone
                end
                for _, alias in ipairs(zone.aliases or {}) do
                    if SafeLower(alias) == lowerZone then
                        return zone
                    end
                end
                if zone.mapID then
                    local info = ns.API.GetMapInfo(zone.mapID)
                    if info and SafeLower(info.name) == lowerZone then
                        return zone
                    end
                end
            end
        end
        for _, zone in ipairs(ns.FISHING_ZONES or {}) do
            if not zone.subZoneMatch then
                for _, alias in ipairs(zone.aliases or {}) do
                    local la = SafeLower(alias)
                    if la ~= "" and (string.find(lowerZone, la, 1, true) or string.find(la, lowerZone, 1, true)) then
                        return zone
                    end
                end
            end
        end
    end

    return nil
end

local function IsOppositeFaction(zoneFaction, playerFaction)
    if not zoneFaction or zoneFaction == "Neutral" or zoneFaction == "Contested" then
        return false
    end
    if not playerFaction or playerFaction == "Neutral" then
        return false
    end
    return zoneFaction ~= playerFaction
end

local function ZoneMatchesText(zone, queryLower)
    if queryLower == "" then
        return true
    end
    if string.find(SafeLower(zone.en), queryLower, 1, true) or string.find(SafeLower(zone.es), queryLower, 1, true) then
        return true
    end
    if string.find(SafeLower(GuideLogic:GetZoneDisplayName(zone)), queryLower, 1, true) then
        return true
    end
    for _, alias in ipairs(zone.aliases or {}) do
        if string.find(SafeLower(alias), queryLower, 1, true) then
            return true
        end
    end
    for _, spot in ipairs(zone.spots or {}) do
        if string.find(SafeLower(spot.en), queryLower, 1, true) or string.find(SafeLower(spot.es), queryLower, 1, true) then
            return true
        end
    end
    local function CheckFishList(list)
        for _, fKey in ipairs(list or {}) do
            local fish = ns.FISH_CATALOG[fKey]
            if fish then
                if string.find(SafeLower(fish.en), queryLower, 1, true) or
                   string.find(SafeLower(fish.es), queryLower, 1, true) or
                   string.find(SafeLower(GuideLogic:GetFishDisplayName(fish)), queryLower, 1, true) then
                    return true
                end
            end
        end
        return false
    end
    return CheckFishList(zone.openWater) or CheckFishList(zone.pools)
end

function GuideLogic:GetRecommendedZones(snapshot, searchQuery, limit)
    snapshot = snapshot or self:GetPlayerSnapshot()
    local qLower = SafeLower(Trim(searchQuery))
    local currentZone = self:FindCurrentZone(snapshot.mapID, snapshot.zoneName, snapshot.subZoneName)
    local results = {}

    for _, zone in ipairs(ns.FISHING_ZONES or {}) do
        if not IsOppositeFaction(zone.faction, snapshot.faction) and ZoneMatchesText(zone, qLower) then
            local eval = self:EvaluateZone(zone, snapshot)
            if eval.status ~= "TOO_LOW" then
                local score = 0
                if eval.status == "NO_GETAWAY" then
                    score = 100
                elseif eval.status == "LURE_READY" then
                    score = 92
                else
                    score = 50
                end

                -- Prefer zones matching the player's current progression bracket instead of obsolete starter ponds
                if eval.status == "NO_GETAWAY" or eval.status == "LURE_READY" then
                    score = score + math.min(40, math.floor((zone.noGetaway or 0) / 8))
                    if snapshot.baseSkill >= 100 and (zone.noGetaway or 0) <= 25 then
                        score = score - 45
                    elseif snapshot.baseSkill >= 175 and (zone.noGetaway or 0) <= 75 then
                        score = score - 35
                    elseif snapshot.baseSkill >= 250 and (zone.noGetaway or 0) <= 150 then
                        score = score - 25
                    end
                elseif (zone.noGetaway or 0) > snapshot.projectedSkill + 125 then
                    score = score - 15
                end

                if zone.faction == snapshot.faction then
                    score = score + 20
                elseif zone.faction == "Neutral" then
                    score = score + 5
                end

                if eval.hasCookingSynergy then
                    score = score + 30 + math.min(15, (#eval.cookingMatches - 1) * 5)
                end

                if zone.continent == "dungeon" then
                    score = score - 25
                end

                if currentZone and currentZone.key == zone.key then
                    score = score + 15
                end

                table.insert(results, { zone = zone, eval = eval, score = score })
            end
        end
    end

    table.sort(results, function(a, b)
        if a.score ~= b.score then
            return a.score > b.score
        end
        if (a.zone.noGetaway or 0) ~= (b.zone.noGetaway or 0) then
            return (a.zone.noGetaway or 0) > (b.zone.noGetaway or 0)
        end
        return (a.zone.en or "") < (b.zone.en or "")
    end)

    if limit and #results > limit then
        local trimmed = {}
        for i = 1, limit do
            trimmed[i] = results[i]
        end
        return trimmed
    end
    return results
end

function GuideLogic:QueryZones(filters, snapshot)
    filters = filters or {}
    snapshot = snapshot or self:GetPlayerSnapshot()
    local continent = filters.continent or "all"
    local factionOnly = filters.factionOnly and true or false
    local qLower = SafeLower(Trim(filters.search))
    local results = {}

    for _, zone in ipairs(ns.FISHING_ZONES or {}) do
        local matchContinent =
            (continent == "all") or
            (continent == "forever" and zone.forever == true) or
            (zone.continent == continent)
        local matchFaction = (not factionOnly) or (not IsOppositeFaction(zone.faction, snapshot.faction))
        if matchContinent and matchFaction and ZoneMatchesText(zone, qLower) then
            table.insert(results, {
                zone = zone,
                eval = self:EvaluateZone(zone, snapshot),
            })
        end
    end

    return results
end

function GuideLogic:QueryFish(filters, snapshot)
    EnsureIndexes()
    filters = filters or {}
    snapshot = snapshot or self:GetPlayerSnapshot()
    local category = filters.category or "all"
    local qLower = SafeLower(Trim(filters.search))
    local results = {}

    for fKey, fish in pairs(ns.FISH_CATALOG or {}) do
        local matchCat = (category == "all") or HasTag(fish.tags, category)
        if matchCat then
            local displayName = self:GetFishDisplayName(fish)
            local zones = self:GetZonesForFish(fKey)
            local matchText = (qLower == "") or
                string.find(SafeLower(fish.en), qLower, 1, true) or
                string.find(SafeLower(fish.es), qLower, 1, true) or
                string.find(SafeLower(displayName), qLower, 1, true) or
                (fish.cookingSkill and (
                    string.find(SafeLower(fish.cookingSkill.recipeEn), qLower, 1, true) or
                    string.find(SafeLower(fish.cookingSkill.recipeEs), qLower, 1, true)
                ))

            if not matchText and qLower ~= "" then
                for _, link in ipairs(zones) do
                    if string.find(SafeLower(link.zone.en), qLower, 1, true) or
                       string.find(SafeLower(link.zone.es), qLower, 1, true) or
                       string.find(SafeLower(self:GetZoneDisplayName(link.zone)), qLower, 1, true) then
                        matchText = true
                        break
                    end
                end
            end

            if matchText then
                table.insert(results, {
                    key = fKey,
                    fish = fish,
                    displayName = displayName,
                    usefulForCooking = self:IsFishUsefulForCooking(fish, snapshot.cookingSkill),
                    zones = zones,
                })
            end
        end
    end

    table.sort(results, function(a, b)
        if a.usefulForCooking ~= b.usefulForCooking then
            return a.usefulForCooking
        end
        return SafeLower(a.displayName) < SafeLower(b.displayName)
    end)

    return results
end

function GuideLogic:GetTopFishForZone(zone, snapshot, maxCount)
    if not zone then
        return {}
    end
    snapshot = snapshot or self:GetPlayerSnapshot()
    maxCount = maxCount or 5

    local candidates = {}
    local seen = {}
    local function Collect(list, isPool)
        for idx, fKey in ipairs(list or {}) do
            if not seen[fKey] then
                seen[fKey] = true
                local fish = ns.FISH_CATALOG[fKey]
                if fish then
                    local useful = self:IsFishUsefulForCooking(fish, snapshot.cookingSkill)
                    local score = (useful and 100 or 0) + (HasTag(fish.tags, "quest") and 50 or 0) + (HasTag(fish.tags, "alchemy") and 35 or 0) + (HasTag(fish.tags, "forever") and 25 or 0) + (isPool and 10 or 20) - idx
                    table.insert(candidates, {
                        key = fKey,
                        fish = fish,
                        isPool = isPool,
                        usefulForCooking = useful,
                        score = score,
                    })
                end
            end
        end
    end
    Collect(zone.openWater, false)
    Collect(zone.pools, true)

    table.sort(candidates, function(a, b)
        if a.score ~= b.score then
            return a.score > b.score
        end
        return (a.fish.en or "") < (b.fish.en or "")
    end)

    local out = {}
    for i = 1, math.min(maxCount, #candidates) do
        out[i] = candidates[i]
    end
    return out
end

function GuideLogic:SetWaypoint(mapID, x, y, title, zoneName)
    local label = title or zoneName or "Fishy"
    local coordX = tonumber(x)
    local coordY = tonumber(y)

    if mapID and coordX and coordY and _G.TomTom and _G.TomTom.AddWaypoint then
        _G.TomTom:AddWaypoint(mapID, coordX / 100, coordY / 100, {
            title = label,
            persistent = false,
            minimap = true,
            world = true,
        })
        ns.Print(ns.L("GUIDE_WAYPOINT_SET", label, coordX, coordY))
        return "tomtom"
    end

    if mapID and coordX and coordY and _G.C_Map and _G.C_Map.SetUserWaypoint and _G.UiMapPoint and _G.UiMapPoint.CreateFromCoordinates then
        local canSet = true
        if _G.C_Map.CanSetUserWaypointOnMap then
            canSet = _G.C_Map.CanSetUserWaypointOnMap(mapID)
        end
        if canSet then
            local point = _G.UiMapPoint.CreateFromCoordinates(mapID, coordX / 100, coordY / 100)
            _G.C_Map.SetUserWaypoint(point)
            if _G.C_SuperTrack and _G.C_SuperTrack.SetSuperTrackedUserWaypoint then
                _G.C_SuperTrack.SetSuperTrackedUserWaypoint(true)
            end
            ns.Print(ns.L("GUIDE_WAYPOINT_SET", label, coordX, coordY))
            return "blizzard"
        end
    end

    if coordX and coordY then
        ns.Print(ns.L("GUIDE_WAYPOINT_CHAT", zoneName or label, label, coordX, coordY))
    end
    return "chat"
end
