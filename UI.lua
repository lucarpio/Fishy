local _, ns = ...

local UI = {
    initialized = false,
    optionsCategory = nil,
    optControls = nil,
}
ns.UI = UI

local STATE_COLORS = {
    EQUIP_POLE   = { 0.25, 0.55, 1.00, 1.0 },
    APPLY_LURE   = { 1.00, 0.78, 0.15, 1.0 },
    CAST_FISHING = { 0.18, 0.85, 0.95, 1.0 },
    REEL_IN      = { 0.20, 0.95, 0.35, 1.0 },
    NO_POLE      = { 0.95, 0.25, 0.25, 1.0 },
    COMBAT       = { 0.90, 0.20, 0.20, 1.0 },
}

local CHECKBOX_DEFS = {
    { key = "autoEquipPole",     labelKey = "OPT_AUTO_EQUIP_POLE",   tooltipKey = "OPT_AUTO_EQUIP_POLE_TT",   y = -88 },
    { key = "autoLure",          labelKey = "OPT_AUTO_LURE",         tooltipKey = "OPT_AUTO_LURE_TT",         y = -110 },
    { key = "restoreOnCombat",   labelKey = "OPT_RESTORE_COMBAT",    tooltipKey = "OPT_RESTORE_COMBAT_TT",    y = -132 },
    { key = "softTargetEnhance", labelKey = "OPT_SOFT_TARGET",       tooltipKey = "OPT_SOFT_TARGET_TT",       y = -154 },
    { key = "audioBoost",        labelKey = "OPT_AUDIO_BOOST",       tooltipKey = "OPT_AUDIO_BOOST_TT",       y = -176 },
    { key = "castSounds",        labelKey = "OPT_CAST_SOUNDS",       tooltipKey = "OPT_CAST_SOUNDS_TT",       y = -198 },
    { key = "shiftClickActions", labelKey = "OPT_SHIFT_CLICK",       tooltipKey = "OPT_SHIFT_CLICK_TT",       y = -220 },
    { key = "showButton",        labelKey = "OPT_SHOW_BUTTON",       tooltipKey = "OPT_SHOW_BUTTON_TT",       y = -242 },
    { key = "lockButton",        labelKey = "OPT_LOCK_BUTTON",       tooltipKey = "OPT_LOCK_BUTTON_TT",       y = -264 },
    { key = "showZoneTooltip",   labelKey = "OPT_SHOW_ZONE_TOOLTIP", tooltipKey = "OPT_SHOW_ZONE_TOOLTIP_TT", y = -286 },
    { key = "showWorldMapPanel", labelKey = "OPT_SHOW_WORLD_MAP",    tooltipKey = "OPT_SHOW_WORLD_MAP_TT",    y = -308 },
}

local function FormatShortTime(seconds)
    if type(seconds) ~= "number" or seconds <= 0 then
        return ""
    end
    if seconds >= 3600 then
        return string.format("%dh", math.ceil(seconds / 3600))
    elseif seconds >= 60 then
        return string.format("%dm", math.ceil(seconds / 60))
    end
    return string.format("%ds", math.floor(seconds))
end

local function GetShortBindingLabel()
    if not _G.GetBindingKey then
        return ""
    end
    local key = _G.GetBindingKey("CLICK FishyActionButton:LeftButton")
    if not key or key == "" then
        return ""
    end
    if _G.GetBindingText then
        return _G.GetBindingText(key, "KEY_", 1) or key
    end
    return key
end

function UI:ApplyVisibility()
    local btn = ns.Engine.actionButton
    if not btn or not ns.db then
        return
    end
    if _G.InCombatLockdown and _G.InCombatLockdown() then
        ns.Engine.pendingUIVisibility = true
        return
    end

    -- Never call :Hide() on the secure button so CLICK FishyActionButton:LeftButton stays active
    if ns.db.showButton then
        btn:SetAlpha(1)
        btn:EnableMouse(true)
    else
        btn:SetAlpha(0)
        btn:EnableMouse(false)
    end
end

function UI:RestoreButtonPosition()
    local btn = ns.Engine.actionButton
    if not btn or not ns.db or not ns.db.buttonPos then
        return
    end
    local pos = ns.db.buttonPos
    btn:ClearAllPoints()
    btn:SetPoint(pos.point or "CENTER", _G.UIParent, pos.relativePoint or "CENTER", pos.x or 0, pos.y or -180)
end

function UI:Refresh()
    local btn = ns.Engine.actionButton
    if not btn or not self.initialized then
        return
    end

    local inCombat = _G.InCombatLockdown and _G.InCombatLockdown()
    local action = ns.Engine.currentAction or ns.Engine:EvaluateNextAction()
    local color
    local mainTex
    local subTex
    local desaturated = false

    if inCombat then
        color = STATE_COLORS.COMBAT
        mainTex = ns.API.GetEquippedWeaponIcon(_G.INVSLOT_MAINHAND or 16) or ns.ICONS.COMBAT_WEAPON
        subTex = nil
    else
        color = STATE_COLORS[action.state] or STATE_COLORS.CAST_FISHING
        mainTex = action.icon or ns.API.GetFishingSpellIcon()
        subTex = action.subIcon
        desaturated = action.desaturated and true or false
    end

    if self.icon then
        self.icon:SetTexture(mainTex)
        if self.icon.SetDesaturated then
            self.icon:SetDesaturated(desaturated)
        end
    end
    if self.subIcon and self.subIconBg then
        if subTex then
            self.subIcon:SetTexture(subTex)
            self.subIconBg:Show()
            self.subIcon:Show()
        else
            self.subIconBg:Hide()
            self.subIcon:Hide()
        end
    end
    if self.border then
        self.border:SetColorTexture(color[1], color[2], color[3], color[4])
        if self.border.SetAlpha and not ns.Engine.isFishingChannel then
            self.border:SetAlpha(1.0)
        end
    end
    if self.hotkeyText then
        self.hotkeyText:SetText(GetShortBindingLabel())
    end

    self:UpdateLureBadge()
end

function UI:UpdateLureBadge()
    if not self.timerText then
        return
    end
    local threshold = (ns.db and ns.db.lureThreshold) or 15
    local _, remaining = ns.Scanner:HasActiveLure(threshold)
    if remaining and remaining > 0 then
        self.timerText:SetText(FormatShortTime(remaining))
        if remaining <= threshold then
            self.timerText:SetTextColor(1.0, 0.3, 0.3)
        elseif remaining <= 60 then
            self.timerText:SetTextColor(1.0, 0.85, 0.2)
        else
            self.timerText:SetTextColor(0.3, 1.0, 0.45)
        end
    else
        self.timerText:SetText("")
    end
end

function UI:ShowButtonTooltip(btn)
    if not _G.GameTooltip then
        return
    end
    local action = ns.Engine.currentAction or ns.Engine:EvaluateNextAction()
    local key = _G.GetBindingKey and _G.GetBindingKey("CLICK FishyActionButton:LeftButton") or nil
    local bestPole = ns.Scanner:FindBestPole()
    local bestLure = ns.Scanner:FindBestLure()
    local threshold = (ns.db and ns.db.lureThreshold) or 15
    local _, remaining = ns.Scanner:HasActiveLure(threshold)

    _G.GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    _G.GameTooltip:AddLine(ns.L("TT_TITLE"), 0.2, 0.8, 1.0)
    _G.GameTooltip:AddDoubleLine(ns.L("TT_NEXT_ACTION"), action.label or "-", 1, 1, 1, 0.2, 1.0, 0.4)
    _G.GameTooltip:AddDoubleLine(ns.L("TT_KEYBIND"), key or ns.L("TT_UNBOUND"), 0.8, 0.8, 0.8, 1, 0.85, 0.2)

    if bestPole then
        _G.GameTooltip:AddDoubleLine(ns.L("TT_BEST_POLE"), (bestPole.link or ("item:" .. bestPole.itemID)) .. " (+" .. bestPole.bonus .. ")", 0.8, 0.8, 0.8, 1, 1, 1)
    else
        _G.GameTooltip:AddDoubleLine(ns.L("TT_BEST_POLE"), ns.L("TT_NO_USABLE_POLE"), 0.8, 0.8, 0.8, 1, 0.3, 0.3)
    end

    if bestLure then
        _G.GameTooltip:AddDoubleLine(ns.L("TT_BEST_LURE"), (bestLure.link or ("item:" .. bestLure.itemID)) .. " (+" .. bestLure.bonus .. ")", 0.8, 0.8, 0.8, 1, 1, 1)
    else
        _G.GameTooltip:AddDoubleLine(ns.L("TT_BEST_LURE"), ns.L("TT_NO_LURE"), 0.8, 0.8, 0.8, 0.7, 0.7, 0.7)
    end

    if remaining and remaining > 0 then
        _G.GameTooltip:AddDoubleLine(ns.L("TT_ACTIVE_LURE"), FormatShortTime(remaining), 0.8, 0.8, 0.8, 0.3, 1.0, 0.45)
    end

    local function FormatSkillProgress(rank, maxRank, modifier)
        if type(rank) ~= "number" then
            return nil
        end
        local text = string.format("%d/%d", rank, maxRank or rank)
        if type(modifier) == "number" and modifier > 0 then
            text = text .. string.format(" |cff33ff66(+%d)|r", modifier)
        end
        return text
    end

    local fishRank, fishMax, fishMod = ns.Scanner:GetProfessionSkillInfo("fishing")
    local fishText = FormatSkillProgress(fishRank, fishMax, fishMod)
    if fishText then
        _G.GameTooltip:AddDoubleLine(ns.L("TT_FISHING"), fishText, 0.8, 0.8, 0.8, 0.35, 0.85, 1.0)
    else
        _G.GameTooltip:AddDoubleLine(ns.L("TT_FISHING"), ns.L("TT_NOT_LEARNED"), 0.8, 0.8, 0.8, 0.6, 0.6, 0.6)
    end

    local cookRank, cookMax, cookMod = ns.Scanner:GetProfessionSkillInfo("cooking")
    local cookText = FormatSkillProgress(cookRank, cookMax, cookMod)
    if cookText then
        _G.GameTooltip:AddDoubleLine(ns.L("TT_COOKING"), cookText, 0.8, 0.8, 0.8, 1.0, 0.78, 0.35)
    else
        _G.GameTooltip:AddDoubleLine(ns.L("TT_COOKING"), ns.L("TT_NOT_LEARNED"), 0.8, 0.8, 0.8, 0.6, 0.6, 0.6)
    end

    if ns.db and ns.db.showZoneTooltip and ns.GuideLogic then
        local snap = ns.GuideLogic:GetPlayerSnapshot()
        local currentZone = ns.GuideLogic:FindCurrentZone(snap.mapID, snap.zoneName, snap.subZoneName)
        if currentZone then
            local eval = ns.GuideLogic:EvaluateZone(currentZone, snap)
            local zoneTitle = ns.GuideLogic:GetZoneDisplayName(currentZone)
            _G.GameTooltip:AddLine(" ")
            _G.GameTooltip:AddDoubleLine(ns.L("TT_ZONE"), zoneTitle, 0.8, 0.8, 0.8, 0.3, 0.9, 1.0)
            _G.GameTooltip:AddDoubleLine(ns.L("TT_ZONE_STATUS"), eval.statusText, 0.8, 0.8, 0.8, eval.color[1], eval.color[2], eval.color[3])

            local topFish = ns.GuideLogic:GetTopFishForZone(currentZone, snap, 4)
            if #topFish > 0 then
                local parts = {}
                for _, entry in ipairs(topFish) do
                    local label = ns.GuideLogic:GetFishDisplayName(entry.fish)
                    if entry.usefulForCooking then
                        label = label .. " " .. ns.L("TT_ZONE_COOK_TAG")
                    end
                    table.insert(parts, label)
                end
                _G.GameTooltip:AddDoubleLine(ns.L("TT_ZONE_FISH"), table.concat(parts, ", "), 0.8, 0.8, 0.8, 1.0, 0.92, 0.65)
            end
        end
    end

    _G.GameTooltip:AddLine(" ")
    _G.GameTooltip:AddLine(ns.L("TT_LEFT_CLICK"), 0.7, 0.9, 1.0)
    _G.GameTooltip:AddLine(ns.L("TT_RIGHT_CLICK"), 0.7, 0.9, 1.0)
    if ns.db and ns.db.shiftClickActions then
        _G.GameTooltip:AddLine(ns.L("TT_SHIFT_LEFT_CLICK"), 0.7, 0.9, 1.0)
        _G.GameTooltip:AddLine(ns.L("TT_SHIFT_RIGHT_CLICK"), 0.7, 0.9, 1.0)
    end
    _G.GameTooltip:AddLine(ns.L("TT_CTRL_MIDDLE_CLICK"), 0.7, 0.9, 1.0)
    _G.GameTooltip:AddLine(ns.L("TT_DRAG_HINT"), 0.6, 0.6, 0.6)
    _G.GameTooltip:Show()
end

function UI:InitFloatingButton()
    local btn = ns.Engine.actionButton
    if not btn then
        return
    end

    btn:SetClampedToScreen(true)
    btn:SetMovable(true)
    btn:RegisterForDrag("LeftButton")
    self:RestoreButtonPosition()

    local border = btn:CreateTexture(nil, "BACKGROUND")
    border:SetPoint("TOPLEFT", -2, 2)
    border:SetPoint("BOTTOMRIGHT", 2, -2)
    border:SetColorTexture(0.18, 0.85, 0.95, 1.0)
    self.border = border

    local bg = btn:CreateTexture(nil, "BORDER")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.08, 0.85)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", -2, 2)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetTexture(ns.API.GetFishingSpellIcon())
    self.icon = icon

    local subIconBg = btn:CreateTexture(nil, "OVERLAY")
    subIconBg:SetSize(20, 20)
    subIconBg:SetPoint("BOTTOMLEFT", 2, 2)
    subIconBg:SetColorTexture(0.05, 0.05, 0.08, 0.9)
    subIconBg:Hide()
    self.subIconBg = subIconBg

    local subIcon = btn:CreateTexture(nil, "OVERLAY")
    subIcon:SetSize(18, 18)
    subIcon:SetPoint("CENTER", subIconBg, "CENTER", 0, 0)
    subIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    subIcon:Hide()
    self.subIcon = subIcon

    local hotkeyText = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmallGray")
    hotkeyText:SetPoint("TOPRIGHT", -3, -3)
    hotkeyText:SetJustifyH("RIGHT")
    self.hotkeyText = hotkeyText

    local timerText = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    timerText:SetPoint("BOTTOMRIGHT", -3, 3)
    timerText:SetJustifyH("RIGHT")
    self.timerText = timerText

    btn:SetScript("OnDragStart", function(selfBtn)
        if not ns.db then
            return
        end
        if not ns.db.lockButton or (_G.IsAltKeyDown and _G.IsAltKeyDown()) then
            selfBtn:StartMoving()
        end
    end)

    btn:SetScript("OnDragStop", function(selfBtn)
        selfBtn:StopMovingOrSizing()
        if ns.db then
            local point, _, relativePoint, x, y = selfBtn:GetPoint()
            ns.db.buttonPos = {
                point = point or "CENTER",
                relativePoint = relativePoint or "CENTER",
                x = math.floor((x or 0) + 0.5),
                y = math.floor((y or -180) + 0.5),
            }
        end
    end)

    btn:SetScript("OnEnter", function(selfBtn)
        UI:ShowButtonTooltip(selfBtn)
    end)
    btn:SetScript("OnLeave", function()
        if _G.GameTooltip then
            _G.GameTooltip:Hide()
        end
    end)

    local elapsedAcc = 0
    local pulseAcc = 0
    btn:SetScript("OnUpdate", function(_, elapsed)
        local dt = elapsed or 0
        elapsedAcc = elapsedAcc + dt
        if elapsedAcc >= 1.0 then
            elapsedAcc = 0
            if ns.db and ns.db.showButton then
                UI:UpdateLureBadge()
            end
        end

        if UI.border and UI.border.SetAlpha then
            if ns.Engine.isFishingChannel and ns.db and ns.db.showButton then
                pulseAcc = pulseAcc + dt
                local alpha = 0.775 + 0.225 * math.sin(pulseAcc * 6.0)
                UI.border:SetAlpha(alpha)
            elseif pulseAcc ~= 0 then
                pulseAcc = 0
                UI.border:SetAlpha(1.0)
            end
        end
    end)

    self:ApplyVisibility()
end

function UI:RefreshLocalization()
    if self.optControls then
        local c = self.optControls
        c.title:SetText(ns.L("OPT_TITLE"))
        c.subtitle:SetText(ns.L("OPT_SUBTITLE"))
        c.langLabel:SetText(ns.L("OPT_LANGUAGE"))
        c.langEnBtn:SetText(ns.L("OPT_LANG_EN"))
        c.langEsBtn:SetText(ns.L("OPT_LANG_ES"))

        local loc = ns.GetLocale()
        if c.langEnBtn.SetEnabled then
            c.langEnBtn:SetEnabled(loc ~= "en")
            c.langEsBtn:SetEnabled(loc ~= "es")
        end

        for _, def in ipairs(CHECKBOX_DEFS) do
            local cb = c.checkboxes[def.key]
            if cb then
                local textObj = cb.Text or _G[cb:GetName() .. "Text"]
                if textObj then
                    textObj:SetText(ns.L(def.labelKey))
                end
                cb.tooltipText = ns.L(def.tooltipKey)
            end
        end

        if c.sliderText then
            local threshold = (ns.db and ns.db.lureThreshold) or 15
            c.sliderText:SetText(ns.L("OPT_THRESHOLD_LABEL", threshold))
        end
        if c.castSoundLabel and c.castSoundBtn and c.castSoundEdit and c.castSoundTest then
            c.castSoundLabel:SetText(ns.L("OPT_CAST_SOUND_LABEL"))
            c.castSoundBtn:SetText(ns.AudioAndCVars:GetSoundDisplayName(ns.db and ns.db.castSound))
            if c.castSoundEdit.SetText then
                c.castSoundEdit:SetText(tostring((ns.db and ns.db.castSound) or "off"))
            end
            c.castSoundTest:SetText(ns.L("OPT_SOUND_TEST"))
        end
        if c.reelSoundLabel and c.reelSoundBtn and c.reelSoundEdit and c.reelSoundTest then
            c.reelSoundLabel:SetText(ns.L("OPT_REEL_SOUND_LABEL"))
            c.reelSoundBtn:SetText(ns.AudioAndCVars:GetSoundDisplayName(ns.db and ns.db.reelSound))
            if c.reelSoundEdit.SetText then
                c.reelSoundEdit:SetText(tostring((ns.db and ns.db.reelSound) or "off"))
            end
            c.reelSoundTest:SetText(ns.L("OPT_SOUND_TEST"))
        end
        if c.soundHint then
            c.soundHint:SetText(ns.L("OPT_SOUND_CUSTOM_HINT"))
        end
        if c.swapBtn then
            c.swapBtn:SetText(ns.L("OPT_SWAP_BTN"))
        end
        if c.guideBtn then
            c.guideBtn:SetText(ns.L("OPT_OPEN_GUIDE_BTN"))
        end
    end

    self:Refresh()
end

function UI:InitOptionsPanel()
    if not _G.CreateFrame then
        return
    end

    local panel = _G.CreateFrame("Frame", "FishyOptionsPanel")
    panel.name = "Fishy"
    self.optionsPanel = panel

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)

    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)

    local langLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    langLabel:SetPoint("TOPLEFT", 16, -62)

    local langEnBtn = _G.CreateFrame("Button", "FishyOpt_LangEn", panel, "UIPanelButtonTemplate")
    langEnBtn:SetSize(90, 22)
    langEnBtn:SetPoint("LEFT", langLabel, "RIGHT", 12, 0)
    langEnBtn:SetScript("OnClick", function()
        ns.SetLocale("en")
    end)

    local langEsBtn = _G.CreateFrame("Button", "FishyOpt_LangEs", panel, "UIPanelButtonTemplate")
    langEsBtn:SetSize(90, 22)
    langEsBtn:SetPoint("LEFT", langEnBtn, "RIGHT", 8, 0)
    langEsBtn:SetScript("OnClick", function()
        ns.SetLocale("es")
    end)

    local checkboxes = {}
    for _, def in ipairs(CHECKBOX_DEFS) do
        local cb = _G.CreateFrame("CheckButton", "FishyOpt_" .. def.key, panel, "InterfaceOptionsCheckButtonTemplate")
        cb:SetPoint("TOPLEFT", 16, def.y)
        cb:SetScript("OnClick", function(selfBtn)
            if ns.db then
                ns.db[def.key] = selfBtn:GetChecked() and true or false
                if def.key == "showButton" then
                    UI:ApplyVisibility()
                elseif def.key == "showWorldMapPanel" and ns.GuideUI and ns.GuideUI.UpdateWorldMapPanel then
                    ns.GuideUI:UpdateWorldMapPanel()
                end
                ns.Engine:UpdateState()
            end
        end)
        checkboxes[def.key] = cb
    end

    local function CreateSoundRow(yOffset, fieldKey, labelPrefix)
        local label = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        label:SetPoint("TOPLEFT", 16, yOffset)

        local cycleBtn = _G.CreateFrame("Button", "FishyOpt_" .. labelPrefix .. "Btn", panel, "UIPanelButtonTemplate")
        cycleBtn:SetSize(100, 22)
        cycleBtn:SetPoint("LEFT", label, "RIGHT", 10, 0)

        local editBox = _G.CreateFrame("EditBox", "FishyOpt_" .. labelPrefix .. "Edit", panel, "InputBoxTemplate")
        editBox:SetSize(165, 20)
        editBox:SetPoint("LEFT", cycleBtn, "RIGHT", 10, 0)
        if editBox.SetAutoFocus then
            editBox:SetAutoFocus(false)
        end

        local testBtn = _G.CreateFrame("Button", "FishyOpt_" .. labelPrefix .. "Test", panel, "UIPanelButtonTemplate")
        testBtn:SetSize(64, 22)
        testBtn:SetPoint("LEFT", editBox, "RIGHT", 8, 0)

        local function CommitEdit(playPreview)
            if not ns.db then
                return
            end
            local raw = editBox.GetText and editBox:GetText() or ""
            local trimmed = string.match(raw, "^%s*(.-)%s*$") or ""
            if trimmed ~= "" then
                local lower = string.lower(trimmed)
                local preset = ns.AudioAndCVars:GetPresetByKey(lower)
                ns.db[fieldKey] = preset and preset.key or (tonumber(trimmed) or trimmed)
            end
            if editBox.ClearFocus then
                editBox:ClearFocus()
            end
            UI:RefreshLocalization()
            if playPreview then
                ns.AudioAndCVars:PlayConfiguredSound(ns.db[fieldKey], true)
            end
        end

        cycleBtn:SetScript("OnClick", function()
            if ns.db then
                ns.db[fieldKey] = ns.AudioAndCVars:GetNextPresetKey(ns.db[fieldKey])
                UI:RefreshLocalization()
                ns.AudioAndCVars:PlayConfiguredSound(ns.db[fieldKey], true)
            end
        end)

        editBox:SetScript("OnEnterPressed", function()
            CommitEdit(true)
        end)
        editBox:SetScript("OnEscapePressed", function(selfBox)
            if ns.db and selfBox.SetText then
                selfBox:SetText(tostring(ns.db[fieldKey] or "off"))
            end
            if selfBox.ClearFocus then
                selfBox:ClearFocus()
            end
        end)

        testBtn:SetScript("OnClick", function()
            CommitEdit(true)
        end)

        return label, cycleBtn, editBox, testBtn
    end

    local castSoundLabel, castSoundBtn, castSoundEdit, castSoundTest = CreateSoundRow(-342, "castSound", "CastSound")
    local reelSoundLabel, reelSoundBtn, reelSoundEdit, reelSoundTest = CreateSoundRow(-374, "reelSound", "ReelSound")

    local soundHint = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    soundHint:SetPoint("TOPLEFT", 16, -402)

    local slider = _G.CreateFrame("Slider", "FishyOpt_lureThreshold", panel, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", 20, -440)
    slider:SetWidth(260)
    slider:SetMinMaxValues(5, 120)
    slider:SetValueStep(5)
    if slider.SetObeyStepOnDrag then
        slider:SetObeyStepOnDrag(true)
    end
    local sLow = _G[slider:GetName() .. "Low"]
    local sHigh = _G[slider:GetName() .. "High"]
    local sText = _G[slider:GetName() .. "Text"]
    if sLow then sLow:SetText("5s") end
    if sHigh then sHigh:SetText("120s") end

    slider:SetScript("OnValueChanged", function(_, value)
        local val = math.floor((value or 15) + 0.5)
        if sText then
            sText:SetText(ns.L("OPT_THRESHOLD_LABEL", val))
        end
        if ns.db then
            ns.db.lureThreshold = val
            ns.Engine:UpdateState()
        end
    end)

    local swapBtn = _G.CreateFrame("Button", "FishyOpt_SwapBtn", panel, "UIPanelButtonTemplate")
    swapBtn:SetSize(190, 26)
    swapBtn:SetPoint("TOPLEFT", 16, -486)
    swapBtn:SetScript("OnClick", function()
        ns.GearManager:ToggleCombatWeapons()
        ns.Engine:UpdateState()
    end)

    local guideBtn = _G.CreateFrame("Button", "FishyOpt_GuideBtn", panel, "UIPanelButtonTemplate")
    guideBtn:SetSize(190, 26)
    guideBtn:SetPoint("LEFT", swapBtn, "RIGHT", 12, 0)
    guideBtn:SetScript("OnClick", function()
        if ns.GuideUI and ns.GuideUI.Show then
            ns.GuideUI:Show()
        end
    end)

    self.optControls = {
        title = title,
        subtitle = subtitle,
        langLabel = langLabel,
        langEnBtn = langEnBtn,
        langEsBtn = langEsBtn,
        checkboxes = checkboxes,
        castSoundLabel = castSoundLabel,
        castSoundBtn = castSoundBtn,
        castSoundEdit = castSoundEdit,
        castSoundTest = castSoundTest,
        reelSoundLabel = reelSoundLabel,
        reelSoundBtn = reelSoundBtn,
        reelSoundEdit = reelSoundEdit,
        reelSoundTest = reelSoundTest,
        soundHint = soundHint,
        slider = slider,
        sliderText = sText,
        swapBtn = swapBtn,
        guideBtn = guideBtn,
    }

    local function SyncControls()
        if not ns.db then
            return
        end
        for key, cb in pairs(checkboxes) do
            cb:SetChecked(ns.db[key] and true or false)
        end
        slider:SetValue(ns.db.lureThreshold or 15)
        UI:RefreshLocalization()
    end

    panel:SetScript("OnShow", SyncControls)
    panel.refresh = SyncControls
    self:RefreshLocalization()

    if _G.Settings and _G.Settings.RegisterCanvasLayoutCategory and _G.Settings.RegisterAddOnCategory then
        local category = _G.Settings.RegisterCanvasLayoutCategory(panel, "Fishy")
        _G.Settings.RegisterAddOnCategory(category)
        self.optionsCategory = category
    elseif _G.InterfaceOptions_AddCategory then
        _G.InterfaceOptions_AddCategory(panel)
    end
end

function UI:OpenOptions()
    if self.optionsCategory and _G.Settings and _G.Settings.OpenToCategory then
        local id = self.optionsCategory.GetID and self.optionsCategory:GetID() or self.optionsCategory.ID
        if id then
            _G.Settings.OpenToCategory(id)
            return
        end
    end
    if _G.InterfaceOptionsFrame_OpenToCategory and self.optionsPanel then
        _G.InterfaceOptionsFrame_OpenToCategory(self.optionsPanel)
        _G.InterfaceOptionsFrame_OpenToCategory(self.optionsPanel)
    end
end

function UI:PrintStatus()
    local skill = ns.Scanner:GetPlayerFishingSkill()
    local bestPole = ns.Scanner:FindBestPole()
    local bestLure = ns.Scanner:FindBestLure()
    local hasLure, rem = ns.Scanner:HasActiveLure(ns.db.lureThreshold)
    local key = _G.GetBindingKey and _G.GetBindingKey("CLICK FishyActionButton:LeftButton") or nil

    ns.Print(ns.L("STATUS_HEADER"))
    ns.Print(ns.L("STATUS_SKILL", tostring(skill or ns.L("STATUS_SKILL_UNKNOWN"))))
    ns.Print(ns.L("STATUS_KEYBIND", tostring(key or ns.L("TT_UNBOUND"))))
    ns.Print(ns.L("STATUS_BEST_POLE", bestPole and ((bestPole.link or ("item:" .. bestPole.itemID)) .. " (+" .. bestPole.bonus .. ")") or ns.L("STATUS_NONE")))
    ns.Print(ns.L("STATUS_BEST_LURE", bestLure and ((bestLure.link or ("item:" .. bestLure.itemID)) .. " (+" .. bestLure.bonus .. ")") or ns.L("STATUS_NONE")))
    ns.Print(ns.L("STATUS_ACTIVE_LURE", rem > 0 and (FormatShortTime(rem) .. (hasLure and ns.L("STATUS_LURE_READY") or ns.L("STATUS_LURE_RENEW"))) or ns.L("STATUS_NONE")))
    ns.Print(ns.L("STATUS_SAVED_WEAPONS", ns.GearManager:FormatWeaponsSummary(ns.GearManager:GetSavedWeapons())))
    ns.Print(ns.L("STATUS_OPTIONS",
        tostring(ns.db.autoEquipPole), tostring(ns.db.autoLure), tostring(ns.db.restoreOnCombat),
        tostring(ns.db.audioBoost), tostring(ns.db.softTargetEnhance), tonumber(ns.db.lureThreshold) or 15, ns.GetLocale()))
end

local function ToggleSetting(key, labelKey)
    ns.db[key] = not ns.db[key]
    ns.Print(ns.L(labelKey) .. ": " .. (ns.db[key] and ns.L("OPT_ON") or ns.L("OPT_OFF")))
    if key == "showButton" then
        UI:ApplyVisibility()
    end
    ns.Engine:UpdateState()
end

function UI:HandleSlashCommand(msg)
    local trimmed = string.match(msg or "", "^%s*(.-)%s*$") or ""
    local cmd, arg = string.match(trimmed, "^(%S+)%s*(.-)$")
    cmd = string.lower(cmd or "")

    if cmd == "" or cmd == "help" then
        ns.Print(ns.L("HELP_HEADER"))
        ns.Print(ns.L("HELP_GUIDE"))
        ns.Print(ns.L("HELP_MAP"))
        ns.Print(ns.L("HELP_ZONETOOLTIP"))
        ns.Print(ns.L("HELP_ZONEINFO"))
        ns.Print(ns.L("HELP_STATUS"))
        ns.Print(ns.L("HELP_SWAP"))
        ns.Print(ns.L("HELP_SAVE"))
        ns.Print(ns.L("HELP_UI"))
        ns.Print(ns.L("HELP_LOCK"))
        ns.Print(ns.L("HELP_POLE"))
        ns.Print(ns.L("HELP_LURE"))
        ns.Print(ns.L("HELP_COMBATRESTORE"))
        ns.Print(ns.L("HELP_AUDIO"))
        ns.Print(ns.L("HELP_SOUNDS"))
        ns.Print(ns.L("HELP_SOUND_SET"))
        ns.Print(ns.L("HELP_SHIFTCLICK"))
        ns.Print(ns.L("HELP_SOFTTARGET"))
        ns.Print(ns.L("HELP_THRESHOLD"))
        ns.Print(ns.L("HELP_LANG"))
        ns.Print(ns.L("HELP_OPTIONS"))
    elseif cmd == "guide" or cmd == "zones" or cmd == "fish" or cmd == "guia" then
        if ns.GuideUI then
            local q = arg ~= "" and arg or nil
            if q or cmd == "fish" then
                ns.GuideUI:Show({
                    tab = (cmd == "fish") and "fish" or "zones",
                    search = q,
                })
            else
                ns.GuideUI:Toggle()
            end
        end
    elseif cmd == "map" then
        ToggleSetting("showWorldMapPanel", "TOGGLE_WORLD_MAP")
        if ns.GuideUI and ns.GuideUI.UpdateWorldMapPanel then
            ns.GuideUI:UpdateWorldMapPanel()
        end
    elseif cmd == "zonetooltip" then
        ToggleSetting("showZoneTooltip", "TOGGLE_ZONE_TOOLTIP")
    elseif cmd == "zoneinfo" then
        if ns.GuideLogic then
            local snap = ns.GuideLogic:GetPlayerSnapshot()
            local matched = ns.GuideLogic:FindCurrentZone(snap.mapID, snap.zoneName, snap.subZoneName)
            local matchedStr = matched and (matched.key .. " (" .. ns.GuideLogic:GetZoneDisplayName(matched) .. ")") or ns.L("STATUS_NONE")
            ns.Print(ns.L("MSG_ZONEINFO",
                tostring(snap.mapID or "nil"),
                (snap.zoneName and snap.zoneName ~= "") and snap.zoneName or "-",
                (snap.subZoneName and snap.subZoneName ~= "") and snap.subZoneName or "-",
                matchedStr))
        end
    elseif cmd == "status" then
        self:PrintStatus()
    elseif cmd == "swap" then
        ns.GearManager:ToggleCombatWeapons()
        ns.Engine:UpdateState()
    elseif cmd == "save" then
        if ns.GearManager:IsFishingPoleEquipped() then
            ns.Print(ns.L("MSG_SAVE_POLE_EQUIPPED"))
        else
            ns.GearManager:SaveCombatWeapons(true)
        end
    elseif cmd == "ui" then
        ToggleSetting("showButton", "TOGGLE_SHOW_BUTTON")
    elseif cmd == "lock" then
        ToggleSetting("lockButton", "TOGGLE_LOCK_BUTTON")
    elseif cmd == "pole" then
        ToggleSetting("autoEquipPole", "TOGGLE_AUTO_POLE")
    elseif cmd == "lure" then
        ToggleSetting("autoLure", "TOGGLE_AUTO_LURE")
    elseif cmd == "combatrestore" then
        ToggleSetting("restoreOnCombat", "TOGGLE_RESTORE_COMBAT")
    elseif cmd == "audio" then
        ToggleSetting("audioBoost", "TOGGLE_AUDIO_BOOST")
    elseif cmd == "sounds" then
        ToggleSetting("castSounds", "TOGGLE_CAST_SOUNDS")
    elseif cmd == "sound" then
        local which, val = string.match(arg or "", "^(%S+)%s+(%S.-)$")
        which = which and string.lower(which) or ""
        if (which == "cast" or which == "reel") and val and val ~= "" then
            local lowerVal = string.lower(val)
            local preset = ns.AudioAndCVars:GetPresetByKey(lowerVal)
            local storedVal = preset and preset.key or (tonumber(val) or val)
            if which == "cast" then
                ns.db.castSound = storedVal
                ns.Print(ns.L("MSG_SOUND_SET", ns.L("OPT_CAST_SOUND_LABEL"), ns.AudioAndCVars:GetSoundDisplayName(storedVal)))
            else
                ns.db.reelSound = storedVal
                ns.Print(ns.L("MSG_SOUND_SET", ns.L("OPT_REEL_SOUND_LABEL"), ns.AudioAndCVars:GetSoundDisplayName(storedVal)))
            end
            ns.AudioAndCVars:PlayConfiguredSound(storedVal, true)
            UI:RefreshLocalization()
        else
            ns.Print(ns.L("MSG_SOUND_USAGE"))
        end
    elseif cmd == "shiftclick" then
        ToggleSetting("shiftClickActions", "TOGGLE_SHIFT_CLICK")
    elseif cmd == "softtarget" then
        ToggleSetting("softTargetEnhance", "TOGGLE_SOFT_TARGET")
    elseif cmd == "threshold" then
        local num = tonumber(arg)
        if num and num >= 0 and num <= 600 then
            ns.db.lureThreshold = math.floor(num)
            ns.Print(ns.L("MSG_THRESHOLD_SET", ns.db.lureThreshold))
            ns.Engine:UpdateState()
        else
            ns.Print(ns.L("MSG_THRESHOLD_USAGE"))
        end
    elseif cmd == "lang" or cmd == "locale" or cmd == "idioma" then
        local target = arg ~= "" and arg or (ns.GetLocale() == "en" and "es" or "en")
        local applied = ns.SetLocale(target)
        if applied then
            local nameKey = applied == "es" and "LANG_NAME_ES" or "LANG_NAME_EN"
            ns.Print(ns.L("MSG_LANG_SET", ns.L(nameKey)))
        else
            ns.Print(ns.L("MSG_LANG_USAGE"))
        end
    elseif cmd == "options" or cmd == "config" then
        self:OpenOptions()
    else
        ns.Print(ns.L("MSG_UNKNOWN_CMD", cmd))
    end
end

function UI:Init()
    if self.initialized then
        return
    end
    self:InitFloatingButton()
    self:InitOptionsPanel()

    _G.SLASH_FISHY1 = "/fishy"
    _G.SlashCmdList["FISHY"] = function(msg)
        UI:HandleSlashCommand(msg)
    end

    self.initialized = true
    self:Refresh()
end
