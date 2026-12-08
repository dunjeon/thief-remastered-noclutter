#!/bin/sh
# Make the release zip dist/NoClutter-v<version>.zip: mods/noclutter.kpf + installers + INSTALL.txt + LICENSE.
# Packs src/ fresh, version comes from src/modinfo.json.
set -e
cd "$(dirname "$0")"
if grep -q "^const NC_DEBUG = 1;" src/sq_scripts/noclutter.nut; then echo "NC_DEBUG is 1: set it to 0 before a release."; exit 1; fi
VER=$(python3 -c 'import json; print(json.load(open("src/modinfo.json"))["version"])')
mkdir -p build dist
rm -f build/noclutter.kpf
python3 tools_pack.py build/noclutter.kpf
STAGE=dist/NoClutter-v$VER
rm -rf "$STAGE" "$STAGE.zip"
mkdir -p "$STAGE/mods"
cp build/noclutter.kpf "$STAGE/mods/"
cp -r release/INSTALL.txt release/INSTALL.bat release/UNINSTALL.bat release/install_linux.sh release/uninstall_linux.sh release/installer LICENSE "$STAGE/"
rm -rf "$STAGE/installer/__pycache__"
(cd "$STAGE" && python3 -m zipfile -c "../NoClutter-v$VER.zip" INSTALL.txt INSTALL.bat UNINSTALL.bat install_linux.sh uninstall_linux.sh installer LICENSE mods)
rm -rf "$STAGE"
python3 -m zipfile -l "dist/NoClutter-v$VER.zip"
echo "Release: $PWD/dist/NoClutter-v$VER.zip"
