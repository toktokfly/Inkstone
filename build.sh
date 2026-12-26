#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
base="$PWD"
out="$base/build"
app="$out/Inkstone.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$out/cache"
cp Info.plist "$app/Contents/"
cp Resources/{Summary.txt,Inkstone.icns,course.json,slides.json,teach.json} "$app/Contents/Resources/"
swiftc -module-cache-path "$out/cache" Sources/Reference.swift Tools/*.swift -o "$out/makepdf"
(
 cd "$out"
 cp "$base/Resources/Summary.txt" .
 ./makepdf
 cp Inkstone-Daily-Summaries.pdf "$app/Contents/Resources/"
)
swiftc -module-cache-path "$out/cache" Sources/*.swift -o "$app/Contents/MacOS/Inkstone"
codesign --force --sign - "$app"
codesign --verify "$app"
echo "Built $app"
