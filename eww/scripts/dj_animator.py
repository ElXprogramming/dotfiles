#!/usr/bin/env python3
"""Lightweight reactive sprite frame driver for Eww's DJ Luffy pop-out player.

Emits CSS frame classes (play-0..play-7 when Playing, idle-0..idle-3 when Paused/Stopped).
Sleeps peacefully whenever the Eww music_win popup is closed so idle CPU is ~0%.
"""

import os
import subprocess
import sys
import time

STATE_FILE = "/tmp/eww_music_win_open"
PLAY_FRAMES = 8
IDLE_FRAMES = 4


def get_player_status() -> str:
    try:
        res = subprocess.run(
            ["playerctl", "status"],
            capture_output=True,
            text=True,
            timeout=0.4,
        )
        return res.stdout.strip()
    except Exception:
        return "Stopped"


def main() -> None:
    frame = 0
    last_status_check = 0.0
    status = "Stopped"
    last_emitted = ""

    while True:
        # Pause animation loop when popup is closed (zero wasted CPU)
        if not os.path.exists(STATE_FILE):
            time.sleep(0.5)
            continue

        now = time.monotonic()
        if now - last_status_check >= 0.6:
            status = get_player_status()
            last_status_check = now

        if status == "Playing":
            cls = f"play-{frame % PLAY_FRAMES}"
            delay = 0.14  # ~7 FPS hype DJ groove
        else:
            cls = f"idle-{frame % IDLE_FRAMES}"
            delay = 0.35  # ~2.8 FPS chill vibing idle animation

        if cls != last_emitted:
            sys.stdout.write(cls + "\n")
            sys.stdout.flush()
            last_emitted = cls

        frame = (frame + 1) % 24
        time.sleep(delay)


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        pass
