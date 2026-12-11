#!/usr/bin/env bash

# Primary monitor
export POLYBAR_MONITOR="$(
    polybar --list-monitors | awk -F: '
        NR == 1 { first = $1 }
        /primary/ { primary = $1 }
        END { print (primary != "" ? primary : first) }
    '
)"

# NVIDIA GPU
export POLYBAR_GPU=""

if command -v nvidia-smi >/dev/null 2>&1; then
    if nvidia-smi -L >/dev/null 2>&1; then
        export POLYBAR_GPU="nvidia"
    fi
fi

# CPU temperature
export POLYBAR_TEMP_ZONE=""

for sensor in x86_pkg_temp k10temp cpu-thermal cpu_thermal; do
    if grep -qx "$sensor" /sys/class/thermal/thermal_zone*/type 2>/dev/null; then
        export POLYBAR_TEMP_ZONE="$sensor"
        break
    fi
done

# Internal backlight
export POLYBAR_BACKLIGHT=""

for device in /sys/class/backlight/*; do
    [[ -d "$device" ]] || continue
    export POLYBAR_BACKLIGHT="${device##*/}"
    break
done

# Battery and power adapter
export POLYBAR_BATTERY=""
export POLYBAR_ADAPTER=""

for device in /sys/class/power_supply/*; do
    [[ -r "$device/type" ]] || continue

    case "$(cat "$device/type")" in
    Battery)
        export POLYBAR_BATTERY="${device##*/}"
        ;;
    Mains)
        export POLYBAR_ADAPTER="${device##*/}"
        ;;
    esac
done

# External monitor DDC/CI
export POLYBAR_DDC_BUS=""

if command -v ddcutil >/dev/null 2>&1; then
    export POLYBAR_DDC_BUS="$(
        LC_ALL=C ddcutil detect 2>/dev/null |
            awk '/I2C bus:/ && !found {
                sub(/^.*\/dev\/i2c-/, "")
                print
                found=1
            }'
    )"
fi
