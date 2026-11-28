#!/usr/bin/env bash
# Lightweight media metadata helper for the DJ Luffy Eww pop-out player

cmd="${1:-status}"

fmt_time() {
    local secs="${1%.*}"
    [[ "$secs" =~ ^[0-9]+$ ]] || secs=0
    printf "%d:%02d" $((secs / 60)) $((secs % 60))
}

case "$cmd" in
    status)
        s="$(playerctl status 2>/dev/null || true)"
        if [[ -n "$s" ]]; then
            echo "$s"
        else
            echo "Stopped"
        fi
        ;;
    title)
        t="$(playerctl metadata title 2>/dev/null || true)"
        if [[ -n "$t" ]]; then
            echo "$t"
        else
            echo "DJ Luffy's Booth"
        fi
        ;;
    artist)
        a="$(playerctl metadata artist 2>/dev/null || true)"
        if [[ -n "$a" ]]; then
            echo "$a"
        else
            s="$(playerctl status 2>/dev/null || true)"
            if [[ "$s" == "Playing" || "$s" == "Paused" ]]; then
                echo "Grand Line FM"
            else
                echo "Play music to crank the decks!"
            fi
        fi
        ;;
    player)
        p="$(playerctl metadata --format '{{playerName}}' 2>/dev/null || true)"
        if [[ -n "$p" ]]; then
            echo "${p^}"
        else
            echo "Grand Line FM"
        fi
        ;;
    percent)
        pos="$(playerctl position 2>/dev/null || true)"
        len_us="$(playerctl metadata mpris:length 2>/dev/null || true)"
        if [[ -n "$pos" && -n "$len_us" && "$len_us" =~ ^[0-9]+$ && "$len_us" -gt 0 ]]; then
            awk -v p="$pos" -v l="$len_us" 'BEGIN { pct = int((p / (l / 1000000.0)) * 100); if (pct < 0) pct = 0; if (pct > 100) pct = 100; print pct }'
        else
            echo "0"
        fi
        ;;
    pos_str)
        pos="$(playerctl position 2>/dev/null || true)"
        if [[ -n "$pos" ]]; then
            fmt_time "$pos"
        else
            echo "0:00"
        fi
        ;;
    len_str)
        len_us="$(playerctl metadata mpris:length 2>/dev/null || true)"
        if [[ -n "$len_us" && "$len_us" =~ ^[0-9]+$ && "$len_us" -gt 0 ]]; then
            fmt_time $((len_us / 1000000))
        else
            echo "0:00"
        fi
        ;;
    seek)
        pct="${2:-0}"
        len_us="$(playerctl metadata mpris:length 2>/dev/null || true)"
        if [[ -n "$len_us" && "$len_us" =~ ^[0-9]+$ && "$len_us" -gt 0 ]]; then
            target="$(awk -v pct="$pct" -v l="$len_us" 'BEGIN { printf "%.2f", (pct / 100.0) * (l / 1000000.0) }')"
            playerctl position "$target" 2>/dev/null || true
        fi
        ;;
    waybar_json)
        status="$(playerctl status 2>/dev/null || true)"
        title="$(playerctl metadata title 2>/dev/null || true)"
        artist="$(playerctl metadata artist 2>/dev/null || true)"
        python3 - "$status" "$artist" "$title" <<'PY'
import json, sys
status, artist, title = sys.argv[1], sys.argv[2], sys.argv[3]
if status == "Playing":
    label = f"{artist} — {title}" if artist and title else (title or "Playing")
    cls = "playing"
    tip = f"Now Spinning (Click for DJ Luffy): {label}"
elif status == "Paused":
    label = f"{artist} — {title}" if artist and title else (title or "Paused")
    cls = "paused"
    tip = f"Paused (Click for DJ Luffy): {label}"
else:
    label = "DJ Luffy"
    cls = "stopped"
    tip = "Click to pop out DJ Luffy's player (Super + U)"
if len(label) > 36:
    label = label[:35] + "…"
print(json.dumps({"text": label, "tooltip": tip, "class": cls}))
PY
        ;;
esac
