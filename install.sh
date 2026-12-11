#!/usr/bin/env bash
set -euo pipefail

PLUGIN_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/battery-reminder"
STATE_DIR="$HOME/.local/state/battery-reminder"

command -v python3 >/dev/null 2>&1 || { printf 'Python 3 is required.\n' >&2; exit 1; }
command -v notify-send >/dev/null 2>&1 || { printf 'notify-send is required (Arch package: libnotify).\n' >&2; exit 1; }

mkdir -p "$BIN_DIR" "$CONFIG_DIR" "$STATE_DIR"
chmod +x "$PLUGIN_DIR/battery-reminder"
ln -sfn "$PLUGIN_DIR/battery-reminder" "$BIN_DIR/battery-reminder"

if [[ ! -f "$CONFIG_DIR/config.json" ]]; then
  cat > "$CONFIG_DIR/config.json" <<'JSON'
{
  "intervalSeconds": 30,
  "notificationTimeoutMs": 10000,
  "reminders": []
}
JSON
fi

if [[ ! -f "$STATE_DIR/state.json" ]]; then
  printf '{}\n' > "$STATE_DIR/state.json"
fi

if [[ ":$PATH:" != *":$BIN_DIR:"* ]]; then
  printf 'Add this directory to your PATH if it is not already there:\n  %s\n' "$BIN_DIR"
fi

printf 'Installed. Open a new terminal and run: battery-reminder\n'
printf 'Configuration: %s/config.json\n' "$CONFIG_DIR"
