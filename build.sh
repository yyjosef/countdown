#!/bin/sh
# Build Countdown.app and install it in ~/Applications.
set -e
cd "$(dirname "$0")"

app="$HOME/Applications/Countdown.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp AppIcon.icns main.swift "$app/Contents/Resources/"
swiftc -swift-version 5 -O main.swift -o "$app/Contents/MacOS/Countdown"
codesign --force -s - "$app"
echo "Installed $app"

# The countdown command
mkdir -p "$HOME/.local/bin"
ln -sf "$PWD/countdown" "$HOME/.local/bin/countdown"
echo "Linked $HOME/.local/bin/countdown"
