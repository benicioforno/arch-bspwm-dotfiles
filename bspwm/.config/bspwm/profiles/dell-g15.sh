#!/bin/sh
if xrandr --query | grep -q "^HDMI-0 connected" && xrandr --query | grep -q "^DP-0 connected"; then
    xrandr --output HDMI-0 --mode 1920x1080 --rate 144 --primary --pos 0x0 --output DP-0 --off || xrandr --auto
else
    xrandr --auto
fi
