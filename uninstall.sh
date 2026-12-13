#!/usr/bin/env bash
set -euo pipefail

TARGET="$HOME/.local/bin/battery-reminder"
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_COMMAND_REAL="$(readlink -f -- "$SCRIPT_DIR/battery-reminder")"

if [[ -L "$TARGET" ]]; then
  LINK_TARGET="$(readlink -f -- "$TARGET" 2>/dev/null || true)"
  if [[ "$LINK_TARGET" == "$PLUGIN_COMMAND_REAL" ]]; then
    rm -- "$TARGET"
    printf 'Removed battery-reminder command. Your reminders were preserved.\n'
  else
    printf 'Refusing to remove an unrelated command at %s\n' "$TARGET" >&2
    exit 1
  fi
else
  printf 'No installed battery-reminder symlink found.\n'
fi
