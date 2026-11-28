#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="/tmp/eww_music_win_open"

# Ensure eww daemon is running
if ! eww ping >/dev/null 2>&1; then
    eww daemon >/dev/null 2>&1 &
    for _ in $(seq 1 20); do
        eww ping >/dev/null 2>&1 && break
        sleep 0.1
    done
fi

if eww active-windows 2>/dev/null | grep -q "music_win"; then
    rm -f "$STATE_FILE"
    eww close music_win
else
    # Open on whichever Hyprland monitor is currently focused (Eww expects numeric monitor ID)
    FOCUSED_MON="$(hyprctl monitors 2>/dev/null | awk '/^Monitor /{if (match($0, /\(ID ([0-9]+)\)/, a)) id=a[1]} /focused: yes/{print id; exit}' || true)"
    touch "$STATE_FILE"
    if [[ -n "$FOCUSED_MON" ]]; then
        eww open music_win --screen "$FOCUSED_MON"
    else
        eww open music_win
    fi
fi
