#!/usr/bin/env bash

set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/picom"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/picom"

SOURCE="$CONFIG_DIR/picom.conf"
TARGET="$CACHE_DIR/picom.conf"

mkdir -p "$CACHE_DIR"

# Detect widest active monitor
WIDTH="$(
    xrandr --listactivemonitors 2>/dev/null | awk '
        NR > 1 {
            split($3, geometry, /[+\/]/)
            if (geometry[1] + 0 > max)
                max = geometry[1] + 0
        }
        END {
            if (max > 0)
                print max
        }
    ' || true
)"

WIDTH="${WIDTH:-1920}"

# Generate hardware-specific configuration
sed \
    '/^# >>> bspwm-slidefx/,/^# <<< bspwm-slidefx/ {
        s/"-1920"/"-'"$WIDTH"'"/g
        s/"1920"/"'"$WIDTH"'"/g
    }' "$SOURCE" >"$TARGET"

# Test mode
if [[ "${1:-}" == "--dry-run" ]]; then
    echo "Monitor width: $WIDTH"
    echo "Source: $SOURCE"
    echo "Generated config: $TARGET"
    exit 0
fi

# Start compositor if not running
if ! pgrep -u "$(id -u)" -x picom >/dev/null; then
    picom --config "$TARGET" -b
fi
