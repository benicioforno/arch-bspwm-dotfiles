#!/usr/bin/env bash
set -euo pipefail

action=$1
destination=$2
property=_MY_CUSTOM_WORKSPACE_SWITCH
lock_dir="${XDG_RUNTIME_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}}"

mkdir -p -- "$lock_dir"
exec 9>"$lock_dir/bspwm-desktop-switch.lock"
flock 9

current=$(bspc query -D -d focused) || exit 1
mapfile -t desktops < <(bspc query -D)

for index in "${!desktops[@]}"; do
    if [[ "${desktops[index]}" == "$current" ]]; then
        current_index=$index
        break
    fi
done
[[ -v current_index ]] || exit 1
count=${#desktops[@]}

case "$destination" in
    next) target_index=$(( (current_index + 1) % count )) ;;
    prev) target_index=$(( (current_index - 1 + count) % count )) ;;
    last)
        last=$(bspc query -D -d last) || exit 0
        for index in "${!desktops[@]}"; do
            if [[ "${desktops[index]}" == "$last" ]]; then
                target_index=$index
                break
            fi
        done
        ;;
    ''|*[!0-9]*) exit 1 ;;
    *) target_index=$((10#$destination - 1)) ;;
esac

[[ -v target_index ]] && (( target_index >= 0 && target_index < count )) || exit 1
target=${desktops[target_index]}
[[ "$target" != "$current" ]] || exit 0

if [[ "$action" == move ]]; then
    window=$(bspc query -N -n focused) || exit 0
    bspc node "$window" -d "$target"
fi

marked_windows=()
mark_desktop() {
    local desktop=$1 value=$2 node
    while read -r node; do
        if xprop -id "$node" -f "$property" 32i -set "$property" "$value" >/dev/null 2>&1; then
            marked_windows+=("$node")
        fi
    done < <(bspc query -N -d "$desktop" -n .window 2>/dev/null || :)
}

clear_marks() {
    local node
    for node in "${marked_windows[@]}"; do
        xprop -id "$node" -remove "$property" >/dev/null 2>&1 || :
    done
}

if command -v xprop >/dev/null && pgrep -u "$(id -u)" -x picom >/dev/null; then
    trap clear_marks EXIT
    if (( target_index > current_index )); then
        mark_desktop "$current" 1
        mark_desktop "$target" 2
    else
        mark_desktop "$current" 2
        mark_desktop "$target" 1
    fi

    # Let Picom process the X11 property changes before mapping the windows.
    if (( ${#marked_windows[@]} )); then sleep 0.05; fi
fi

bspc desktop -f "$target"
if [[ "$action" == move ]]; then
    bspc node "$window" -f
fi

if (( ${#marked_windows[@]} )); then sleep 0.08; fi
