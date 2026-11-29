#!/usr/bin/env bash
# Popups (notifications dunst) au clic sur la barre.
# usage : popup.sh calendar|net|cpu|mem|disk|weather [ville]
export LC_TIME="${LC_TIME:-fr_FR.UTF-8}"

show() { dunstify -a popup -t 8000 -h string:x-dunst-stack-tag:popup "$1" "$2"; }

case "$1" in
calendar)
    today=$(date +%-d)
    body=$(cal -m 2>/dev/null | awk -v d="$today" 'NR<=2 {print; next}
        { line=" " $0 " "; gsub(" " d " ", " <b><u>" d "</u></b> ", line); print substr(line, 2) }')
    show "$(date '+%A %d %B %Y')" "<tt>$body</tt>" ;;
net)
    if command -v nmcli >/dev/null; then
        body=$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev | awk -F: '$3=="connected" || $3=="connecté" {print $1" ("$2") : "$4}')
        ssid=$(nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi 2>/dev/null | awk -F: '$1=="yes"||$1=="oui" {print "wifi : "$2" — signal "$3"%"}')
        [ -n "$ssid" ] && body="$body"$'\n'"$ssid"
    fi
    ips=$(ip -brief -4 addr | awk '$1!="lo" && $3!="" {print $1" : "$3}')
    show "Réseau" "${body:+$body$'\n'}$ips" ;;
cpu)
    show "Processus — CPU" "<tt>$(ps -eo comm,%cpu --sort=-%cpu | head -8 | awk 'NR==1{printf "%-18s %s\n","processus","cpu"; next}{printf "%-18.18s %s%%\n",$1,$2}')</tt>" ;;
mem)
    total=$(free -h | awk '/^Mem/ {print $3" / "$2}')
    show "Mémoire — $total" "<tt>$(ps -eo comm,rss --sort=-rss | head -8 | awk 'NR==1{printf "%-18s %s\n","processus","ram"; next}{printf "%-18.18s %.0f Mo\n",$1,$2/1024}')</tt>" ;;
disk)
    show "Disques" "<tt>$(df -h -x tmpfs -x devtmpfs -x efivarfs -x overlay --output=target,used,size,pcent 2>/dev/null | head -8)</tt>" ;;
weather)
    city="${2:-}"
    w=$(curl -sf --max-time 6 "https://wttr.in/${city}?format=%l\n%C,+%t+(ressenti+%f)\nvent+%w+·+humidité+%h&lang=fr")
    show "Météo" "${w:-pas de connexion}" ;;
esac
