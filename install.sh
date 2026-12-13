#!/usr/bin/env bash
set -euo pipefail

PLUGIN_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/battery-reminder"
STATE_DIR="$HOME/.local/state/battery-reminder"

command -v python3 >/dev/null 2>&1 || { printf 'Python 3 is required.\n' >&2; exit 1; }
command -v notify-send >/dev/null 2>&1 || { printf 'notify-send is required (Arch package: libnotify).\n' >&2; exit 1; }

PLUGIN_COMMAND="$PLUGIN_DIR/battery-reminder"
TARGET="$BIN_DIR/battery-reminder"
PLUGIN_COMMAND_REAL="$(readlink -f -- "$PLUGIN_COMMAND")"

# Never replace an existing command unless it is already this plugin's link.
if [[ -e "$TARGET" || -L "$TARGET" ]]; then
  if [[ -L "$TARGET" ]] && \
     [[ "$(readlink -f -- "$TARGET" 2>/dev/null || true)" == "$PLUGIN_COMMAND_REAL" ]]; then
    printf 'Existing battery-reminder symlink found; keeping it.\n'
  else
    printf 'Refusing to overwrite an existing command at %s\n' "$TARGET" >&2
    exit 1
  fi
else
  INSTALL_LINK=1
fi

mkdir -p "$BIN_DIR" "$CONFIG_DIR" "$STATE_DIR"
chmod +x "$PLUGIN_COMMAND"

# ln -s (without -f) also protects against a path appearing after the check.
if [[ "${INSTALL_LINK:-0}" == 1 ]]; then
  ln -s -- "$PLUGIN_COMMAND" "$TARGET"
fi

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
