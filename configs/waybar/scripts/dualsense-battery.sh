#!/usr/bin/env bash

set -euo pipefail
shopt -s nullglob

batteries=(/sys/class/power_supply/ps-controller-battery-*)

# Controller disconnected
if (( ${#batteries[@]} == 0 )); then
    exit 0
fi

battery="${batteries[0]}"

if [[ ! -r "$battery/capacity" || ! -r "$battery/status" ]]; then
    exit 0
fi

capacity=$(<"$battery/capacity") || exit 0
status=$(<"$battery/status") || exit 0

if [[ ! "$capacity" =~ ^[0-9]+$ ]]; then
    exit 0
fi

if [[ "$status" == "Charging" ]]; then
    class="charging"
elif (( capacity <= 15 )); then
    class="critical"
elif (( capacity <= 30 )); then
    class="warning"
else
    class="normal"
fi

printf '{"text":"󰊴  %s%%","tooltip":"DualSense: %s%% — %s","class":"%s","percentage":%s}\n' \
    "$capacity" "$capacity" "$status" "$class" "$capacity"
