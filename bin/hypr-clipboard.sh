#!/usr/bin/env bash
# ==============================================================================
# Hyprland Clipboard Dispatcher
# Supports cliphist, copyq, and zenity/yad clipboard viewer & editor
# ==============================================================================

export PATH="/home/moonxplor/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

# 1. If cliphist with rofi or wofi is available
if command -v cliphist >/dev/null 2>&1; then
    if command -v rofi >/dev/null 2>&1; then
        cliphist list | rofi -dmenu -p "Clipboard" | cliphist decode | wl-copy
        exit 0
    elif command -v wofi >/dev/null 2>&1; then
        cliphist list | wofi --dmenu -p "Clipboard" | cliphist decode | wl-copy
        exit 0
    fi
fi

# 2. If copyq is available
if command -v copyq >/dev/null 2>&1; then
    copyq toggle 2>/dev/null || copyq show 2>/dev/null
    exit 0
fi

# 3. GUI viewer/editor using zenity or yad with wl-clipboard
if command -v zenity >/dev/null 2>&1; then
    CONTENT=$(wl-paste 2>/dev/null || true)
    NEW_CONTENT=$(echo -n "$CONTENT" | zenity --text-info \
        --title="Clipboard Manager" \
        --width=480 \
        --height=340 \
        --editable \
        --ok-label="Copy to Clipboard" \
        --cancel-label="Close" 2>/dev/null)
    STATUS=$?
    if [ $STATUS -eq 0 ]; then
        echo -n "$NEW_CONTENT" | wl-copy
    fi
    exit 0
elif command -v yad >/dev/null 2>&1; then
    CONTENT=$(wl-paste 2>/dev/null || true)
    NEW_CONTENT=$(yad --text-info \
        --title="Clipboard Manager" \
        --width=480 \
        --height=340 \
        --editable \
        --button="Copy:0" \
        --button="Close:1" \
        <<< "$CONTENT" 2>/dev/null)
    STATUS=$?
    if [ $STATUS -eq 0 ]; then
        echo -n "$NEW_CONTENT" | wl-copy
    fi
    exit 0
fi
