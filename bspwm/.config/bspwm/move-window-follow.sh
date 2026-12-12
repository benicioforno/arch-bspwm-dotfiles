#!/bin/sh

window=$(bspc query -N -n focused) || exit 0
target=$1

# Keep the source desktop focused until SlideFX starts the transition.
bspc node "$window" -d "^$target" || exit 1
if [ -x "$HOME/.local/bin/bspwm-slidefx" ]; then
    "$HOME/.local/bin/bspwm-slidefx" -w "$target" || :
fi

# Focus the moved window even if SlideFX was unavailable.
bspc node "$window" -f
