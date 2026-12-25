#!/usr/bin/env bash
# Construit l'ISO AIR OS 1 Beta. A lancer en root sur Arch Linux (ou dans le conteneur archlinux).
#   scripts/construire-air-os.sh [dossier_de_sortie]
set -euo pipefail
racine="$(cd "$(dirname "$0")/.." && pwd)"
sortie="$(realpath -m "${1:-$racine/out}")"
travail="${AIR_TRAVAIL:-/tmp/air-os-travail}"
profil="$travail/profil"

# Themes Fluent de Vince Liuice (GPL-3.0), versions figees
KDE_DEPOT=https://github.com/vinceliuice/Fluent-kde
KDE_VERSION=44794f29c89de994b0179aebabd2f5776c90d236
ICO_DEPOT=https://github.com/vinceliuice/Fluent-icon-theme
ICO_VERSION=c8a244f571ef8fb47812bdc9dbce76546cedce69

prendre() { # depot version dossier
    git init -q "$3" && git -C "$3" fetch -q --depth 1 "$1" "$2" && git -C "$3" checkout -q FETCH_HEAD
}

mkdir -p "$travail" "$sortie"
rm -rf "$profil" "$travail/kde" "$travail/ico"
cp -a "$racine/configs/airos" "$profil"
prendre "$KDE_DEPOT" "$KDE_VERSION" "$travail/kde"
prendre "$ICO_DEPOT" "$ICO_VERSION" "$travail/ico"

p="$profil/airootfs/usr/share"
mkdir -p "$p"/{aurorae/themes,Kvantum,icons,plasma/desktoptheme,licenses/air-os}
cp -R "$travail"/kde/aurorae/Fluent-round-{light,dark} "$p/aurorae/themes/"
cp -R "$travail/kde/Kvantum/Fluent-round" "$p/Kvantum/"
cp "$travail/kde/LICENSE" "$p/licenses/air-os/Fluent-kde"
cp "$travail/ico/COPYING" "$p/licenses/air-os/Fluent-icon-theme"

for t in clair sombre; do
    d="$p/plasma/desktoptheme/AIR-OS-$t"
    cp -R "$travail/kde/plasma/desktoptheme/Fluent-round" "$d"
    [[ $t == clair ]] && cp -R "$travail"/kde/plasma/desktoptheme/Fluent-round-light/* "$d/"
    rm "$d/metadata.desktop"
    printf '{"KPlugin":{"Id":"AIR-OS-%s","Name":"AIR OS %s","License":"GPL-3.0","Authors":[{"Name":"Vince Liuice"}]},"X-Plasma-API":"6.0"}\n' "$t" "$t" > "$d/metadata.json"
    printf '[Wallpaper]\ndefaultWallpaperTheme=AIR-OS\ndefaultFileSuffix=.png\ndefaultWidth=1672\ndefaultHeight=941\n\n[ContrastEffect]\nenabled=false\n\n[BlurBehindEffect]\nenabled=true\n\n[AdaptiveTransparency]\nenabled=true\n' > "$d/plasmarc"
    if [[ $t == clair ]]; then c=AirOsClair; else c=AirOsSombre; fi
    cp "$p/color-schemes/$c.colors" "$d/colors"
done

bash "$travail/ico/install.sh" -d "$p/icons" -n Fluent standard
cp -R "$travail/ico/cursors/dist" "$p/icons/Fluent-cursors"
cp -R "$travail/ico/cursors/dist-dark" "$p/icons/Fluent-dark-cursors"

# Paquets introuvables : liste complete plutot qu'un echec au premier
pacman --config "$profil/pacman.conf" -Sy >/dev/null
manque="$(comm -23 <(grep -Ev '^\s*(#|$)' "$profil/packages.x86_64" | sort -u) \
    <({ pacman --config "$profil/pacman.conf" -Slq; pacman --config "$profil/pacman.conf" -Sgq | sort -u; } | sort -u))"
if [[ -n "$manque" ]]; then echo "::error::Paquets introuvables : ${manque//$'\n'/ }"; exit 1; fi

"$racine/archiso/mkarchiso" -v -r -w "$travail/iso" -o "$sortie" "$profil"
cd "$sortie"; sha256sum AIR-OS-1-Beta-x86_64.iso > AIR-OS-1-Beta-x86_64.iso.sha256
ls -l "$sortie"
