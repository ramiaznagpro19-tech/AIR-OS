#!/usr/bin/env bash
# Execute dans l'image pendant la construction, puis supprime.
set -euo pipefail
locale-gen
/usr/local/bin/air-os-marque
plymouth-set-default-theme air-os
mkinitcpio -P
fc-cache -f
gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
# memes icones que le modele HTML
for a in firefox vlc steam; do sed -i "s/^Icon=.*/Icon=air-$a/" "/usr/share/applications/$a.desktop"; done
# outils techniques caches du menu Demarrer (les Parametres AIR OS remplacent la configuration d'origine)
for a in assistant designer linguist qdbusviewer qv4l2 qvidcap lstopo kvantummanager systemsettings org.kde.kmenuedit org.kde.kinfocenter org.kde.plasma.emojier bssh; do
    f="/usr/share/applications/$a.desktop"
    if [[ -f $f ]]; then sed -i '/^NoDisplay=/d; /^\[Desktop Entry\]/a NoDisplay=true' "$f"; else echo "absent : $a"; fi
done
for f in /usr/share/applications/*vkcube*.desktop; do [[ -f $f ]] && sed -i '/^\[Desktop Entry\]/a NoDisplay=true' "$f"; done
update-desktop-database -q /usr/share/applications || true
systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service
echo "== paquets les plus lourds"
LC_ALL=C pacman -Qi | awk '/^Name/{n=$3}/^Installed Size/{s=$4*($5=="GiB"?1024:$5=="KiB"?1/1024:1);print int(s),n}' | sort -rn | head -n 40 || true
ls -l /boot || true
