#!/usr/bin/env bash
# Demarre l'ISO dans QEMU, execute dans-la-vm.sh dedans, recupere resultats et captures.
#   lancer.sh image.iso dossier_resultats
set -euo pipefail
ici="$(cd "$(dirname "$0")" && pwd)"; iso="$1"; R="$(realpath -m "$2")"; T="$(mktemp -d)"; mkdir -p "$R" "$T/bin"; chmod 755 "$T"
printf '#include <stdio.h>\nint main(void){puts("linux-ok");return 0;}\n' | gcc -x c -static -o "$T/bin/bonjour-linux" -
x86_64-w64-mingw32-gcc -static -o "$T/bin/bonjour.exe" "$ici/bonjour.c"
(cd "$T/bin" && wixl -o essai.msi "$ici/essai.wxs")
printf '#!/bin/sh\necho run-ok\n' > "$T/bin/essai.run"
curl -fsSL -o "$T/bin/essai.AppImage" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
cp "$ici/dans-la-vm.sh" "$T/"

# Le test est injecte par QEMU : l'ISO testee est exactement celle qui est publiee
unite="$(printf '[Unit]\nDescription=Essai AIR OS\n[Service]\nStandardOutput=journal\nExecStartPre=/usr/bin/mkdir -p /run/t\nExecStartPre=/usr/bin/mount -t 9p -o trans=virtio,version=9p2000.L essai /run/t\nExecStart=/bin/bash /run/t/dans-la-vm.sh\n' | base64 -w0)"
ajout="$(printf '[Unit]\nWants=essai.service\n' | base64 -w0)"
commun=(-machine q35,accel=kvm:tcg -cpu max -smp 4 -m 6144 -display none -device virtio-vga,xres=1280,yres=720
    -device virtio-net,netdev=n -netdev user,id=n -device intel-hda -device hda-duplex -device virtio-rng-pci
    -cdrom "$iso" -boot d)
fw="$(ls /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd 2>/dev/null | head -1 || true)"
cp "${fw/CODE/VARS}" "$T/vars.fd"
photo() { echo "screendump $T/x.ppm" | socat - "UNIX-CONNECT:$T/mon" >/dev/null; sleep 1; convert "$T/x.ppm" "$1"; }

echo "== UEFI"
qemu-system-x86_64 "${commun[@]}" \
    -drive "if=pflash,format=raw,readonly=on,file=$fw" -drive "if=pflash,format=raw,file=$T/vars.fd" \
    -smbios "type=11,value=io.systemd.credential.binary:systemd.extra-unit.essai.service=$unite,value=io.systemd.credential.binary:systemd.unit-dropin.multi-user.target=$ajout" \
    -virtfs "local,path=$T,mount_tag=essai,security_model=none" -monitor "unix:$T/mon,server,nowait" -serial "file:$R/serie-uefi.txt" & vm=$!
sleep 7; photo "$R/0-menu-uefi.png" || true
sleep 14; photo "$R/0-demarrage.png" || true
fin=$((SECONDS + 2700)); secours=$((SECONDS + 420))
while (( SECONDS < fin )) && kill -0 $vm 2>/dev/null; do
    for f in "$T"/photo.*; do [[ -e $f ]] || continue; photo "$R/${f##*/photo.}.png" || true; rm -f "$f"; done
    [[ -e $T/fini ]] && break
    if (( SECONDS > secours )) && [[ ! -s $T/resultats.txt ]]; then echo "ECHEC la session n'a pas demarre" > "$R/resultats.txt"; photo "$R/bloque.png" || true; break; fi
    sleep 1
done
kill $vm 2>/dev/null || true; wait $vm 2>/dev/null || true
for f in resultats.txt journal.txt journal-bureau.txt proton.log; do [[ -s $T/$f ]] && cp "$T/$f" "$R/"; done
[[ -e $T/fini ]] || echo "ECHEC essai interrompu avant la fin" >> "$R/resultats.txt"

echo "== BIOS"
qemu-system-x86_64 "${commun[@]}" -monitor "unix:$T/mon,server,nowait" & vm=$!
sleep 5; photo "$R/9-menu-bios.png" || true
sleep 100; photo "$R/9-bureau-bios.png" || true
kill $vm 2>/dev/null || true; wait $vm 2>/dev/null || true
# Comme dans AIR Box sur telephone : processeur entierement emule, 3 Go, ecran portrait. Informatif.
echo "== MOBILE"
rm -f "$T"/{fini,resultats.txt}; cat > "$T/dans-la-vm.sh" <<'V'
#!/bin/bash
until pgrep -u air -f air-configuration >/dev/null; do sleep 3; done
echo "NOTE  mobile : configuration affichee $(cut -d. -f1 /proc/uptime) s apres le demarrage" > /run/t/resultats.txt
sleep 60; echo "NOTE  mobile : memoire utilisee $(free -m | awk '/Mem/{print $3"/"$2}') Mo" >> /run/t/resultats.txt
touch /run/t/photo.m1-configuration; sleep 15
pkill -u air -f air-configuration; sleep 40; touch /run/t/photo.m2-bureau; sleep 15; touch /run/t/fini
V
qemu-system-x86_64 -machine q35 -accel tcg,thread=multi -cpu max -smp 4 -m 3072 -display none -device virtio-vga,xres=720,yres=1280 \
    -device virtio-net,netdev=n -netdev user,id=n -cdrom "$iso" -boot d \
    -smbios "type=11,value=io.systemd.credential.binary:systemd.extra-unit.essai.service=$unite,value=io.systemd.credential.binary:systemd.unit-dropin.multi-user.target=$ajout" \
    -virtfs "local,path=$T,mount_tag=essai,security_model=none" -monitor "unix:$T/mon,server,nowait" & vm=$!
fin=$((SECONDS + 1500))
while (( SECONDS < fin )) && kill -0 $vm 2>/dev/null && [[ ! -e $T/fini ]]; do
    for f in "$T"/photo.*; do [[ -e $f ]] || continue; photo "$R/${f##*/photo.}.png" || true; rm -f "$f"; done; sleep 2
done
[[ -e $T/fini ]] || { photo "$R/m-bloque.png" || true; echo "NOTE  mobile : essai non termine apres $((SECONDS - fin + 1500)) s" >> "$T/resultats.txt"; }
kill $vm 2>/dev/null || true; wait $vm 2>/dev/null || true
cat "$T/resultats.txt" >> "$R/resultats.txt"
cat "$R/resultats.txt"
! grep -q '^ECHEC' "$R/resultats.txt"
