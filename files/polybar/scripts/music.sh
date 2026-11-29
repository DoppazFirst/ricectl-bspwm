#!/usr/bin/env bash
# Affiche « artiste - titre » du lecteur actif (playerctl)
# + notification avec pochette à chaque nouveau morceau.
# usage : music.sh <longueur_max> <icône_lecture> <icône_pause> [notif 1|0]

max="${1:-40}"
icon_play="${2:->}"
icon_pause="${3:-||}"
notif="${4:-1}"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/rice-noir"
mkdir -p "$cache"

command -v playerctl >/dev/null || { echo ""; exec sleep infinity; }

cover() { # url -> chemin local
    case "$1" in
        file://*) p="${1#file://}"; printf '%b' "${p//%/\\x}" ;;
        http*)    f="$cache/cover-$(printf '%s' "$1" | md5sum | cut -c1-12)"
                  [ -s "$f" ] || curl -sfL --max-time 5 -o "$f" "$1"
                  [ -s "$f" ] && echo "$f" ;;
    esac
}

fmt='{{status}}|{{artist}}|{{title}}|{{mpris:artUrl}}'
prev=""

while true; do
    playerctl --follow metadata --format "$fmt" 2>/dev/null |
    while IFS='|' read -r status artist title art; do
        if [ -z "$title" ] || [ "$status" = "Stopped" ]; then
            echo ""; continue
        fi
        if [ "$notif" = "1" ] && [ "$status" = "Playing" ] && [ "$artist|$title" != "$prev" ]; then
            prev="$artist|$title"
            img=$(cover "$art")
            ( dunstify -a music -u low -t 5000 -h string:x-dunst-stack-tag:music \
                ${img:+-i "$img"} "$title" "${artist:-}" & ) 2>/dev/null
        fi
        text="$title"
        [ -n "$artist" ] && text="$artist - $title"
        if [ "${#text}" -gt "$max" ]; then
            text="${text:0:$((max - 1))}…"
        fi
        text="${text//%\{/% \{}"
        if [ "$status" = "Playing" ]; then
            echo "$icon_play $text"
        else
            echo "$icon_pause $text"
        fi
    done
    echo ""
    sleep 2
done
