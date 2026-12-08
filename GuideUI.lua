local _, ns = ...

local GuideUI = {
    initialized = false,
    frame = nil,
    worldMapPanel = nil,
    activeTab = "recommended",
    continentFilter = "all",
    factionOnly = false,
    fishCategory = "all",
    searchText = "",
    selectedKey = nil,
    masterItems = {},
    masterRows = {},
    detailWidgets = {
        headers = {},
        lines = {},
        fishButtons = {},
        actionButtons = {},
    },
    detailY = -4,
}
ns.GuideUI = GuideUI

local TAB_DEFS = {
    { key = "recommended", labelKey = "GUIDE_TAB_RECOMMENDED" },
    { key = "zones",       labelKey = "GUIDE_TAB_ZONES" },
    { key = "fish",        labelKey = "GUIDE_TAB_FISH" },
    { key = "progression", labelKey = "GUIDE_TAB_PROGRESSION" },
}

local ZONE_FILTER_DEFS = {
    { key = "all",      labelKey = "GUIDE_FILTER_ALL" },
    { key = "kalimdor", labelKey = "GUIDE_FILTER_KALIMDOR" },
    { key = "ek",       labelKey = "GUIDE_FILTER_EK" },
    { key = "forever",  labelKey = "GUIDE_FILTER_FOREVER" },
    { key = "dungeon",  labelKey = "GUIDE_FILTER_DUNGEON" },
}

local FISH_CAT_DEFS = {
    { key = "all",      labelKey = "GUIDE_CAT_ALL" },
    { key = "cooking",  labelKey = "GUIDE_CAT_COOKING" },
    { key = "alchemy",  labelKey = "GUIDE_CAT_ALCHEMY" },
    { key = "quest",    labelKey = "GUIDE_CAT_QUEST" },
    { key = "forever",  labelKey = "GUIDE_CAT_FOREVER" },
    { key = "seasonal", labelKey = "GUIDE_CAT_SEASONAL" },
}

local function ApplySimpleBackdrop(frame, bgR, bgG, bgB, bgA, borderR, borderG, borderB, borderA)
    local border = frame:CreateTexture(nil, "BACKGROUND")
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    border:SetColorTexture(borderR or 0.18, borderG or 0.72, borderB or 0.90, borderA or 0.9)

    local bg = frame:CreateTexture(nil, "BORDER")
    bg:SetAllPoints()
    bg:SetColorTexture(bgR or 0.06, bgG or 0.07, bgB or 0.10, bgA or 0.94)
    return bg, border
end

local function SafeSetTextColor(fs, r, g, b, a)
    if fs and fs.SetTextColor then
        fs:SetTextColor(r, g, b, a or 1)
    end
end

local function ColorToHex(color)
    local r = math.max(0, math.min(1, (color and color[1]) or 1))
    local g = math.max(0, math.min(1, (color and color[2]) or 1))
    local b = math.max(0, math.min(1, (color and color[3]) or 1))
    return string.format("%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

local function HideWorldMapTooltipIfOwned(owner)
    if _G.GameTooltip and (not _G.GameTooltip.IsOwned or _G.GameTooltip:IsOwned(owner)) then
        _G.GameTooltip:Hide()
    end
end

local function SafeSetEnabled(btn, enabled)
    if not btn then
        return
    end
    if enabled and btn.Enable then
        btn:Enable()
    elseif not enabled and btn.Disable then
        btn:Disable()
    elseif btn.SetEnabled then
        btn:SetEnabled(enabled and true or false)
    end
end

function GuideUI:ResetDetailPool()
    self.detailY = -6
    for _, pool in pairs(self.detailWidgets) do
        for _, w in ipairs(pool) do
            w.inUse = false
            if w.Hide then
                w:Hide()
            end
        end
    end
end

function GuideUI:AcquireFontString(poolName, fontObj)
    local pool = self.detailWidgets[poolName]
    for _, fs in ipairs(pool) do
        if not fs.inUse then
            fs.inUse = true
            fs:Show()
            return fs
        end
    end
    local fs = self.detailChild:CreateFontString(nil, "ARTWORK", fontObj or "GameFontHighlightSmall")
    if fs.SetJustifyH then
        fs:SetJustifyH("LEFT")
    end
    if fs.SetWordWrap then
        fs:SetWordWrap(true)
    end
    fs.inUse = true
    table.insert(pool, fs)
    return fs
end

function GuideUI:AddDetailHeader(text, r, g, b)
    local fs = self:AcquireFontString("headers", "GameFontNormal")
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", self.detailChild, "TOPLEFT", 6, self.detailY)
    fs:SetWidth(345)
    fs:SetText(text or "")
    SafeSetTextColor(fs, r or 0.25, g or 0.85, b or 1.0)
    self.detailY = self.detailY - 18
    return fs
end

function GuideUI:AddDetailLine(text, r, g, b, indent)
    local fs = self:AcquireFontString("lines", "GameFontHighlightSmall")
    local xOff = 8 + (indent or 0)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", self.detailChild, "TOPLEFT", xOff, self.detailY)
    fs:SetWidth(345 - (indent or 0))
    fs:SetText(text or "")
    SafeSetTextColor(fs, r or 0.92, g or 0.92, b or 0.92)
    local linesApprox = math.max(1, math.ceil(string.len(text or "") / 46))
    self.detailY = self.detailY - (linesApprox * 13 + 4)
    return fs
end

function GuideUI:AcquireFishButton()
    local pool = self.detailWidgets.fishButtons
    for _, btn in ipairs(pool) do
        if not btn.inUse then
            btn.inUse = true
            btn:Show()
            return btn
        end
    end

    local btn = _G.CreateFrame("Button", nil, self.detailChild)
    btn:SetSize(340, 24)

    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(0.2, 0.75, 0.95, 0.16)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(18, 18)
    icon:SetPoint("LEFT", 2, 0)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    btn.icon = icon

    local label = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    label:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    label:SetPoint("RIGHT", btn, "RIGHT", -4, 0)
    if label.SetJustifyH then
        label:SetJustifyH("LEFT")
    end
    btn.label = label

    btn:SetScript("OnEnter", function(selfBtn)
        if not _G.GameTooltip or not selfBtn.fishData then
            return
        end
        local fish = selfBtn.fishData
        _G.GameTooltip:SetOwner(selfBtn, "ANCHOR_RIGHT")
        if fish.itemID and _G.GameTooltip.SetItemByID then
            _G.GameTooltip:SetItemByID(fish.itemID)
        else
            _G.GameTooltip:AddLine(ns.GuideLogic:GetFishDisplayName(fish), 0.3, 0.85, 1.0)
        end
        local loc = ns.GetLocale()
        local note = (loc == "es") and (fish.noteEs or fish.noteEn) or (fish.noteEn or fish.noteEs)
        if note and note ~= "" then
            _G.GameTooltip:AddLine(" ")
            _G.GameTooltip:AddLine(note, 0.85, 0.85, 0.85, true)
        end
        if fish.timeEn or fish.timeEs then
            local tStr = (loc == "es") and (fish.timeEs or fish.timeEn) or (fish.timeEn or fish.timeEs)
            _G.GameTooltip:AddLine(tStr, 1.0, 0.82, 0.25, true)
        end
        if fish.itemID then
            _G.GameTooltip:AddLine(ns.L("GUIDE_SHIFT_CLICK_HINT"), 0.55, 0.85, 1.0)
        end
        _G.GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        if _G.GameTooltip then
            _G.GameTooltip:Hide()
        end
    end)

    btn:SetScript("OnClick", function(selfBtn)
        local fish = selfBtn.fishData
        if not fish then
            return
        end
        if _G.IsShiftKeyDown and _G.IsShiftKeyDown() and fish.itemID and _G.ChatEdit_InsertLink then
            local link = ns.API.GetItemLink(fish.itemID)
            if link then
                _G.ChatEdit_InsertLink(link)
                return
            end
        end
        if selfBtn.onClickFn then
            selfBtn.onClickFn()
        end
    end)

    btn.inUse = true
    table.insert(pool, btn)
    return btn
end

function GuideUI:AddFishRow(fishKey, fish, snapshot, badgeText, onClickFn)
    local btn = self:AcquireFishButton()
    btn:ClearAllPoints()
    btn:SetPoint("TOPLEFT", self.detailChild, "TOPLEFT", 8, self.detailY)
    btn.fishData = fish
    btn.fishKey = fishKey
    btn.onClickFn = onClickFn

    btn.icon:SetTexture(ns.GuideLogic:GetFishIcon(fish))

    local name = ns.GuideLogic:GetFishDisplayName(fish)
    local suffix = ""
    if ns.GuideLogic:IsFishUsefulForCooking(fish, snapshot.cookingSkill) then
        suffix = suffix .. " |cff33ff66" .. ns.L("TT_ZONE_COOK_TAG") .. "|r"
    end
    if badgeText and badgeText ~= "" then
        suffix = suffix .. " |cff99ccff(" .. badgeText .. ")|r"
    end
    btn.label:SetText(name .. suffix)
    self.detailY = self.detailY - 24
    return btn
end

function GuideUI:AddActionButton(labelText, onClickFn, r, g, b)
    local pool = self.detailWidgets.actionButtons
    local btn = nil
    for _, candidate in ipairs(pool) do
        if not candidate.inUse then
            btn = candidate
            btn.inUse = true
            btn:Show()
            break
        end
    end
    if not btn then
        btn = _G.CreateFrame("Button", nil, self.detailChild)
        btn:SetSize(338, 22)
        local bg = btn:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.12, 0.22, 0.30, 0.85)
        btn.bg = bg

        local hl = btn:CreateTexture(nil, "HIGHLIGHT")
        hl:SetAllPoints()
        hl:SetColorTexture(0.25, 0.80, 1.0, 0.22)

        local label = btn:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        label:SetPoint("LEFT", 6, 0)
        label:SetPoint("RIGHT", -6, 0)
        if label.SetJustifyH then
            label:SetJustifyH("LEFT")
        end
        btn.label = label
        btn.inUse = true
        table.insert(pool, btn)
    end

    btn:ClearAllPoints()
    btn:SetPoint("TOPLEFT", self.detailChild, "TOPLEFT", 8, self.detailY)
    btn.label:SetText(labelText or "")
    SafeSetTextColor(btn.label, r or 0.75, g or 0.92, b or 1.0)
    btn:SetScript("OnClick", onClickFn)
    self.detailY = self.detailY - 24
    return btn
end

function GuideUI:GetMasterRow(index)
    local row = self.masterRows[index]
    if row then
        row:Show()
        return row
    end

    row = _G.CreateFrame("Button", nil, self.masterChild)
    row:SetSize(222, 34)
    row:SetPoint("TOPLEFT", self.masterChild, "TOPLEFT", 2, -((index - 1) * 36 + 2))

    local bg = row:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.10, 0.12, 0.16, 0.85)
    row.bg = bg

    local hl = row:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(0.2, 0.75, 0.95, 0.18)

    local title = row:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", 6, -4)
    title:SetPoint("RIGHT", -6, 0)
    if title.SetJustifyH then
        title:SetJustifyH("LEFT")
    end
    row.title = title

    local sub = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("BOTTOMLEFT", 6, 4)
    sub:SetPoint("RIGHT", -6, 0)
    if sub.SetJustifyH then
        sub:SetJustifyH("LEFT")
    end
    row.sub = sub

    row:SetScript("OnClick", function(selfBtn)
        if selfBtn.itemKey then
            GuideUI.selectedKey = selfBtn.itemKey
            GuideUI:RenderSelection()
        end
    end)

    self.masterRows[index] = row
    return row
end

function GuideUI:RenderZoneDetail(zone, snapshot)
    local eval = ns.GuideLogic:EvaluateZone(zone, snapshot)
    local loc = ns.GetLocale()
    local zoneName = ns.GuideLogic:GetZoneDisplayName(zone)

    self:AddDetailHeader(zoneName, 0.25, 0.90, 1.0)
    local meta = string.format("%s | Lvl %s | %s",
        tostring(zone.faction or "Neutral"),
        tostring(zone.levelRange or "-"),
        ns.L("GUIDE_REQ_SKILL", zone.minSkill or 1, zone.noGetaway or 1))
    self:AddDetailLine(meta, 0.85, 0.85, 0.85)
    self:AddDetailLine(eval.statusText, eval.color[1], eval.color[2], eval.color[3])

    if eval.hasCookingSynergy then
        self.detailY = self.detailY - 4
        self:AddDetailHeader(ns.L("GUIDE_SECTION_COOKING"), 0.3, 1.0, 0.45)
        for _, m in ipairs(eval.cookingMatches) do
            local recipe = (loc == "es") and m.fish.cookingSkill.recipeEs or m.fish.cookingSkill.recipeEn
            self:AddDetailLine(string.format("%s -> %s (%d-%d)",
                ns.GuideLogic:GetFishDisplayName(m.fish), recipe,
                m.fish.cookingSkill.req or 1, m.fish.cookingSkill.maxUseful or 300), 0.75, 1.0, 0.75, 4)
        end
    end

    if zone.openWater and #zone.openWater > 0 then
        self.detailY = self.detailY - 4
        self:AddDetailHeader(ns.L("GUIDE_SECTION_OPEN_WATER"), 0.4, 0.85, 1.0)
        for _, fKey in ipairs(zone.openWater) do
            local fish = ns.FISH_CATALOG[fKey]
            if fish then
                self:AddFishRow(fKey, fish, snapshot, nil, function()
                    GuideUI:Show({ tab = "fish", selectedKey = fKey })
                end)
            end
        end
    end

    if zone.pools and #zone.pools > 0 then
        self.detailY = self.detailY - 4
        self:AddDetailHeader(ns.L("GUIDE_SECTION_POOLS"), 1.0, 0.82, 0.25)
        for _, fKey in ipairs(zone.pools) do
            local fish = ns.FISH_CATALOG[fKey]
            if fish then
                self:AddFishRow(fKey, fish, snapshot, ns.L("GUIDE_POOL_TAG"), function()
                    GuideUI:Show({ tab = "fish", selectedKey = fKey })
                end)
            end
        end
    end

    if zone.spots and #zone.spots > 0 then
        self.detailY = self.detailY - 4
        self:AddDetailHeader(ns.L("GUIDE_SECTION_SPOTS"), 0.35, 0.95, 0.75)
        for _, spot in ipairs(zone.spots) do
            local spotName = (loc == "es") and (spot.es or spot.en) or (spot.en or spot.es)
            local spotText = string.format("%s (%.1f, %.1f)", spotName, spot.x or 0, spot.y or 0)
            local targetMap = spot.mapID or zone.mapID
            self:AddActionButton(spotText, function()
                ns.GuideLogic:SetWaypoint(targetMap, spot.x, spot.y, spotName, zoneName)
            end, 0.75, 0.95, 1.0)
        end
        self:AddDetailLine(ns.L("GUIDE_CLICK_WAYPOINT_HINT"), 0.65, 0.65, 0.65)
    end

    if zone.notes then
        local noteText = (loc == "es") and (zone.notes.es or zone.notes.en) or (zone.notes.en or zone.notes.es)
        if noteText and noteText ~= "" then
            self.detailY = self.detailY - 4
            self:AddDetailHeader(ns.L("GUIDE_SECTION_NOTES"), 1.0, 0.85, 0.4)
            self:AddDetailLine(noteText, 0.9, 0.9, 0.9)
        end
    end
end

function GuideUI:RenderFishDetail(entry, snapshot)
    local fish = entry.fish
    local loc = ns.GetLocale()
    local fishName = ns.GuideLogic:GetFishDisplayName(fish)

    self:AddDetailHeader(fishName, 0.25, 0.90, 1.0)
    self:AddFishRow(entry.key, fish, snapshot, nil, nil)

    if fish.cookingSkill then
        self.detailY = self.detailY - 4
        self:AddDetailHeader(ns.L("GUIDE_SECTION_COOKING"), 0.3, 1.0, 0.45)
        local recipe = (loc == "es") and fish.cookingSkill.recipeEs or fish.cookingSkill.recipeEn
        self:AddDetailLine(string.format("%s (%d - %d)", recipe, fish.cookingSkill.req or 1, fish.cookingSkill.maxUseful or 300), 0.85, 1.0, 0.85)
    end

    if fish.timeEn or fish.timeEs then
        local timeStr = (loc == "es") and (fish.timeEs or fish.timeEn) or (fish.timeEn or fish.timeEs)
        self:AddDetailLine(timeStr, 1.0, 0.82, 0.25)
    end

    local note = (loc == "es") and (fish.noteEs or fish.noteEn) or (fish.noteEn or fish.noteEs)
    if note and note ~= "" then
        self.detailY = self.detailY - 4
        self:AddDetailHeader(ns.L("GUIDE_SECTION_NOTES"), 1.0, 0.85, 0.4)
        self:AddDetailLine(note, 0.9, 0.9, 0.9)
    end

    self.detailY = self.detailY - 4
    self:AddDetailHeader(ns.L("GUIDE_SECTION_CAUGHT_IN"), 0.4, 0.85, 1.0)
    for _, link in ipairs(entry.zones or {}) do
        local z = link.zone
        local eval = ns.GuideLogic:EvaluateZone(z, snapshot)
        local waterTags = {}
        if link.isOpen then table.insert(waterTags, ns.L("GUIDE_OPEN_TAG")) end
        if link.isPool then table.insert(waterTags, ns.L("GUIDE_POOL_TAG")) end
        local btnText = string.format("%s [%s] (%d/%d) - %s",
            ns.GuideLogic:GetZoneDisplayName(z),
            table.concat(waterTags, "+"),
            z.minSkill or 1,
            z.noGetaway or 1,
            eval.statusText)
        self:AddActionButton(btnText, function()
            GuideUI:SelectZone(z.key)
        end, eval.color[1], eval.color[2], eval.color[3])
    end
end

function GuideUI:RenderProgressionDetail(sectionKey)
    local loc = ns.GetLocale()
    local prog = ns.FISHING_PROGRESSION or {}

    if sectionKey == "milestones" then
        self:AddDetailHeader(ns.L("GUIDE_SECTION_MILESTONES"), 0.25, 0.90, 1.0)
        for _, m in ipairs(prog.milestones or {}) do
            local title = (loc == "es") and m.titleEs or m.titleEn
            local detail = (loc == "es") and m.detailEs or m.detailEn
            self.detailY = self.detailY - 4
            self:AddDetailHeader(string.format("%s (%s | Lvl %s)", title, m.skill, m.reqLevel), 1.0, 0.85, 0.25)
            self:AddDetailLine(detail, 0.92, 0.92, 0.92)
            if m.x and m.y then
                local spotName = (loc == "es") and m.spotNameEs or m.spotNameEn
                self:AddActionButton(string.format("%s (%.1f, %.1f)", spotName, m.x, m.y), function()
                    ns.GuideLogic:SetWaypoint(m.mapID, m.x, m.y, spotName, title)
                end, 0.75, 0.95, 1.0)
            end
        end
    elseif sectionKey == "trainers" then
        self:AddDetailHeader(ns.L("GUIDE_SECTION_TRAINERS"), 0.25, 0.90, 1.0)
        self:AddDetailLine(ns.L("GUIDE_CLICK_WAYPOINT_HINT"), 0.65, 0.65, 0.65)
        for _, t in ipairs(prog.trainers or {}) do
            local zName = (loc == "es") and t.zoneEs or t.zoneEn
            local badge = t.forever and (" [" .. ns.L("GUIDE_FOREVER_BADGE") .. "]") or ""
            local label = string.format("%s (%s) - %s (%.1f, %.1f)%s", t.name, t.faction, zName, t.x, t.y, badge)
            local r, g, b = 0.8, 0.92, 1.0
            if t.faction == "Alliance" then
                r, g, b = 0.45, 0.75, 1.0
            elseif t.faction == "Horde" then
                r, g, b = 1.0, 0.45, 0.45
            elseif t.forever then
                r, g, b = 0.35, 1.0, 0.65
            end
            self:AddActionButton(label, function()
                ns.GuideLogic:SetWaypoint(t.mapID, t.x, t.y, t.name, zName)
            end, r, g, b)
        end
    else
        self:AddDetailHeader(ns.L("GUIDE_SECTION_CAMPS"), 0.35, 1.0, 0.65)
        for _, c in ipairs(prog.camps or {}) do
            local title = (loc == "es") and c.titleEs or c.titleEn
            local unlock = (loc == "es") and c.unlockEs or c.unlockEn
            local mats = (loc == "es") and c.matsEs or c.matsEn
            local effect = (loc == "es") and c.effectEs or c.effectEn
            self.detailY = self.detailY - 4
            self:AddDetailHeader(title, 1.0, 0.85, 0.25)
            self:AddDetailLine(unlock, 0.85, 0.92, 1.0)
            self:AddDetailLine(mats, 0.95, 0.95, 0.75)
            self:AddDetailLine(effect, 0.75, 1.0, 0.75)
            if c.x and c.y then
                self:AddActionButton(string.format("Zephras Isle (%.1f, %.1f)", c.x, c.y), function()
                    ns.GuideLogic:SetWaypoint(c.mapID, c.x, c.y, title, "Zephras Isle")
                end, 0.75, 0.95, 1.0)
            end
        end
    end
end

function GuideUI:RenderSelection()
    if not self.initialized then
        return
    end
    local snapshot = ns.GuideLogic:GetPlayerSnapshot()
    self:ResetDetailPool()

    for _, row in ipairs(self.masterRows) do
        if row:IsShown() then
            if row.itemKey == self.selectedKey then
                row.bg:SetColorTexture(0.16, 0.36, 0.48, 0.95)
            else
                row.bg:SetColorTexture(0.10, 0.12, 0.16, 0.85)
            end
        end
    end

    local selectedItem = nil
    for _, item in ipairs(self.masterItems) do
        if item.key == self.selectedKey then
            selectedItem = item
            break
        end
    end

    if not selectedItem then
        self:AddDetailLine(ns.L("GUIDE_NO_RESULTS"), 0.75, 0.75, 0.75)
    elseif self.activeTab == "recommended" or self.activeTab == "zones" then
        self:RenderZoneDetail(selectedItem.zone, snapshot)
    elseif self.activeTab == "fish" then
        self:RenderFishDetail(selectedItem, snapshot)
    elseif self.activeTab == "progression" then
        self:RenderProgressionDetail(selectedItem.key)
    end

    if self.detailChild and self.detailChild.SetHeight then
        self.detailChild:SetHeight(math.max(320, math.abs(self.detailY) + 16))
    end
    if self.detailScroll and self.detailScroll.SetVerticalScroll then
        self.detailScroll:SetVerticalScroll(0)
    end
end

function GuideUI:Refresh()
    if not self.initialized then
        return
    end
    local snapshot = ns.GuideLogic:GetPlayerSnapshot()
    local cookText = snapshot.cookingSkill and tostring(snapshot.cookingSkill) or ns.L("TT_NOT_LEARNED")
    self.skillSummary:SetText(ns.L("GUIDE_SKILL_SUMMARY",
        snapshot.baseSkill, snapshot.fishingMod, snapshot.projectedSkill, cookText))

    for _, tabDef in ipairs(TAB_DEFS) do
        local tabBtn = self.tabButtons[tabDef.key]
        if tabBtn then
            tabBtn:SetText(ns.L(tabDef.labelKey))
            SafeSetEnabled(tabBtn, self.activeTab ~= tabDef.key)
        end
    end

    -- Show/hide contextual filter rows
    for _, btn in ipairs(self.zoneFilterButtons) do
        if self.activeTab == "zones" then
            btn:Show()
            SafeSetEnabled(btn, self.continentFilter ~= btn.filterKey)
        else
            btn:Hide()
        end
    end
    if self.factionFilterBtn then
        if self.activeTab == "zones" then
            self.factionFilterBtn:Show()
            self.factionFilterBtn:SetText((self.factionOnly and "* " or "") .. ns.L("GUIDE_FILTER_MY_FACTION"))
        else
            self.factionFilterBtn:Hide()
        end
    end
    for _, btn in ipairs(self.fishFilterButtons) do
        if self.activeTab == "fish" then
            btn:Show()
            SafeSetEnabled(btn, self.fishCategory ~= btn.filterKey)
        else
            btn:Hide()
        end
    end

    local items = {}
    if self.activeTab == "recommended" then
        local recs = ns.GuideLogic:GetRecommendedZones(snapshot, self.searchText)
        for _, r in ipairs(recs) do
            table.insert(items, {
                key = r.zone.key,
                zone = r.zone,
                eval = r.eval,
            })
        end
    elseif self.activeTab == "zones" then
        local zones = ns.GuideLogic:QueryZones({
            continent = self.continentFilter,
            factionOnly = self.factionOnly,
            search = self.searchText,
        }, snapshot)
        for _, z in ipairs(zones) do
            table.insert(items, {
                key = z.zone.key,
                zone = z.zone,
                eval = z.eval,
            })
        end
    elseif self.activeTab == "fish" then
        items = ns.GuideLogic:QueryFish({
            category = self.fishCategory,
            search = self.searchText,
        }, snapshot)
    elseif self.activeTab == "progression" then
        items = {
            { key = "milestones", title = ns.L("GUIDE_SECTION_MILESTONES"), sub = "1 - 300 & Extravaganza" },
            { key = "trainers",   title = ns.L("GUIDE_SECTION_TRAINERS"),   sub = "Alliance / Horde / Forever" },
            { key = "camps",      title = ns.L("GUIDE_SECTION_CAMPS"),      sub = "Fish Bowl / Rack / Hut" },
        }
    end

    self.masterItems = items

    -- Hide previously allocated master rows first
    for _, r in ipairs(self.masterRows) do
        r:Hide()
    end

    local foundSelected = false
    for idx, item in ipairs(items) do
        local row = self:GetMasterRow(idx)
        row.itemKey = item.key
        if item.key == self.selectedKey then
            foundSelected = true
        end

        if self.activeTab == "recommended" or self.activeTab == "zones" then
            local z = item.zone
            local ev = item.eval
            local badges = {}
            if z.forever then table.insert(badges, ns.L("GUIDE_FOREVER_BADGE")) end
            if ev.hasCookingSynergy then table.insert(badges, ns.L("GUIDE_COOK_SYNERGY_BADGE")) end
            local badgeStr = (#badges > 0) and (" [" .. table.concat(badges, "/") .. "]") or ""
            row.title:SetText(ns.GuideLogic:GetZoneDisplayName(z) .. badgeStr)
            SafeSetTextColor(row.title, ev.color[1], ev.color[2], ev.color[3])
            row.sub:SetText(string.format("%d/%d - %s", z.minSkill or 1, z.noGetaway or 1, ev.statusText))
            SafeSetTextColor(row.sub, 0.80, 0.80, 0.80)
        elseif self.activeTab == "fish" then
            row.title:SetText(item.displayName .. (item.usefulForCooking and (" " .. ns.L("TT_ZONE_COOK_TAG")) or ""))
            if item.usefulForCooking then
                SafeSetTextColor(row.title, 0.3, 1.0, 0.45)
            else
                SafeSetTextColor(row.title, 0.95, 0.95, 0.95)
            end
            row.sub:SetText(string.format("%d zones", #(item.zones or {})))
            SafeSetTextColor(row.sub, 0.72, 0.78, 0.85)
        else
            row.title:SetText(item.title)
            SafeSetTextColor(row.title, 0.3, 0.88, 1.0)
            row.sub:SetText(item.sub)
            SafeSetTextColor(row.sub, 0.80, 0.80, 0.80)
        end
    end

    if self.masterChild and self.masterChild.SetHeight then
        self.masterChild:SetHeight(math.max(300, #items * 36 + 8))
    end

    if not foundSelected then
        self.selectedKey = items[1] and items[1].key or nil
    end

    self:RenderSelection()
end

function GuideUI:SelectTab(tabKey)
    self.activeTab = tabKey or "recommended"
    if ns.db then
        ns.db.guideLastTab = self.activeTab
    end
    self.selectedKey = nil
    self:Refresh()
end

function GuideUI:SelectZone(zoneKey)
    self.activeTab = "zones"
    self.continentFilter = "all"
    self.factionOnly = false
    self.searchText = ""
    if self.searchBox and self.searchBox.SetText then
        self.searchBox:SetText("")
    end
    self.selectedKey = zoneKey
    if ns.db then
        ns.db.guideLastTab = "zones"
    end
    self:Refresh()
end

function GuideUI:Show(opts)
    if not self.initialized then
        self:Init()
    end
    if not self.frame then
        return
    end
    if type(opts) == "table" then
        if opts.tab then
            self.activeTab = opts.tab
            if ns.db then
                ns.db.guideLastTab = opts.tab
            end
        end
        if opts.search ~= nil then
            self.searchText = tostring(opts.search)
            if self.searchBox and self.searchBox.SetText then
                self.searchBox:SetText(self.searchText)
            end
        elseif opts.zoneKey or opts.selectedKey then
            self.searchText = ""
            if self.searchBox and self.searchBox.SetText then
                self.searchBox:SetText("")
            end
            if opts.zoneKey then
                self.continentFilter = "all"
                self.factionOnly = false
            elseif opts.tab == "fish" then
                self.fishCategory = "all"
            end
        end
        if opts.zoneKey then
            self.selectedKey = opts.zoneKey
        elseif opts.selectedKey then
            self.selectedKey = opts.selectedKey
        end
    end
    self.frame:Show()
    self:Refresh()
end

function GuideUI:Hide()
    if self.frame then
        self.frame:Hide()
    end
end

function GuideUI:Toggle()
    if not self.initialized then
        self:Init()
    end
    if not self.frame then
        return
    end
    if self.frame:IsShown() then
        self:Hide()
    else
        self:Show()
    end
end

function GuideUI:RefreshLocalization()
    if not self.initialized then
        return
    end
    if self.titleText then
        self.titleText:SetText(ns.L("GUIDE_TITLE"))
    end
    if self.currentZoneBtn then
        self.currentZoneBtn:SetText(ns.L("GUIDE_CURRENT_ZONE_BTN"))
    end
    for _, btn in ipairs(self.zoneFilterButtons) do
        btn:SetText(ns.L(btn.labelKey))
    end
    for _, btn in ipairs(self.fishFilterButtons) do
        btn:SetText(ns.L(btn.labelKey))
    end
    self:Refresh()
    self:UpdateWorldMapPanel()
end

function GuideUI:OnContextChanged()
    if not self.worldMapPanel and _G.WorldMapFrame then
        self:InitWorldMapPanel()
    end
    if self.frame and self.frame.IsShown and self.frame:IsShown() then
        self:Refresh()
    end
    self:UpdateWorldMapPanel()
end

function GuideUI:ShowWorldMapTooltip(owner)
    if not _G.GameTooltip or not self.mapZone or not self.mapEval then
        return
    end
    local zone = self.mapZone
    local eval = self.mapEval
    _G.GameTooltip:SetOwner(owner or self.worldMapPanel, "ANCHOR_TOPLEFT", 0, 4)
    _G.GameTooltip:AddDoubleLine(ns.GuideLogic:GetZoneDisplayName(zone), "Fishy", 1.0, 0.82, 0.0, 0.25, 0.85, 1.0)
    _G.GameTooltip:AddLine(ns.L("GUIDE_REQ_SKILL", zone.minSkill or 1, zone.noGetaway or 1), 0.9, 0.9, 0.9)
    _G.GameTooltip:AddLine(eval.statusText, eval.color[1], eval.color[2], eval.color[3])

    if self.mapTopFish and #self.mapTopFish > 0 then
        _G.GameTooltip:AddLine(" ")
        _G.GameTooltip:AddLine(ns.L("TT_ZONE_FISH"), 0.75, 0.75, 0.75)
        for _, entry in ipairs(self.mapTopFish) do
            local name = ns.GuideLogic:GetFishDisplayName(entry.fish)
            if entry.usefulForCooking then
                name = name .. " " .. ns.L("TT_ZONE_COOK_TAG")
                _G.GameTooltip:AddLine("  - " .. name, 1.0, 0.82, 0.25)
            else
                _G.GameTooltip:AddLine("  - " .. name, 0.95, 0.92, 0.80)
            end
        end
    end

    _G.GameTooltip:AddLine(" ")
    _G.GameTooltip:AddLine(ns.L("MAP_TOOLTIP_CLICK_HINT"), 0.55, 0.85, 1.0)
    _G.GameTooltip:Show()
end

function GuideUI:UpdateWorldMapPanel()
    local panel = self.worldMapPanel
    if not panel then
        return
    end
    if not (ns.db and ns.db.showWorldMapPanel) then
        self.mapZone = nil
        self.mapEval = nil
        self.mapTopFish = nil
        self.mapZoneKey = nil
        HideWorldMapTooltipIfOwned(panel)
        panel:Hide()
        return
    end
    if _G.WorldMapFrame and _G.WorldMapFrame.IsShown and not _G.WorldMapFrame:IsShown() then
        self.mapZone = nil
        self.mapEval = nil
        self.mapTopFish = nil
        self.mapZoneKey = nil
        HideWorldMapTooltipIfOwned(panel)
        panel:Hide()
        return
    end

    local mapID = _G.WorldMapFrame and _G.WorldMapFrame.GetMapID and _G.WorldMapFrame:GetMapID() or nil
    local mapInfo = mapID and ns.API.GetMapInfo(mapID) or nil
    local zone = ns.GuideLogic:FindCurrentZone(mapID, mapInfo and mapInfo.name or "", "")
    if not zone then
        self.mapZone = nil
        self.mapEval = nil
        self.mapTopFish = nil
        self.mapZoneKey = nil
        HideWorldMapTooltipIfOwned(panel)
        panel:Hide()
        return
    end

    local snap = ns.GuideLogic:GetPlayerSnapshot()
    local eval = ns.GuideLogic:EvaluateZone(zone, snap)
    local topFish = ns.GuideLogic:GetTopFishForZone(zone, snap, 5)

    self.mapZoneKey = zone.key
    self.mapZone = zone
    self.mapEval = eval
    self.mapTopFish = topFish

    local minSkill = zone.minSkill or 1
    local noGetaway = zone.noGetaway or minSkill
    local rangeText = (minSkill == noGetaway) and tostring(noGetaway) or string.format("%d-%d", minSkill, noGetaway)
    self.mapBadgeText:SetText(string.format("|cff40d8ffFishy|r |cff%s%s|r", ColorToHex(eval.color), rangeText))

    local textWidth = (self.mapBadgeText.GetStringWidth and self.mapBadgeText:GetStringWidth()) or 0
    local width = (textWidth > 0) and math.max(92, math.ceil(textWidth) + 31) or 112
    panel:SetSize(width, 22)

    if self.mapBorder and self.mapBorder.SetColorTexture then
        self.mapBorder:SetColorTexture(eval.color[1], eval.color[2], eval.color[3], self.mapHovered and 0.98 or 0.72)
    end

    panel:Show()
    if _G.GameTooltip and _G.GameTooltip.IsOwned and _G.GameTooltip:IsOwned(panel) then
        self:ShowWorldMapTooltip(panel)
    end
end

function GuideUI:InitWorldMapPanel()
    if not (_G.CreateFrame and _G.WorldMapFrame) then
        return
    end

    local panel = _G.CreateFrame("Button", "FishyWorldMapPanel", _G.WorldMapFrame)
    panel:SetSize(112, 22)
    local anchor = _G.WorldMapFrame.ScrollContainer or _G.WorldMapFrame
    panel:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT", 8, 8)
    if panel.SetFrameStrata then
        panel:SetFrameStrata("HIGH")
    end
    if panel.SetFrameLevel and anchor.GetFrameLevel then
        panel:SetFrameLevel((anchor:GetFrameLevel() or 1) + 20)
    end
    if panel.RegisterForClicks then
        panel:RegisterForClicks("LeftButtonUp")
    end
    local bg, border = ApplySimpleBackdrop(panel, 0.05, 0.06, 0.09, 0.82, 0.18, 0.78, 0.95, 0.72)
    self.mapBg = bg
    self.mapBorder = border
    panel:Hide()

    local hoverTex = panel:CreateTexture(nil, "OVERLAY")
    hoverTex:SetAllPoints()
    hoverTex:SetColorTexture(1, 1, 1, 0.08)
    hoverTex:Hide()

    local icon = panel:CreateTexture(nil, "ARTWORK")
    icon:SetSize(14, 14)
    icon:SetPoint("LEFT", panel, "LEFT", 5, 0)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetTexture(ns.API.GetFishingSpellIcon())

    local badgeText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    badgeText:SetPoint("LEFT", icon, "RIGHT", 5, 0)
    if badgeText.SetJustifyH then badgeText:SetJustifyH("LEFT") end
    self.mapBadgeText = badgeText

    panel:SetScript("OnEnter", function(selfBtn)
        GuideUI.mapHovered = true
        hoverTex:Show()
        if GuideUI.mapBorder and GuideUI.mapBorder.SetColorTexture then
            local c = (GuideUI.mapEval and GuideUI.mapEval.color) or { 0.18, 0.78, 0.95 }
            GuideUI.mapBorder:SetColorTexture(c[1], c[2], c[3], 0.98)
        end
        GuideUI:ShowWorldMapTooltip(selfBtn)
    end)
    panel:SetScript("OnLeave", function(selfBtn)
        GuideUI.mapHovered = false
        hoverTex:Hide()
        if GuideUI.mapBorder and GuideUI.mapBorder.SetColorTexture then
            local c = (GuideUI.mapEval and GuideUI.mapEval.color) or { 0.18, 0.78, 0.95 }
            GuideUI.mapBorder:SetColorTexture(c[1], c[2], c[3], 0.72)
        end
        HideWorldMapTooltipIfOwned(selfBtn)
    end)
    panel:SetScript("OnHide", function(selfBtn)
        GuideUI.mapHovered = false
        hoverTex:Hide()
        HideWorldMapTooltipIfOwned(selfBtn)
    end)
    panel:SetScript("OnClick", function()
        if GuideUI.mapZoneKey then
            GuideUI:Show({ tab = "zones", zoneKey = GuideUI.mapZoneKey })
        else
            GuideUI:Show()
        end
    end)

    self.worldMapPanel = panel

    if _G.hooksecurefunc and _G.WorldMapFrame.OnMapChanged then
        _G.hooksecurefunc(_G.WorldMapFrame, "OnMapChanged", function()
            GuideUI:UpdateWorldMapPanel()
        end)
    end
    if _G.WorldMapFrame.HookScript then
        _G.WorldMapFrame:HookScript("OnShow", function()
            GuideUI:UpdateWorldMapPanel()
        end)
    end
end

function GuideUI:Init()
    if self.initialized then
        return
    end
    if not _G.CreateFrame then
        self.initialized = true
        return
    end

    if ns.db and ns.db.guideLastTab then
        self.activeTab = ns.db.guideLastTab
    end

    local frame = _G.CreateFrame("Frame", "FishyGuideFrame", _G.UIParent)
    frame:SetSize(660, 470)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    if frame.SetFrameStrata then
        frame:SetFrameStrata("DIALOG")
    end

    local pos = (ns.db and ns.db.guidePos) or { point = "CENTER", relativePoint = "CENTER", x = 0, y = 40 }
    frame:ClearAllPoints()
    frame:SetPoint(pos.point or "CENTER", _G.UIParent, pos.relativePoint or "CENTER", pos.x or 0, pos.y or 40)

    ApplySimpleBackdrop(frame, 0.05, 0.06, 0.09, 0.96, 0.18, 0.78, 0.95, 0.95)
    frame:Hide()

    frame:SetScript("OnDragStart", function(selfFrame)
        selfFrame:StartMoving()
    end)
    frame:SetScript("OnDragStop", function(selfFrame)
        selfFrame:StopMovingOrSizing()
        if ns.db then
            local p, _, rp, x, y = selfFrame:GetPoint()
            ns.db.guidePos = {
                point = p or "CENTER",
                relativePoint = rp or "CENTER",
                x = math.floor((x or 0) + 0.5),
                y = math.floor((y or 40) + 0.5),
            }
        end
    end)

    if _G.UISpecialFrames then
        table.insert(_G.UISpecialFrames, "FishyGuideFrame")
    end

    local titleText = frame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    titleText:SetPoint("TOPLEFT", 14, -12)
    titleText:SetText(ns.L("GUIDE_TITLE"))
    SafeSetTextColor(titleText, 0.25, 0.85, 1.0)
    self.titleText = titleText

    local closeBtn = _G.CreateFrame("Button", "FishyGuideCloseBtn", frame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -4, -4)
    closeBtn:SetScript("OnClick", function()
        GuideUI:Hide()
    end)

    local skillSummary = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    skillSummary:SetPoint("TOPLEFT", 14, -34)
    self.skillSummary = skillSummary

    -- Tabs
    self.tabButtons = {}
    local prevTab = nil
    for _, tabDef in ipairs(TAB_DEFS) do
        local btn = _G.CreateFrame("Button", "FishyGuideTab_" .. tabDef.key, frame, "UIPanelButtonTemplate")
        btn:SetSize(130, 22)
        if prevTab then
            btn:SetPoint("LEFT", prevTab, "RIGHT", 6, 0)
        else
            btn:SetPoint("TOPLEFT", 14, -56)
        end
        btn:SetText(ns.L(tabDef.labelKey))
        btn:SetScript("OnClick", function()
            GuideUI:SelectTab(tabDef.key)
        end)
        self.tabButtons[tabDef.key] = btn
        prevTab = btn
    end

    -- Search & Current Zone jump
    local searchBox = _G.CreateFrame("EditBox", "FishyGuideSearchBox", frame, "InputBoxTemplate")
    searchBox:SetSize(220, 20)
    searchBox:SetPoint("TOPLEFT", 20, -86)
    if searchBox.SetAutoFocus then
        searchBox:SetAutoFocus(false)
    end
    searchBox:SetScript("OnTextChanged", function(selfBox)
        local text = selfBox:GetText() or ""
        if text ~= GuideUI.searchText then
            GuideUI.searchText = text
            GuideUI:Refresh()
        end
    end)
    searchBox:SetScript("OnEscapePressed", function(selfBox)
        selfBox:ClearFocus()
    end)
    self.searchBox = searchBox

    local currentZoneBtn = _G.CreateFrame("Button", "FishyGuideCurrentZoneBtn", frame, "UIPanelButtonTemplate")
    currentZoneBtn:SetSize(110, 22)
    currentZoneBtn:SetPoint("LEFT", searchBox, "RIGHT", 8, 0)
    currentZoneBtn:SetText(ns.L("GUIDE_CURRENT_ZONE_BTN"))
    currentZoneBtn:SetScript("OnClick", function()
        local snap = ns.GuideLogic:GetPlayerSnapshot()
        local z = ns.GuideLogic:FindCurrentZone(snap.mapID, snap.zoneName, snap.subZoneName)
        if z then
            GuideUI:SelectZone(z.key)
        end
    end)
    self.currentZoneBtn = currentZoneBtn

    -- Filter buttons (Zones)
    self.zoneFilterButtons = {}
    local prevFilter = nil
    for _, fDef in ipairs(ZONE_FILTER_DEFS) do
        local fBtn = _G.CreateFrame("Button", "FishyGuideFilter_" .. fDef.key, frame, "UIPanelButtonTemplate")
        fBtn:SetSize(98, 20)
        if prevFilter then
            fBtn:SetPoint("LEFT", prevFilter, "RIGHT", 4, 0)
        else
            fBtn:SetPoint("TOPLEFT", 14, -114)
        end
        fBtn.filterKey = fDef.key
        fBtn.labelKey = fDef.labelKey
        fBtn:SetText(ns.L(fDef.labelKey))
        fBtn:SetScript("OnClick", function()
            GuideUI.continentFilter = fDef.key
            GuideUI.selectedKey = nil
            GuideUI:Refresh()
        end)
        table.insert(self.zoneFilterButtons, fBtn)
        prevFilter = fBtn
    end

    local factionBtn = _G.CreateFrame("Button", "FishyGuideFactionBtn", frame, "UIPanelButtonTemplate")
    factionBtn:SetSize(106, 20)
    factionBtn:SetPoint("LEFT", prevFilter, "RIGHT", 6, 0)
    factionBtn:SetScript("OnClick", function()
        GuideUI.factionOnly = not GuideUI.factionOnly
        GuideUI:Refresh()
    end)
    self.factionFilterBtn = factionBtn

    -- Filter buttons (Fish)
    self.fishFilterButtons = {}
    local prevCat = nil
    for _, cDef in ipairs(FISH_CAT_DEFS) do
        local cBtn = _G.CreateFrame("Button", "FishyGuideCat_" .. cDef.key, frame, "UIPanelButtonTemplate")
        cBtn:SetSize(96, 20)
        if prevCat then
            cBtn:SetPoint("LEFT", prevCat, "RIGHT", 4, 0)
        else
            cBtn:SetPoint("TOPLEFT", 14, -114)
        end
        cBtn.filterKey = cDef.key
        cBtn.labelKey = cDef.labelKey
        cBtn:SetText(ns.L(cDef.labelKey))
        cBtn:SetScript("OnClick", function()
            GuideUI.fishCategory = cDef.key
            GuideUI.selectedKey = nil
            GuideUI:Refresh()
        end)
        table.insert(self.fishFilterButtons, cBtn)
        prevCat = cBtn
    end

    -- Master ScrollFrame (Left)
    local masterScroll = _G.CreateFrame("ScrollFrame", "FishyGuideMasterScroll", frame, "UIPanelScrollFrameTemplate")
    masterScroll:SetSize(228, 310)
    masterScroll:SetPoint("TOPLEFT", 14, -142)
    local masterChild = _G.CreateFrame("Frame", "FishyGuideMasterChild", masterScroll)
    masterChild:SetSize(226, 310)
    if masterScroll.SetScrollChild then
        masterScroll:SetScrollChild(masterChild)
    end
    self.masterScroll = masterScroll
    self.masterChild = masterChild

    -- Detail ScrollFrame (Right)
    local detailScroll = _G.CreateFrame("ScrollFrame", "FishyGuideDetailScroll", frame, "UIPanelScrollFrameTemplate")
    detailScroll:SetSize(372, 310)
    detailScroll:SetPoint("TOPLEFT", masterScroll, "TOPRIGHT", 28, 0)
    local detailChild = _G.CreateFrame("Frame", "FishyGuideDetailChild", detailScroll)
    detailChild:SetSize(366, 310)
    if detailScroll.SetScrollChild then
        detailScroll:SetScrollChild(detailChild)
    end
    self.detailScroll = detailScroll
    self.detailChild = detailChild

    self.frame = frame
    self:InitWorldMapPanel()
    self.initialized = true
end
