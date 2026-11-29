#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  rice-noir — thème de démarrage (Plymouth, GRUB, ly)
#  Lancé par « ricectl boot » (ne pas lancer à la main).
#  usage : sudo boot-theme.sh <dossier_rendu> <police.ttf> <fg> <bg> <dim>
# ─────────────────────────────────────────────────────────────
set -euo pipefail

SRC="$1"; FONT="$2"; FG="$3"; BG="$4"; DIM="$5"
[ "$EUID" -eq 0 ] || { echo "à lancer avec sudo"; exit 1; }

b=$'\e[1m'; d=$'\e[2m'; g=$'\e[32m'; y=$'\e[33m'; n=$'\e[0m'
step() { echo; echo "${b}:: $*${n}"; }
ok()   { echo "  ${g}✓${n} $*"; }
warn() { echo "  ${y}!${n} $*"; }
confirm() { read -rp "  $1 [o/N] " r; [[ "$r" =~ ^[oOyY] ]]; }
backup() { [ -f "$1" ] && [ ! -f "$1.avant-rice-noir" ] && cp -a "$1" "$1.avant-rice-noir"; return 0; }

STAMP=$(date +%s)
REBUILD_INITRAMFS=0
REBUILD_GRUB=0
HAS_GRUB=0; [ -f /etc/default/grub ] && [ -d /boot/grub ] && HAS_GRUB=1
HAS_SDBOOT=0; [ -d /boot/loader/entries ] && HAS_SDBOOT=1

# ── 1. Plymouth ─────────────────────────────────────────────
step "Animation de démarrage (Plymouth) : écran noir + un point qui respire"
echo "  ${d}modifie /etc/mkinitcpio.conf et les options du noyau (sauvegardés en .avant-rice-noir)${n}"
if confirm "installer ?"; then
    pacman -S --needed --noconfirm plymouth >/dev/null
    install -d /usr/share/plymouth/themes/rice-noir
    install -m644 "$SRC/rice-noir.plymouth" "$SRC/rice-noir.script" /usr/share/plymouth/themes/rice-noir/
    plymouth-set-default-theme rice-noir
    ok "thème installé"

    backup /etc/mkinitcpio.conf
    if ! grep -qE '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf; then
        if grep -qE '^HOOKS=.*\bsystemd\b' /etc/mkinitcpio.conf; then
            sed -i -E '/^HOOKS=/ s/\bsystemd\b/systemd plymouth/' /etc/mkinitcpio.conf
        else
            sed -i -E '/^HOOKS=/ s/\budev\b/udev plymouth/' /etc/mkinitcpio.conf
        fi
        if grep -qE '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf; then
            ok "hook plymouth ajouté à mkinitcpio"
        else
            warn "impossible d'ajouter le hook automatiquement : ajoute « plymouth » après udev dans HOOKS (/etc/mkinitcpio.conf)"
        fi
    fi
    REBUILD_INITRAMFS=1

    if [ "$HAS_GRUB" = 1 ]; then
        backup /etc/default/grub
        line=$(grep -E '^GRUB_CMDLINE_LINUX_DEFAULT=' /etc/default/grub || true)
        for opt in quiet splash; do
            if ! echo "$line" | grep -qw "$opt"; then
                sed -i -E "s/^(GRUB_CMDLINE_LINUX_DEFAULT=\"[^\"]*)\"/\1 $opt\"/" /etc/default/grub
                line=$(grep -E '^GRUB_CMDLINE_LINUX_DEFAULT=' /etc/default/grub)
            fi
        done
        ok "options « quiet splash » dans GRUB"
        REBUILD_GRUB=1
    elif [ "$HAS_SDBOOT" = 1 ]; then
        for e in /boot/loader/entries/*.conf; do
            backup "$e"
            for opt in quiet splash; do
                grep -qE "^options .*\b$opt\b" "$e" || sed -i -E "s/^(options .*)$/\1 $opt/" "$e"
            done
        done
        ok "options « quiet splash » dans systemd-boot"
    else
        warn "chargeur de démarrage non reconnu : ajoute « quiet splash » aux options du noyau toi-même"
    fi
fi

# ── 2. GRUB ─────────────────────────────────────────────────
if [ "$HAS_GRUB" = 1 ]; then
    step "Menu GRUB noir (police du rice, entrée sélectionnée en accent)"
    if confirm "installer ?"; then
        install -d /boot/grub/themes/rice-noir
        install -m644 "$SRC/theme.txt" /boot/grub/themes/rice-noir/theme.txt
        if [ -f "$FONT" ]; then
            pf2=/boot/grub/themes/rice-noir/rice-noir.pf2
            grub-mkfont -s 16 -n rice-noir -o "$pf2" "$FONT"
            # nom réel de la police dans le .pf2 (section NAME), reporté dans le thème
            fname=$(head -c 512 "$pf2" | tr -c '[:print:]' '\n' | grep -m1 '^rice-noir' || true)
            if [ -n "$fname" ]; then
                sed -i "s/\"rice-noir Regular 16\"/\"$fname\"/g" /boot/grub/themes/rice-noir/theme.txt
                ok "police GRUB : $fname"
            else
                warn "nom de police illisible, GRUB pourrait utiliser sa police par défaut"
            fi
        else
            warn "police introuvable, GRUB utilisera sa police par défaut"
            sed -i 's/"rice-noir Regular 16"/"Unifont Regular 16"/' /boot/grub/themes/rice-noir/theme.txt
        fi
        backup /etc/default/grub
        if grep -qE '^#?GRUB_THEME=' /etc/default/grub; then
            sed -i -E 's|^#?GRUB_THEME=.*|GRUB_THEME="/boot/grub/themes/rice-noir/theme.txt"|' /etc/default/grub
        else
            echo 'GRUB_THEME="/boot/grub/themes/rice-noir/theme.txt"' >> /etc/default/grub
        fi
        grep -qE '^GRUB_TERMINAL_OUTPUT=.*console' /etc/default/grub && \
            sed -i -E 's/^GRUB_TERMINAL_OUTPUT=.*/#&/' /etc/default/grub
        ok "thème GRUB installé"
        REBUILD_GRUB=1
    fi
else
    step "Menu GRUB"
    echo "  ${d}GRUB non détecté (systemd-boot ?) : étape ignorée${n}"
fi

# ── 3. ly ───────────────────────────────────────────────────
step "Écran de connexion noir (ly)"
echo "  ${d}remplace startx / ton gestionnaire de connexion actuel au démarrage${n}"
if confirm "installer et activer ly ?"; then
    pacman -S --needed --noconfirm ly >/dev/null
    cfg=/etc/ly/config.ini
    if [ -f "$cfg" ]; then
        backup "$cfg"
        set_key() { grep -qE "^#?\s*$1\s*=" "$cfg" && sed -i -E "s|^#?\s*$1\s*=.*|$1 = $2|" "$cfg"; return 0; }
        hex() { echo "0x00${1#\#}" | tr 'a-f' 'A-F' | sed 's/^0X/0x/'; }
        set_key fg "$(hex "$FG")"
        set_key bg "$(hex "$BG")"
        set_key border_fg "$(hex "$DIM")"
        set_key animation none
        set_key bigclock en
        set_key clock "%H:%M"
        set_key hide_borders false
        ok "couleurs appliquées"
    fi
    for dm in sddm lightdm gdm lxdm; do
        systemctl is-enabled "$dm" >/dev/null 2>&1 && { systemctl disable "$dm" >/dev/null 2>&1; warn "$dm désactivé"; }
    done
    if systemctl list-unit-files 'ly@.service' >/dev/null 2>&1 && systemctl list-unit-files 'ly@.service' | grep -q ly@; then
        systemctl disable getty@tty2.service >/dev/null 2>&1 || true
        systemctl enable ly@tty2.service >/dev/null 2>&1
    else
        systemctl enable ly.service >/dev/null 2>&1
    fi
    ok "ly activé (au prochain démarrage, choisis bspwm)"
fi

# ── reconstruction ──────────────────────────────────────────
if [ "$REBUILD_INITRAMFS" = 1 ]; then
    step "Reconstruction de l'initramfs"
    mkinitcpio -P >/dev/null 2>&1 && ok "initramfs reconstruit" || warn "mkinitcpio a renvoyé une erreur : lance « sudo mkinitcpio -P » pour voir"
fi
if [ "$REBUILD_GRUB" = 1 ]; then
    step "Régénération de grub.cfg"
    grub-mkconfig -o /boot/grub/grub.cfg >/dev/null 2>&1 && ok "grub.cfg à jour" || warn "grub-mkconfig a échoué"
fi

echo
echo "  ${g}${b}fini.${n} redémarre pour voir le résultat."
echo "  ${d}retour arrière : ricectl boot restore${n}"
