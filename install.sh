#!/bin/sh
# Install Countdown from the latest GitHub release:
#
#   curl -fsSL https://raw.githubusercontent.com/yyjosef/countdown/main/install.sh | sh
#
# It puts Countdown.app in ~/Applications and the countdown command in
# ~/.local/bin. Run it again to update.
set -e

url=https://github.com/yyjosef/countdown/releases/latest/download/Countdown.zip
apps="$HOME/Applications"
bin="$HOME/.local/bin"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Downloading Countdown..."
curl -fsSL "$url" -o "$tmp/Countdown.zip"
ditto -x -k "$tmp/Countdown.zip" "$tmp"

# Quit Countdown if it's running, so the new copy can replace it.
if pgrep -qx Countdown; then
  osascript -e 'quit app "Countdown"' >/dev/null 2>&1 || true
  sleep 1
  pkill -x Countdown 2>/dev/null || true
fi

mkdir -p "$apps" "$bin"
rm -rf "$apps/Countdown.app"
mv "$tmp/Countdown.app" "$apps/"
ln -sf "$apps/Countdown.app/Contents/Resources/countdown" "$bin/countdown"

echo "Installed $apps/Countdown.app"
echo "Open Countdown from Spotlight or Launchpad, or run: countdown 10m"

case ":$PATH:" in
  *":$bin:"*) ;;
  *)
    echo
    echo "To use the countdown command, add ~/.local/bin to your PATH:"
    echo "  echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.zprofile"
    echo "Then open a new Terminal window."
    ;;
esac
