local addonName, ns = ...

local Engine = {
    isFishingChannel = false,
    pendingUpdate = false,
    pendingClickSync = false,
    pendingClearOverride = false,
    currentAction = nil,
    lureTimer = nil,
    initialized = false,
}
ns.Engine = Engine

Engine.STATES = {
    EQUIP_POLE = "EQUIP_POLE",
    APPLY_LURE = "APPLY_LURE",
    CAST_FISHING = "CAST_FISHING",
    REEL_IN = "REEL_IN",
    NO_POLE = "NO_POLE",
}

local function IsInCombat()
    return _G.InCombatLockdown and _G.InCombatLockdown()
end

local function CancelLureTimer()
    if Engine.lureTimer and Engine.lureTimer.Cancel then
        Engine.lureTimer:Cancel()
    end
    Engine.lureTimer = nil
end

local function ScheduleLureRefresh(remainingSeconds)
    CancelLureTimer()
    if not ns.db or not _G.C_Timer or not _G.C_Timer.NewTimer then
        return
    end
    local threshold = tonumber(ns.db.lureThreshold) or 15
    if type(remainingSeconds) ~= "number" or remainingSeconds <= threshold then
        return
    end
    local waitSeconds = (remainingSeconds - threshold) + 0.25
    if waitSeconds > 0 and waitSeconds < 7200 then
        Engine.lureTimer = _G.C_Timer.NewTimer(waitSeconds, function()
            Engine.lureTimer = nil
            Engine:UpdateState()
        end)
    end
end

function Engine:IsFishingSpell(spellID)
    if spellID and ns.FISHING_SPELL_IDS[spellID] then
        return true
    end
    local fishingName = ns.API.GetFishingSpellName()
    if spellID then
        local spellName = ns.API.GetSpellName(spellID)
        if spellName and fishingName and spellName == fishingName then
            return true
        end
    end
    if _G.UnitChannelInfo then
        local channelName = _G.UnitChannelInfo("player")
        if channelName and fishingName and channelName == fishingName then
            return true
        end
    end
    return false
end

function Engine:EvaluateNextAction()
    local mhSlot = _G.INVSLOT_MAINHAND or 16
    local fishingIcon = ns.API.GetFishingSpellIcon()

    if self.isFishingChannel then
        return {
            state = self.STATES.REEL_IN,
            label = ns.L("STATE_REEL_IN"),
            icon = ns.ICONS.REEL_IN,
            subIcon = fishingIcon,
            desaturated = false,
            macro = "",
            lureRemaining = 0,
        }
    end

    local bestPole, equippedPole = ns.Scanner:FindBestPole()
    local poleEquipped = ns.GearManager:IsFishingPoleEquipped()

    if ns.db and ns.db.autoEquipPole and bestPole and not bestPole.isEquipped then
        return {
            state = self.STATES.EQUIP_POLE,
            label = ns.L("STATE_EQUIP_POLE"),
            itemID = bestPole.itemID,
            poleBonus = bestPole.bonus,
            icon = ns.API.GetEquippedWeaponIcon(mhSlot) or ns.ICONS.COMBAT_WEAPON,
            subIcon = bestPole.icon or ns.ICONS.FISHING_POLE,
            desaturated = false,
            macro = "/equip item:" .. tostring(bestPole.itemID),
            lureRemaining = 0,
        }
    end

    if not poleEquipped and not bestPole then
        return {
            state = self.STATES.NO_POLE,
            label = ns.L("STATE_NO_POLE"),
            icon = ns.ICONS.FISHING_POLE,
            subIcon = nil,
            desaturated = true,
            macro = "",
            lureRemaining = 0,
        }
    end

    local threshold = (ns.db and ns.db.lureThreshold) or 15
    local hasLure, lureRemaining = ns.Scanner:HasActiveLure(threshold)

    if poleEquipped and ns.db and ns.db.autoLure and not hasLure then
        local bestLure = ns.Scanner:FindBestLure()
        if bestLure then
            return {
                state = self.STATES.APPLY_LURE,
                label = ns.L("STATE_APPLY_LURE"),
                itemID = bestLure.itemID,
                lureBonus = bestLure.bonus,
                icon = bestLure.icon,
                subIcon = nil,
                desaturated = false,
                macro = "/use item:" .. tostring(bestLure.itemID) .. "\n/use 16",
                lureRemaining = lureRemaining or 0,
            }
        end
    end

    local poleIcon = ns.API.GetEquippedWeaponIcon(mhSlot) or (equippedPole and equippedPole.icon) or (bestPole and bestPole.icon) or ns.ICONS.FISHING_POLE
    return {
        state = self.STATES.CAST_FISHING,
        label = ns.L("STATE_CAST_FISHING"),
        icon = poleIcon,
        subIcon = fishingIcon,
        desaturated = false,
        macro = "/cast " .. ns.API.GetFishingSpellName(),
        lureRemaining = lureRemaining or 0,
    }
end

function Engine:SyncClickRegistration()
    if not self.actionButton then
        return
    end
    if IsInCombat() then
        self.pendingClickSync = true
        return
    end

    local useKeyDown = ns.API.GetCVar("ActionButtonUseKeyDown")
    local isDown = (useKeyDown == "1" or useKeyDown == true)
    if isDown then
        self.actionButton:RegisterForClicks("LeftButtonDown", "RightButtonUp", "MiddleButtonUp")
    else
        self.actionButton:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
    end
    self.pendingClickSync = false
end

function Engine:ApplyReelOverride()
    if not self.overrideOwner or IsInCombat() then
        return false
    end
    if not (_G.GetBindingKey and _G.SetOverrideBinding) then
        return false
    end

    if _G.ClearOverrideBindings then
        _G.ClearOverrideBindings(self.overrideOwner)
    end

    local keys = { _G.GetBindingKey("CLICK FishyActionButton:LeftButton") }
    for _, key in ipairs(keys) do
        if type(key) == "string" and key ~= "" then
            _G.SetOverrideBinding(self.overrideOwner, true, key, "INTERACTTARGET")
        end
    end
    self.pendingClearOverride = false
    return true
end

function Engine:ClearReelOverride()
    if not self.overrideOwner then
        return
    end
    if IsInCombat() then
        self.pendingClearOverride = true
        return
    end
    if _G.ClearOverrideBindings then
        _G.ClearOverrideBindings(self.overrideOwner)
    end
    self.pendingClearOverride = false
end

function Engine:UpdateState()
    local action = self:EvaluateNextAction()
    self.currentAction = action

    if action.state == self.STATES.CAST_FISHING and action.lureRemaining and action.lureRemaining > 0 then
        ScheduleLureRefresh(action.lureRemaining)
    else
        CancelLureTimer()
    end

    if self.actionButton then
        if IsInCombat() then
            self.pendingUpdate = true
        else
            if action.macro and action.macro ~= "" then
                self.actionButton:SetAttribute("type1", "macro")
                self.actionButton:SetAttribute("macrotext1", action.macro)
            else
                self.actionButton:SetAttribute("type1", nil)
                self.actionButton:SetAttribute("macrotext1", nil)
            end
            self.actionButton:SetAttribute("shift-type1", (ns.db and ns.db.shiftClickActions) and "none" or nil)
            self.actionButton:SetAttribute("ctrl-type1", "none")
            self.pendingUpdate = false
        end
    end

    if ns.UI and ns.UI.Refresh then
        ns.UI:Refresh()
    end
end

function Engine:HandleFishingStart()
    self.isFishingChannel = true
    ns.AudioAndCVars:EnableFishingSession()
    ns.AudioAndCVars:PlayCastSound()
    self:ApplyReelOverride()
    self:UpdateState()
end

function Engine:HandleFishingStop()
    if not self.isFishingChannel then
        return
    end
    self.isFishingChannel = false
    self:ClearReelOverride()
    ns.AudioAndCVars:RestoreSession()
    ns.AudioAndCVars:PlayReelSound()
    self:UpdateState()

    if _G.C_Timer and _G.C_Timer.After then
        _G.C_Timer.After(0.15, function()
            Engine:UpdateState()
        end)
    end
end

function Engine:Init()
    if self.initialized then
        return
    end

    local btn = _G.CreateFrame("Button", "FishyActionButton", _G.UIParent, "SecureActionButtonTemplate")
    btn:SetSize(48, 48)
    btn:SetAttribute("type2", nil)
    self.actionButton = btn

    local overrideOwner = _G.CreateFrame("Frame", "FishyOverrideOwner", _G.UIParent)
    self.overrideOwner = overrideOwner

    btn:SetScript("PreClick", function(_, mouseButton)
        if mouseButton == "LeftButton" and not IsInCombat() then
            if _G.IsControlKeyDown and _G.IsControlKeyDown() then
                return
            end
            if ns.db and ns.db.shiftClickActions and _G.IsShiftKeyDown and _G.IsShiftKeyDown() then
                return
            end
            local action = Engine.currentAction
            if action and action.state == Engine.STATES.EQUIP_POLE then
                ns.GearManager:SaveCombatWeapons()
            elseif action and action.state == Engine.STATES.NO_POLE then
                ns.Print(ns.L("MSG_NO_POLE"))
            end
        end
    end)

    btn:SetScript("PostClick", function(_, mouseButton)
        local shiftHeld = ns.db and ns.db.shiftClickActions and _G.IsShiftKeyDown and _G.IsShiftKeyDown()
        local ctrlHeld = _G.IsControlKeyDown and _G.IsControlKeyDown()
        if mouseButton == "MiddleButton" or (mouseButton == "LeftButton" and ctrlHeld) then
            if ns.GuideUI and ns.GuideUI.Toggle then
                ns.GuideUI:Toggle()
            end
        elseif mouseButton == "LeftButton" and shiftHeld then
            if ns.UI and ns.UI.OpenOptions then
                ns.UI:OpenOptions()
            end
        elseif mouseButton == "RightButton" then
            if shiftHeld then
                if ns.GearManager:IsFishingPoleEquipped() then
                    ns.Print(ns.L("MSG_SAVE_POLE_EQUIPPED"))
                else
                    ns.GearManager:SaveCombatWeapons(true)
                end
            elseif ns.GearManager:IsFishingPoleEquipped() then
                ns.GearManager:RestoreCombatWeapons(false)
                Engine:UpdateState()
            else
                ns.GearManager:SaveCombatWeapons(false)
                ns.Print(ns.L("MSG_ALREADY_COMBAT_WEAPONS", ns.GearManager:FormatWeaponsSummary(ns.GearManager:GetSavedWeapons())))
            end
        end
    end)

    self:SyncClickRegistration()
    self.initialized = true
end

function Engine:OnEvent(event, ...)
    if event == "ADDON_LOADED" then
        local loadedAddon = ...
        if loadedAddon == ns.ADDON_NAME then
            ns.InitDB()
            self:Init()
            if ns.UI and ns.UI.Init then
                ns.UI:Init()
            end
            if ns.GuideUI and ns.GuideUI.Init then
                ns.GuideUI:Init()
            end
        end
    elseif event == "PLAYER_LOGIN" then
        if not ns.db then
            ns.InitDB()
        end
        if not self.initialized then
            self:Init()
        end
        if ns.UI and ns.UI.Init and not ns.UI.initialized then
            ns.UI:Init()
        end
        if ns.GuideUI and ns.GuideUI.Init and not ns.GuideUI.initialized then
            ns.GuideUI:Init()
        end
        ns.AudioAndCVars:RecoverDirtyCVarsOnLogin()
        ns.GearManager:SaveCombatWeapons(false)
        self:SyncClickRegistration()
        self:UpdateState()
    elseif event == "BAG_UPDATE_DELAYED" or event == "SKILL_LINES_CHANGED" or event == "UPDATE_BINDINGS" then
        self:UpdateState()
        if event ~= "UPDATE_BINDINGS" and ns.GuideUI and ns.GuideUI.OnContextChanged then
            ns.GuideUI:OnContextChanged()
        end
    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
        if ns.GuideUI and ns.GuideUI.OnContextChanged then
            ns.GuideUI:OnContextChanged()
        end
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        local slot = ...
        local mhSlot = _G.INVSLOT_MAINHAND or 16
        local ohSlot = _G.INVSLOT_OFFHAND or 17
        if slot == mhSlot or slot == ohSlot then
            ns.GearManager:ScheduleAutoSave()
            self:UpdateState()
        end
    elseif event == "UNIT_INVENTORY_CHANGED" then
        local unit = ...
        if unit == "player" then
            self:UpdateState()
        end
    elseif event == "CVAR_UPDATE" then
        local cvarName = ...
        if cvarName == "ActionButtonUseKeyDown" then
            self:SyncClickRegistration()
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        local unit, _, spellID = ...
        if unit == "player" and self:IsFishingSpell(spellID) then
            self:HandleFishingStart()
        end
    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then
        local unit = ...
        if unit == "player" and self.isFishingChannel then
            self:HandleFishingStop()
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        if self.isFishingChannel then
            self.isFishingChannel = false
            self.pendingClearOverride = true
            ns.AudioAndCVars:RestoreSession()
        end
        if ns.db and ns.db.restoreOnCombat and ns.GearManager:IsFishingPoleEquipped() then
            ns.GearManager:RestoreCombatWeapons(false)
        end
        if ns.UI and ns.UI.Refresh then
            ns.UI:Refresh()
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        if self.pendingClearOverride then
            self:ClearReelOverride()
        end
        if self.pendingClickSync then
            self:SyncClickRegistration()
        end
        if self.pendingUpdate or self.pendingUIVisibility then
            self.pendingUIVisibility = false
            if ns.UI and ns.UI.ApplyVisibility then
                ns.UI:ApplyVisibility()
            end
            self:UpdateState()
        elseif ns.UI and ns.UI.Refresh then
            ns.UI:Refresh()
        end
    elseif event == "PLAYER_LOGOUT" then
        ns.AudioAndCVars:RestoreSession()
    end
end

if _G.CreateFrame then
    local eventFrame = _G.CreateFrame("Frame", "FishyEventFrame")
    Engine.eventFrame = eventFrame
    eventFrame:RegisterEvent("ADDON_LOADED")
    eventFrame:RegisterEvent("PLAYER_LOGIN")
    eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
    eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    eventFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
    eventFrame:RegisterEvent("SKILL_LINES_CHANGED")
    eventFrame:RegisterEvent("UPDATE_BINDINGS")
    eventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    eventFrame:RegisterEvent("ZONE_CHANGED")
    eventFrame:RegisterEvent("CVAR_UPDATE")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
    eventFrame:RegisterEvent("UNIT_SPELLCAST_FAILED")
    eventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
    eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    eventFrame:RegisterEvent("PLAYER_LOGOUT")
    eventFrame:SetScript("OnEvent", function(_, event, ...)
        Engine:OnEvent(event, ...)
    end)
end
