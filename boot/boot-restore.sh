#!/usr/bin/env bash
# rice-noir — annule le thème de démarrage (remet les fichiers sauvegardés).
set -uo pipefail
[ "$EUID" -eq 0 ] || { echo "à lancer avec sudo"; exit 1; }

for f in /etc/mkinitcpio.conf /etc/default/grub /etc/ly/config.ini /boot/loader/entries/*.conf; do
    [ -f "$f.avant-rice-noir" ] && mv "$f.avant-rice-noir" "$f" && echo "  ✓ $f restauré"
done
rm -rf /usr/share/plymouth/themes/rice-noir /boot/grub/themes/rice-noir
command -v plymouth-set-default-theme >/dev/null && plymouth-set-default-theme -r >/dev/null 2>&1
if systemctl is-enabled ly@tty2.service >/dev/null 2>&1 || systemctl is-enabled ly.service >/dev/null 2>&1; then
    read -rp "  désactiver ly (retour à startx) ? [o/N] " r
    if [[ "$r" =~ ^[oOyY] ]]; then
        systemctl disable ly@tty2.service ly.service >/dev/null 2>&1
        systemctl enable getty@tty2.service >/dev/null 2>&1
        echo "  ✓ ly désactivé"
    fi
fi
mkinitcpio -P >/dev/null 2>&1 && echo "  ✓ initramfs reconstruit"
[ -f /boot/grub/grub.cfg ] && grub-mkconfig -o /boot/grub/grub.cfg >/dev/null 2>&1 && echo "  ✓ grub.cfg régénéré"
echo "  fini, redémarre."
