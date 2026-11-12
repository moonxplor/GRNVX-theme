#!/usr/bin/env bash
# ==============================================================================
# Hyprland Application Launcher Dispatcher
# Supports rofi, wofi, plasmawindowed, and krunner fallbacks
# ==============================================================================

export PATH="/home/moonxplor/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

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

if command -v plasmawindowed >/dev/null 2>&1; then
    if pgrep -f "plasmawindowed.*kickoff" >/dev/null 2>&1; then
        pkill -f "plasmawindowed.*kickoff"
    else
        plasmawindowed org.kde.plasma.kickoff &
    fi
    exit 0
fi

if command -v krunner >/dev/null 2>&1; then
    krunner &
    exit 0
fi
