#!/usr/bin/env bash
set -euo pipefail

TARGET="$HOME/.local/bin/battery-reminder"
if [[ -L "$TARGET" ]]; then
  LINK_TARGET="$(readlink -f -- "$TARGET" || true)"
  SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
  if [[ "$LINK_TARGET" == "$SCRIPT_DIR/battery-reminder" ]]; then
    rm -- "$TARGET"
    printf 'Removed battery-reminder command. Your reminders were preserved.\n'
  else
    printf 'Refusing to remove an unrelated command at %s\n' "$TARGET" >&2
    exit 1
  fi
else
  printf 'No installed battery-reminder symlink found.\n'
fi
