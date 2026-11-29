#!/bin/sh
# Active / désactive les gaps (valeur normale lue dans le thème).

if [ "$(bspc config window_gap)" -gt 0 ]; then
    bspc config window_gap 0
else
    gap=$("$HOME/.local/bin/ricectl" get windows.gap 2>/dev/null || echo 10)
    bspc config window_gap "$gap"
fi
