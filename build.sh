#!/bin/sh
# Build mods/noclutter.kpf (a stored zip) and optionally install it.
#   ./build.sh          -> build/noclutter.kpf
#   ./build.sh install  -> also copy into the game's mods folder
set -e
cd "$(dirname "$0")"
GAME="${THIEF_DIR:-$HOME/.local/share/Steam/steamapps/common/Thief The Dark Project Remastered}"
mkdir -p build
rm -f build/noclutter.kpf
python3 tools_pack.py build/noclutter.kpf
unzip -l build/noclutter.kpf
if [ "$1" = install ]; then
	cp build/noclutter.kpf "$GAME/mods/noclutter.kpf"
	echo "Installed to $GAME/mods/noclutter.kpf"
fi
