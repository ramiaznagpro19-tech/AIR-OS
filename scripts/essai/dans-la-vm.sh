#!/bin/bash
# Execute en root DANS AIR OS pendant l'essai automatique. /run/t est partage avec l'hote.
T=/run/t; R=$T/resultats.txt; : > $R
ok() { echo "OK    $1" >> $R; sync; }
ko() { echo "ECHEC $1 ${2:0:300}" >> $R; sync; }
verif() { local n="$1"; shift; local s; if s="$("$@" 2>&1)"; then ok "$n"; else ko "$n" "$s"; fi; }
photo() { sleep "${2:-3}"; touch "$T/photo.$1"; for _ in {1..60}; do [[ -e $T/photo.$1 ]] || break; sleep .5; done; }
demander() { touch "$T/$1"; for _ in {1..40}; do [[ -e $T/$1 ]] || break; sleep .3; done; sleep "${2:-2}"; }
clic() { demander "clic.$1" "${2:-2}"; }      # vrai clic de souris, en pixels : clic 700_460
touche() { demander "touche.$1" "${2:-1}"; }  # vraie touche de clavier
utilisateur() { systemd-run --quiet --user --machine=air@ --collect --pipe --wait -- "$@"; }
fond() { systemd-run --quiet --user --machine=air@ --collect -- "$@"; }

for _ in {1..90}; do pgrep -u air plasmashell >/dev/null && break; sleep 2; done
sleep 25
verif "bureau demarre" pgrep -u air plasmashell
verif "gestionnaire de fenetres" pgrep -u air kwin_wayland
verif "nom du systeme AIR OS 1 Beta" grep -q 'PRETTY_NAME="AIR OS 1 Bêta"' /etc/os-release
verif "nom de l'appareil" test "$(hostnamectl hostname)" = air-os
verif "volume nomme AIR_OS_1_BETA" test -e /dev/disk/by-label/AIR_OS_1_BETA
verif "theme AIR OS applique" utilisateur sh -c 'test "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = AirOsClair'
verif "configuration ouverte au demarrage" pgrep -u air -f air-configuration
photo 1-configuration
# --- Wi-Fi : deux cartes simulees par le noyau, l'une sert de box
modprobe mac80211_hwsim radios=2; sleep 4
nmcli device set wlan1 managed no
printf 'network={\nssid="Essai AIR"\nmode=2\nfrequency=2412\nkey_mgmt=WPA-PSK\nproto=RSN\npairwise=CCMP\npsk="motdepasse123"\n}\n' > /tmp/box.conf
wpa_supplicant -B -i wlan1 -c /tmp/box.conf -D nl80211 > /tmp/box.log 2>&1; sleep 3; ip addr add 10.77.0.1/24 dev wlan1
python3 $T/dhcp.py wlan1 > /tmp/dhcp.log 2>&1 &
sleep 5; pkill -u air -f air-configuration
fond air-configuration '--automatique={"langue":"fr","clavier":"fr","nom":"PC de Rami","pin":"","fuseau":"Europe/Paris","apps":[],"etape":4}'; photo 1-configuration-wifi 14
pkill -u air -f air-configuration
cat > /tmp/wifi.py <<'P'
import sys, time
sys.path.insert(0, "/usr/share/air-os/commun")
import air_commun as a
if sys.argv[1] == "voir":
    for _ in range(8):
        a.executer("nmcli", "device", "wifi", "rescan"); e = a.lire_wifi()
        if any(r["ssid"] == "Essai AIR" and r["securise"] for r in e["reseaux"]): sys.exit()
        time.sleep(3)
    sys.exit(str(e))
r = a.connecter_wifi("Essai AIR", sys.argv[2], False)
print(r); e = a.lire_wifi()
sys.exit(0 if r == sys.argv[3] and any(x["connecte"] for x in e["reseaux"]) == (r == "") else 1)
P
verif "Wi-Fi : vrai reseau detecte" utilisateur python3 /tmp/wifi.py voir
verif "Wi-Fi : mauvais mot de passe refuse" utilisateur python3 /tmp/wifi.py lier mauvaismotdepasse "Mot de passe incorrect."
verif "Wi-Fi : connexion avec mot de passe" utilisateur python3 /tmp/wifi.py lier motdepasse123 ""
fond air-parametres --page=reseau; photo 4-parametres-wifi 8; pkill -u air -f air-parametres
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
# --- vrais clics dans les Parametres (fenetre agrandie en 1280x720)
ouvrir_page() { pkill -u air -f air-parametres; sleep 1; fond air-parametres --page=$1; sleep 7; touche meta_l-pgup 2; }
ouvrir_page bluetooth; clic 700_460 8; photo 5-clic-souris 1
verif "Parametres : un clic ouvre le module Souris" pgrep -u air -f "kcmshell6 kcm_mouse"; pkill -u air kcmshell6
ouvrir_page systeme; photo 5-page-systeme 1; clic 1147_185 4
verif "Parametres : un clic coupe le son" utilisateur sh -c "wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q MUTED"
clic 1147_185 1
ouvrir_page perso; clic 1166_188 9; photo 5-clic-sombre 1
verif "Parametres : un clic active le mode sombre" utilisateur sh -c 'test "$(kreadconfig6 --file kdeglobals --group General --key ColorScheme)" = AirOsSombre'
clic 1166_188 7; clic 576_308 5; photo 5-clic-fond 1
verif "Parametres : un clic change le fond d'ecran" grep -q 'Image=.*AIR-OS-Fluent' /home/air/.config/plasma-org.kde.plasma.desktop-appletsrc
clic 392_308 3; pkill -u air -f air-parametres
verif "Parametres : resolution lue" utilisateur python3 -c "
import runpy; e = runpy.run_path('/usr/local/bin/air-parametres')['lire_etat'](); print(e)
assert e['ecran'] and e['ecran']['modes'] and e['volume'] >= 0 and e['profil']"
verif "Parametres : fuseau par pkexec" utilisateur sh -c 'echo "{\"fuseau\":\"Europe/Paris\"}" | pkexec /usr/local/bin/air-configurer-systeme && readlink /etc/localtime | grep -q Paris'
# --- chaque module avance s'ouvre
muets=""
for m in $(grep -o 'm: "kcm[^"]*"' /usr/share/air-os/parametres/Parametres.qml | cut -d'"' -f2 | sort -u); do
    find /usr/lib/qt6/plugins/plasma/kcms -name "$m.so" | grep -q . || continue
    fond kcmshell6 $m; sleep 5; pgrep -u air -f "kcmshell6 $m" >/dev/null || muets+="$m "
    photo k-$m 0; pkill -u air kcmshell6; sleep .5
done
[[ -z $muets ]] && ok "tous les modules avances s'ouvrent" || ko "modules qui ne s'ouvrent pas :" "$muets"
verif "zone d'horloge epuree" grep -q '^hiddenItems=.*devicenotifier' /home/air/.config/plasma-org.kde.plasma.desktop-appletsrc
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
# --- installation complete sur le disque virtuel, choix faits dans l'assistant
fond air-configuration '--automatique={"langue":"fr","clavier":"fr","nom":"PC de Rami","pin":"","fuseau":"Europe/Paris","apps":[],"etape":7}'; photo 9-disques 8
pkill -u air -f air-configuration
fond air-configuration "--automatique={$C,\"disque\":\"/dev/vda\"}"; sleep 20; photo 9-installation 1
for _ in {1..200}; do pgrep -f /usr/local/bin/air-installer >/dev/null || break; sleep 5; done
photo 9-installe 6
verif "installation : disque pret" sh -c 'mkdir -p /tmp/v && mount -o ro /dev/vda3 /tmp/v && test -e /tmp/v/etc/air-os-installe && test -s /tmp/v/boot/grub/grub.cfg; r=$?; df -h /tmp/v | tail -1; umount /tmp/v; exit $r'
journalctl -b --no-pager | grep -i 'air-installer\|air-configuration\|pkexec' | tail -n 40 > $T/journal-installation.txt
touch $T/fini; sync
