local _, ns = ...

local AudioAndCVars = {
    active = false,
}
ns.AudioAndCVars = AudioAndCVars

local SOFT_TARGET_CVARS = {
    SoftTargetInteract = "3",
    SoftTargetInteractArc = "2",
    SoftTargetInteractRange = "30",
    SoftTargetInteractRangeIsHard = "0",
    SoftTargetIconGameObject = "1",
}

local function SaveOriginalCVar(saved, name)
    if saved[name] == nil and ns.API.CVarExists(name) then
        local current = ns.API.GetCVar(name)
        if current ~= nil then
            saved[name] = tostring(current)
        end
    end
end

local function ApplyCVarIfPresent(saved, name, targetValue)
    if not ns.API.CVarExists(name) then
        return
    end
    SaveOriginalCVar(saved, name)
    ns.API.SetCVar(name, targetValue)
end

function AudioAndCVars:EnableFishingSession()
    if not ns.db then
        return
    end
    if self.active then
        return
    end

    local wantsSoftTarget = ns.db.softTargetEnhance
    local wantsAudio = ns.db.audioBoost
    if not wantsSoftTarget and not wantsAudio then
        return
    end

    -- Preserve original values across reloads/crashes; never overwrite already-saved originals
    if type(ns.db.savedCVars) ~= "table" then
        ns.db.savedCVars = {}
    end
    local saved = ns.db.savedCVars

    if wantsSoftTarget then
        for cvarName, targetValue in pairs(SOFT_TARGET_CVARS) do
            ApplyCVarIfPresent(saved, cvarName, targetValue)
        end
    end

    if wantsAudio then
        ApplyCVarIfPresent(saved, "Sound_EnableAllSound", "1")
        ApplyCVarIfPresent(saved, "Sound_EnableSFX", "1")
        ApplyCVarIfPresent(saved, "Sound_SFXVolume", "1.0")
        ApplyCVarIfPresent(saved, "Sound_MasterVolume", "1.0")
        ApplyCVarIfPresent(saved, "Sound_MusicVolume", "0.0")
        ApplyCVarIfPresent(saved, "Sound_AmbienceVolume", "0.0")
        ApplyCVarIfPresent(saved, "Sound_DialogVolume", "0.0")
        ApplyCVarIfPresent(saved, "Sound_EnableSoundWhenGameIsInBG", "1")
        ApplyCVarIfPresent(saved, "Sound_ListenerAtCharacter", "1")
        ApplyCVarIfPresent(saved, "Sound_EnableReverb", "0")
    end

    if next(saved) == nil then
        ns.db.savedCVars = nil
    end

    self.active = true
end

function AudioAndCVars:RestoreSession()
    if ns.db and type(ns.db.savedCVars) == "table" then
        for cvarName, originalValue in pairs(ns.db.savedCVars) do
            if ns.API.CVarExists(cvarName) then
                ns.API.SetCVar(cvarName, originalValue)
            end
        end
        ns.db.savedCVars = nil
    end
    self.active = false
end

function AudioAndCVars:RecoverDirtyCVarsOnLogin()
    if ns.db and type(ns.db.savedCVars) == "table" then
        self:RestoreSession()
    end
end

function AudioAndCVars:GetPresetByKey(key)
    if type(key) ~= "string" or type(ns.SOUND_PRESETS) ~= "table" then
        return nil
    end
    local lower = string.lower(key)
    for _, preset in ipairs(ns.SOUND_PRESETS) do
        if preset.key == lower then
            return preset
        end
    end
    return nil
end

function AudioAndCVars:GetNextPresetKey(currentKey)
    if type(ns.SOUND_PRESETS) ~= "table" or #ns.SOUND_PRESETS == 0 then
        return "off"
    end
    local lower = type(currentKey) == "string" and string.lower(currentKey) or nil
    for i, preset in ipairs(ns.SOUND_PRESETS) do
        if preset.key == lower then
            local nextPreset = ns.SOUND_PRESETS[(i % #ns.SOUND_PRESETS) + 1]
            return nextPreset.key
        end
    end
    return ns.SOUND_PRESETS[1].key
end

function AudioAndCVars:GetSoundDisplayName(value)
    if value == nil or value == 0 or value == "" or value == "off" then
        return "Off"
    end
    local preset = self:GetPresetByKey(tostring(value))
    if preset then
        return preset.label
    end
    local num = tonumber(value)
    if num then
        return "ID: " .. tostring(num)
    end
    local base = string.match(tostring(value), "([^/\\]+)$")
    return base or tostring(value)
end

function AudioAndCVars:ResolveSoundFilePath(value)
    if type(value) ~= "string" then
        return value
    end
    local trimmed = string.match(value, "^%s*(.-)%s*$") or ""
    if trimmed == "" then
        return trimmed
    end
    if not string.find(trimmed, "[/\\]") then
        local lower = string.lower(trimmed)
        if string.match(lower, "%.ogg$") or string.match(lower, "%.mp3$") or string.match(lower, "%.wav$") then
            return "Interface\\AddOns\\Fishy\\Sounds\\" .. trimmed
        end
    end
    return trimmed
end

function AudioAndCVars:PlayConfiguredSound(value, reportErrors)
    if value == nil or value == 0 or value == "" or value == "off" then
        return false
    end

    local preset = self:GetPresetByKey(tostring(value))
    if preset then
        if preset.key == "off" then
            return false
        end
        local soundID = (_G.SOUNDKIT and preset.kitKey and _G.SOUNDKIT[preset.kitKey]) or preset.fallbackID
        if soundID and soundID > 0 and _G.PlaySound then
            local ok, willPlay = pcall(_G.PlaySound, soundID, "SFX")
            return ok and willPlay ~= false
        end
        return false
    end

    local num = tonumber(value)
    if num then
        if num > 0 and _G.PlaySound then
            local ok, willPlay = pcall(_G.PlaySound, num, "SFX")
            return ok and willPlay ~= false
        end
        return false
    end

    if type(value) == "string" and _G.PlaySoundFile then
        local resolvedPath = self:ResolveSoundFilePath(value)
        local ok, willPlay = pcall(_G.PlaySoundFile, resolvedPath, "SFX")
        if ok and willPlay ~= false then
            return true
        end
        if reportErrors then
            ns.Print(ns.L("MSG_SOUND_PLAY_FAILED", resolvedPath))
        end
        return false
    end

    return false
end

function AudioAndCVars:PlayCastSound()
    if ns.db and ns.db.castSounds then
        return self:PlayConfiguredSound(ns.db.castSound)
    end
    return false
end

function AudioAndCVars:PlayReelSound()
    if ns.db and ns.db.castSounds then
        return self:PlayConfiguredSound(ns.db.reelSound)
    end
    return false
end
