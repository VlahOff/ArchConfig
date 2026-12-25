#!/usr/bin/env bash

set -euo pipefail
shopt -s nullglob

batteries=(/sys/class/power_supply/ps-controller-battery-*)

# Controller disconnected
if (( ${#batteries[@]} == 0 )); then
    exit 0
fi

json_escape() {
    local s="$1"
    s="${s//\\/\\\\}"
    s="${s//\"/\\\"}"
    s="${s//$'\n'/\\n}"
    s="${s//$'\r'/\\r}"
    s="${s//$'\t'/\\t}"
    printf '%s' "$s"
}

capacities=()
statuses=()
class="normal"
severity=0

for battery in "${batteries[@]}"; do
    if [[ ! -r "$battery/capacity" || ! -r "$battery/status" ]]; then
        continue
    fi

    capacity=$(<"$battery/capacity") || continue
    status=$(<"$battery/status") || continue

    if [[ ! "$capacity" =~ ^[0-9]+$ ]]; then
        continue
    fi

    cap=$((10#$capacity))
    capacities+=("$cap")
    statuses+=("$status")

    if [[ "$status" == "Charging" || "$status" == "Full" ]]; then
        item_class="charging"
        item_severity=1
    elif (( cap <= 15 )); then
        item_class="critical"
        item_severity=3
    elif (( cap <= 30 )); then
        item_class="warning"
        item_severity=2
    else
        item_class="normal"
        item_severity=0
    fi

    if (( item_severity > severity )); then
        severity=$item_severity
        class="$item_class"
    fi
done

if (( ${#capacities[@]} == 0 )); then
    exit 0
fi

if (( ${#capacities[@]} == 1 )); then
    text="󰊴  ${capacities[0]}%"
    tooltip="DualSense: ${capacities[0]}% — $(json_escape "${statuses[0]}")"
else
    text_parts=()
    tooltip_parts=()
    for i in "${!capacities[@]}"; do
        text_parts+=("${capacities[i]}%")
        tooltip_parts+=("DualSense $((i + 1)): ${capacities[i]}% — $(json_escape "${statuses[i]}")")
    done

    text="󰊴  ${text_parts[0]}"
    tooltip="${tooltip_parts[0]}"
    for (( i = 1; i < ${#text_parts[@]}; i++ )); do
        text+=" · ${text_parts[i]}"
        tooltip+="\\n${tooltip_parts[i]}"
    done
fi

printf '{"text":"%s","tooltip":"%s","class":"%s"}\n' \
    "$text" "$tooltip" "$class"
