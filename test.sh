#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
./build.sh
runner="$PWD/build/Smoke.app/Contents"
mkdir -p "$runner/MacOS" "$runner/Resources"
cp Resources/*.json Resources/Summary.txt "$runner/Resources/"
swiftc -D TESTING -module-cache-path "$PWD/build/cache" Sources/*.swift Tests/Smoke.swift -o "$runner/MacOS/Smoke"
"$runner/MacOS/Smoke"
