local _, ns = ...

local Scanner = {}
ns.Scanner = Scanner

local INVSLOT_MAINHAND = _G.INVSLOT_MAINHAND or 16
local NUM_BAG_SLOTS = _G.NUM_BAG_SLOTS or 4

local function SafeLower(text)
    if type(text) ~= "string" then
        return ""
    end
    return string.lower(text)
end

local function IsRedColor(color)
    if type(color) ~= "table" then
        return false
    end
    local r = color.r or color[1] or 0
    local g = color.g or color[2] or 0
    local b = color.b or color[3] or 0
    return r > 0.9 and g < 0.25 and b < 0.25
end

local function ExtractBonusFromLine(lowerText)
    local bonus =
        string.match(lowerText, "increased fishing %+(%d+)") or
        string.match(lowerText, "fishing %+(%d+)") or
        string.match(lowerText, "%+(%d+) fishing") or
        string.match(lowerText, "fishing skill by (%d+)") or
        string.match(lowerText, "habilidad de pesca en (%d+)") or
        string.match(lowerText, "pesca aumentada en (%d+)") or
        string.match(lowerText, "pesca %+(%d+)") or
        string.match(lowerText, "%+(%d+) pesca")
    if bonus then
        return tonumber(bonus)
    end
    return nil
end

local function ExtractReqSkillFromLine(lowerText)
    local req =
        string.match(lowerText, "requires fishing %((%d+)%)") or
        string.match(lowerText, "requires fishing (%d+)") or
        string.match(lowerText, "requiere pesca %((%d+)%)") or
        string.match(lowerText, "requiere pesca (%d+)")
    if req then
        return tonumber(req)
    end
    return nil
end

local function ExtractDurationSeconds(lowerText)
    local mins =
        string.match(lowerText, "for (%d+) min") or
        string.match(lowerText, "durante (%d+) min")
    if mins then
        return tonumber(mins) * 60
    end
    local hours =
        string.match(lowerText, "for (%d+) hour") or
        string.match(lowerText, "durante (%d+) hora")
    if hours then
        return tonumber(hours) * 3600
    end
    return nil
end

function Scanner:GetProfessionSkillInfo(kind)
    local isFishing = (kind == "fishing")
    local targetSkillLine = isFishing and 356 or 185
    local targetSlot = isFishing and 4 or 5
    local localizedName = SafeLower(isFishing and ns.API.GetFishingSpellName() or ns.API.GetCookingSpellName())
    local enName = isFishing and "fishing" or "cooking"
    local esName = isFishing and "pesca" or "cocina"

    local function MatchesName(lowerName)
        return lowerName ~= "" and (lowerName == localizedName or lowerName == enName or lowerName == esName)
    end

    -- Modern GetProfessions API
    if _G.GetProfessions and _G.GetProfessionInfo then
        local p1, p2, p3, p4, p5 = _G.GetProfessions()
        local slots = { p1, p2, p3, p4, p5 }
        for slotPos = 1, 5 do
            local idx = slots[slotPos]
            if idx then
                local name, _, rank, maxRank, _, _, skillLine, modifier = _G.GetProfessionInfo(idx)
                local lowerName = SafeLower(name)
                if skillLine == targetSkillLine or MatchesName(lowerName) or (slotPos == targetSlot and name == nil and skillLine == nil) then
                    if type(rank) == "number" then
                        return rank, maxRank, tonumber(modifier) or 0
                    end
                end
            end
        end
    end

    -- Classic GetSkillLineInfo API
    if _G.GetNumSkillLines and _G.GetSkillLineInfo then
        local numLines = _G.GetNumSkillLines() or 0
        for i = 1, numLines do
            local skillName, isHeader, _, skillRank, _, skillModifier, skillMaxRank = _G.GetSkillLineInfo(i)
            if not isHeader and skillName and MatchesName(SafeLower(skillName)) then
                return tonumber(skillRank), tonumber(skillMaxRank), tonumber(skillModifier) or 0
            end
        end
    end

    return nil, nil, nil
end

function Scanner:GetPlayerFishingSkill()
    return (self:GetProfessionSkillInfo("fishing"))
end

function Scanner:GetPlayerCookingSkill()
    return self:GetProfessionSkillInfo("cooking")
end

function Scanner:ParseTooltipLines(tooltipData)
    local result = {
        bonus = nil,
        reqSkill = nil,
        duration = nil,
        isRedRequirement = false,
        isLureText = false,
    }
    if type(tooltipData) ~= "table" or type(tooltipData.lines) ~= "table" then
        return result
    end

    for _, line in ipairs(tooltipData.lines) do
        local text = line and line.leftText
        if type(text) == "string" and text ~= "" then
            local lowerText = SafeLower(text)

            local req = ExtractReqSkillFromLine(lowerText)
            if req then
                result.reqSkill = math.max(result.reqSkill or 0, req)
                if IsRedColor(line.leftColor) then
                    result.isRedRequirement = true
                end
            elseif IsRedColor(line.leftColor) and (string.find(lowerText, "fishing", 1, true) or string.find(lowerText, "pesca", 1, true)) then
                result.isRedRequirement = true
            end

            local bonus = ExtractBonusFromLine(lowerText)
            if bonus then
                result.bonus = math.max(result.bonus or 0, bonus)
                local isUse = string.find(lowerText, "use:", 1, true) or string.find(lowerText, "uso:", 1, true)
                local mentionsPoleOrLure =
                    string.find(lowerText, "pole", 1, true) or
                    string.find(lowerText, "caña", 1, true) or
                    string.find(lowerText, "cana", 1, true) or
                    string.find(lowerText, "lure", 1, true) or
                    string.find(lowerText, "cebo", 1, true) or
                    string.find(lowerText, "anzuelo", 1, true) or
                    string.find(lowerText, "min", 1, true) or
                    string.find(lowerText, "hour", 1, true) or
                    string.find(lowerText, "hora", 1, true)
                if isUse and mentionsPoleOrLure then
                    result.isLureText = true
                end
            end

            local dur = ExtractDurationSeconds(lowerText)
            if dur then
                result.duration = dur
            end
        end
    end

    return result
end

local function GetTooltipForLocation(bag, slot, invSlot)
    if not (_G.C_TooltipInfo) then
        return nil
    end
    if invSlot and _G.C_TooltipInfo.GetInventoryItem then
        return _G.C_TooltipInfo.GetInventoryItem("player", invSlot)
    end
    if bag ~= nil and slot ~= nil and _G.C_TooltipInfo.GetBagItem then
        return _G.C_TooltipInfo.GetBagItem(bag, slot)
    end
    return nil
end

function Scanner:IsFishingPoleItem(itemID)
    if not itemID then
        return false
    end
    if ns.KNOWN_POLES[itemID] then
        return true
    end
    local _, _, _, _, _, classID, subClassID = ns.API.GetItemInfoInstant(itemID)
    local weaponClass = (_G.Enum and _G.Enum.ItemClass and _G.Enum.ItemClass.Weapon) or 2
    local poleSubclass = (_G.Enum and _G.Enum.ItemWeaponSubclass and _G.Enum.ItemWeaponSubclass.Fishingpole) or 20
    return classID == weaponClass and subClassID == poleSubclass
end

function Scanner:EvaluatePole(itemID, bag, slot, invSlot, playerSkill)
    if not self:IsFishingPoleItem(itemID) then
        return nil
    end

    local known = ns.KNOWN_POLES[itemID]
    local tooltipData = GetTooltipForLocation(bag, slot, invSlot)
    local parsed = self:ParseTooltipLines(tooltipData)

    local bonus = parsed.bonus
    if bonus == nil and known then
        bonus = known.bonus
    end
    bonus = bonus or 0

    local reqSkill = parsed.reqSkill
    if reqSkill == nil and known then
        reqSkill = known.reqSkill
    end
    reqSkill = reqSkill or 0

    local usable = not parsed.isRedRequirement
    if playerSkill ~= nil and reqSkill > playerSkill then
        usable = false
    end

    local _, link, quality, iLevel, _, _, _, _, _, iconFromInfo = ns.API.GetItemInfo(itemID)
    if not link and invSlot and _G.GetInventoryItemLink then
        link = _G.GetInventoryItemLink("player", invSlot)
    elseif not link and bag ~= nil and slot ~= nil then
        link = ns.API.GetContainerItemLink(bag, slot)
    end

    local icon = iconFromInfo or ns.API.GetItemIconByID(itemID) or ns.API.GetFishingSpellIcon()

    return {
        itemID = itemID,
        bonus = bonus,
        reqSkill = reqSkill,
        usable = usable,
        quality = quality or 1,
        iLevel = iLevel or 0,
        bag = bag,
        slot = slot,
        isEquipped = (invSlot == INVSLOT_MAINHAND),
        icon = icon,
        link = link,
    }
end

local function IsBetterPole(candidate, current)
    if not current then
        return true
    end
    if candidate.bonus ~= current.bonus then
        return candidate.bonus > current.bonus
    end
    if candidate.isEquipped ~= current.isEquipped then
        return candidate.isEquipped
    end
    if candidate.quality ~= current.quality then
        return candidate.quality > current.quality
    end
    if candidate.iLevel ~= current.iLevel then
        return candidate.iLevel > current.iLevel
    end
    return candidate.itemID > current.itemID
end

function Scanner:FindBestPole()
    local playerSkill = self:GetPlayerFishingSkill()
    local bestPole = nil
    local equippedPole = nil

    if _G.GetInventoryItemID then
        local mhID = _G.GetInventoryItemID("player", INVSLOT_MAINHAND)
        if mhID then
            equippedPole = self:EvaluatePole(mhID, nil, nil, INVSLOT_MAINHAND, playerSkill)
            if equippedPole and equippedPole.usable then
                bestPole = equippedPole
            end
        end
    end

    for bag = 0, NUM_BAG_SLOTS do
        local numSlots = ns.API.GetContainerNumSlots(bag)
        for slot = 1, numSlots do
            local itemID = ns.API.GetContainerItemID(bag, slot)
            if itemID then
                local candidate = self:EvaluatePole(itemID, bag, slot, nil, playerSkill)
                if candidate and candidate.usable and IsBetterPole(candidate, bestPole) then
                    bestPole = candidate
                end
            end
        end
    end

    return bestPole, equippedPole
end

local function IsBetterLure(candidate, current)
    if not current then
        return true
    end
    if candidate.bonus ~= current.bonus then
        return candidate.bonus > current.bonus
    end
    if candidate.duration ~= current.duration then
        return candidate.duration > current.duration
    end
    if candidate.stackCount ~= current.stackCount then
        return candidate.stackCount < current.stackCount
    end
    return candidate.itemID > current.itemID
end

function Scanner:FindBestLure()
    local playerSkill = self:GetPlayerFishingSkill()
    local bestLure = nil

    for bag = 0, NUM_BAG_SLOTS do
        local numSlots = ns.API.GetContainerNumSlots(bag)
        for slot = 1, numSlots do
            local itemID = ns.API.GetContainerItemID(bag, slot)
            if itemID then
                local known = ns.KNOWN_LURES[itemID]
                local parsed = nil

                if not known then
                    local tooltipData = GetTooltipForLocation(bag, slot, nil)
                    parsed = self:ParseTooltipLines(tooltipData)
                elseif _G.C_TooltipInfo then
                    local tooltipData = GetTooltipForLocation(bag, slot, nil)
                    parsed = self:ParseTooltipLines(tooltipData)
                end

                if known or (parsed and parsed.isLureText and parsed.bonus) then
                    local bonus = (parsed and parsed.bonus) or (known and known.bonus) or 0
                    local reqSkill = (parsed and parsed.reqSkill) or (known and known.reqSkill) or 0
                    local duration = (parsed and parsed.duration) or (known and known.duration) or 600
                    local usable = not (parsed and parsed.isRedRequirement)
                    if playerSkill ~= nil and reqSkill > playerSkill then
                        usable = false
                    end

                    local start, cdDuration, enable = ns.API.GetContainerItemCooldown(bag, slot)
                    local onCooldown = (enable == 1 or enable == true or enable == nil) and start and start > 0 and cdDuration and cdDuration > 1.5

                    if usable and not onCooldown and bonus > 0 then
                        local info = ns.API.GetContainerItemInfo(bag, slot)
                        local stackCount = (info and info.stackCount) or 1
                        local link = (info and info.hyperlink) or ns.API.GetContainerItemLink(bag, slot)
                        local icon = (info and info.iconFileID) or ns.API.GetItemIconByID(itemID) or ns.API.GetFishingSpellIcon()
                        local candidate = {
                            itemID = itemID,
                            bonus = bonus,
                            reqSkill = reqSkill,
                            duration = duration,
                            bag = bag,
                            slot = slot,
                            stackCount = stackCount,
                            icon = icon,
                            link = link,
                        }
                        if IsBetterLure(candidate, bestLure) then
                            bestLure = candidate
                        end
                    end
                end
            end
        end
    end

    return bestLure
end

function Scanner:HasActiveLure(thresholdSeconds)
    local threshold = tonumber(thresholdSeconds) or 0
    if not _G.GetWeaponEnchantInfo then
        return false, 0
    end
    local hasMainHandEnchant, mainHandExpiration = _G.GetWeaponEnchantInfo()
    if hasMainHandEnchant and type(mainHandExpiration) == "number" and mainHandExpiration > 0 then
        local remaining = mainHandExpiration / 1000
        return (remaining > threshold), remaining
    end
    return false, 0
end
