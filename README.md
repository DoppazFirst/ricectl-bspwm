# rice-noir

Rice Arch : bspwm + polybar, tout en noir. Configuré entièrement depuis un seul fichier (`~/.config/rice-noir/theme.json`) avec l'outil **ricectl**.

![rice-noir — aperçu (config blackout)](screenshots/blackout/2026-11-29_21-46-38.png)

```
 1  2  3  4  5    Daft Punk - Veridis Quo        ven. 27 nov  23:07      7%  󰍛 3.41 GiB   41%   MaBox   78%
```

## Rices (exemples)

Quelques rices réalisés avec **ricectl**. Tout part d'un seul fichier `~/.config/rice-noir/theme.json` ; tu peux sauvegarder/recharger une config (`ricectl save <nom>` / `ricectl load <nom>`, `ricectl export` / `ricectl import`) et partager un profil. Captures 1366×768.

### blackout

![blackout 1](screenshots/blackout/2026-11-29_21-46-07.png)

![blackout 2](screenshots/blackout/2026-11-29_21-46-38.png)

![blackout pasted](screenshots/blackout/pasted-image.png)

### blue

![blue 1](screenshots/blue/2026-11-29_21-56-12.png)

![blue 2](screenshots/blue/2026-11-29_21-58-39.png)

## Installation

Sur **Arch Linux**. Ne pas lancer en root. Clonage du repo (le dossier s'appelle `ricectl-bspwm`, le nom `rice-noir` reste le nom du thème) :

```bash
git clone https://github.com/DoppazFirst/ricectl-bspwm.git
cd ricectl-bspwm
./install.sh            # paquets + configs (demande avant d'installer)
./install.sh --no-pkgs  # configs seulement
./install.sh -y         # sans questions
```

Sans git : **Code → Download ZIP** sur GitHub, décompresse, `cd ricectl-bspwm`, puis `./install.sh`.
L'installeur se place lui-même dans le bon dossier (`cd "$(dirname "$0")"`), donc le nom du dossier décompressé/cloné n'a pas d'importance.

Ensuite : `startx` (ou choisis bspwm dans ton gestionnaire de connexion).
Tes anciennes configs sont copiées dans `~/.config/rice-noir-backup-<date>/`.

Paquets installés : bspwm sxhkd polybar picom alacritty rofi dunst feh playerctl brightnessctl maim xclip libnotify libpulse pavucontrol xorg (server, xinit, xsetroot, xrandr, xset) ttf-jetbrains-mono-nerd python.

## La barre

| Module       | Affiche                                                    |
|--------------|------------------------------------------------------------|
| `bspwm`      | bureaux (actif en blanc, occupés en gris, vides éteints)    |
| `music`      | artiste - titre (playerctl : Spotify, mpv, Firefox…). Clic = lecture/pause, clic droit/molette = suivant/précédent |
| `date`       | date + heure (clic = secondes)                             |
| `cpu`        | utilisation CPU (rouge au-dessus de 90 %)                   |
| `memory`     | RAM utilisée (3.41 GiB, ou 3.41/15.5, ou %)                 |
| `filesystem` | utilisation du disque `/`                                  |
| `wlan`       | wifi (nom du réseau, icône éteinte si déconnecté)          |
| `eth`        | ethernet (masqué si débranché)                             |
| `battery`    | batterie (masquée automatiquement sur un PC fixe)          |
| `updates`    | mises à jour Arch (+ AUR) en attente, clic = lancer la mise à jour |
| `cava`       | visualiseur audio (masqué quand c'est silencieux) |
| `recording`  | ● REC pendant un enregistrement d'écran |
| `control`    | bouton du centre de contrôle |
| extras       | `bluetooth`, `weather` (météo), `volume`, `xwindow` (titre de la fenêtre), `temperature` |

Clic sur l'heure : calendrier · sur le CPU / la RAM : processus les plus gourmands · sur le disque : détail · sur le réseau : connexion et IP · sur la météo : détail.

## ricectl : la perso

Lance `ricectl` dans un terminal (ou **super + p**) : un menu avec aperçu en direct de la barre.

- **couleurs** : les 9 couleurs une par une, ou une palette toute faite (noir, graphite, noir-rouge, noir-ambre, noir-bleu, noir-vert, blanc-sur-noir)
- **police** : choix parmi les Nerd Fonts installées, taille barre et terminal
- **coins, gaps, effets** : arrondi des fenêtres, gaps, bordures, ombres, fondus
- **barre** : en haut/en bas, hauteur, collée ou flottante, marge, arrondi, bordure, séparateur, icônes ou texte
- **modules** : ajouter, retirer, réordonner, passer à gauche/au centre/à droite
- **bureaux** : nombre, style (`1 2 3`, `I II III`, `● ○`, icônes), masquer les vides
- **horloge** : formats de l'heure et de la date
- **réglages** : format RAM et disque, texte wifi/ethernet, seuil batterie, terminal, lanceur
- **fond d'écran** : une image, ou noir uni
- **terminal** : alacritty ou kitty (les deux sont configurés), palette (doux / mono / vif / accent), opacité, marge, curseur, clignotement
- **raccourcis** : change n'importe quel raccourci ou désactive-le, choisis la touche principale (super, alt…). Les conflits sont détectés.
- **réglages** : thème GTK noir (Thunar, pavucontrol…) et icônes
- **style de barre** : pleine ou en îlots (chaque module dans son bloc), menu barre > 11
- **extras** (menu x) : disposition du clavier, ville météo, palette tirée du fond d'écran, thèmes btop / fastfetch / neovim / Spotify / Discord
- **profils** : sauvegarde le rice entier sous un nom et recharge-le quand tu veux

`a` applique : les configs sont régénérées et bspwm, polybar, picom, dunst et sxhkd se rechargent sans déconnexion.

En ligne de commande :

```bash
ricectl preview
ricectl preset noir-bleu
ricectl set bar.floating true corners.bar 10 bar.height 32
ricectl set colors.accent "#ff5f5f"
ricectl modules right cpu memory battery
ricectl modules left bspwm music
ricectl font "Iosevka Nerd Font" 11
ricectl wallpaper ~/Images/mur.png
ricectl keys                                  # liste les raccourcis
ricectl keys terminal "mod + shift + Return"
ricectl keys browser none                     # désactiver
ricectl keys mod alt                          # touche principale
ricectl set apps.terminal kitty terminal.opacity 90 terminal.palette mono
ricectl save soir && ricectl load soir        # profils
ricectl export ~/mon-rice.json                # partager / sauvegarder
ricectl import ~/mon-rice.json
ricectl wallcolors                            # couleurs depuis le fond d'écran
ricectl set keyboard.layout fr weather.city Lyon bar.style islands
ricectl spotify                               # thème Spotify (spicetify)
ricectl edit       # édite theme.json dans $EDITOR
ricectl reset
```

Les fichiers dans `~/.config/{bspwm,sxhkd,polybar,picom,alacritty,rofi,dunst}` sont **générés** : modifie les modèles dans `~/.local/share/rice-noir/templates/` si tu veux changer la structure elle-même.

## Raccourcis

Par défaut (tout est modifiable dans ricectl > raccourcis) :

| Touches                     | Action                          |
|-----------------------------|---------------------------------|
| super + Entrée              | terminal                        |
| super + d                   | lanceur (rofi)                  |
| super + b / e               | navigateur / fichiers           |
| super + p                   | ricectl                         |
| super + /                   | aide-mémoire des raccourcis     |
| super + x                   | menu veille / déco / redémarrer / éteindre |
| super + g                   | couper / remettre les gaps      |
| super + v                   | historique du presse-papier     |
| super + ²                   | terminal déroulant              |
| super + a                   | centre de contrôle (musique, volume, luminosité, wifi…) |
| super + w                   | menu wifi                       |
| super + shift + b           | menu bluetooth                  |
| super + shift + s           | menu capture + enregistrement vidéo |
| super + shift + e           | émojis                          |
| super + c                   | calculatrice                    |
| super + shift + c           | pipette (copie la couleur sous la souris) |
| super + z                   | mode focus (barre cachée, sans gaps, notifs en pause) |
| super + q / shift+q         | fermer / tuer la fenêtre        |
| super + 1…0                 | aller au bureau                 |
| super + shift + 1…0         | envoyer la fenêtre au bureau    |
| super + h j k l / flèches   | focus (avec shift : échanger)   |
| super + alt + h j k l       | redimensionner                  |
| super + ctrl + h j k l      | présélection                    |
| super + t / s / f / m       | mosaïque / flottant / plein écran / monocle |
| super + Tab                 | bureau précédent                |
| super + Échap               | recharger les raccourcis        |
| super + alt + r / q         | redémarrer / quitter bspwm      |
| Impr / shift + Impr         | capture de zone → presse-papier / plein écran → ~/Images |
| touches média, volume, luminosité | gérées                    |

## Extras

- **Volume / luminosité** : les touches média affichent une notification avec barre de progression.
- **GTK** : thème adw-gtk3-dark recoloré avec ta palette + icônes Papirus. Relance les apps GTK pour voir.

- **Prompt** : `ricectl prompt on` ajoute starship à ton .zshrc (désactive powerlevel10k / oh-my-posh si tu en as un).
- **Widget** : grosse horloge + musique sur le bureau (conky), position et taille dans ricectl > extras.
- **Apps** : btop prend le thème tout seul ; neovim : `:colorscheme rice-noir` ; Discord : active « rice-noir » dans Vesktop > Thèmes ; Spotify : installe `spicetify-cli` (AUR) puis `ricectl spotify`.

## Démarrage noir

`ricectl boot` installe (avec sudo, en demandant à chaque étape) :
- **Plymouth** : écran noir avec un point qui respire pendant le boot (et la saisie du mot de passe si ton disque est chiffré) ;
- **GRUB** : menu noir à la police du rice ;
- **ly** : écran de connexion noir (remplace startx).

Les fichiers système modifiés sont sauvegardés en `.avant-rice-noir`. Retour arrière : `ricectl boot restore`.

## Dépannage

- **Barre absente** : regarde `$XDG_RUNTIME_DIR/polybar.log`.
- **Écran noir ou bug d'affichage en VM** : `ricectl set effects.backend xrender`.
- **Icônes en carrés** : la police n'est pas une Nerd Font → `ricectl font "JetBrainsMono Nerd Font"` ou `ricectl set bar.icons false`.
- **Batterie absente sur un portable** : `ricectl set battery.device BAT1` (voir `ls /sys/class/power_supply`).
