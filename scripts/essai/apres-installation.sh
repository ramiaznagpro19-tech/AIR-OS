#!/bin/bash
# Execute en root dans le systeme INSTALLE, demarre depuis le disque virtuel.
T=/run/t; R=$T/resultats2.txt; : > $R
ok() { echo "OK    $1" >> $R; }
ko() { echo "ECHEC $1 ${2:0:300}" >> $R; }
verif() { local n="$1"; shift; local s; if s="$("$@" 2>&1)"; then ok "$n"; else ko "$n" "$s"; fi; }
photo() { sleep "${2:-3}"; touch "$T/photo.$1"; for _ in {1..60}; do [[ -e $T/photo.$1 ]] || break; sleep .5; done; }
demander() { touch "$T/$1"; for _ in {1..40}; do [[ -e $T/$1 ]] || break; sleep .3; done; sleep .4; }
verif "installe : demarre depuis le disque" sh -c 'findmnt -no FSTYPE / | grep -q btrfs && test ! -d /run/archiso'
verif "installe : nom garde" test "$(hostnamectl hostname)" = pc-de-rami
sleep 40; photo j1-connexion
verif "installe : le code PIN est demande" sh -c '! pgrep -u air plasmashell'
for essai in shift nu; do
    for c in 4 8 2 1; do [[ $essai = shift ]] && demander touche.shift-$c || demander touche.$c; done
    photo j2-code-$essai 1; demander touche.ret; sleep 30
    pgrep -u air plasmashell >/dev/null && { echo "NOTE  code saisi : $essai" >> $R; break; }
done
verif "installe : session ouverte avec le code PIN" pgrep -u air plasmashell
sleep 15; photo j3-bureau
verif "installe : la configuration ne revient pas" sh -c '! pgrep -u air -f air-configuration'
verif "installe : sudo protege par le code" sh -c '! runuser -u air -- sudo -n true'
verif "installe : trousseau pacman" sh -c 'pacman-key --list-keys 2>/dev/null | grep -q pub'
verif "installe : mises a jour possibles" sh -c 'pacman -Sy >/dev/null && pacman -Si steam >/dev/null'
echo "NOTE  installe : services en echec : $(systemctl --failed --no-legend --plain | awk '{print $1}' | tr '\n' ' ')" >> $R
echo "NOTE  installe : espace utilise $(df -h / | awk 'NR==2{print $3}')" >> $R
journalctl -b -p warning --no-pager | tail -n 200 > $T/journal2.txt
touch $T/fini; sync
