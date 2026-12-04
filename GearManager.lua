local _, ns = ...

local GearManager = {
    autoSaveTimer = nil,
}
ns.GearManager = GearManager

local INVSLOT_MAINHAND = _G.INVSLOT_MAINHAND or 16
local INVSLOT_OFFHAND = _G.INVSLOT_OFFHAND or 17
local NUM_BAG_SLOTS = _G.NUM_BAG_SLOTS or 4

function GearManager:GetCharacterKey()
    local name = _G.UnitName and _G.UnitName("player") or nil
    local realm = _G.GetRealmName and _G.GetRealmName() or nil
    if name and name ~= "" and realm and realm ~= "" then
        return name .. "-" .. realm
    end
    return (name and name ~= "") and name or "default"
end

function GearManager:GetSavedWeapons()
    if not ns.db then
        return nil
    end
    local key = self:GetCharacterKey()
    if type(ns.db.savedWeaponsByChar) == "table" and ns.db.savedWeaponsByChar[key] then
        return ns.db.savedWeaponsByChar[key]
    end
    return ns.db.savedWeapons
end

function GearManager:SetSavedWeapons(data)
    if not ns.db then
        return
    end
    if type(ns.db.savedWeaponsByChar) ~= "table" then
        ns.db.savedWeaponsByChar = {}
    end
    ns.db.savedWeaponsByChar[self:GetCharacterKey()] = data
    ns.db.savedWeapons = nil
end

function GearManager:FormatWeaponsSummary(saved)
    if not saved or (not saved.mainHandID and not saved.mainHandLink and not saved.offHandID and not saved.offHandLink) then
        return ns.L("STATUS_NONE")
    end
    local parts = {}
    if saved.mainHandLink or saved.mainHandID then
        table.insert(parts, saved.mainHandLink or ("item:" .. tostring(saved.mainHandID)))
    end
    if saved.offHandLink or saved.offHandID then
        table.insert(parts, saved.offHandLink or ("item:" .. tostring(saved.offHandID)))
    end
    return table.concat(parts, " + ")
end

function GearManager:IsFishingPoleEquipped()
    if not _G.GetInventoryItemID then
        return false
    end
    local mhID = _G.GetInventoryItemID("player", INVSLOT_MAINHAND)
    if not mhID then
        return false
    end
    return ns.Scanner:IsFishingPoleItem(mhID)
end

function GearManager:CancelAutoSave()
    if self.autoSaveTimer and self.autoSaveTimer.Cancel then
        self.autoSaveTimer:Cancel()
    end
    self.autoSaveTimer = nil
end

local function GetEquippedItemGUID(invSlot)
    if _G.ItemLocation and _G.ItemLocation.CreateFromEquipmentSlot and _G.C_Item and _G.C_Item.GetItemGUID then
        local ok, guid = pcall(function()
            local loc = _G.ItemLocation:CreateFromEquipmentSlot(invSlot)
            if loc and (not loc.IsValid or loc:IsValid()) then
                return _G.C_Item.GetItemGUID(loc)
            end
            return nil
        end)
        if ok then
            return guid
        end
    end
    return nil
end

local function GetBagItemGUID(bag, slot)
    if _G.ItemLocation and _G.ItemLocation.CreateFromBagAndSlot and _G.C_Item and _G.C_Item.GetItemGUID then
        local ok, guid = pcall(function()
            local loc = _G.ItemLocation:CreateFromBagAndSlot(bag, slot)
            if loc and (not loc.IsValid or loc:IsValid()) then
                return _G.C_Item.GetItemGUID(loc)
            end
            return nil
        end)
        if ok then
            return guid
        end
    end
    return nil
end

function GearManager:SaveCombatWeapons(verbose)
    if not ns.db or not _G.GetInventoryItemID then
        return false
    end
    if self:IsFishingPoleEquipped() then
        return false
    end

    local mhID = _G.GetInventoryItemID("player", INVSLOT_MAINHAND)
    local ohID = _G.GetInventoryItemID("player", INVSLOT_OFFHAND)
    if not mhID and not ohID then
        return false
    end

    local mhLink = _G.GetInventoryItemLink and _G.GetInventoryItemLink("player", INVSLOT_MAINHAND) or nil
    local ohLink = _G.GetInventoryItemLink and _G.GetInventoryItemLink("player", INVSLOT_OFFHAND) or nil

    local saved = {
        mainHandID = mhID,
        mainHandLink = mhLink,
        mainHandGUID = mhID and GetEquippedItemGUID(INVSLOT_MAINHAND) or nil,
        offHandID = ohID,
        offHandLink = ohLink,
        offHandGUID = ohID and GetEquippedItemGUID(INVSLOT_OFFHAND) or nil,
    }
    self:SetSavedWeapons(saved)
    self:CancelAutoSave()

    if verbose then
        ns.Print(ns.L("MSG_WEAPONS_SAVED", self:FormatWeaponsSummary(saved)))
    end
    return true
end

function GearManager:ScheduleAutoSave()
    self:CancelAutoSave()
    if self:IsFishingPoleEquipped() then
        return
    end
    if _G.C_Timer and _G.C_Timer.NewTimer then
        self.autoSaveTimer = _G.C_Timer.NewTimer(0.2, function()
            GearManager.autoSaveTimer = nil
            if not GearManager:IsFishingPoleEquipped() then
                GearManager:SaveCombatWeapons(false)
            end
        end)
    else
        self:SaveCombatWeapons(false)
    end
end

local function IsSlotAvailable(bag, slot, excludeSlots)
    if excludeSlots and excludeSlots[bag .. ":" .. slot] then
        return false
    end
    local info = ns.API.GetContainerItemInfo(bag, slot)
    if info and info.isLocked then
        return false
    end
    return true
end

function GearManager:FindItemInBags(itemLink, itemID, itemGUID, excludeSlots)
    if not itemLink and not itemID and not itemGUID then
        return nil, nil
    end

    -- First pass: exact item GUID match (distinguishes identical dual-wield weapons)
    if itemGUID then
        for bag = 0, NUM_BAG_SLOTS do
            local numSlots = ns.API.GetContainerNumSlots(bag)
            for slot = 1, numSlots do
                if IsSlotAvailable(bag, slot, excludeSlots) then
                    local bagGUID = GetBagItemGUID(bag, slot)
                    if bagGUID and bagGUID == itemGUID then
                        return bag, slot
                    end
                end
            end
        end
    end

    -- Second pass: exact hyperlink match (preserves enchants / random suffixes)
    if itemLink then
        for bag = 0, NUM_BAG_SLOTS do
            local numSlots = ns.API.GetContainerNumSlots(bag)
            for slot = 1, numSlots do
                if IsSlotAvailable(bag, slot, excludeSlots) then
                    local bagLink = ns.API.GetContainerItemLink(bag, slot)
                    if bagLink and bagLink == itemLink then
                        return bag, slot
                    end
                end
            end
        end
    end

    -- Third pass: fallback by itemID
    if itemID then
        for bag = 0, NUM_BAG_SLOTS do
            local numSlots = ns.API.GetContainerNumSlots(bag)
            for slot = 1, numSlots do
                if IsSlotAvailable(bag, slot, excludeSlots) then
                    local bagID = ns.API.GetContainerItemID(bag, slot)
                    if bagID and bagID == itemID then
                        return bag, slot
                    end
                end
            end
        end
    end

    return nil, nil
end

function GearManager:EquipBagItemToSlot(bag, slot, invSlot)
    if bag == nil or slot == nil or invSlot == nil then
        return false
    end
    if not (_G.EquipCursorItem) then
        local itemID = ns.API.GetContainerItemID(bag, slot)
        if itemID then
            ns.API.EquipItemByName(itemID, invSlot)
            return true
        end
        return false
    end

    local ok = pcall(function()
        if _G.ClearCursor then
            _G.ClearCursor()
        end
        ns.API.PickupContainerItem(bag, slot)
        _G.EquipCursorItem(invSlot)
        if _G.CursorHasItem and _G.CursorHasItem() and _G.ClearCursor then
            _G.ClearCursor()
        end
    end)

    return ok
end

function GearManager:RestoreCombatWeapons(silent)
    local saved = self:GetSavedWeapons()
    if not saved then
        if not silent then
            ns.Print(ns.L("MSG_NO_SAVED_WEAPONS"))
        end
        return false
    end

    self:CancelAutoSave()
    local restoredAny = false
    local usedSlots = {}

    if saved.mainHandID or saved.mainHandLink or saved.mainHandGUID then
        local currentMH = _G.GetInventoryItemID and _G.GetInventoryItemID("player", INVSLOT_MAINHAND)
        local currentMHGUID = GetEquippedItemGUID(INVSLOT_MAINHAND)
        local needMH = (currentMH ~= saved.mainHandID) or (saved.mainHandGUID and currentMHGUID and currentMHGUID ~= saved.mainHandGUID)
        if needMH then
            local bag, slot = self:FindItemInBags(saved.mainHandLink, saved.mainHandID, saved.mainHandGUID, usedSlots)
            if bag ~= nil and slot ~= nil then
                if self:EquipBagItemToSlot(bag, slot, INVSLOT_MAINHAND) then
                    usedSlots[bag .. ":" .. slot] = true
                    restoredAny = true
                end
            end
        end
    end

    if saved.offHandID or saved.offHandLink or saved.offHandGUID then
        local currentOH = _G.GetInventoryItemID and _G.GetInventoryItemID("player", INVSLOT_OFFHAND)
        local currentOHGUID = GetEquippedItemGUID(INVSLOT_OFFHAND)
        local needOH = (currentOH ~= saved.offHandID) or (saved.offHandGUID and currentOHGUID and currentOHGUID ~= saved.offHandGUID)
        if needOH then
            local bag, slot = self:FindItemInBags(saved.offHandLink, saved.offHandID, saved.offHandGUID, usedSlots)
            if bag ~= nil and slot ~= nil then
                if self:EquipBagItemToSlot(bag, slot, INVSLOT_OFFHAND) then
                    usedSlots[bag .. ":" .. slot] = true
                    restoredAny = true
                end
            end
        end

        -- Retry off-hand shortly after in case replacing a 2H fishing pole blocked slot 17 on frame 0
        if _G.C_Timer and _G.C_Timer.After then
            local retrySaved = saved
            _G.C_Timer.After(0.2, function()
                if GearManager:IsFishingPoleEquipped() then
                    return
                end
                if GearManager:GetSavedWeapons() ~= retrySaved then
                    return
                end
                local retryOH = _G.GetInventoryItemID and _G.GetInventoryItemID("player", INVSLOT_OFFHAND)
                local retryOHGUID = GetEquippedItemGUID(INVSLOT_OFFHAND)
                local stillNeedsOH = (retryOH ~= retrySaved.offHandID) or (retrySaved.offHandGUID and retryOHGUID and retryOHGUID ~= retrySaved.offHandGUID)
                if stillNeedsOH then
                    local bag, slot = GearManager:FindItemInBags(retrySaved.offHandLink, retrySaved.offHandID, retrySaved.offHandGUID, nil)
                    if bag ~= nil and slot ~= nil then
                        GearManager:EquipBagItemToSlot(bag, slot, INVSLOT_OFFHAND)
                    end
                end
            end)
        end
    end

    if restoredAny and not silent then
        ns.Print(ns.L("MSG_WEAPONS_RESTORED"))
    elseif not restoredAny and not silent then
        ns.Print(ns.L("MSG_WEAPONS_NOT_FOUND"))
    end

    return restoredAny
end

function GearManager:EquipBestPoleDirect(silent)
    local bestPole = ns.Scanner:FindBestPole()
    if not bestPole then
        if not silent then
            ns.Print(ns.L("MSG_POLE_NOT_FOUND"))
        end
        return false
    end
    if bestPole.isEquipped then
        if not silent then
            ns.Print(ns.L("MSG_POLE_ALREADY_EQUIPPED"))
        end
        return true
    end

    self:SaveCombatWeapons(false)
    local equipped = self:EquipBagItemToSlot(bestPole.bag, bestPole.slot, INVSLOT_MAINHAND)
    if equipped and not silent then
        ns.Print(ns.L("MSG_POLE_EQUIPPED", bestPole.link or ("item:" .. bestPole.itemID)))
    end
    return equipped
end

function GearManager:ToggleCombatWeapons()
    if self:IsFishingPoleEquipped() then
        return self:RestoreCombatWeapons(false)
    end
    return self:EquipBestPoleDirect(false)
end

function ns:ToggleCombatWeapons()
    return GearManager:ToggleCombatWeapons()
end

function ns:RestoreCombatWeapons()
    return GearManager:RestoreCombatWeapons(false)
end
