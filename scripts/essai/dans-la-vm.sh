#!/bin/bash
# Execute en root DANS AIR OS pendant l'essai automatique. /run/t est partage avec l'hote.
T=/run/t; R=$T/resultats.txt; : > $R
ok() { echo "OK    $1" >> $R; sync; }
ko() { echo "ECHEC $1 ${2:0:300}" >> $R; sync; }
verif() { local n="$1"; shift; local s; if s="$("$@" 2>&1)"; then ok "$n"; else ko "$n" "$s"; fi; }
photo() { sleep "${2:-3}"; touch "$T/photo.$1"; for _ in {1..60}; do [[ -e $T/photo.$1 ]] || break; sleep .5; done; }
utilisateur() { systemd-run --quiet --user --machine=air@ --collect --pipe --wait -- "$@"; }
fond() { systemd-run --quiet --user --machine=air@ --collect -- "$@"; }

for _ in {1..90}; do pgrep -u air plasmashell >/dev/null && break; sleep 2; done
sleep 25
verif "bureau demarre" pgrep -u air plasmashell
verif "gestionnaire de fenetres" pgrep -u air kwin_wayland
verif "nom du systeme AIR OS 1" grep -q 'PRETTY_NAME="AIR OS 1"' /etc/os-release
verif "nom de l'appareil" test "$(hostnamectl hostname)" = air-os
verif "volume nomme AIR_OS_1" test -e /dev/disk/by-label/AIR_OS_1
verif "theme AIR OS applique" utilisateur sh -c 'test "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = AirOsClair'
verif "configuration ouverte au demarrage" pgrep -u air -f air-configuration
photo 1-configuration
pkill -u air -f air-configuration
C='"langue":"fr","clavier":"fr","nom":"PC de Rami","pin":"4821","fuseau":"Europe/Brussels","apps":["Firefox","VLC","Discord","Gmail","Steam","YouTube"]'
fond air-configuration "--automatique={$C,\"etape\":6}"; photo 1-configuration-applis 5
pkill -u air -f air-configuration
fond air-configuration "--automatique={$C}"; photo 1-configuration-fin 20
verif "configuration : nom" test "$(hostnamectl hostname)" = pc-de-rami
verif "configuration : fuseau" test "$(readlink /etc/localtime | sed 's/.*zoneinfo.//')" = Europe/Brussels
verif "configuration : code PIN" sh -c 'getent shadow air | cut -d: -f2 | grep -q "^[$]"'
verif "configuration : terminee" test -e /home/air/.config/air-os-configure
pkill -u air -f air-configuration
photo 1-bureau 4
utilisateur busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell activateLauncherMenu >/dev/null 2>&1
photo 2-menu 6
utilisateur busctl --user call org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell activateLauncherMenu >/dev/null 2>&1
fond air-parametres; photo 3-parametres 8
verif "Parametres ouverts" pgrep -u air -f air-parametres
pkill -u air -f air-parametres; fond air-parametres --page=applis; photo 4-parametres-applications 6
pkill -u air -f air-parametres
mods="$(python3 - <<'P'
import glob,os,re
q=open('/usr/share/air-os/parametres/Parametres.qml').read()
m={os.path.basename(p)[:-3] for p in glob.glob('/usr/lib/qt6/plugins/plasma/kcms/**/*.so',recursive=True)}
print(' '.join(sorted(set(re.findall(r'm: "(kcm[^"]+)"',q))-m)))
P
)"
[[ -z $mods ]] && ok "tous les modules des Parametres existent" || echo "NOTE  modules masques car absents : $mods" >> $R
fond kcmshell6 kcm_kscreen; photo 5-affichage 7; pkill -u air kcmshell6
fond dolphin; photo 6-fichiers 7; pkill -u air dolphin
fond plasma-apply-lookandfeel --apply org.airos.sombre; fond air-parametres --page=perso; photo 7-sombre 9
verif "mode sombre" utilisateur sh -c 'test "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = AirOsSombre'
pkill -u air -f air-parametres; fond dolphin; photo 7-sombre-fichiers 6; pkill -u air dolphin; fond plasma-apply-lookandfeel --apply org.airos.clair

# --- programmes Linux et Windows
D=/home/air/essai; install -d -o air -g air $D; cp $T/bin/* $D/; chown -R air: $D; chmod -x $D/*
verif "Linux : binaire ELF" utilisateur sh -c "air-run --oui $D/bonjour-linux | grep -q linux-ok"
verif "Linux : .run" utilisateur sh -c "env -u DISPLAY -u WAYLAND_DISPLAY air-run --oui $D/essai.run | grep -q run-ok"
verif "Linux : AppImage" utilisateur sh -c "air-run --oui $D/essai.AppImage --version"
verif "Windows : .exe avec Proton" timeout 1200 systemd-run --quiet --user --machine=air@ --collect --pipe --wait -- sh -c "air-run --oui $D/bonjour.exe > /tmp/proton.log 2>&1; grep -q exe-ok $D/exe-ok.txt || { tail -c 300 /tmp/proton.log; exit 1; }"
verif "Windows : .msi avec Proton" timeout 400 systemd-run --quiet --user --machine=air@ --collect --pipe --wait -- sh -c "air-run --oui $D/essai.msi /qn > /tmp/msi.log 2>&1; find ~/.local/share/air-os/windows/proton -path '*EssaiAirOs/bonjour.exe' | grep -q . || { tail -c 300 /tmp/msi.log; exit 1; }"
verif ".msi et .exe : Proton par defaut" utilisateur sh -c "test \"\$(xdg-mime query default application/x-msi)\" = air-run-windows.desktop && test \"\$(xdg-mime query default application/vnd.microsoft.portable-executable)\" = air-run-windows.desktop"
cp /tmp/proton.log /tmp/msi.log $T/ 2>/dev/null
fond air-run --oui /home/air/.local/share/air-os/windows/proton/drive_c/windows/system32/notepad.exe; photo 8-exe 25; pkill -u air -f notepad
verif "Proton detecte par les Parametres" utilisateur sh -c "ls ~/.local/share/Steam/compatibilitytools.d/*/proton ~/.local/share/umu/compatibilitytools/*/proton 2>/dev/null | grep -q ."
echo "NOTE  proton : $(find /home/air/.local/share -maxdepth 6 -name proton -type f | head -3 | tr '\n' ' ')" >> $R
echo "NOTE  services en echec : $(systemctl --failed --no-legend --plain | awk '{print $1}' | tr '\n' ' ')" >> $R
echo "NOTE  memoire utilisee : $(free -m | awk '/Mem/{print $3}') Mo" >> $R
journalctl -b -p warning --no-pager | tail -n 400 > $T/journal.txt
journalctl -b _UID=1000 --no-pager | grep -iE 'qml|airos|error|lookandfeel' | tail -n 200 > $T/journal-bureau.txt
touch $T/fini; sync
