#!/usr/bin/env bash
# Execute dans l'image pendant la construction, puis supprime.
set -euo pipefail
locale-gen
/usr/local/bin/air-os-marque
plymouth-set-default-theme air-os
mkinitcpio -P
fc-cache -f
gtk-update-icon-cache -f /usr/share/icons/hicolor >/dev/null 2>&1 || true
update-desktop-database -q /usr/share/applications || true
systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service
