#!/usr/bin/env bash
# ==============================================================================
# Hyprland Application Launcher Dispatcher
# Toggles the Quickshell squared app launcher popup via IPC, with fallbacks
# ==============================================================================

export PATH="/home/moonxplor/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# Primary: Toggle native Quickshell squared app launcher overlay
if command -v qs >/dev/null 2>&1; then
    if pgrep -x quickshell >/dev/null 2>&1; then
        if qs ipc call launcher toggle >/dev/null 2>&1; then
            exit 0
        fi
    else
        nohup quickshell >/dev/null 2>&1 &
        for _ in 1 2 3 4 5 6 7 8 9 10; do
            sleep 0.15
            if qs ipc call launcher toggle >/dev/null 2>&1; then
                exit 0
            fi
        done
    fi
fi

if command -v rofi >/dev/null 2>&1; then
    if pgrep -x rofi >/dev/null 2>&1; then
        pkill -x rofi
    else
        rofi -show drun -show-icons
    fi
    exit 0
fi

if command -v wofi >/dev/null 2>&1; then
    if pgrep -x wofi >/dev/null 2>&1; then
        pkill -x wofi
    else
        wofi --show drun
    fi
    exit 0
fi

if command -v krunner >/dev/null 2>&1; then
    krunner &
    exit 0
fi
