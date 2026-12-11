#!/usr/bin/env bash

BUS=14
STEP=5
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/brightness-aoc"

mkdir -p "$(dirname "$CACHE")"

read_brightness() {
    ddcutil --bus "$BUS" getvcp 10 --terse 2>/dev/null |
        awk '$1=="VCP" && $3=="C" && $5>0 {printf "%.0f\n", $4/$5*100}'
}

case "$1" in
get)
    if [[ -s "$CACHE" ]]; then
        printf '%s%%\n' "$(cat "$CACHE")"
    else
        echo "--%"
    fi
    ;;

up | down | refresh)
    exec 9>"${CACHE}.lock"
    flock 9

    if [[ "$1" == "refresh" ]]; then
        value=$(read_brightness)
        [[ -n "$value" ]] || exit 1
    else
        value=$(cat "$CACHE" 2>/dev/null)
        [[ "$value" =~ ^[0-9]+$ ]] || value=$(read_brightness)
        [[ "$value" =~ ^[0-9]+$ ]] || exit 1

        if [[ "$1" == "up" ]]; then
            value=$((value + STEP))
        else
            value=$((value - STEP))
        fi

        ((value > 100)) && value=100
        ((value < 0)) && value=0

        ddcutil --bus "$BUS" --noverify setvcp 10 "$value" 2>/dev/null || exit 1
    fi

    echo "$value" >"$CACHE"
    ;;
esac
