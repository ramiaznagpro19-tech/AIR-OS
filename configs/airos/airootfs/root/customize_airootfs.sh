#!/usr/bin/env bash
# Execute dans l'image pendant la construction, puis supprime.
set -euo pipefail
locale-gen
plymouth-set-default-theme air-os
mkinitcpio -P
fc-cache -f
gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
AIR_VERIFIER=1 /usr/local/bin/air-os-marque
# depot 32 bits : Steam et Proton se mettent a jour sur un systeme installe
sed -i '/^#\[multilib\]/,/^#Include/s/^#//' /etc/pacman.conf
grep -A1 '^\[multilib\]' /etc/pacman.conf
update-desktop-database -q /usr/share/applications || true
systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service
echo "== paquets les plus lourds"
LC_ALL=C pacman -Qi | awk '/^Name/{n=$3}/^Installed Size/{s=$4*($5=="GiB"?1024:$5=="KiB"?1/1024:1);print int(s),n}' | sort -rn | head -n 40 || true
ls -l /boot || true
