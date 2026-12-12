#!/bin/sh

parent=$(bspc query -T -n @parent 2>/dev/null) || exit 0
# The first splitType belongs to the parent, before its child nodes.
orientation=${parent#*'"splitType":"'}
orientation=${orientation%%\"*}

case "$orientation" in
    vertical) bspc node @parent -R 90 ;;
    horizontal) bspc node @parent -R 270 ;;
esac
