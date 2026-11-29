#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  rice-noir — installeur (Arch Linux)
#
#  ./install.sh            installe paquets + configs
#  ./install.sh --no-pkgs  configs seulement (paquets déjà là)
#  ./install.sh -y         sans questions
# ─────────────────────────────────────────────────────────────
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

YES=0
PKGS=1
for a in "$@"; do
    case "$a" in
        -y|--yes)   YES=1 ;;
        --no-pkgs)  PKGS=0 ;;
        -h|--help)  sed -n '2,9p' "$0"; exit 0 ;;
        *) echo "option inconnue : $a" >&2; exit 1 ;;
    esac
done

b=$'\e[1m'; d=$'\e[2m'; g=$'\e[32m'; y=$'\e[33m'; r=$'\e[31m'; n=$'\e[0m'
step() { echo "${b}::${n} $*"; }
ok()   { echo "  ${g}✓${n} $*"; }
warn() { echo "  ${y}!${n} $*"; }
die()  { echo "  ${r}✗${n} $*" >&2; exit 1; }
confirm() {
    [ "$YES" = 1 ] && return 0
    read -rp "  $1 [O/n] " rep
    [[ -z "$rep" || "$rep" =~ ^[oOyY] ]]
}

[ "$EUID" -eq 0 ] && die "ne lance pas ce script en root (il utilisera sudo quand il faut)"

CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
SHARE="$HOME/.local/share/rice-noir"
BIN="$HOME/.local/bin"

echo
echo "${b}  rice-noir${n} ${d}· bspwm + polybar, full black${n}"
echo

# ── paquets ──────────────────────────────────────────────────
PACKAGES=(
    bspwm sxhkd polybar picom alacritty kitty rofi dunst
    feh playerctl brightnessctl maim xclip libnotify libpulse pavucontrol
    xorg-server xorg-xinit xorg-xsetroot xorg-xrandr xorg-xset
    ttf-jetbrains-mono-nerd python
    adw-gtk-theme papirus-icon-theme
    clipmenu xdotool pacman-contrib bluez-utils xorg-setxkbmap imagemagick curl
    cava rofi-emoji rofi-calc xcolor ffmpeg slop xorg-xdpyinfo xorg-xrdb xdg-user-dirs
    conky starship capitaine-cursors
)
if [ "$PKGS" = 1 ]; then
    command -v pacman >/dev/null || die "pacman introuvable : ce script est pour Arch (sinon : --no-pkgs)"
    step "Paquets"
    echo "  ${d}${PACKAGES[*]}${n}"
    if confirm "installer avec pacman ?"; then
        flags=(--needed); [ "$YES" = 1 ] && flags+=(--noconfirm)
        sudo pacman -S "${flags[@]}" "${PACKAGES[@]}"
        ok "paquets installés"
    else
        warn "paquets ignorés"
    fi
fi

command -v python3 >/dev/null || die "python3 requis pour ricectl"

# ── sauvegarde des configs existantes ───────────────────────
step "Sauvegarde"
BACKUP="$CONF/rice-noir-backup-$(date +%Y%m%d-%H%M%S)"
saved=0
for dir in bspwm sxhkd polybar picom alacritty kitty rofi dunst gtk-3.0 gtk-4.0; do
    if [ -e "$CONF/$dir" ]; then
        mkdir -p "$BACKUP"
        cp -a "$CONF/$dir" "$BACKUP/"
        saved=1
    fi
done
[ "$saved" = 1 ] && ok "anciennes configs copiées dans ${BACKUP/#$HOME/\~}" || ok "rien à sauvegarder"

# ── fichiers du rice ────────────────────────────────────────
step "Installation"
rm -rf "$SHARE"
mkdir -p "$SHARE" "$BIN" "$CONF/rice-noir"
cp -a templates files firefox apps boot theme.default.json "$SHARE/"
install -m755 ricectl "$BIN/ricectl"
ok "ricectl -> ${BIN/#$HOME/\~}/ricectl"

if [ ! -f "$CONF/rice-noir/theme.json" ]; then
    cp theme.default.json "$CONF/rice-noir/theme.json"
    ok "thème par défaut installé"
else
    ok "thème existant conservé (${d}~/.config/rice-noir/theme.json${n})"
fi

"$BIN/ricectl" apply --no-reload

# ── démarrage ───────────────────────────────────────────────
step "Démarrage"
if [ ! -f "$HOME/.xinitrc" ]; then
    printf '#!/bin/sh\n[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources\nexec bspwm\n' > "$HOME/.xinitrc"
    ok "~/.xinitrc créé (startx lance bspwm)"
elif ! grep -q bspwm "$HOME/.xinitrc"; then
    if confirm "~/.xinitrc existe sans bspwm : le remplacer (copie en .xinitrc.bak) ?"; then
        cp "$HOME/.xinitrc" "$HOME/.xinitrc.bak"
        printf '#!/bin/sh\n[ -f ~/.Xresources ] && xrdb -merge ~/.Xresources\nexec bspwm\n' > "$HOME/.xinitrc"
        ok "~/.xinitrc mis à jour"
    else
        warn "ajoute « exec bspwm » à la fin de ton ~/.xinitrc"
    fi
else
    ok "~/.xinitrc lance déjà bspwm"
fi

case ":$PATH:" in
    *":$BIN:"*) ;;
    *) warn "~/.local/bin n'est pas dans ton PATH — ajoute à ~/.bashrc :  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac

# rechargement si on est déjà dans bspwm
if [ -n "${DISPLAY:-}" ] && pgrep -x bspwm >/dev/null; then
    "$BIN/ricectl" apply >/dev/null && ok "session bspwm rechargée"
fi

echo
echo "  ${g}${b}c'est prêt.${n}"
echo "  ${d}lance${n} startx ${d}(ou choisis bspwm dans ton display manager)${n}"
echo "  ${d}perso :${n} ricectl ${d}ou${n} super + p"
echo
