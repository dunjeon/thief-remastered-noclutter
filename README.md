# No Clutter Pickup — Thief: The Dark Project Remastered

Clutter that can't go into your inventory (cups, plates, bottles, potted plants, bones, rocks,
shovels, debris...) can no longer be picked up: it doesn't highlight and can't be grabbed.

Still pickable: loot, keys, tools, weapons, food, books and scrolls, quest items (for example the
Lost City masks), anything a mission objective asks for, crates and bodies.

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
- `workshop/`: Steam Workshop upload (`upload.sh <steam-login> [visibility] [note]`; ships only the .kpf,
  never the installers), description, `make_preview.py` for `preview.png` and `src/modimage.png`.

## Building from source
Needs Python 3. `./build.sh install` (Linux) packs `src/` into `build/noclutter.kpf` and copies it to
the game's `mods` folder; `./release.sh` makes the release zip in `dist/`. On Windows, run
`python tools_pack.py build\noclutter.kpf` and copy the file by hand.

## Debug
Set `NC_DEBUG = 1` in `noclutter.nut` and rebuild to write `[NoClutter] blocked <id> <archetype>` lines
to `darkscript.log` in the Saved Games folder. Script compile errors show up there too.

## How it works
On `BeginScript` (mission start, save load, object created) each object posts itself
`NoClutterInit`. It counts as clutter if:
- its `FrobInfo` world action has Move (bit 1, pick up),
- its `InvType` is Junk (or missing, which also means Junk),
- it doesn't inherit from `Creature`, `Avatar`, `Barrel` (crates) or `QuestItems`,
- and no quest variable `goal_target_N` points at it.

Clutter gets Move cleared from its world action. The change is on the object itself, so it is
kept in save games.

Archetype data came from dark.gam (`P$FrobInfo`, `P$InvType`, `L$MetaProp` where `LD$MetaProp`
priority 0 is the archetype parent; `P$SymName` strings have a u32 length prefix).

## Status
v0.1, 2026-12-08: tested in game by the user; 138 clutter objects blocked, no script errors.
Released on GitHub and the Steam Workshop (id 3852963112) 2026-12-08.

## License
MIT, see [LICENSE](LICENSE).
