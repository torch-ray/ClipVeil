#!/bin/bash
# Picks the newest non-beta Xcode installed on the CI runner and makes it the active one.
set -euo pipefail

xcode=$(find /Applications -maxdepth 1 -name 'Xcode_*.app' ! -iname '*beta*' ! -iname '*RC*' \
    | sort -V | tail -n 1)

if [[ -z "$xcode" ]]; then
    echo "No Xcode found in /Applications" >&2
    exit 1
fi

sudo xcode-select --switch "$xcode"
xcodebuild -version
swift --version
