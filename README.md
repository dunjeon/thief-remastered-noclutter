# No Clutter Pickup — Thief: The Dark Project Remastered

Clutter that can't go into your inventory (cups, plates, bottles, potted plants, bones, rocks,
shovels, debris...) can no longer be picked up: it doesn't highlight and can't be grabbed.

Still pickable: loot, keys, tools, weapons, food, books and scrolls, quest items (for example the
Lost City masks), anything a mission objective asks for, crates and bodies. Clutter lying near a
pressure plate also stays pickable, because some puzzles need it as a weight (for example the broken
Keeper statue pieces on the pedestals in The Haunted Cathedral).

## Download & install
1. Download **NoClutter-v<version>.zip** from [Releases](https://github.com/dunjeon/thief-remastered-noclutter/releases/latest) and unzip it anywhere.
2. Quit the game, then run the installer:
   - **Windows:** double-click `INSTALL.bat`
   - **Linux / Steam Deck:** run `./install_linux.sh`
3. Done. It finds the game through Steam, copies `noclutter.kpf` into the game's `mods` folder and adds
   it to `mod_path` in `cam_mod.ini` (backup kept as `cam_mod.ini.bak-noclutter`).

To remove it: `UNINSTALL.bat` / `./uninstall_linux.sh`. Manual steps are in the zip's `INSTALL.txt`.
Also on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3852963112) (the game
can't load Workshop mods yet, so the Workshop page explains how to copy the file in by hand).

## Files
- `src/dbmods/noclutter.dml`: puts the `NoClutter` script on every `physical` object via the
  `NoClutterScript` metaproperty.
- `src/sq_scripts/noclutter.nut`: the Squirrel script.
- `build.sh [install]`: packs `build/noclutter.kpf` (stored zip) and copies it to `<game>/mods/`.
- `release.sh`: makes `dist/NoClutter-v<version>.zip` (the .kpf, installers from `release/`, INSTALL.txt, LICENSE).
- `release/installer/`: `install.ps1` (Windows, run by INSTALL.bat) and `install.py` (Linux), same logic.

## Building from source
Needs Python 3. `./build.sh install` (Linux) packs `src/` into `build/noclutter.kpf` and copies it to
the game's `mods` folder; `./release.sh` makes the release zip in `dist/`. On Windows, run
`python tools_pack.py build\noclutter.kpf` and copy the file by hand.

## Debug
Set `NC_DEBUG = 1` in `noclutter.nut` and rebuild to write `[NoClutter]` lines (plates found, and
clutter blocked / kept / restored near a plate / already blocked) to `darkscript.log` in the Saved Games folder. Script compile errors show up there too.

## How it works
On `BeginScript` (mission start, save load, object created) each object posts itself
`NoClutterInit`. It counts as clutter if:
- its `FrobInfo` world action has Move (bit 1, pick up),
- its `InvType` is Junk (or missing, which also means Junk),
- it doesn't inherit from `Creature`, `Avatar`, `Barrel` (crates) or `QuestItems`,
- no quest variable `goal_target_N` points at it,
- and it isn't within 25 units of a pressure plate (`PhysPPlat` property or `PressPlate` archetype).

Plates are found by scanning object IDs 1..8192 once after each round of `BeginScript` messages.
Plates don't get `BeginScript` on a save load, so they can't register themselves. Clutter near a
plate that an older version blocked in a save gets Move back when that save loads.

Clutter gets Move cleared from its world action. The change is on the object itself, so it is
kept in save games.

Archetype data came from dark.gam (`P$FrobInfo`, `P$InvType`, `L$MetaProp` where `LD$MetaProp`
priority 0 is the archetype parent; `P$SymName` strings have a u32 length prefix).

## Status
v0.1, 2026-12-08: tested in game by the user; 138 clutter objects blocked, no script errors.
Released on GitHub and the Steam Workshop (id 3852963112) 2026-12-08.

v0.2, 2026-12-08: clutter near pressure plates stays pickable (puzzle weights). Tested in game by the
user in The Haunted Cathedral on a v0.1 save: all 9 plates found, statue pieces restored and placed on
the pedestal.

## License
MIT, see [LICENSE](LICENSE).
