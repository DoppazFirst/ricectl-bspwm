#!/usr/bin/env bash
# « artiste — titre » (pour le widget conky). Rien si aucun lecteur.
playerctl metadata --format '{{artist}} — {{title}}' 2>/dev/null | sed 's/^ — //' | cut -c1-60
