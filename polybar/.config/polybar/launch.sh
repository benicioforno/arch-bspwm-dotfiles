#!/usr/bin/env bash

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/polybar"

# Detect hardware
source "$CONFIG_DIR/scripts/detect-hardware.sh" || exit 1

# Base modules
MODULES="cpu"

# CPU temperature
if [[ -n "$POLYBAR_TEMP_ZONE" ]]; then
    MODULES+=" cpu-temp"
fi

# Memory
MODULES+=" memory"

# NVIDIA GPU
if [[ "$POLYBAR_GPU" == "nvidia" ]]; then
    MODULES+=" gpu"
fi

# External monitor brightness
if [[ -n "$POLYBAR_DDC_BUS" ]]; then
    MODULES+=" brightness-aoc"
fi

# Internal display brightness
if [[ -n "$POLYBAR_BACKLIGHT" ]]; then
    MODULES+=" brightness-notebook"
fi

# Audio and network
MODULES+=" pulseaudio network"

# Battery
if [[ -n "$POLYBAR_BATTERY" && -n "$POLYBAR_ADAPTER" ]]; then
    MODULES+=" battery"
fi

export POLYBAR_MODULES_RIGHT="$MODULES"

# Test mode
if [[ "$1" == "--dry-run" ]]; then
    env | grep '^POLYBAR_' | sort
    exit 0
fi

# Stop existing Polybar instances
pkill -u "$(id -u)" -x polybar 2>/dev/null

while pgrep -u "$(id -u)" -x polybar >/dev/null; do
    sleep 0.2
done

# Launch Polybar
exec polybar --config="$CONFIG_DIR/config.ini" example
