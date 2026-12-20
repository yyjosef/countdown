#!/bin/sh
# Build Countdown and publish it as a GitHub release, which install.sh downloads.
# Raise CFBundleShortVersionString in Info.plist before each new release.
set -e
cd "$(dirname "$0")"

version=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Info.plist)
./build.sh

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
ditto -c -k --norsrc --noextattr --keepParent "$HOME/Applications/Countdown.app" "$tmp/Countdown.zip"

gh release create "v$version" "$tmp/Countdown.zip" --title "Countdown $version" --generate-notes
