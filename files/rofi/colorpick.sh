#!/usr/bin/env bash
# Pipette : clique n'importe où, le code couleur est copié.
command -v xcolor >/dev/null || { dunstify "Pipette" "xcolor requis"; exit 1; }
hex=$(xcolor -f HEX) || exit 0
printf '%s' "$hex" | xclip -selection clipboard
dunstify -a pipette -u low -t 3000 -h string:x-dunst-stack-tag:pipette "<span background='$hex'>      </span>  $hex" "copié"
