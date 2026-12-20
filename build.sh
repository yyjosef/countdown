#!/bin/sh
# Build Countdown.app and install it in ~/Applications.
set -e
cd "$(dirname "$0")"

app="$HOME/Applications/Countdown.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Info.plist "$app/Contents/Info.plist"
cp AppIcon.icns main.swift countdown "$app/Contents/Resources/"

# One app that runs on both Apple Silicon and Intel Macs.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for arch in arm64 x86_64; do
  swiftc -swift-version 5 -O -target "$arch-apple-macos13" main.swift -o "$tmp/$arch"
done
lipo -create "$tmp/arm64" "$tmp/x86_64" -output "$app/Contents/MacOS/Countdown"

# Drop extra file attributes (like a download tag on the icon) before signing.
xattr -cr "$app"
codesign --force -s - "$app"
echo "Installed $app"

# The countdown command
mkdir -p "$HOME/.local/bin"
ln -sf "$PWD/countdown" "$HOME/.local/bin/countdown"
echo "Linked $HOME/.local/bin/countdown"
