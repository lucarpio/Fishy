local addonName, ns = ...
_G.Fishy = ns

ns.ADDON_NAME = addonName or "Fishy"

ns.ICONS = {
    COMBAT_WEAPON = "Interface\\Icons\\Ability_DualWield",
    FISHING_POLE  = "Interface\\Icons\\INV_Fishingpole_02",
    REEL_IN       = "Interface\\Icons\\INV_Misc_Fish_02",
}

-- Localized keybind labels for Blizzard Keybindings UI (updated via ns.UpdateBindingNames)
_G.BINDING_HEADER_FISHY = "Fishy"

ns.DEFAULTS = {
    locale = "en",
    autoEquipPole = true,
    autoLure = true,
    restoreOnCombat = true,
    audioBoost = true,
    castSounds = true,
    castSound = "whoosh",
    reelSound = "coin",
    shiftClickActions = true,
    softTargetEnhance = true,
    showButton = true,
    lockButton = false,
    showZoneTooltip = true,
    showWorldMapPanel = true,
    lureThreshold = 15,
    buttonPos = {
        point = "CENTER",
        relativePoint = "CENTER",
        x = 0,
        y = -180,
    },
    guidePos = {
        point = "CENTER",
        relativePoint = "CENTER",
        x = 0,
        y = 40,
    },
    guideLastTab = "recommended",
    savedWeapons = nil,
    savedWeaponsByChar = {},
    savedCVars = nil,
}

ns.LOCALES = {
    en = {
        BINDING_FISH = "Fish (One-Button)",
        BINDING_SWAP = "Toggle Fishing Pole / Combat Weapons",

        STATE_REEL_IN = "Reel In",
        STATE_EQUIP_POLE = "Equip Pole",
        STATE_NO_POLE = "No Usable Pole",
        STATE_APPLY_LURE = "Apply Lure",
        STATE_CAST_FISHING = "Cast Fishing",
        MSG_NO_POLE = "No usable fishing pole found in your inventory.",

        MSG_NO_SAVED_WEAPONS = "No saved combat weapons to restore.",
        MSG_WEAPONS_RESTORED = "Combat weapons restored.",
        MSG_WEAPONS_NOT_FOUND = "Could not find your saved weapons in bags (or they are already equipped).",
        MSG_POLE_NOT_FOUND = "No usable fishing pole found in your bags.",
        MSG_POLE_ALREADY_EQUIPPED = "Your best fishing pole is already equipped.",
        MSG_POLE_EQUIPPED = "Equipped pole: %s",
        MSG_WEAPONS_SAVED = "Combat weapons saved: %s",
        MSG_ALREADY_COMBAT_WEAPONS = "Combat weapons are already equipped (updated saved set: %s).",
        MSG_SAVE_POLE_EQUIPPED = "Equip your combat weapons first before saving them.",

        TT_TITLE = "Fishy",
        TT_NEXT_ACTION = "Next action:",
        TT_KEYBIND = "Keybind:",
        TT_UNBOUND = "Unbound (Options > Keybindings)",
        TT_BEST_POLE = "Best pole:",
        TT_NO_USABLE_POLE = "None usable",
        TT_BEST_LURE = "Best lure:",
        TT_NO_LURE = "None in bags",
        TT_ACTIVE_LURE = "Active lure:",
        TT_FISHING = "Fishing:",
        TT_COOKING = "Cooking:",
        TT_NOT_LEARNED = "Not learned",
        TT_LEFT_CLICK = "Left-Click: Execute next step",
        TT_RIGHT_CLICK = "Right-Click: Restore combat weapons",
        TT_SHIFT_LEFT_CLICK = "Shift+Left-Click: Open options",
        TT_SHIFT_RIGHT_CLICK = "Shift+Right-Click: Save current weapons",
        TT_CTRL_MIDDLE_CLICK = "Ctrl+Left / Middle-Click: Open Fishing Guide",
        TT_DRAG_HINT = "Drag (or Alt+Drag if locked): Move button",
        TT_ZONE = "Zone:",
        TT_ZONE_STATUS = "Fishing here:",
        TT_ZONE_FISH = "Key catches:",
        TT_ZONE_COOK_TAG = "[Cook]",

        STATUS_NO_GETAWAY = "0% getaways",
        STATUS_LURE_REACHES = "0%% getaways with lure (+%d)",
        STATUS_SOME_GETAWAYS = "Some getaways (0%% at %d)",
        STATUS_SKILL_TOO_LOW = "Skill too low (min %d)",

        GUIDE_TITLE = "Fishy - WoW Forever Fishing Guide",
        GUIDE_TAB_RECOMMENDED = "For My Skill",
        GUIDE_TAB_ZONES = "Zones",
        GUIDE_TAB_FISH = "Fish",
        GUIDE_TAB_PROGRESSION = "Progression",
        GUIDE_SEARCH_PLACEHOLDER = "Search zone or fish (EN/ES)...",
        GUIDE_CURRENT_ZONE_BTN = "Current Zone",
        GUIDE_FILTER_ALL = "All",
        GUIDE_FILTER_KALIMDOR = "Kalimdor",
        GUIDE_FILTER_EK = "Eastern Kingdoms",
        GUIDE_FILTER_FOREVER = "WoW Forever",
        GUIDE_FILTER_DUNGEON = "Dungeons",
        GUIDE_FILTER_MY_FACTION = "My Faction",
        GUIDE_CAT_ALL = "All",
        GUIDE_CAT_COOKING = "Cooking",
        GUIDE_CAT_ALCHEMY = "Alchemy",
        GUIDE_CAT_QUEST = "Quest",
        GUIDE_CAT_FOREVER = "WoW Forever",
        GUIDE_CAT_SEASONAL = "Time / Season",
        GUIDE_SECTION_OPEN_WATER = "Open Water Catches",
        GUIDE_SECTION_POOLS = "Schools / Pools",
        GUIDE_SECTION_SPOTS = "Fishing Spots & Waypoints",
        GUIDE_SECTION_COOKING = "Cooking Synergy",
        GUIDE_SECTION_NOTES = "WoW Forever Notes",
        GUIDE_SECTION_CAUGHT_IN = "Where to Catch",
        GUIDE_SECTION_MILESTONES = "Rank Milestones & Quests",
        GUIDE_SECTION_TRAINERS = "Fishing Trainers",
        GUIDE_SECTION_CAMPS = "WoW Forever Camp Structures",
        GUIDE_SKILL_SUMMARY = "Fishing: %d (+%d) | Projected: %d | Cooking: %s",
        GUIDE_REQ_SKILL = "Min %d | 0%% getaways: %d",
        GUIDE_WAYPOINT_SET = "Waypoint set: %s (%.1f, %.1f)",
        GUIDE_WAYPOINT_CHAT = "Coordinates for %s: %s (%.1f, %.1f)",
        GUIDE_SHIFT_CLICK_HINT = "Shift+Click a fish to link it in chat",
        GUIDE_CLICK_WAYPOINT_HINT = "Click a spot to set a waypoint",
        GUIDE_NO_RESULTS = "No matching zones or fish found.",
        GUIDE_FOREVER_BADGE = "Forever",
        GUIDE_COOK_SYNERGY_BADGE = "Cooking+",
        GUIDE_POOL_TAG = "Pool",
        GUIDE_OPEN_TAG = "Open Water",

        MAP_PANEL_TITLE = "Fishy - Zone Info",
        MAP_OPEN_GUIDE = "Open in Guide",
        MAP_TOOLTIP_CLICK_HINT = "Click: Open in Fishing Guide",

        OPT_SHOW_BUTTON = "Show floating button",
        OPT_SHOW_BUTTON_TT = "Shows or hides the floating button (your keybind always keeps working).",
        OPT_LOCK_BUTTON = "Lock floating button position",
        OPT_LOCK_BUTTON_TT = "Prevents accidental dragging (hold Alt to drag while locked).",
        OPT_SHOW_ZONE_TOOLTIP = "Show current zone fish in button tooltip",
        OPT_SHOW_ZONE_TOOLTIP_TT = "Displays your current zone's fishing skill requirement and top catches in the floating button tooltip.",
        OPT_SHOW_WORLD_MAP = "Show Fishy panel on World Map",
        OPT_SHOW_WORLD_MAP_TT = "Displays a compact Fishy badge on the World Map with hover catches and one-click Guide access.",
        OPT_THRESHOLD_LABEL = "Reapply lure when remaining time is under: %ds",
        OPT_SWAP_BTN = "Toggle Pole / Weapons",
        OPT_OPEN_GUIDE_BTN = "Open Fishing Guide",

        OPT_TITLE = "Fishy - One-Button Fishing",
        OPT_SUBTITLE = "Assign your single keybind in Options > Keybindings > AddOns > Fishy.",
        OPT_LANGUAGE = "Language:",
        OPT_LANG_EN = "English",
        OPT_LANG_ES = "Español",
        OPT_AUTO_EQUIP_POLE = "Auto-equip best usable fishing pole",
        OPT_AUTO_EQUIP_POLE_TT = "Equips the fishing pole with the highest Fishing bonus from your bags before casting.",
        OPT_AUTO_LURE = "Auto-apply best usable lure",
        OPT_AUTO_LURE_TT = "Applies the best lure in your bags when no lure is active or it is about to expire.",
        OPT_RESTORE_COMBAT = "Auto-restore combat weapons on entering combat",
        OPT_RESTORE_COMBAT_TT = "Re-equips your saved main-hand and off-hand weapons when entering combat.",
        OPT_SOFT_TARGET = "Enhance Soft-Target Interact while fishing",
        OPT_SOFT_TARGET_TT = "Enables SoftTargetInteract with expanded arc and range while channeling Fishing.",
        OPT_AUDIO_BOOST = "Boost splash sound (Audio Boost)",
        OPT_AUDIO_BOOST_TT = "Raises SFX volume and lowers music/ambience while fishing, restoring everything afterward.",
        OPT_CAST_SOUNDS = "Play sounds on cast and reel-in",
        OPT_CAST_SOUNDS_TT = "Plays an audio cue when you cast your line and when you reel it back in.",
        OPT_CAST_SOUND_LABEL = "Cast sound:",
        OPT_REEL_SOUND_LABEL = "Reel-in sound:",
        OPT_SOUND_TEST = "Test",
        OPT_SOUND_CUSTOM_HINT = "Custom .ogg/.mp3 files go in Interface\\AddOns\\Fishy\\Sounds\\ (restart WoW after adding new files).",
        OPT_SHIFT_CLICK = "Enable Shift+Click shortcuts on button",
        OPT_SHIFT_CLICK_TT = "Shift+Left-Click opens Fishy options; Shift+Right-Click saves your currently equipped combat weapons.",
        OPT_SHOW_BUTTON = "Show floating button",
        OPT_SHOW_BUTTON_TT = "Shows or hides the floating button (your keybind always keeps working).",
        OPT_LOCK_BUTTON = "Lock floating button position",
        OPT_LOCK_BUTTON_TT = "Prevents accidental dragging (hold Alt to drag while locked).",
        OPT_THRESHOLD_LABEL = "Reapply lure when remaining time is under: %ds",
        OPT_SWAP_BTN = "Toggle Pole / Weapons",

        STATUS_HEADER = "--- Fishy Status ---",
        STATUS_SKILL = "Fishing Skill: %s",
        STATUS_SKILL_UNKNOWN = "Unknown",
        STATUS_KEYBIND = "Keybind: %s",
        STATUS_BEST_POLE = "Best usable pole: %s",
        STATUS_BEST_LURE = "Best usable lure: %s",
        STATUS_ACTIVE_LURE = "Active lure: %s",
        STATUS_SAVED_WEAPONS = "Saved combat weapons: %s",
        STATUS_LURE_READY = " (Ready)",
        STATUS_LURE_RENEW = " (Renew soon)",
        STATUS_NONE = "None",
        STATUS_OPTIONS = "Options: pole=%s, lure=%s, combat=%s, audio=%s, softtarget=%s, threshold=%ds, lang=%s",

        OPT_ON = "|cff33ff66ENABLED|r",
        OPT_OFF = "|cffff4444DISABLED|r",
        TOGGLE_SHOW_BUTTON = "Floating button",
        TOGGLE_LOCK_BUTTON = "Lock button",
        TOGGLE_AUTO_POLE = "Auto-equip best pole",
        TOGGLE_AUTO_LURE = "Auto-apply best lure",
        TOGGLE_RESTORE_COMBAT = "Restore weapons in combat",
        TOGGLE_AUDIO_BOOST = "Audio Boost",
        TOGGLE_CAST_SOUNDS = "Cast & reel-in sounds",
        TOGGLE_SHIFT_CLICK = "Shift+Click shortcuts",
        TOGGLE_SOFT_TARGET = "Soft-Target Interact",
        TOGGLE_ZONE_TOOLTIP = "Zone info in tooltip",
        TOGGLE_WORLD_MAP = "World Map panel",

        HELP_HEADER = "Available commands:",
        HELP_STATUS = "/fishy status - Show pole, lure, keybind, and options status",
        HELP_GUIDE = "/fishy guide [query] - Open or search the Fishing Guide (alias: /fishy zones)",
        HELP_MAP = "/fishy map - Toggle the World Map fishing panel",
        HELP_ZONETOOLTIP = "/fishy zonetooltip - Toggle zone fish summary in button tooltip",
        HELP_ZONEINFO = "/fishy zoneinfo - Print current uiMapID, zone, and subzone diagnostics",
        HELP_SWAP = "/fishy swap - Toggle between best pole and saved combat weapons",
        HELP_SAVE = "/fishy save - Save your currently equipped combat weapons",
        HELP_UI = "/fishy ui - Show or hide the floating button",
        HELP_LOCK = "/fishy lock - Lock or unlock dragging the floating button",
        HELP_POLE = "/fishy pole - Toggle auto-equipping best pole",
        HELP_LURE = "/fishy lure - Toggle auto-applying best lure",
        HELP_COMBATRESTORE = "/fishy combatrestore - Toggle restoring weapons on combat",
        HELP_AUDIO = "/fishy audio - Toggle Audio Boost while fishing",
        HELP_SOUNDS = "/fishy sounds - Toggle cast and reel-in sounds",
        HELP_SOUND_SET = "/fishy sound <cast|reel> <preset|id|path> - Set cast/reel sound",
        HELP_SHIFTCLICK = "/fishy shiftclick - Toggle Shift+Click shortcuts on the floating button",
        HELP_SOFTTARGET = "/fishy softtarget - Toggle Soft-Target Interact enhancement",
        HELP_THRESHOLD = "/fishy threshold <sec> - Seconds left before reapplying lure (default 15)",
        HELP_LANG = "/fishy lang [en|es] - Switch language between English and Spanish",
        HELP_OPTIONS = "/fishy options - Open the options panel",

        MSG_ZONEINFO = "Zone info -> uiMapID: %s | Zone: %s | SubZone: %s | Matched: %s",

        MSG_THRESHOLD_SET = "Lure renewal threshold set to %d seconds.",
        MSG_THRESHOLD_USAGE = "Usage: /fishy threshold <seconds> (0 to 600)",
        MSG_LANG_SET = "Language set to %s.",
        MSG_LANG_USAGE = "Usage: /fishy lang [en|es]",
        MSG_SOUND_SET = "%s set to: %s",
        MSG_SOUND_USAGE = "Usage: /fishy sound <cast|reel> <whoosh|coin|ping|tick|chime|quest|off|soundID|filePath>",
        MSG_SOUND_PLAY_FAILED = "Could not play '%s'. Put .ogg/.mp3 files in Interface\\AddOns\\Fishy\\Sounds\\ and restart WoW after adding new files.",
        MSG_UNKNOWN_CMD = "Unknown command '%s'. Type /fishy help.",
        LANG_NAME_EN = "English",
        LANG_NAME_ES = "Español",
    },
    es = {
        BINDING_FISH = "Pescar (Botón Único)",
        BINDING_SWAP = "Alternar Caña / Armas de Combate",

        STATE_REEL_IN = "Recoger Boya",
        STATE_EQUIP_POLE = "Equipar Caña",
        STATE_NO_POLE = "Sin Caña Usable",
        STATE_APPLY_LURE = "Aplicar Cebo",
        STATE_CAST_FISHING = "Lanzar Pesca",
        MSG_NO_POLE = "No tienes ninguna caña de pescar usable en tu inventario.",

        MSG_NO_SAVED_WEAPONS = "No hay armas de combate guardadas para restaurar.",
        MSG_WEAPONS_RESTORED = "Armas de combate restauradas.",
        MSG_WEAPONS_NOT_FOUND = "No se encontraron tus armas guardadas en las bolsas (o ya están equipadas).",
        MSG_POLE_NOT_FOUND = "No se encontró ninguna caña de pescar usable en las bolsas.",
        MSG_POLE_ALREADY_EQUIPPED = "Ya llevas equipada tu mejor caña.",
        MSG_POLE_EQUIPPED = "Caña equipada: %s",
        MSG_WEAPONS_SAVED = "Armas de combate guardadas: %s",
        MSG_ALREADY_COMBAT_WEAPONS = "Ya llevas armas de combate equipadas (set guardado actualizado: %s).",
        MSG_SAVE_POLE_EQUIPPED = "Equipa primero tus armas de combate antes de guardarlas.",

        TT_TITLE = "Fishy",
        TT_NEXT_ACTION = "Siguiente acción:",
        TT_KEYBIND = "Tecla asignada:",
        TT_UNBOUND = "Sin asignar (Opciones > Atajos)",
        TT_BEST_POLE = "Mejor caña:",
        TT_NO_USABLE_POLE = "Ninguna usable",
        TT_BEST_LURE = "Mejor cebo:",
        TT_NO_LURE = "Ninguno en bolsas",
        TT_ACTIVE_LURE = "Cebo activo:",
        TT_FISHING = "Pesca:",
        TT_COOKING = "Cocina:",
        TT_NOT_LEARNED = "No aprendida",
        TT_LEFT_CLICK = "Clic Izquierdo: Ejecutar siguiente paso",
        TT_RIGHT_CLICK = "Clic Derecho: Restaurar armas de combate",
        TT_SHIFT_LEFT_CLICK = "Shift+Clic Izquierdo: Abrir opciones",
        TT_SHIFT_RIGHT_CLICK = "Shift+Clic Derecho: Guardar armas actuales",
        TT_CTRL_MIDDLE_CLICK = "Ctrl+Clic Izq. / Clic Central: Abrir Guía de Pesca",
        TT_DRAG_HINT = "Arrastrar (o Alt+Arrastrar si bloqueado): Mover botón",
        TT_ZONE = "Zona:",
        TT_ZONE_STATUS = "Pesca aquí:",
        TT_ZONE_FISH = "Peces clave:",
        TT_ZONE_COOK_TAG = "[Cocina]",

        STATUS_NO_GETAWAY = "0% escapes",
        STATUS_LURE_REACHES = "0%% escapes con cebo (+%d)",
        STATUS_SOME_GETAWAYS = "Algunos escapes (0%% en %d)",
        STATUS_SKILL_TOO_LOW = "Nivel insuficiente (mín %d)",

        GUIDE_TITLE = "Fishy - Guía de Pesca WoW Forever",
        GUIDE_TAB_RECOMMENDED = "Para mi nivel",
        GUIDE_TAB_ZONES = "Zonas",
        GUIDE_TAB_FISH = "Peces",
        GUIDE_TAB_PROGRESSION = "Progresión",
        GUIDE_SEARCH_PLACEHOLDER = "Buscar zona o pez (ES/EN)...",
        GUIDE_CURRENT_ZONE_BTN = "Zona actual",
        GUIDE_FILTER_ALL = "Todas",
        GUIDE_FILTER_KALIMDOR = "Kalimdor",
        GUIDE_FILTER_EK = "Reinos del Este",
        GUIDE_FILTER_FOREVER = "WoW Forever",
        GUIDE_FILTER_DUNGEON = "Mazmorras",
        GUIDE_FILTER_MY_FACTION = "Mi facción",
        GUIDE_CAT_ALL = "Todos",
        GUIDE_CAT_COOKING = "Cocina",
        GUIDE_CAT_ALCHEMY = "Alquimia",
        GUIDE_CAT_QUEST = "Misión",
        GUIDE_CAT_FOREVER = "WoW Forever",
        GUIDE_CAT_SEASONAL = "Horario / Estación",
        GUIDE_SECTION_OPEN_WATER = "Agua abierta",
        GUIDE_SECTION_POOLS = "Bancos de peces (Pools)",
        GUIDE_SECTION_SPOTS = "Puntos de pesca y Waypoints",
        GUIDE_SECTION_COOKING = "Sinergia con Cocina",
        GUIDE_SECTION_NOTES = "Notas de WoW Forever",
        GUIDE_SECTION_CAUGHT_IN = "Dónde se pesca",
        GUIDE_SECTION_MILESTONES = "Rangos y Misiones clave",
        GUIDE_SECTION_TRAINERS = "Instructores de Pesca",
        GUIDE_SECTION_CAMPS = "Campamentos de WoW Forever",
        GUIDE_SKILL_SUMMARY = "Pesca: %d (+%d) | Proyectada: %d | Cocina: %s",
        GUIDE_REQ_SKILL = "Mín %d | 0%% escapes: %d",
        GUIDE_WAYPOINT_SET = "Waypoint creado: %s (%.1f, %.1f)",
        GUIDE_WAYPOINT_CHAT = "Coordenadas para %s: %s (%.1f, %.1f)",
        GUIDE_SHIFT_CLICK_HINT = "Shift+Clic en un pez para enlazarlo en el chat",
        GUIDE_CLICK_WAYPOINT_HINT = "Clic en un punto para crear waypoint",
        GUIDE_NO_RESULTS = "No se encontraron zonas o peces que coincidan.",
        GUIDE_FOREVER_BADGE = "Forever",
        GUIDE_COOK_SYNERGY_BADGE = "Cocina+",
        GUIDE_POOL_TAG = "Banco",
        GUIDE_OPEN_TAG = "Agua abierta",

        MAP_PANEL_TITLE = "Fishy - Pesca en zona",
        MAP_OPEN_GUIDE = "Abrir en Guía",
        MAP_TOOLTIP_CLICK_HINT = "Clic: Abrir en la Guía de Pesca",

        OPT_TITLE = "Fishy - Pesca con Un Solo Botón",
        OPT_SUBTITLE = "Asigna tu tecla única en Opciones > Atajos de Teclado > AddOns > Fishy.",
        OPT_LANGUAGE = "Idioma:",
        OPT_LANG_EN = "English",
        OPT_LANG_ES = "Español",
        OPT_AUTO_EQUIP_POLE = "Equipar automáticamente la mejor caña usable",
        OPT_AUTO_EQUIP_POLE_TT = "Equipa la caña con mayor bonus de Pesca de tus bolsas antes de lanzar.",
        OPT_AUTO_LURE = "Aplicar automáticamente el mejor cebo usable",
        OPT_AUTO_LURE_TT = "Aplica el mejor cebo del inventario cuando no haya cebo activo o esté por caducar.",
        OPT_RESTORE_COMBAT = "Restaurar armas automáticamente al entrar en combate",
        OPT_RESTORE_COMBAT_TT = "Re-equipa tus armas de mano principal y secundaria guardadas cuando entras en combate.",
        OPT_SOFT_TARGET = "Mejorar Soft-Target Interact al lanzar la caña",
        OPT_SOFT_TARGET_TT = "Activa SoftTargetInteract con rango y arco ampliados mientras pescas.",
        OPT_AUDIO_BOOST = "Amplificar sonido del chapoteo (Audio Boost)",
        OPT_AUDIO_BOOST_TT = "Sube el volumen SFX y baja música/ambiente mientras pescas, restaurando todo al terminar.",
        OPT_CAST_SOUNDS = "Reproducir sonidos al lanzar y recoger la caña",
        OPT_CAST_SOUNDS_TT = "Reproduce un aviso de sonido al lanzar el anzuelo y al recoger la línea.",
        OPT_CAST_SOUND_LABEL = "Sonido al lanzar:",
        OPT_REEL_SOUND_LABEL = "Sonido al recoger:",
        OPT_SOUND_TEST = "Probar",
        OPT_SOUND_CUSTOM_HINT = "Los archivos .ogg/.mp3 propios van en Interface\\AddOns\\Fishy\\Sounds\\ (reinicia WoW tras añadir archivos nuevos).",
        OPT_SHIFT_CLICK = "Activar atajos Shift+Clic en el botón",
        OPT_SHIFT_CLICK_TT = "Shift+Clic Izquierdo abre las opciones de Fishy; Shift+Clic Derecho guarda tus armas de combate equipadas.",
        OPT_SHOW_BUTTON = "Mostrar botón flotante",
        OPT_SHOW_BUTTON_TT = "Muestra u oculta el botón visual flotante (el atajo de teclado sigue funcionando siempre).",
        OPT_LOCK_BUTTON = "Bloquear posición del botón flotante",
        OPT_LOCK_BUTTON_TT = "Evita mover el botón accidentalmente (mantén Alt para arrastrarlo bloqueado).",
        OPT_SHOW_ZONE_TOOLTIP = "Mostrar peces de la zona en el tooltip del botón",
        OPT_SHOW_ZONE_TOOLTIP_TT = "Muestra el requisito de Pesca y los peces principales de tu zona actual en el tooltip del botón flotante.",
        OPT_SHOW_WORLD_MAP = "Mostrar panel de Fishy en el Mapa Mundial",
        OPT_SHOW_WORLD_MAP_TT = "Muestra una insignia compacta de Fishy en el Mapa Mundial con los peces al pasar el ratón y acceso en un clic a la Guía.",
        OPT_THRESHOLD_LABEL = "Renovar cebo cuando queden menos de: %ds",
        OPT_SWAP_BTN = "Alternar Caña / Armas",
        OPT_OPEN_GUIDE_BTN = "Abrir Guía de Pesca",

        STATUS_HEADER = "--- Estado de Fishy ---",
        STATUS_SKILL = "Habilidad de Pesca: %s",
        STATUS_SKILL_UNKNOWN = "Desconocida",
        STATUS_KEYBIND = "Atajo único: %s",
        STATUS_BEST_POLE = "Mejor caña usable: %s",
        STATUS_BEST_LURE = "Mejor cebo usable: %s",
        STATUS_ACTIVE_LURE = "Cebo activo: %s",
        STATUS_SAVED_WEAPONS = "Armas de combate guardadas: %s",
        STATUS_LURE_READY = " (Listo)",
        STATUS_LURE_RENEW = " (Por renovar)",
        STATUS_NONE = "Ninguno",
        STATUS_OPTIONS = "Opciones: caña=%s, cebo=%s, combate=%s, audio=%s, softtarget=%s, umbral=%ds, idioma=%s",

        OPT_ON = "|cff33ff66ACTIVADO|r",
        OPT_OFF = "|cffff4444DESACTIVADO|r",
        TOGGLE_SHOW_BUTTON = "Botón flotante",
        TOGGLE_LOCK_BUTTON = "Bloquear botón",
        TOGGLE_AUTO_POLE = "Auto-equipar mejor caña",
        TOGGLE_AUTO_LURE = "Auto-aplicar mejor cebo",
        TOGGLE_RESTORE_COMBAT = "Restaurar armas en combate",
        TOGGLE_AUDIO_BOOST = "Audio Boost",
        TOGGLE_CAST_SOUNDS = "Sonidos de lanzar y recoger",
        TOGGLE_SHIFT_CLICK = "Atajos Shift+Clic",
        TOGGLE_SOFT_TARGET = "Soft-Target Interact",
        TOGGLE_ZONE_TOOLTIP = "Resumen de zona en tooltip",
        TOGGLE_WORLD_MAP = "Panel en Mapa Mundial",

        HELP_HEADER = "Comandos disponibles:",
        HELP_STATUS = "/fishy status - Muestra estado de caña, cebo, atajo y opciones",
        HELP_GUIDE = "/fishy guide [búsqueda] - Abre o busca en la Guía de Pesca (alias: /fishy zones)",
        HELP_MAP = "/fishy map - Activa/desactiva el panel de pesca en el Mapa Mundial",
        HELP_ZONETOOLTIP = "/fishy zonetooltip - Activa/desactiva el resumen de zona en el tooltip",
        HELP_ZONEINFO = "/fishy zoneinfo - Muestra diagnóstico de uiMapID, zona y subzona actual",
        HELP_SWAP = "/fishy swap - Alterna entre tu mejor caña y tus armas de combate",
        HELP_SAVE = "/fishy save - Guarda las armas de combate equipadas actualmente",
        HELP_UI = "/fishy ui - Muestra u oculta el botón flotante",
        HELP_LOCK = "/fishy lock - Bloquea o desbloquea mover el botón flotante",
        HELP_POLE = "/fishy pole - Activa/desactiva equipar mejor caña",
        HELP_LURE = "/fishy lure - Activa/desactiva aplicar mejor cebo",
        HELP_COMBATRESTORE = "/fishy combatrestore - Activa/desactiva restaurar armas al entrar en combate",
        HELP_AUDIO = "/fishy audio - Activa/desactiva Audio Boost al pescar",
        HELP_SOUNDS = "/fishy sounds - Activa/desactiva sonidos al lanzar y recoger",
        HELP_SOUND_SET = "/fishy sound <cast|reel> <preset|id|ruta> - Configura el sonido",
        HELP_SHIFTCLICK = "/fishy shiftclick - Activa/desactiva atajos Shift+Clic en el botón flotante",
        HELP_SOFTTARGET = "/fishy softtarget - Activa/desactiva mejora de Soft-Target Interact",
        HELP_THRESHOLD = "/fishy threshold <seg> - Segundos restantes para renovar cebo (defecto 15)",
        HELP_LANG = "/fishy lang [en|es] - Cambia el idioma entre inglés y español",
        HELP_OPTIONS = "/fishy options - Abre el panel de opciones",

        MSG_ZONEINFO = "Info zona -> uiMapID: %s | Zona: %s | SubZona: %s | Coincidencia: %s",

        MSG_THRESHOLD_SET = "Umbral de renovación de cebo ajustado a %d segundos.",
        MSG_THRESHOLD_USAGE = "Uso: /fishy threshold <segundos> (0 a 600)",
        MSG_LANG_SET = "Idioma cambiado a %s.",
        MSG_LANG_USAGE = "Uso: /fishy lang [en|es]",
        MSG_SOUND_SET = "%s cambiado a: %s",
        MSG_SOUND_USAGE = "Uso: /fishy sound <cast|reel> <whoosh|coin|ping|tick|chime|quest|off|soundID|rutaArchivo>",
        MSG_SOUND_PLAY_FAILED = "No se pudo reproducir '%s'. Coloca archivos .ogg/.mp3 en Interface\\AddOns\\Fishy\\Sounds\\ y reinicia WoW tras añadir archivos nuevos.",
        MSG_UNKNOWN_CMD = "Comando desconocido '%s'. Escribe /fishy help.",
        LANG_NAME_EN = "English",
        LANG_NAME_ES = "Español",
    },
}

function ns.GetLocale()
    local loc = ns.db and ns.db.locale
    if loc and ns.LOCALES[loc] then
        return loc
    end
    return "en"
end

function ns.L(key, ...)
    local loc = ns.GetLocale()
    local tbl = ns.LOCALES[loc] or ns.LOCALES.en
    local str = tbl[key] or ns.LOCALES.en[key] or key
    if select("#", ...) > 0 then
        return string.format(str, ...)
    end
    return str
end

function ns.UpdateBindingNames()
    _G.BINDING_HEADER_FISHY = "Fishy"
    _G["BINDING_NAME_CLICK FishyActionButton:LeftButton"] = ns.L("BINDING_FISH")
    _G.BINDING_NAME_FISHY_SWAP_WEAPONS = ns.L("BINDING_SWAP")
end

function ns.SetLocale(lang)
    if type(lang) ~= "string" then
        return nil
    end
    local lower = string.lower(lang)
    local normalized = nil
    if lower == "en" or lower == "english" or lower == "ing" or lower == "ingles" or lower == "inglés" then
        normalized = "en"
    elseif lower == "es" or lower == "spanish" or lower == "espanol" or lower == "español" then
        normalized = "es"
    end
    if not normalized then
        return nil
    end

    if ns.db then
        ns.db.locale = normalized
    end
    ns.UpdateBindingNames()
    if ns.Engine and ns.Engine.initialized then
        ns.Engine:UpdateState()
    end
    if ns.UI and ns.UI.initialized and ns.UI.RefreshLocalization then
        ns.UI:RefreshLocalization()
    end
    if ns.GuideUI and ns.GuideUI.initialized and ns.GuideUI.RefreshLocalization then
        ns.GuideUI:RefreshLocalization()
    end
    return normalized
end

ns.UpdateBindingNames()

ns.SOUND_PRESETS = {
    { key = "whoosh", label = "Whoosh", kitKey = "IG_ABILITY_OPEN",                fallbackID = 836 },
    { key = "coin",   label = "Coin",   kitKey = "LOOT_WINDOW_COIN_SOUND",         fallbackID = 120 },
    { key = "ping",   label = "Ping",   kitKey = "MAP_PING",                       fallbackID = 3175 },
    { key = "tick",   label = "Tick",   kitKey = "IG_MAINMENU_OPTION_CHECKBOX_ON", fallbackID = 856 },
    { key = "chime",  label = "Chime",  kitKey = "READY_CHECK",                    fallbackID = 8960 },
    { key = "quest",  label = "Quest",  kitKey = "IG_QUEST_LIST_COMPLETE",         fallbackID = 878 },
    { key = "off",    label = "Off",    kitKey = nil,                              fallbackID = 0 },
}

-- Known Fishing spell IDs across Classic / Modern / Forever client variants
ns.FISHING_SPELL_IDS = {
    [7620] = true,
    [7731] = true,
    [7732] = true,
    [18248] = true,
    [33095] = true,
    [51294] = true,
    [88868] = true,
    [110410] = true,
    [131474] = true,
    [131476] = true,
    [131490] = true,
}

-- Curated fishing poles (itemID -> { bonus, reqSkill })
ns.KNOWN_POLES = {
    [19970] = { bonus = 35, reqSkill = 300 }, -- Arcanite Fishing Pole
    [44050] = { bonus = 30, reqSkill = 300 }, -- Mastercraft Kalu'ak Fishing Pole
    [45991] = { bonus = 30, reqSkill = 300 }, -- Bone Fishing Pole
    [45992] = { bonus = 30, reqSkill = 300 }, -- Jeweled Fishing Pole
    [19022] = { bonus = 25, reqSkill = 100 }, -- Nat Pagle's Extreme Angler FC-5000
    [45858] = { bonus = 25, reqSkill = 1 },   -- Nat's Lucky Fishing Pole
    [6367]  = { bonus = 20, reqSkill = 100 }, -- Big Iron Fishing Pole
    [25978] = { bonus = 20, reqSkill = 1 },   -- Seth's Graphite Fishing Pole
    [6366]  = { bonus = 15, reqSkill = 50 },  -- Darkwood Fishing Pole
    [6365]  = { bonus = 5,  reqSkill = 10 },  -- Strong Fishing Pole
    [12225] = { bonus = 3,  reqSkill = 1 },   -- Blump Family Fishing Pole
    [6256]  = { bonus = 0,  reqSkill = 1 },   -- Fishing Pole
}

-- Curated fishing lures (itemID -> { bonus, reqSkill, duration })
ns.KNOWN_LURES = {
    [46006] = { bonus = 100, reqSkill = 100, duration = 3600 }, -- Glow Worm
    [6533]  = { bonus = 100, reqSkill = 100, duration = 600 },  -- Aquadynamic Fish Attractor
    [34861] = { bonus = 100, reqSkill = 100, duration = 600 },  -- Sharpened Fish Hook
    [6532]  = { bonus = 75,  reqSkill = 100, duration = 600 },  -- Bright Baubles
    [7307]  = { bonus = 75,  reqSkill = 100, duration = 600 },  -- Flesh Eating Worm
    [6530]  = { bonus = 50,  reqSkill = 50,  duration = 600 },  -- Nightcrawlers
    [6811]  = { bonus = 50,  reqSkill = 50,  duration = 600 },  -- Aquadynamic Fish Lens
    [6529]  = { bonus = 25,  reqSkill = 1,   duration = 600 },  -- Shiny Bauble
}

local API = {}
ns.API = API

function API.GetContainerNumSlots(bag)
    if _G.C_Container and _G.C_Container.GetContainerNumSlots then
        return _G.C_Container.GetContainerNumSlots(bag) or 0
    end
    if _G.GetContainerNumSlots then
        return _G.GetContainerNumSlots(bag) or 0
    end
    return 0
end

function API.GetContainerItemID(bag, slot)
    if _G.C_Container and _G.C_Container.GetContainerItemID then
        return _G.C_Container.GetContainerItemID(bag, slot)
    end
    if _G.GetContainerItemID then
        return _G.GetContainerItemID(bag, slot)
    end
    return nil
end

function API.GetContainerItemLink(bag, slot)
    if _G.C_Container and _G.C_Container.GetContainerItemLink then
        return _G.C_Container.GetContainerItemLink(bag, slot)
    end
    if _G.GetContainerItemLink then
        return _G.GetContainerItemLink(bag, slot)
    end
    return nil
end

function API.GetContainerItemInfo(bag, slot)
    if _G.C_Container and _G.C_Container.GetContainerItemInfo then
        return _G.C_Container.GetContainerItemInfo(bag, slot)
    end
    if _G.GetContainerItemInfo then
        local icon, itemCount, locked, quality, readable, lootable, itemLink, isFiltered, noValue, itemID = _G.GetContainerItemInfo(bag, slot)
        if not itemID and not itemLink and not icon then
            return nil
        end
        return {
            iconFileID = icon,
            stackCount = itemCount or 1,
            isLocked = locked,
            quality = quality,
            isReadable = readable,
            hasLoot = lootable,
            hyperlink = itemLink,
            isFiltered = isFiltered,
            hasNoValue = noValue,
            itemID = itemID,
        }
    end
    return nil
end

function API.GetContainerItemCooldown(bag, slot)
    if _G.C_Container and _G.C_Container.GetContainerItemCooldown then
        return _G.C_Container.GetContainerItemCooldown(bag, slot)
    end
    if _G.GetContainerItemCooldown then
        return _G.GetContainerItemCooldown(bag, slot)
    end
    return 0, 0, 1
end

function API.PickupContainerItem(bag, slot)
    if _G.C_Container and _G.C_Container.PickupContainerItem then
        return _G.C_Container.PickupContainerItem(bag, slot)
    end
    if _G.PickupContainerItem then
        return _G.PickupContainerItem(bag, slot)
    end
end

function API.GetItemInfo(item)
    if _G.C_Item and _G.C_Item.GetItemInfo then
        return _G.C_Item.GetItemInfo(item)
    end
    if _G.GetItemInfo then
        return _G.GetItemInfo(item)
    end
    return nil
end

function API.GetItemInfoInstant(item)
    if _G.C_Item and _G.C_Item.GetItemInfoInstant then
        return _G.C_Item.GetItemInfoInstant(item)
    end
    if _G.GetItemInfoInstant then
        return _G.GetItemInfoInstant(item)
    end
    return nil
end

function API.GetItemIconByID(item)
    if _G.C_Item and _G.C_Item.GetItemIconByID then
        return _G.C_Item.GetItemIconByID(item)
    end
    if _G.GetItemIcon then
        return _G.GetItemIcon(item)
    end
    return nil
end

function API.GetItemLink(item)
    if not item then
        return nil
    end
    local _, link = API.GetItemInfo(item)
    return link
end

function API.GetBestMapForUnit(unit)
    if _G.C_Map and _G.C_Map.GetBestMapForUnit then
        return _G.C_Map.GetBestMapForUnit(unit or "player")
    end
    return nil
end

function API.GetMapInfo(uiMapID)
    if uiMapID and _G.C_Map and _G.C_Map.GetMapInfo then
        return _G.C_Map.GetMapInfo(uiMapID)
    end
    return nil
end

function API.GetRealZoneText()
    if _G.GetRealZoneText then
        return _G.GetRealZoneText() or ""
    end
    if _G.GetZoneText then
        return _G.GetZoneText() or ""
    end
    return ""
end

function API.GetSubZoneText()
    if _G.GetSubZoneText then
        return _G.GetSubZoneText() or ""
    end
    return ""
end

function API.GetPlayerFaction()
    if _G.UnitFactionGroup then
        local faction = _G.UnitFactionGroup("player")
        if faction and faction ~= "" then
            return faction
        end
    end
    return "Neutral"
end

function API.EquipItemByName(item, slot)
    if _G.C_Item and _G.C_Item.EquipItemByName then
        return _G.C_Item.EquipItemByName(item, slot)
    end
    if _G.EquipItemByName then
        return _G.EquipItemByName(item, slot)
    end
end

function API.GetSpellName(spellID)
    if not spellID then
        return nil
    end
    if _G.C_Spell and _G.C_Spell.GetSpellName then
        return _G.C_Spell.GetSpellName(spellID)
    end
    if _G.C_Spell and _G.C_Spell.GetSpellInfo then
        local info = _G.C_Spell.GetSpellInfo(spellID)
        if info then
            return info.name
        end
    end
    if _G.GetSpellInfo then
        return (_G.GetSpellInfo(spellID))
    end
    return nil
end

function API.GetSpellTexture(spellID)
    if not spellID then
        return nil
    end
    if _G.C_Spell and _G.C_Spell.GetSpellTexture then
        return _G.C_Spell.GetSpellTexture(spellID)
    end
    if _G.C_Spell and _G.C_Spell.GetSpellInfo then
        local info = _G.C_Spell.GetSpellInfo(spellID)
        if info then
            return info.iconID
        end
    end
    if _G.GetSpellInfo then
        local _, _, icon = _G.GetSpellInfo(spellID)
        return icon
    end
    return nil
end

function API.GetCVar(name)
    if _G.C_CVar and _G.C_CVar.GetCVar then
        return _G.C_CVar.GetCVar(name)
    end
    if _G.GetCVar then
        return _G.GetCVar(name)
    end
    return nil
end

function API.SetCVar(name, value)
    if _G.C_CVar and _G.C_CVar.SetCVar then
        return _G.C_CVar.SetCVar(name, tostring(value))
    end
    if _G.SetCVar then
        return _G.SetCVar(name, tostring(value))
    end
    return false
end

function API.CVarExists(name)
    if _G.C_CVar and _G.C_CVar.GetCVarInfo then
        local val = _G.C_CVar.GetCVarInfo(name)
        return val ~= nil
    end
    return API.GetCVar(name) ~= nil
end

function API.GetFishingSpellName()
    return API.GetSpellName(7620) or "Fishing"
end

function API.GetCookingSpellName()
    return API.GetSpellName(2550) or "Cooking"
end

function API.GetFishingSpellIcon()
    return API.GetSpellTexture(7620) or 136245
end

function API.GetEquippedWeaponIcon(slot)
    local invSlot = slot or (_G.INVSLOT_MAINHAND or 16)
    if _G.GetInventoryItemTexture then
        local tex = _G.GetInventoryItemTexture("player", invSlot)
        if tex then
            return tex
        end
    end
    if _G.GetInventoryItemID then
        local itemID = _G.GetInventoryItemID("player", invSlot)
        if itemID then
            return API.GetItemIconByID(itemID)
        end
    end
    return nil
end

local function CopyDefaults(src, dst)
    if type(dst) ~= "table" then
        dst = {}
    end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

function ns.InitDB()
    _G.FishyDB = CopyDefaults(ns.DEFAULTS, _G.FishyDB)
    ns.db = _G.FishyDB
    ns.UpdateBindingNames()
    return ns.db
end

function ns.Print(msg)
    if _G.DEFAULT_CHAT_FRAME and _G.DEFAULT_CHAT_FRAME.AddMessage then
        _G.DEFAULT_CHAT_FRAME:AddMessage("|cff33ccff[Fishy]|r " .. tostring(msg))
    else
        print("[Fishy] " .. tostring(msg))
    end
end
