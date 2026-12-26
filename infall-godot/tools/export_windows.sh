#!/bin/bash
# Exports the Windows build and zips it with the mods folder beside it. Needs Godot 4.3's export templates.
# Run from infall-godot/:   tools/export_windows.sh [zip path]
cd "$(dirname "$0")/.."
zip_path=${1:-build/Infall-windows.zip}
case "$zip_path" in /*) ;; *) zip_path="$PWD/$zip_path" ;; esac      # the zip is made from inside build/windows
rm -rf build/windows && mkdir -p build/windows
godot --headless --path . --export-release "Windows Desktop" build/windows/Infall.exe 2>&1 | grep -i "error" | grep -v "resources still in use"
[ -f build/windows/Infall.exe ] || { echo "export failed"; exit 1; }
mkdir -p build/windows/mods
cp -r mods/README.md mods/_sample-ship build/windows/mods/
rm -f "$zip_path"
(cd build/windows && zip -q -r "$zip_path" Infall.exe mods)
ls -la "$zip_path"
