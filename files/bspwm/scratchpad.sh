#!/usr/bin/env bash
# Terminal déroulant : affiche / cache un terminal flottant.
# usage : scratchpad.sh <terminal>

term="${1:-alacritty}"
id=$(xdotool search --class '^scratchpad$' 2>/dev/null | head -1)

if [ -z "$id" ]; then
    case "$term" in
        kitty) kitty --class scratchpad & ;;
        *)     alacritty --class scratchpad,scratchpad & ;;
    esac
    exit 0
fi

bspc node "$id" --flag hidden
bspc node -f "$id" 2>/dev/null
