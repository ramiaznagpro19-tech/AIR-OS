#!/usr/bin/env bash
# shellcheck disable=SC2034
# AIR OS 1 Beta - profil archiso (base Arch Linux)

iso_name="AIR-OS"
iso_label="AIR_OS_1_BETA"
iso_publisher="AIR OS <https://github.com/ramiaznagpro19-tech/AIR-OS>"
iso_application="AIR OS 1 Beta"
iso_version="1-Beta"
install_dir="airos"
buildmodes=('iso')
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
kernel_params_x86_64="cow_spacesize=70% quiet splash loglevel=3 systemd.show_status=auto rd.udev.log_level=3 vt.global_cursor_default=0"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d"]="0:0:750"
  ["/etc/sudoers.d/10-air-os"]="0:0:440"
  ["/root"]="0:0:750"
  ["/usr/local/bin/air-run"]="0:0:755"
  ["/usr/local/bin/air-parametres"]="0:0:755"
  ["/usr/local/bin/air-configuration"]="0:0:755"
  ["/usr/local/bin/air-configurer-systeme"]="0:0:755"
  ["/usr/local/bin/air-installer"]="0:0:755"
  ["/usr/local/bin/air-os-marque"]="0:0:755"
)
