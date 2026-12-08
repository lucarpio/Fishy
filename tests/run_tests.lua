-- Offline Lua unit tests for Fishy (Lua 5.1 - 5.4 compatible)
-- Run with: lua tests/run_tests.lua

local function Assert(cond, msg)
    if not cond then
        error("ASSERTION FAILED: " .. tostring(msg), 2)
    end
end

local function AssertEq(actual, expected, msg)
    if actual ~= expected then
        error(string.format("ASSERTION FAILED (%s): expected %s, got %s",
            tostring(msg), tostring(expected), tostring(actual)), 2)
    end
end

-- Mock WoW global environment
local mockState = {
    inCombat = false,
    shiftDown = false,
    ctrlDown = false,
    fishingSkill = 120,
    fishingMax = 225,
    fishingMod = 0,
    cookingSkill = 40,
    cookingMax = 75,
    cookingMod = 0,
    faction = "Alliance",
    mapID = 1429,
    zoneName = "Elwynn Forest",
    subZoneName = "",
    mapInfo = {
        [1429] = { name = "Elwynn Forest" },
        [1434] = { name = "Stranglethorn Vale" },
        [1444] = { name = "Feralas" },
        [1445] = { name = "Dustwallow Marsh" },
        [1453] = { name = "Stormwind City" },
    },
    worldMapID = 1429,
    worldMapShown = false,
    tomtomWaypoints = {},
    userWaypoint = nil,
    superTracked = false,
    chatLinks = {},
    equipped = {},
    bags = { [0] = {}, [1] = {}, [2] = {}, [3] = {}, [4] = {} },
    itemInfo = {},
    itemInstant = {},
    tooltips = { bags = {}, inv = {} },
    cooldowns = {},
    weaponEnchant = { has = false, expMS = 0 },
    cvars = {
        ActionButtonUseKeyDown = "0",
        SoftTargetInteract = "1",
        SoftTargetInteractArc = "0",
        SoftTargetInteractRange = "10",
        SoftTargetInteractRangeIsHard = "1",
        SoftTargetIconGameObject = "0",
        Sound_EnableAllSound = "1",
        Sound_EnableSFX = "1",
        Sound_SFXVolume = "0.5",
        Sound_MasterVolume = "0.4",
        Sound_MusicVolume = "0.6",
        Sound_AmbienceVolume = "0.5",
        Sound_DialogVolume = "0.5",
        Sound_EnableSoundWhenGameIsInBG = "0",
        Sound_ListenerAtCharacter = "0",
        Sound_EnableReverb = "1",
    },
    bindings = { ["CLICK FishyActionButton:LeftButton"] = { "F" } },
    overrideBindings = {},
    frames = {},
    prints = {},
    timers = {},
    playedSounds = {},
}

local function ResetMocks()
    mockState.inCombat = false
    mockState.shiftDown = false
    mockState.ctrlDown = false
    mockState.fishingSkill = 120
    mockState.fishingMax = 225
    mockState.fishingMod = 0
    mockState.cookingSkill = 40
    mockState.cookingMax = 75
    mockState.cookingMod = 0
    mockState.faction = "Alliance"
    mockState.mapID = 1429
    mockState.zoneName = "Elwynn Forest"
    mockState.subZoneName = ""
    mockState.worldMapID = 1429
    mockState.worldMapShown = false
    mockState.tomtomWaypoints = {}
    mockState.userWaypoint = nil
    mockState.superTracked = false
    mockState.chatLinks = {}
    _G.TomTom = nil
    mockState.equipped = {}
    mockState.bags = { [0] = {}, [1] = {}, [2] = {}, [3] = {}, [4] = {} }
    mockState.itemInfo = {}
    mockState.itemInstant = {}
    mockState.tooltips = { bags = {}, inv = {} }
    mockState.cooldowns = {}
    mockState.weaponEnchant = { has = false, expMS = 0 }
    mockState.cvars = {
        ActionButtonUseKeyDown = "0",
        SoftTargetInteract = "1",
        SoftTargetInteractArc = "0",
        SoftTargetInteractRange = "10",
        SoftTargetInteractRangeIsHard = "1",
        SoftTargetIconGameObject = "0",
        Sound_EnableAllSound = "1",
        Sound_EnableSFX = "1",
        Sound_SFXVolume = "0.5",
        Sound_MasterVolume = "0.4",
        Sound_MusicVolume = "0.6",
        Sound_AmbienceVolume = "0.5",
        Sound_DialogVolume = "0.5",
        Sound_EnableSoundWhenGameIsInBG = "0",
        Sound_ListenerAtCharacter = "0",
        Sound_EnableReverb = "1",
    }
    mockState.bindings = { ["CLICK FishyActionButton:LeftButton"] = { "F" } }
    mockState.overrideBindings = {}
    mockState.prints = {}
    mockState.timers = {}
    mockState.playedSounds = {}
    _G.FishyDB = nil
end

local function MakeMockFrame(frameType, name, parent, template)
    local f = {
        _type = frameType,
        _name = name,
        _parent = parent,
        _template = template,
        _attrs = {},
        _scripts = {},
        _events = {},
        _alpha = 1,
        _mouse = true,
        _shown = true,
        _width = 100,
        _height = 24,
        _scroll = 0,
        _clicks = {},
        _hooks = {},
        _point = { "CENTER", parent, "CENTER", 0, -180 },
    }
    function f:SetSize(w, h)
        self._width = w or self._width
        self._height = h or self._height
    end
    function f:SetWidth(w) self._width = w or self._width end
    function f:GetWidth() return self._width end
    function f:SetHeight(h) self._height = h end
    function f:GetHeight() return self._height end
    function f:SetFrameStrata() end
    function f:SetClampedToScreen() end
    function f:SetMovable() end
    function f:StartMoving() end
    function f:StopMovingOrSizing() end
    function f:RegisterForDrag() end
    function f:ClearAllPoints() end
    function f:SetPoint(...) self._point = { ... } end
    function f:GetPoint() return self._point[1], self._point[2], self._point[3], self._point[4], self._point[5] end
    function f:SetAlpha(a) self._alpha = a end
    function f:EnableMouse(e) self._mouse = e end
    function f:Show() self._shown = true end
    function f:Hide() self._shown = false end
    function f:IsShown() return self._shown end
    function f:Enable() self._enabled = true end
    function f:Disable() self._enabled = false end
    function f:SetScrollChild(child) self._scrollChild = child end
    function f:SetVerticalScroll(v) self._scroll = v end
    function f:GetVerticalScroll() return self._scroll end
    function f:SetAttribute(k, v) self._attrs[k] = v end
    function f:GetAttribute(k) return self._attrs[k] end
    function f:SetScript(k, fn) self._scripts[k] = fn end
    function f:GetScript(k) return self._scripts[k] end
    function f:HookScript(k, fn)
        self._hooks[k] = self._hooks[k] or {}
        table.insert(self._hooks[k], fn)
    end
    function f:RegisterEvent(e) self._events[e] = true end
    function f:RegisterForClicks(...) self._clicks = { ... } end
    function f:SetMinMaxValues() end
    function f:SetValueStep() end
    function f:SetObeyStepOnDrag() end
    function f:SetValue() end
    function f:SetChecked() end
    function f:GetChecked() return true end
    function f:SetText(t) self._text = t end
    function f:GetText() return self._text or "" end
    function f:SetAutoFocus() end
    function f:ClearFocus() end
    function f:SetEnabled(e) self._enabled = e end
    function f:GetName() return self._name or "MockFrame" end
    function f:CreateTexture()
        local tex = { _visible = true, _desaturated = false, _alpha = 1.0 }
        function tex:SetPoint() end
        function tex:ClearAllPoints() end
        function tex:SetAllPoints() end
        function tex:SetSize() end
        function tex:SetColorTexture(r, g, b, a) self._color = { r, g, b, a } end
        function tex:SetTexCoord() end
        function tex:SetTexture(t) self._tex = t end
        function tex:SetDesaturated(d) self._desaturated = d and true or false end
        function tex:SetAlpha(a) self._alpha = a end
        function tex:Show() self._visible = true end
        function tex:Hide() self._visible = false end
        return tex
    end
    function f:CreateFontString()
        local fs = { _visible = true, _text = "" }
        function fs:SetPoint() end
        function fs:ClearAllPoints() end
        function fs:SetWidth() end
        function fs:SetJustifyH() end
        function fs:SetWordWrap() end
        function fs:SetText(t) self._text = t end
        function fs:GetText() return self._text end
        function fs:GetStringWidth()
            local plain = (self._text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            return string.len(plain) * 6
        end
        function fs:SetTextColor(r, g, b, a) self._color = { r, g, b, a } end
        function fs:Show() self._visible = true end
        function fs:Hide() self._visible = false end
        return fs
    end
    if name then
        _G[name] = f
        mockState.frames[name] = f
    end
    return f
end

-- Install WoW API globals
_G.INVSLOT_MAINHAND = 16
_G.INVSLOT_OFFHAND = 17
_G.NUM_BAG_SLOTS = 4
_G.Enum = {
    ItemClass = { Weapon = 2 },
    ItemWeaponSubclass = { Fishingpole = 20 },
}
_G.UISpecialFrames = {}
_G.UIParent = MakeMockFrame("Frame", "UIParent")
_G.DEFAULT_CHAT_FRAME = {
    AddMessage = function(_, msg)
        table.insert(mockState.prints, msg)
    end,
}
_G.CreateFrame = MakeMockFrame
_G.InCombatLockdown = function() return mockState.inCombat end
_G.IsShiftKeyDown = function() return mockState.shiftDown end
_G.IsControlKeyDown = function() return mockState.ctrlDown end
_G.UnitFactionGroup = function() return mockState.faction, mockState.faction end
_G.GetRealZoneText = function() return mockState.zoneName end
_G.GetSubZoneText = function() return mockState.subZoneName end
_G.ChatEdit_InsertLink = function(link) table.insert(mockState.chatLinks, link) end
_G.hooksecurefunc = function(tbl, method, fn)
    local orig = tbl[method]
    tbl[method] = function(...)
        if orig then orig(...) end
        fn(...)
    end
end
_G.C_Map = {
    GetBestMapForUnit = function() return mockState.mapID end,
    GetMapInfo = function(id) return mockState.mapInfo[id] end,
    CanSetUserWaypointOnMap = function(id) return id ~= nil end,
    SetUserWaypoint = function(pt) mockState.userWaypoint = pt end,
}
_G.UiMapPoint = {
    CreateFromCoordinates = function(mapID, x, y)
        return { uiMapID = mapID, position = { x = x, y = y } }
    end,
}
_G.C_SuperTrack = {
    SetSuperTrackedUserWaypoint = function(val) mockState.superTracked = val end,
}
local wmf = MakeMockFrame("Frame", "WorldMapFrame")
wmf._shown = false
function wmf:GetMapID() return mockState.worldMapID end
function wmf:IsShown() return mockState.worldMapShown end
function wmf:OnMapChanged() end
_G.UnitName = function() return "Angler" end
_G.GetRealmName = function() return "Forever" end
_G.GetProfessions = function()
    return nil, nil, nil, mockState.fishingSkill and 4 or nil, mockState.cookingSkill and 5 or nil
end
_G.GetProfessionInfo = function(idx)
    if idx == 4 and mockState.fishingSkill then
        return "Fishing", 136245, mockState.fishingSkill, mockState.fishingMax, nil, nil, 356, mockState.fishingMod
    elseif idx == 5 and mockState.cookingSkill then
        return "Cooking", 133971, mockState.cookingSkill, mockState.cookingMax, nil, nil, 185, mockState.cookingMod
    end
    return nil
end
_G.GetInventoryItemID = function(_, slot)
    local item = mockState.equipped[slot]
    return item and item.itemID or nil
end
_G.GetInventoryItemLink = function(_, slot)
    local item = mockState.equipped[slot]
    return item and item.link or nil
end
_G.GetInventoryItemTexture = function(_, slot)
    local item = mockState.equipped[slot]
    return item and item.icon or nil
end
_G.EquipCursorItem = function(slot)
    if mockState.cursorItem then
        local prev = mockState.equipped[slot]
        mockState.equipped[slot] = mockState.cursorItem
        if mockState.cursorOrigin then
            mockState.bags[mockState.cursorOrigin.bag][mockState.cursorOrigin.slot] = prev
        end
        mockState.cursorItem = nil
        mockState.cursorOrigin = nil
    end
end
_G.ClearCursor = function()
    mockState.cursorItem = nil
    mockState.cursorOrigin = nil
end
_G.CursorHasItem = function() return mockState.cursorItem ~= nil end
_G.GetWeaponEnchantInfo = function()
    return mockState.weaponEnchant.has, mockState.weaponEnchant.expMS
end
_G.GetBindingKey = function(cmd)
    local keys = mockState.bindings[cmd]
    if not keys then return nil end
    return (table.unpack or unpack)(keys)
end
_G.SetOverrideBinding = function(owner, isPriority, key, cmd)
    mockState.overrideBindings[owner] = mockState.overrideBindings[owner] or {}
    mockState.overrideBindings[owner][key] = cmd
end
_G.ClearOverrideBindings = function(owner)
    mockState.overrideBindings[owner] = {}
end
_G.C_Container = {
    GetContainerNumSlots = function(bag) return bag == 0 and 16 or 12 end,
    GetContainerItemID = function(bag, slot)
        local item = mockState.bags[bag] and mockState.bags[bag][slot]
        return item and item.itemID or nil
    end,
    GetContainerItemLink = function(bag, slot)
        local item = mockState.bags[bag] and mockState.bags[bag][slot]
        return item and item.link or nil
    end,
    GetContainerItemInfo = function(bag, slot)
        local item = mockState.bags[bag] and mockState.bags[bag][slot]
        if not item then return nil end
        return {
            iconFileID = item.icon or 134400,
            stackCount = item.stackCount or 1,
            isLocked = item.isLocked or false,
            hyperlink = item.link,
            itemID = item.itemID,
        }
    end,
    GetContainerItemCooldown = function(bag, slot)
        local cd = mockState.cooldowns[bag .. ":" .. slot]
        if cd then return cd.start, cd.duration, 1 end
        return 0, 0, 1
    end,
    PickupContainerItem = function(bag, slot)
        mockState.cursorItem = mockState.bags[bag][slot]
        mockState.cursorOrigin = { bag = bag, slot = slot }
    end,
}
_G.C_Item = {
    GetItemInfo = function(itemID)
        local info = mockState.itemInfo[itemID]
        if info then
            return info.name, info.link, info.quality or 1, info.iLevel or 1, nil, nil, nil, nil, nil, info.icon
        end
        return nil
    end,
    GetItemInfoInstant = function(itemID)
        local inst = mockState.itemInstant[itemID]
        if inst then
            return itemID, nil, nil, nil, inst.icon, inst.classID, inst.subClassID
        end
        return itemID, nil, nil, nil, nil, 0, 0
    end,
    GetItemIconByID = function(itemID)
        local info = mockState.itemInfo[itemID]
        return info and info.icon or 132932
    end,
    GetItemGUID = function(loc)
        local item = nil
        if loc and loc._invSlot then
            item = mockState.equipped[loc._invSlot]
        elseif loc and loc._bag ~= nil and loc._slot ~= nil then
            item = mockState.bags[loc._bag] and mockState.bags[loc._bag][loc._slot]
        end
        return item and item.guid or nil
    end,
}
_G.ItemLocation = {
    CreateFromEquipmentSlot = function(_, invSlot)
        local item = mockState.equipped[invSlot]
        return {
            _invSlot = invSlot,
            IsValid = function() return item ~= nil end,
        }
    end,
    CreateFromBagAndSlot = function(_, bag, slot)
        local item = mockState.bags[bag] and mockState.bags[bag][slot]
        return {
            _bag = bag,
            _slot = slot,
            IsValid = function() return item ~= nil end,
        }
    end,
}
_G.C_Spell = {
    GetSpellName = function(spellID)
        if spellID == 7620 then return "Pesca" end
        if spellID == 2550 then return "Cocina" end
        return nil
    end,
    GetSpellTexture = function(spellID)
        if spellID == 7620 then return 136245 end
        return nil
    end,
}
_G.C_TooltipInfo = {
    GetBagItem = function(bag, slot)
        return mockState.tooltips.bags[bag .. ":" .. slot]
    end,
    GetInventoryItem = function(_, invSlot)
        return mockState.tooltips.inv[invSlot]
    end,
}
_G.C_CVar = {
    GetCVar = function(name) return mockState.cvars[name] end,
    SetCVar = function(name, val) mockState.cvars[name] = tostring(val) end,
    GetCVarInfo = function(name) return mockState.cvars[name] end,
}
_G.C_Timer = {
    After = function(_, fn) table.insert(mockState.timers, fn) end,
    NewTimer = function(_, fn)
        local t = { fn = fn, cancelled = false }
        function t:Cancel() self.cancelled = true end
        table.insert(mockState.timers, t)
        return t
    end,
}
_G.SlashCmdList = {}
_G.SOUNDKIT = {
    IG_ABILITY_OPEN = 836,
    LOOT_WINDOW_COIN_SOUND = 120,
    MAP_PING = 3175,
    IG_MAINMENU_OPTION_CHECKBOX_ON = 856,
    READY_CHECK = 8960,
    IG_QUEST_LIST_COMPLETE = 878,
}
_G.PlaySound = function(soundID, channel)
    table.insert(mockState.playedSounds, { kind = "kit", id = soundID, channel = channel })
    return true
end
_G.PlaySoundFile = function(filePath, channel)
    table.insert(mockState.playedSounds, { kind = "file", path = filePath, channel = channel })
    return true
end

-- Load addon files in exact .toc order
local ns = {}
local files = { "Data.lua", "FishingData.lua", "Scanner.lua", "GearManager.lua", "AudioAndCVars.lua", "GuideLogic.lua", "Engine.lua", "UI.lua", "GuideUI.lua" }
local baseDir = ""
if arg and arg[0] then
    baseDir = arg[0]:match("^(.*[/\\])tests[/\\]run_tests%.lua$") or ""
end

local loadfn = loadstring or load
for _, filename in ipairs(files) do
    local chunk, err = loadfile(baseDir .. filename)
    assert(chunk, "Failed loading " .. filename .. ": " .. tostring(err))
    chunk("Fishy", ns)
end

local function BootAddon()
    ns.Engine:OnEvent("ADDON_LOADED", "Fishy")
    ns.Engine:OnEvent("PLAYER_LOGIN")
end

-- Test 1: Best pole selection respects skill requirements & custom Forever tooltips (ES/EN)
ResetMocks()
BootAddon()
mockState.fishingSkill = 120
mockState.equipped[16] = { itemID = 19019, link = "|cff0070dd[Thunderfury]|r" }
mockState.equipped[17] = { itemID = 19349, link = "|cff0070dd[Elementium Bulwark]|r" }
mockState.bags[0][1] = { itemID = 19970, link = "|cff0070dd[Arcanite Fishing Pole]|r" } -- +35, req 300 (unusable at 120)
mockState.bags[0][2] = { itemID = 6367,  link = "|cff1eff00[Big Iron Fishing Pole]|r" } -- +20, req 100 (usable)
mockState.bags[0][3] = { itemID = 99001, link = "|cff0070dd[Forever Mithril Rod]|r" } -- Custom Forever pole +28, req 100
mockState.itemInstant[99001] = { classID = 2, subClassID = 20, icon = 132933 }
mockState.tooltips.bags["0:3"] = {
    lines = {
        { leftText = "Forever Mithril Rod" },
        { leftText = "Requiere Pesca (100)", leftColor = { r = 1, g = 1, b = 1 } },
        { leftText = "Equipar: Pesca +28." },
    },
}
local bestPole = ns.Scanner:FindBestPole()
Assert(bestPole ~= nil, "bestPole should be found")
AssertEq(bestPole.itemID, 99001, "custom Forever +28 pole should beat +20 and ignore unusable +35")

-- Test 2: Best lure selection respects cooldowns, skill requirements, partial stacks & custom tooltips
mockState.bags[1][1] = { itemID = 6533, link = "[Aquadynamic Fish Attractor]", stackCount = 5 } -- +100
mockState.cooldowns["1:1"] = { start = 100, duration = 60 } -- on cooldown -> skip
mockState.bags[1][2] = { itemID = 6532, link = "[Bright Baubles]", stackCount = 10 } -- +75
mockState.bags[1][3] = { itemID = 6532, link = "[Bright Baubles]", stackCount = 2 }  -- +75 smaller stack -> preferred
mockState.bags[1][4] = { itemID = 99002, link = "[Forever Enchanted Worm]", stackCount = 3 }
mockState.tooltips.bags["1:4"] = {
    lines = {
        { leftText = "Forever Enchanted Worm" },
        { leftText = "Uso: Aumenta la habilidad de pesca en 90 durante 10 min en tu caña." },
    },
}
local bestLure = ns.Scanner:FindBestLure()
Assert(bestLure ~= nil, "bestLure should be found")
AssertEq(bestLure.itemID, 99002, "custom Forever +90 lure should beat +75 when +100 is on cooldown")

-- Test 3: Full 1-button state machine cycle
mockState.bags[1][4] = nil -- remove custom lure to test standard stack tie-break
ns.Engine:UpdateState()
AssertEq(ns.Engine.currentAction.state, "EQUIP_POLE", "step 1 should equip best pole")
AssertEq(mockState.frames["FishyActionButton"]:GetAttribute("macrotext1"), "/equip item:99001", "equip macro")

-- Simulate PreClick saving combat weapons and equipping pole
mockState.frames["FishyActionButton"]:GetScript("PreClick")(mockState.frames["FishyActionButton"], "LeftButton")
local savedAfterPreClick = ns.GearManager:GetSavedWeapons()
Assert(savedAfterPreClick ~= nil, "combat weapons should be saved before equipping pole")
AssertEq(savedAfterPreClick.mainHandID, 19019, "saved MH weapon")
AssertEq(savedAfterPreClick.offHandID, 19349, "saved OH weapon")

mockState.equipped[16] = mockState.bags[0][3]
mockState.tooltips.inv[16] = mockState.tooltips.bags["0:3"]
mockState.tooltips.bags["0:3"] = nil
mockState.bags[0][3] = { itemID = 19019, link = "|cff0070dd[Thunderfury]|r" }
mockState.equipped[17] = nil
mockState.bags[0][4] = { itemID = 19349, link = "|cff0070dd[Elementium Bulwark]|r" }
ns.Engine:OnEvent("UNIT_INVENTORY_CHANGED", "player")
AssertEq(ns.Engine.currentAction.state, "APPLY_LURE", "step 2 should apply lure")
AssertEq(mockState.frames["FishyActionButton"]:GetAttribute("macrotext1"), "/use item:6532\n/use 16", "lure macro")

-- Simulate lure applied
mockState.weaponEnchant = { has = true, expMS = 600000 }
ns.Engine:OnEvent("UNIT_INVENTORY_CHANGED", "player")
AssertEq(ns.Engine.currentAction.state, "CAST_FISHING", "step 3 should cast fishing")
AssertEq(mockState.frames["FishyActionButton"]:GetAttribute("macrotext1"), "/cast Pesca", "cast macro")

-- Simulate channeling start -> override binding + audio boost + soft-target CVars
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_START", "player", "guid1", 7620)
AssertEq(ns.Engine.currentAction.state, "REEL_IN", "step 4 should switch to REEL_IN while channeling")
AssertEq(mockState.overrideBindings[ns.Engine.overrideOwner]["F"], "INTERACTTARGET", "bound key overridden to INTERACTTARGET")
AssertEq(mockState.cvars.SoftTargetInteract, "3", "SoftTargetInteract enabled")
AssertEq(mockState.cvars.SoftTargetInteractRange, "30", "SoftTargetInteractRange boosted")
AssertEq(mockState.cvars.Sound_SFXVolume, "1.0", "SFX volume boosted")
AssertEq(mockState.cvars.Sound_MasterVolume, "1.0", "Master volume boosted to 1.0")
AssertEq(mockState.cvars.Sound_MusicVolume, "0.0", "Music muted during cast")
AssertEq(mockState.cvars.Sound_AmbienceVolume, "0.0", "Ambience muted during cast")
AssertEq(mockState.cvars.Sound_EnableSoundWhenGameIsInBG, "1", "Background sound enabled during cast")
AssertEq(mockState.cvars.Sound_ListenerAtCharacter, "1", "Listener anchored at character during cast")

-- Simulate channel stop -> restore bindings and CVars
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player", "guid1", 7620)
AssertEq(ns.Engine.currentAction.state, "CAST_FISHING", "returns to CAST_FISHING after stop")
AssertEq(mockState.overrideBindings[ns.Engine.overrideOwner]["F"], nil, "override binding cleared")
AssertEq(mockState.cvars.SoftTargetInteract, "1", "SoftTargetInteract restored")
AssertEq(mockState.cvars.Sound_SFXVolume, "0.5", "SFX volume restored")
AssertEq(mockState.cvars.Sound_MasterVolume, "0.4", "Master volume restored")
AssertEq(mockState.cvars.Sound_MusicVolume, "0.6", "Music volume restored")
AssertEq(mockState.cvars.Sound_AmbienceVolume, "0.5", "Ambience volume restored")
AssertEq(mockState.cvars.Sound_EnableSoundWhenGameIsInBG, "0", "Background sound restored")
AssertEq(mockState.cvars.Sound_ListenerAtCharacter, "0", "Listener restored")

-- Test 4: Combat lockdown deferral + restoreOnCombat
mockState.inCombat = true
ns.Engine:OnEvent("PLAYER_REGEN_DISABLED")
AssertEq(mockState.equipped[16].itemID, 19019, "MH combat weapon restored on combat")
AssertEq(mockState.equipped[17].itemID, 19349, "OH combat weapon restored on combat")

-- Defer secure updates while in combat
local prevAttr = mockState.frames["FishyActionButton"]:GetAttribute("macrotext1")
mockState.weaponEnchant = { has = false, expMS = 0 }
ns.Engine:OnEvent("BAG_UPDATE_DELAYED")
Assert(ns.Engine.pendingUpdate == true, "pendingUpdate should be flagged during combat")
AssertEq(mockState.frames["FishyActionButton"]:GetAttribute("macrotext1"), prevAttr, "secure attribute untouched in combat")

mockState.inCombat = false
ns.Engine:OnEvent("PLAYER_REGEN_ENABLED")
Assert(ns.Engine.pendingUpdate == false, "pendingUpdate cleared after combat")
AssertEq(ns.Engine.currentAction.state, "EQUIP_POLE", "state updated after leaving combat")

-- Test 5: Dirty CVar recovery on login
ResetMocks()
_G.FishyDB = {
    savedCVars = {
        SoftTargetInteract = "0",
        Sound_SFXVolume = "0.35",
    },
}
mockState.cvars.SoftTargetInteract = "3"
mockState.cvars.Sound_SFXVolume = "1.0"
BootAddon()
AssertEq(mockState.cvars.SoftTargetInteract, "0", "dirty SoftTargetInteract recovered on login")
AssertEq(mockState.cvars.Sound_SFXVolume, "0.35", "dirty SFX volume recovered on login")
Assert(_G.FishyDB.savedCVars == nil, "savedCVars cleared after recovery")

-- Test 6: Default English localization, live Spanish switch, and strict "Fishy" tooltip title
ResetMocks()
BootAddon()
AssertEq(ns.GetLocale(), "en", "default locale should be English")
AssertEq(ns.L("STATE_CAST_FISHING"), "Cast Fishing", "English state label")
AssertEq(_G["BINDING_NAME_CLICK FishyActionButton:LeftButton"], "Fish (One-Button)", "English binding label")

local tooltipLines = {}
_G.GameTooltip = {
    SetOwner = function() end,
    AddLine = function(_, text) table.insert(tooltipLines, text) end,
    AddDoubleLine = function(_, left, right) table.insert(tooltipLines, left .. " " .. tostring(right)) end,
    Show = function() end,
    Hide = function() end,
}
ns.UI:ShowButtonTooltip(mockState.frames["FishyActionButton"])
AssertEq(tooltipLines[1], "Fishy", "tooltip title must be strictly 'Fishy'")

ns.SetLocale("es")
AssertEq(ns.GetLocale(), "es", "locale switched to Spanish")
AssertEq(ns.L("STATE_CAST_FISHING"), "Lanzar Pesca", "Spanish state label after switch")
AssertEq(_G["BINDING_NAME_CLICK FishyActionButton:LeftButton"], "Pescar (Botón Único)", "Spanish binding label after switch")

-- Test 7: Auto-save new combat weapons on PLAYER_EQUIPMENT_CHANGED + debounce & right-click guard
ResetMocks()
mockState.equipped[16] = { itemID = 19019, link = "[Old Sword]" }
mockState.equipped[17] = { itemID = 19349, link = "[Old Shield]" }
BootAddon()
AssertEq(ns.GearManager:GetSavedWeapons().mainHandID, 19019, "initial MH saved on login")

-- Equip new weapons normally outside fishing
mockState.timers = {}
mockState.equipped[16] = { itemID = 22691, link = "[Corrupted Ashbringer]" }
mockState.equipped[17] = nil
ns.Engine:OnEvent("PLAYER_EQUIPMENT_CHANGED", 16)
local autoTimer = mockState.timers[#mockState.timers]
Assert(autoTimer and autoTimer.fn, "autoSaveTimer should be scheduled")
autoTimer.fn()
AssertEq(ns.GearManager:GetSavedWeapons().mainHandID, 22691, "newly equipped weapon auto-saved")
AssertEq(ns.GearManager:GetSavedWeapons().offHandID, nil, "cleared offhand updated on new 2H weapon")

-- Right-click while holding combat weapons should NOT restore old weapons
mockState.bags[0][1] = { itemID = 19019, link = "[Old Sword]" }
mockState.frames["FishyActionButton"]:GetScript("PostClick")(mockState.frames["FishyActionButton"], "RightButton")
AssertEq(mockState.equipped[16].itemID, 22691, "right-click with combat weapons keeps new weapon")

-- Debounce protects off-hand when equipping a 2H fishing pole (slot 17 clears before slot 16 becomes pole)
mockState.equipped[16] = { itemID = 19019, link = "[Sword]" }
mockState.equipped[17] = { itemID = 19349, link = "[Shield]" }
ns.GearManager:SaveCombatWeapons(false)
mockState.timers = {}
mockState.equipped[17] = nil
ns.Engine:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
local pendingTimer = mockState.timers[#mockState.timers]
mockState.equipped[16] = { itemID = 6367, link = "[Big Iron Fishing Pole]" }
ns.Engine:OnEvent("PLAYER_EQUIPMENT_CHANGED", 16)
Assert(pendingTimer.cancelled == true, "slot 17 timer cancelled when pole equips in slot 16")
AssertEq(ns.GearManager:GetSavedWeapons().offHandID, 19349, "off-hand preserved when equipping pole")

-- Test 8: Floating button icon, sub-icon, desaturation, and combat visuals per state
ResetMocks()
mockState.fishingSkill = 150
mockState.equipped[16] = { itemID = 19019, link = "[Thunderfury]", icon = 135358 }
mockState.bags[0][1] = { itemID = 6367, link = "[Big Iron Fishing Pole]", icon = 132934 }
mockState.itemInfo[6367] = { icon = 132934 }
mockState.bags[0][2] = { itemID = 6532, link = "[Bright Baubles]", icon = 134321 }
BootAddon()

-- State: EQUIP_POLE (weapon main icon + pole sub-icon)
AssertEq(ns.UI.icon._tex, 135358, "EQUIP_POLE shows equipped weapon icon")
AssertEq(ns.UI.subIcon._tex, 132934, "EQUIP_POLE shows pole sub-icon")
AssertEq(ns.UI.subIcon._visible, true, "EQUIP_POLE shows sub-icon")
AssertEq(ns.UI.icon._desaturated, false, "EQUIP_POLE not desaturated")

-- State: APPLY_LURE (lure main icon, no sub-icon)
mockState.equipped[16] = { itemID = 6367, link = "[Big Iron Fishing Pole]", icon = 132934 }
ns.Engine:UpdateState()
AssertEq(ns.UI.icon._tex, 134321, "APPLY_LURE shows best lure icon")
AssertEq(ns.UI.subIcon._visible, false, "APPLY_LURE hides sub-icon")

-- State: CAST_FISHING (pole main icon + fishing hook sub-icon)
mockState.weaponEnchant = { has = true, expMS = 600000 }
ns.Engine:UpdateState()
AssertEq(ns.UI.icon._tex, 132934, "CAST_FISHING shows equipped pole icon")
AssertEq(ns.UI.subIcon._tex, 136245, "CAST_FISHING shows fishing spell sub-icon")
AssertEq(ns.UI.subIcon._visible, true, "CAST_FISHING shows sub-icon")

-- State: REEL_IN (fish icon + fishing hook sub-icon)
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_START", "player", "guid1", 7620)
AssertEq(ns.UI.icon._tex, ns.ICONS.REEL_IN, "REEL_IN shows fish icon")
AssertEq(ns.UI.subIcon._tex, 136245, "REEL_IN keeps fishing spell sub-icon")
AssertEq(ns.UI.subIcon._visible, true, "REEL_IN shows sub-icon")

-- State: COMBAT (weapon/combat icon, hides sub-icon)
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player", "guid1", 7620)
mockState.equipped[16] = { itemID = 19019, link = "[Thunderfury]", icon = 135358 }
mockState.inCombat = true
ns.Engine:OnEvent("PLAYER_REGEN_DISABLED")
AssertEq(ns.UI.icon._tex, 135358, "COMBAT shows combat weapon icon")
AssertEq(ns.UI.subIcon._visible, false, "COMBAT hides sub-icon")
mockState.inCombat = false
ns.Engine:OnEvent("PLAYER_REGEN_ENABLED")

-- State: NO_POLE (desaturated pole icon)
mockState.equipped[16] = nil
mockState.bags[0][1] = nil
ns.Engine:UpdateState()
AssertEq(ns.UI.icon._tex, ns.ICONS.FISHING_POLE, "NO_POLE shows fallback pole icon")
AssertEq(ns.UI.icon._desaturated, true, "NO_POLE desaturates icon")
AssertEq(ns.UI.subIcon._visible, false, "NO_POLE hides sub-icon")

-- Test 9: Tooltip displays Fishing and Cooking skill progress (rank/maxRank + modifier)
ResetMocks()
mockState.fishingSkill = 180
mockState.fishingMax = 225
mockState.fishingMod = 25
mockState.cookingSkill = 40
mockState.cookingMax = 75
BootAddon()

local ttSkills = {}
_G.GameTooltip = {
    SetOwner = function() end,
    AddLine = function(_, text) table.insert(ttSkills, text) end,
    AddDoubleLine = function(_, left, right) ttSkills[left] = tostring(right) end,
    Show = function() end,
    Hide = function() end,
}
ns.UI:ShowButtonTooltip(mockState.frames["FishyActionButton"])
AssertEq(ttSkills["Fishing:"], "180/225 |cff33ff66(+25)|r", "Fishing progress and modifier in tooltip")
AssertEq(ttSkills["Cooking:"], "40/75", "Cooking progress in tooltip")

mockState.cookingSkill = nil
ns.SetLocale("es")
ttSkills = {}
ns.UI:ShowButtonTooltip(mockState.frames["FishyActionButton"])
AssertEq(ttSkills["Cocina:"], "No aprendida", "Unlearned cooking shows localized fallback")

-- Test 10: Cast and reel-in sounds (presets, toggle off, custom ID, custom file path)
ResetMocks()
BootAddon()

ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_START", "player", "guid1", 7620)
AssertEq(#mockState.playedSounds, 1, "cast sound played on fishing start")
AssertEq(mockState.playedSounds[1].kind, "kit", "cast sound uses PlaySound")
AssertEq(mockState.playedSounds[1].id, 836, "default cast sound is whoosh (836)")

ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player", "guid1", 7620)
AssertEq(#mockState.playedSounds, 2, "reel-in sound played on fishing stop")
AssertEq(mockState.playedSounds[2].kind, "kit", "reel-in sound uses PlaySound")
AssertEq(mockState.playedSounds[2].id, 120, "default reel-in sound is coin (120)")

-- Suppress sounds when castSounds is disabled
mockState.playedSounds = {}
ns.db.castSounds = false
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_START", "player", "guid2", 7620)
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player", "guid2", 7620)
AssertEq(#mockState.playedSounds, 0, "no sounds played when castSounds is disabled")

-- Configure custom SoundKit ID and custom file path via /fishy sound
ns.db.castSounds = true
ns.UI:HandleSlashCommand("sound cast 3175")
ns.UI:HandleSlashCommand("sound reel Interface\\AddOns\\Fishy\\Sounds\\reel.ogg")
mockState.playedSounds = {}
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_START", "player", "guid3", 7620)
ns.Engine:OnEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player", "guid3", 7620)
AssertEq(mockState.playedSounds[1].kind, "kit", "custom numeric cast sound uses PlaySound")
AssertEq(mockState.playedSounds[1].id, 3175, "custom numeric cast sound ID")
AssertEq(mockState.playedSounds[2].kind, "file", "custom file path reel sound uses PlaySoundFile")
AssertEq(mockState.playedSounds[2].path, "Interface\\AddOns\\Fishy\\Sounds\\reel.ogg", "custom file path")

-- Test 11: Short custom sound filename resolution and Shift+Left/Right-Click shortcuts
ResetMocks()
mockState.equipped[16] = { itemID = 19019, link = "[Old Sword]" }
mockState.equipped[17] = { itemID = 19349, link = "[Old Shield]" }
BootAddon()

-- Short filename resolves into Interface\AddOns\Fishy\Sounds\
mockState.playedSounds = {}
ns.UI:HandleSlashCommand("sound cast my_cast.ogg")
AssertEq(mockState.playedSounds[1].kind, "file", "short .ogg filename uses PlaySoundFile")
AssertEq(mockState.playedSounds[1].path, "Interface\\AddOns\\Fishy\\Sounds\\my_cast.ogg", "short filename expands to Sounds folder")

-- shift-type1 attribute blocks cast on Shift+Left-Click when shiftClickActions is true
local actionBtn = mockState.frames["FishyActionButton"]
AssertEq(actionBtn:GetAttribute("shift-type1"), "none", "shift-type1 set to none when shiftClickActions enabled")

-- Shift+Left-Click opens options
local optionsOpened = false
local origOpenOptions = ns.UI.OpenOptions
ns.UI.OpenOptions = function() optionsOpened = true end
mockState.shiftDown = true
actionBtn:GetScript("PreClick")(actionBtn, "LeftButton")
actionBtn:GetScript("PostClick")(actionBtn, "LeftButton")
Assert(optionsOpened == true, "Shift+Left-Click should open options")
ns.UI.OpenOptions = origOpenOptions

-- Shift+Right-Click saves newly equipped combat weapons
mockState.equipped[16] = { itemID = 22691, link = "[Corrupted Ashbringer]" }
mockState.equipped[17] = nil
actionBtn:GetScript("PostClick")(actionBtn, "RightButton")
AssertEq(ns.GearManager:GetSavedWeapons().mainHandID, 22691, "Shift+Right-Click saves new MH weapon")
AssertEq(ns.GearManager:GetSavedWeapons().offHandID, nil, "Shift+Right-Click clears OH when 2H equipped")

-- Disabling shiftClickActions clears shift-type1
mockState.shiftDown = false
ns.UI:HandleSlashCommand("shiftclick")
AssertEq(actionBtn:GetAttribute("shift-type1"), nil, "shift-type1 cleared when shiftClickActions disabled")

-- Test 12: Dual-wield restoration with two identical weapons (same itemID & link)
ResetMocks()
local cutlassLink = "|cff0070dd[Blackwater Cutlass]|r"
mockState.equipped[16] = { itemID = 16740, link = cutlassLink, guid = "guid-mh" }
mockState.equipped[17] = { itemID = 16740, link = cutlassLink, guid = "guid-oh" }
BootAddon()

local savedDual = ns.GearManager:GetSavedWeapons()
AssertEq(savedDual.mainHandGUID, "guid-mh", "saved MH GUID")
AssertEq(savedDual.offHandGUID, "guid-oh", "saved OH GUID")

-- Swap to 2H pole, placing both identical cutlasses in bags
mockState.equipped[16] = { itemID = 6367, link = "[Big Iron Fishing Pole]" }
mockState.equipped[17] = nil
mockState.bags[0][3] = { itemID = 16740, link = cutlassLink, guid = "guid-mh" }
mockState.bags[0][4] = { itemID = 16740, link = cutlassLink, guid = "guid-oh" }

-- Case A: Restore when GUIDs match -> equips exact MH and OH
ns.GearManager:RestoreCombatWeapons(true)
AssertEq(mockState.equipped[16].guid, "guid-mh", "restored MH cutlass by GUID")
AssertEq(mockState.equipped[17].guid, "guid-oh", "restored OH cutlass by GUID")

-- Case B: Restore without GUIDs while slot 0:3 stays locked on frame 0 -> OH skips locked 0:3 and picks 0:4
mockState.equipped[16] = { itemID = 6367, link = "[Big Iron Fishing Pole]" }
mockState.equipped[17] = nil
mockState.bags[0][3] = { itemID = 16740, link = cutlassLink, isLocked = false }
mockState.bags[0][4] = { itemID = 16740, link = cutlassLink, isLocked = false }
savedDual.mainHandGUID = nil
savedDual.offHandGUID = nil

local origEquip = _G.EquipCursorItem
_G.EquipCursorItem = function(slot)
    -- Simulate WoW leaving bag slot locked on frame 0 instead of immediately moving items
    if mockState.cursorOrigin and mockState.cursorOrigin.bag == 0 and mockState.cursorOrigin.slot == 3 then
        mockState.bags[0][3].isLocked = true
        mockState.equipped[slot] = mockState.cursorItem
        mockState.cursorItem = nil
        mockState.cursorOrigin = nil
        return
    end
    origEquip(slot)
end
ns.GearManager:RestoreCombatWeapons(true)
_G.EquipCursorItem = origEquip

AssertEq(mockState.equipped[16].itemID, 16740, "MH cutlass equipped even with frame-0 lock")
AssertEq(mockState.equipped[17].itemID, 16740, "OH cutlass equipped from second slot instead of colliding on locked slot")

-- Test 13: FishingData integrity (references, ranges, WoW Forever zones & camps)
ResetMocks()
BootAddon()
local zoneCount = 0
local sawForever = {}
for _, z in ipairs(ns.FISHING_ZONES) do
    zoneCount = zoneCount + 1
    Assert(z.key and z.key ~= "", "zone must have key")
    Assert(z.en and z.en ~= "", "zone must have EN name: " .. z.key)
    Assert(z.es and z.es ~= "", "zone must have ES name: " .. z.key)
    Assert(z.minSkill <= z.noGetaway, "minSkill <= noGetaway in " .. z.key)
    for _, fKey in ipairs(z.openWater or {}) do
        Assert(ns.FISH_CATALOG[fKey] ~= nil, "missing openWater fish " .. tostring(fKey) .. " in " .. z.key)
    end
    for _, fKey in ipairs(z.pools or {}) do
        Assert(ns.FISH_CATALOG[fKey] ~= nil, "missing pool fish " .. tostring(fKey) .. " in " .. z.key)
    end
    sawForever[z.key] = z.forever and true or false
end
Assert(zoneCount >= 40, "expected full WoW Forever zone database")
Assert(sawForever.zephras_isle == true, "Zephras Isle present as WoW Forever zone")
Assert(sawForever.riverglades == true, "The Riverglades present as WoW Forever zone")
Assert(sawForever.shendralas == true, "Shen'Dralas present as WoW Forever zone")
Assert(sawForever.mount_hyjal == true, "Mount Hyjal present as WoW Forever zone")
AssertEq(#ns.FISHING_PROGRESSION.camps, 3, "3 WoW Forever camp structures defined")

-- Test 14: Skill evaluation, lure projection & no double-counting equipped pole bonus
ResetMocks()
mockState.fishingSkill = 120
mockState.fishingMod = 0
mockState.equipped[16] = { itemID = 6367, link = "[Big Iron Fishing Pole]" } -- +20
mockState.bags[0][1] = { itemID = 6532, link = "[Bright Baubles]" } -- +75
BootAddon()
local snap14 = ns.GuideLogic:GetPlayerSnapshot()
AssertEq(snap14.effectiveSkill, 140, "effective skill includes +20 equipped pole when mod=0")
AssertEq(snap14.projectedSkill, 215, "projected skill includes +75 best lure in bags")
-- When GetProfessionInfo already reports modifier (in-game), don't double count pole
mockState.fishingMod = 20
local snap14b = ns.GuideLogic:GetPlayerSnapshot()
AssertEq(snap14b.effectiveSkill, 140, "no double counting when GetProfessionInfo modifier includes pole")

local redridge = ns.GuideLogic:GetZoneByKey("redridge_mountains") -- min 55, noGetaway 150
local evalRed = ns.GuideLogic:EvaluateZone(redridge, snap14b)
AssertEq(evalRed.status, "LURE_READY", "140 eff + 75 lure reaches Redridge 150 threshold")
AssertEq(evalRed.neededBonus, 10, "needs +10 more to reach 0% getaway")

local feralas = ns.GuideLogic:GetZoneByKey("feralas") -- min 205, noGetaway 300
local evalFer = ns.GuideLogic:EvaluateZone(feralas, snap14b)
AssertEq(evalFer.status, "SOME_GETAWAYS", "215 projected >= 205 minSkill but < 300")

local jaguero = ns.GuideLogic:GetZoneByKey("jaguero_isle") -- min 330, noGetaway 425
local evalJag = ns.GuideLogic:EvaluateZone(jaguero, snap14b)
AssertEq(evalJag.status, "TOO_LOW", "215 projected < 330 minSkill")

-- Test 15: Cooking synergy & recommended zone ranking with faction filtering
ResetMocks()
mockState.fishingSkill = 135
mockState.cookingSkill = 90
mockState.faction = "Horde"
BootAddon()
local snap15 = ns.GuideLogic:GetPlayerSnapshot()
local barrens = ns.GuideLogic:GetZoneByKey("the_barrens")
local evalBarrens = ns.GuideLogic:EvaluateZone(barrens, snap15)
Assert(evalBarrens.hasCookingSynergy == true, "The Barrens Deviate/Sagefish/Longjaw match Cooking 90")
local recs15 = ns.GuideLogic:GetRecommendedZones(snap15)
Assert(#recs15 > 0, "recommended zones non-empty")
for _, r in ipairs(recs15) do
    Assert(r.zone.faction ~= "Alliance", "Alliance-only zones excluded for Horde player: " .. r.zone.key)
end

-- Test 16: Bilingual search, client-localized item override & reverse fish lookup
ResetMocks()
mockState.cookingSkill = 260
mockState.itemInfo[13759] = { name = "Pargo nocturno crudo (Cliente)", icon = 134400 }
BootAddon()
local fishHits = ns.GuideLogic:QueryFish({ search = "Pargo nocturno" })
Assert(#fishHits >= 1 and fishHits[1].key == "nightfin_snapper", "fish search matches Spanish/client localized name")
Assert(fishHits[1].usefulForCooking == true, "Nightfin Snapper flagged useful for Cooking 260")
local alchemyHits = ns.GuideLogic:QueryFish({ category = "alchemy" })
Assert(#alchemyHits >= 3, "alchemy category returns Oily Blackmouth, Firefin, Stonescale Eel, Stranglekelp")
local zoneFishSearch = ns.GuideLogic:QueryZones({ search = "Deviate Fish" })
Assert(#zoneFishSearch >= 2, "zone search matches by fish name (The Barrens & Wailing Caverns)")

-- Test 17: Zone detection (uiMapID, subzone override, and WoW Forever custom zone name fallback)
ResetMocks()
BootAddon()
local zElwynn = ns.GuideLogic:FindCurrentZone(1429, "Elwynn Forest", "")
AssertEq(zElwynn and zElwynn.key, "elwynn_forest", "detects Elwynn by uiMapID 1429")
local zSW = ns.GuideLogic:FindCurrentZone(84, "Stormwind", "")
AssertEq(zSW and zSW.key, "stormwind_city", "detects Stormwind by altMapID 84")
local zJag = ns.GuideLogic:FindCurrentZone(1434, "Stranglethorn Vale", "Jaguero Isle")
AssertEq(zJag and zJag.key, "jaguero_isle", "subzone override detects Jaguero Isle over STV")
local zZephras = ns.GuideLogic:FindCurrentZone(nil, "Zephras Isle", "Shen'dar Village")
AssertEq(zZephras and zZephras.key, "zephras_isle", "detects custom WoW Forever zone Zephras Isle by name")
local zRiver = ns.GuideLogic:FindCurrentZone(nil, "The Riverglades", "Powderfuse Port")
AssertEq(zRiver and zRiver.key, "riverglades", "detects custom WoW Forever zone Riverglades by name")

-- Test 18: Waypoint dispatch (TomTom -> Blizzard C_Map -> Chat fallback)
ResetMocks()
BootAddon()
_G.TomTom = {
    AddWaypoint = function(_, m, x, y, opts)
        table.insert(mockState.tomtomWaypoints, { map = m, x = x, y = y, title = opts and opts.title })
    end,
}
AssertEq(ns.GuideLogic:SetWaypoint(1434, 27.6, 77.0, "Old Man Heming", "Booty Bay"), "tomtom", "prefers TomTom when available")
AssertEq(#mockState.tomtomWaypoints, 1, "TomTom waypoint added")
_G.TomTom = nil
AssertEq(ns.GuideLogic:SetWaypoint(1445, 58.6, 60.0, "Nat Pagle", "Dustwallow Marsh"), "blizzard", "falls back to Blizzard C_Map waypoint")
AssertEq(mockState.userWaypoint.uiMapID, 1445, "Blizzard waypoint mapID")
AssertEq(mockState.superTracked, true, "Blizzard waypoint super-tracked")
mockState.prints = {}
AssertEq(ns.GuideLogic:SetWaypoint(nil, 45.0, 48.4, "Fenn Fairweather", "Zephras Isle"), "chat", "falls back to chat coords for custom map without uiMapID")
Assert(#mockState.prints >= 1, "chat fallback prints coordinates")

-- Test 19: UI integration (Ctrl/Middle-Click Guide toggle, tooltip zone summary, World Map panel, slash commands, locale refresh)
ResetMocks()
mockState.fishingSkill = 135
mockState.cookingSkill = 55
mockState.mapID = 1429
mockState.zoneName = "Elwynn Forest"
mockState.bags[0][1] = { itemID = 6532, link = "[Bright Baubles]" }
BootAddon()

local btn = mockState.frames["FishyActionButton"]
AssertEq(btn:GetAttribute("ctrl-type1"), "none", "ctrl-type1 set to none so Ctrl+Left-Click never casts")
AssertEq(ns.GuideUI.frame:IsShown(), false, "Guide starts hidden")
mockState.ctrlDown = true
btn:GetScript("PreClick")(btn, "LeftButton")
btn:GetScript("PostClick")(btn, "LeftButton")
AssertEq(ns.GuideUI.frame:IsShown(), true, "Ctrl+Left-Click opens Guide")
mockState.ctrlDown = false
btn:GetScript("PostClick")(btn, "MiddleButton")
AssertEq(ns.GuideUI.frame:IsShown(), false, "Middle-Click toggles Guide closed")

-- Tooltip includes compact zone summary and keeps strict 'Fishy' title
local tt19 = {}
_G.GameTooltip = {
    _owner = nil,
    _shown = false,
    SetOwner = function(self, owner)
        tt19 = {}
        self._owner = owner
    end,
    IsOwned = function(self, owner)
        return self._owner == owner
    end,
    AddLine = function(_, text) table.insert(tt19, text) end,
    AddDoubleLine = function(_, left, right)
        tt19[left] = tostring(right)
        table.insert(tt19, tostring(left) .. " | " .. tostring(right))
    end,
    Show = function(self) self._shown = true end,
    Hide = function(self)
        self._shown = false
        self._owner = nil
    end,
}
ns.UI:ShowButtonTooltip(btn)
AssertEq(tt19[1], "Fishy", "tooltip title remains strictly 'Fishy'")
AssertEq(tt19["Zone:"], "Elwynn Forest", "tooltip shows current zone")
Assert(tt19["Key catches:"] ~= nil, "tooltip shows top fish summary")

-- World Map badge updates on map change, stays compact, shows details on hover, opens Guide on click, and respects /fishy map toggle
mockState.worldMapShown = true
mockState.worldMapID = 1444
_G.WorldMapFrame:OnMapChanged()
local mapBadge = ns.GuideUI.worldMapPanel
AssertEq(mapBadge:IsShown(), true, "World Map badge visible on fishable zone")
AssertEq(ns.GuideUI.mapZoneKey, "feralas", "World Map badge tracks viewed map 1444 (Feralas)")
AssertEq(mapBadge:GetHeight(), 22, "World Map badge stays compact (22px height)")
Assert(mapBadge:GetWidth() <= 140, "World Map badge stays compact (<=140px width)")
Assert(string.find(ns.GuideUI.mapBadgeText:GetText(), "205-300", 1, true) ~= nil, "World Map badge shows compact skill range")

mapBadge:GetScript("OnEnter")(mapBadge)
AssertEq(_G.GameTooltip._shown, true, "Hovering World Map badge shows GameTooltip")
AssertEq(_G.GameTooltip:IsOwned(mapBadge), true, "World Map badge owns GameTooltip on hover")
AssertEq(tt19["Feralas"], "Fishy", "World Map badge tooltip shows viewed zone header")
local joinedMapTT = table.concat(tt19, "\n")
Assert(string.find(joinedMapTT, "Min 205 | 0% getaways: 300", 1, true) ~= nil, "World Map tooltip shows skill requirement")
Assert(string.find(joinedMapTT, "Key catches:", 1, true) ~= nil, "World Map tooltip lists zone catches")
Assert(string.find(joinedMapTT, "Click: Open in Fishing Guide", 1, true) ~= nil, "World Map tooltip shows click hint")

mapBadge:GetScript("OnClick")(mapBadge, "LeftButton")
AssertEq(ns.GuideUI.frame:IsShown(), true, "Clicking World Map badge opens Guide")
AssertEq(ns.GuideUI.activeTab, "zones", "Clicking World Map badge switches Guide to Zones tab")
AssertEq(ns.GuideUI.selectedKey, "feralas", "Clicking World Map badge selects viewed zone in Guide")

mapBadge:GetScript("OnLeave")(mapBadge)
AssertEq(_G.GameTooltip._shown, false, "Leaving World Map badge hides GameTooltip")

ns.UI:HandleSlashCommand("map")
AssertEq(mapBadge:IsShown(), false, "/fishy map hides World Map badge")

-- Slash commands: /fishy guide <query>, /fishy zoneinfo, and live Spanish refresh
ns.UI:HandleSlashCommand("guide Hyjal")
AssertEq(ns.GuideUI.frame:IsShown(), true, "/fishy guide Hyjal opens Guide")
AssertEq(ns.GuideUI.selectedKey, "mount_hyjal", "search 'Hyjal' selects Mount Hyjal")
mockState.prints = {}
ns.UI:HandleSlashCommand("zoneinfo")
Assert(#mockState.prints >= 1 and string.find(mockState.prints[1], "1429", 1, true) ~= nil, "/fishy zoneinfo prints uiMapID")
ns.SetLocale("es")
AssertEq(ns.GuideUI.titleText:GetText(), "Fishy - Guía de Pesca WoW Forever", "GuideUI refreshes title on live Spanish switch")

print("ALL FISHY TESTS PASSED")
