# No Clutter Pickup — Thief: The Dark Project Remastered (personal mod)

Clutter that can't go into your inventory (cups, plates, bottles, potted plants, bones, rocks,
shovels, debris...) can no longer be picked up: it doesn't highlight and can't be grabbed.

Still pickable: loot, keys, tools, weapons, food, books/scrolls, quest items (`QuestItems`
archetype, e.g. Lost City masks), anything a mission objective targets, crates/barrels and bodies.

Personal mod: no Workshop, no release zip, no GitHub.

## Files
- `src/dbmods/noclutter.dml`: puts the `NoClutter` script on every `physical` object via the
  `NoClutterScript` metaproperty.
- `src/sq_scripts/noclutter.nut`: the script.
- `build.sh [install]`: packs `build/noclutter.kpf`, `install` copies it to `<game>/mods/`.
  Already added to `mod_path` in `cam_mod.ini` (backup `cam_mod.ini.bak-noclutter`).

## How it works
On `BeginScript` (mission start, save load, object created) each object posts itself
`NoClutterInit`. It counts as clutter if its `FrobInfo` world action has Move (bit 1), its
`InvType` is Junk (or missing, which also means Junk), it doesn't inherit from `Creature`,
`Avatar`, `Barrel` (crates) or `QuestItems`, and no quest var `goal_target_N` points at it.
Clutter gets Move cleared from its world action (the object's own copy of FrobInfo; saved in
the savegame).

Archetype data came from dark.gam (P$FrobInfo, P$InvType, L$MetaProp with LD$MetaProp
priority 0 = archetype parent; P$SymName strings have a u32 length prefix).

## Debug
`NC_DEBUG = 1` writes `[NoClutter] blocked <id> <archetype>` lines to `darkscript.log`.

## Status
v0.1, 2026-12-08: built and installed, debug on, untested in game.
