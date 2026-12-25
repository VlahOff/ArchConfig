#!/usr/bin/env bash

set -euo pipefail

profile_meta() {
    case "$1" in
        performance)
            icon=""
            label="Performance"
            ;;
        balanced)
            icon=""
            label="Balanced"
            ;;
        power-saver)
            icon=""
            label="Power saver"
            ;;
        *)
            printf 'Unknown power profile: %s\n' "$1" >&2
            exit 1
            ;;
    esac
}

profile=$(powerprofilesctl get)
profile_meta "$profile"
current_icon="$icon"
current_label="$label"

list_output=$(powerprofilesctl list)
available_profiles=()
while IFS= read -r line; do
    if [[ "$line" =~ ^[[:space:]]*\*?[[:space:]]*(performance|balanced|power-saver):[[:space:]]*$ ]]; then
        available_profiles+=("${BASH_REMATCH[1]}")
    fi
done <<< "$list_output"

if (( ${#available_profiles[@]} == 0 )); then
    available_profiles=("$profile")
fi

# Preserve canonical cycling order among available profiles.
ordered_profiles=()
for candidate in performance balanced power-saver; do
    for avail in "${available_profiles[@]}"; do
        if [[ "$avail" == "$candidate" ]]; then
            ordered_profiles+=("$candidate")
            break
        fi
    done
done

next_profile="$profile"
for i in "${!ordered_profiles[@]}"; do
    if [[ "${ordered_profiles[i]}" == "$profile" ]]; then
        next_index=$(( (i + 1) % ${#ordered_profiles[@]} ))
        next_profile="${ordered_profiles[next_index]}"
        break
    fi
done

if [[ "${1:-}" == "--cycle" ]]; then
    if [[ "$next_profile" != "$profile" ]]; then
        exec powerprofilesctl set "$next_profile"
    fi
    exit 0
fi

profile_meta "$next_profile"
next_label="$label"

printf '{"text":"%s %s","tooltip":"Power profile: %s\\nClick for %s","class":"%s"}\n' \
    "$current_icon" "$current_label" "$current_label" "$next_label" "$profile"
