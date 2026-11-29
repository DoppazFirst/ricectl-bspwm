#!/usr/bin/env bash
# Visualiseur audio pour polybar (cava). Masqué quand c'est silencieux.
# usage : cava.sh <nombre_de_barres>

bars="${1:-8}"
command -v cava >/dev/null || { echo ""; exec sleep infinity; }

conf=$(mktemp -t cava-polybar.XXXXXX)
trap 'rm -f "$conf"; kill 0' EXIT
cat > "$conf" <<EOF
[general]
bars = $bars
framerate = 30
sleep_timer = 2

[input]
method = pulse
source = auto

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
bar_delimiter = 59
EOF

glyphs=(▁ ▂ ▃ ▄ ▅ ▆ ▇ █)
last=""
cava -p "$conf" 2>/dev/null | while IFS= read -r line; do
    line="${line//;/}"
    if [[ -z "$line" || "$line" =~ ^0+$ ]]; then
        [ "$last" != "" ] && echo "" && last=""
        continue
    fi
    out=""
    for ((i = 0; i < ${#line}; i++)); do out+="${glyphs[${line:i:1}]}"; done
    echo "$out"; last="$out"
done
