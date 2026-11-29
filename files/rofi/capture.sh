#!/usr/bin/env bash
# Menu capture : screenshots + enregistrement vidéo.

pid="${XDG_RUNTIME_DIR:-/tmp}/rice-rec.pid"
pics="$(xdg-user-dir PICTURES 2>/dev/null || echo "$HOME/Images")"
vids="$(xdg-user-dir VIDEOS 2>/dev/null || echo "$HOME/Vidéos")"
[ "$pics" = "$HOME" ] && pics="$HOME/Images"
[ "$vids" = "$HOME" ] && vids="$HOME/Vidéos"
stamp() { date +%F_%H-%M-%S; }
note() { dunstify -a capture -u low -t 3000 -h string:x-dunst-stack-tag:capture "$@"; }

stop_rec() {
    kill -INT "$(cat "$pid")" 2>/dev/null
    rm -f "$pid"
    note "Enregistrement terminé" "$(ls -t "$vids"/rec-*.mp4 2>/dev/null | head -1 | sed "s|$HOME|~|")"
}

if [ -f "$pid" ] && kill -0 "$(cat "$pid")" 2>/dev/null; then
    choice=$(printf '%s\n' "  arrêter l'enregistrement" | rofi -dmenu -i -p capture -no-custom) || exit 0
    stop_rec; exit 0
fi

opts=(
    "  zone → presse-papier"
    "  zone → fichier"
    "  fenêtre → fichier"
    "  écran → fichier"
    "  écran dans 5 s → fichier"
    "  enregistrer une zone"
    "  enregistrer l'écran"
)
choice=$(printf '%s\n' "${opts[@]}" | rofi -dmenu -i -p capture -no-custom) || exit 0
mkdir -p "$pics" "$vids"
sleep 0.2  # laisse rofi disparaître

shot() { f="$pics/$(stamp).png"; maim "$@" "$f" && note "Capture enregistrée" "${f/#$HOME/\~}"; }

record() { # geometry offset
    f="$vids/rec-$(stamp).mp4"
    ffmpeg -loglevel error -f x11grab -framerate 30 -video_size "$1" -i "${DISPLAY}+$2" \
        -c:v libx264 -preset veryfast -crf 23 -pix_fmt yuv420p "$f" &
    echo $! > "$pid"
    note "Enregistrement…" "relance le menu capture pour arrêter"
}

case "$choice" in
    *"zone → presse-papier") maim -s | xclip -selection clipboard -t image/png && note "Capture copiée" ;;
    *"zone → fichier")       shot -s ;;
    *"fenêtre → fichier")    shot -i "$(xdotool getactivewindow)" ;;
    *"écran → fichier")      shot ;;
    *"dans 5 s"*)            note "Capture dans 5 s"; sleep 5; shot ;;
    *"enregistrer une zone")
        read -r x y w h < <(slop -f "%x %y %w %h") || exit 0
        record "$((w / 2 * 2))x$((h / 2 * 2))" "$x,$y" ;;
    *"enregistrer l'écran")
        geo=$(xdpyinfo 2>/dev/null | awk '/dimensions:/ {print $2}')
        [ -z "$geo" ] && geo=$(xrandr | awk '/\*/ {print $1; exit}')
        record "$geo" "0,0" ;;
esac
