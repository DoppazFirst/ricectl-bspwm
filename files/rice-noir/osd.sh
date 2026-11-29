#!/usr/bin/env bash
# Volume / luminosité + notification avec barre de progression.
# usage : osd.sh volume up|down|mute   ·   osd.sh brightness up|down
export LC_ALL=C

notify() { # icône titre valeur
    dunstify -a osd -u low -t 1200 \
        -h string:x-dunst-stack-tag:osd -h "int:value:$3" "$1  $2" "$3%"
}

case "$1" in
volume)
    case "$2" in
        up)   pactl set-sink-mute @DEFAULT_SINK@ 0; pactl set-sink-volume @DEFAULT_SINK@ +5% ;;
        down) pactl set-sink-volume @DEFAULT_SINK@ -5% ;;
        mute) pactl set-sink-mute @DEFAULT_SINK@ toggle ;;
    esac
    vol=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -oE '[0-9]+%' | head -1 | tr -d %)
    if [ "${vol:-0}" -gt 100 ]; then pactl set-sink-volume @DEFAULT_SINK@ 100%; vol=100; fi
    if pactl get-sink-mute @DEFAULT_SINK@ | grep -q yes; then
        dunstify -a osd -u low -t 1200 -h string:x-dunst-stack-tag:osd -h int:value:0 "  Muet" ""
    else
        notify "" "Volume" "${vol:-0}"
    fi ;;
brightness)
    case "$2" in
        up)   brightnessctl -q set +5% ;;
        down) brightnessctl -q set 5%- ;;
    esac
    cur=$(brightnessctl g); max=$(brightnessctl m)
    notify "" "Luminosité" "$(( cur * 100 / (max > 0 ? max : 1) ))" ;;
*)
    echo "usage : osd.sh volume up|down|mute | brightness up|down" >&2; exit 1 ;;
esac
