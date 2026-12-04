# Fishy — One-Button Fishing for WoW Forever

Native Lua addon for **World of Warcraft: Forever** (`1.60.1` / `Interface: 16001`) that combines the entire fishing sequence into **one single keybind** (plus an optional floating button). Defaults to **English**, with live switching to **Spanish** (`Español`).

## Features
1. **Auto-equip best usable fishing pole** from your bags into Main Hand (`slot 16`), saving your combat weapons.
2. **Auto-apply best usable lure** when no lure is active or remaining time is below the configured threshold (default `15s`).
3. **Cast Fishing** automatically once pole and lure are ready.
4. **Reel in with the same key** without moving your mouse: while channeling Fishing, Fishy enables **Soft-Target Interact** (expanded arc & range), boosts splash audio (**Audio Boost**), and temporarily overrides your bound key to `INTERACTTARGET`. Press the **same key** on splash to reel in and loot.
5. **Restore combat weapons** automatically on entering combat (`restoreOnCombat = true`), by right-clicking the floating button, or with `/fishy swap`.

## Installation
1. Link or copy this `Fishy` folder to `<WoW Folder>\_forever_\Interface\AddOns\Fishy`.
2. Open **Options → Keybindings → AddOns → Fishy** and bind **Fish (One-Button)** to a single key.

## Slash Commands (`/fishy`)
- `/fishy status` — Show Fishing skill, best pole, best lure, keybind, and options.
- `/fishy swap` — Toggle between your best fishing pole and saved combat weapons.
- `/fishy save` — Save your currently equipped combat weapons manually.
- `/fishy lang [en|es]` — Switch language between English (`en`) and Spanish (`es`).
- `/fishy ui` — Show or hide the floating button (the keybind keeps working).
- `/fishy lock` — Lock or unlock dragging the floating button.
- `/fishy pole` — Toggle auto-equipping best pole.
- `/fishy lure` — Toggle auto-applying best lure.
- `/fishy combatrestore` — Toggle restoring weapons on combat.
- `/fishy audio` — Toggle Audio Boost while fishing.
- `/fishy sounds` — Toggle cast and reel-in sound effects.
- `/fishy sound <cast|reel> <preset|id|path>` — Choose cast/reel sound (`whoosh`, `coin`, `ping`, `tick`, `chime`, `quest`, `off`, SoundKit ID, or a custom `.ogg`/`.mp3` filename placed in `Interface\AddOns\Fishy\Sounds\`).
- `/fishy shiftclick` — Toggle floating-button shortcuts (**Shift+Left-Click** opens options, **Shift+Right-Click** saves currently equipped combat weapons).
- `/fishy softtarget` — Toggle Soft-Target Interact enhancement.
- `/fishy threshold <sec>` — Set lure renewal threshold in seconds (default `15`).
- `/fishy options` — Open the Fishy options panel.
