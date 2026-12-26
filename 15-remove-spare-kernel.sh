#!/usr/bin/env bash
# Removes the spare LTS kernel. Run it last: after a restart, and after systemctl hibernate worked.
# From then on the CachyOS USB stick is the only fallback.
# sudo: needed to remove packages and to read /boot.
source "$(dirname "$0")/lib.sh"

title "Removes the spare LTS kernel, once hibernation has worked."

say "Checking that it is safe"
[[ $(uname -r) != *lts* ]] || die "you are running the LTS kernel: reboot into the normal one first"
installed linux-cachyos || die "the normal kernel is not installed: keeping everything"
note "searching the system log for a successful hibernation; this can take a moment"
[ -n "$(journalctl -q -g "returned from sleep operation 'hibernate'" || true)" ] || die "hibernation has not worked yet: test it with systemctl hibernate"
ok "the normal kernel is running, and hibernation has worked"

pkgs=()
for p in linux-cachyos-lts linux-cachyos-lts-headers; do if installed "$p"; then pkgs+=("$p"); fi; done
if [ "${#pkgs[@]}" -eq 0 ]; then ok "the LTS kernel is already gone: nothing to remove"; exit 0; fi

check_boot_images   # before the fallback is gone
say "Removing: ${pkgs[*]}"
sudo pacman -Rsu --noconfirm "${pkgs[@]}"
ok "removed"

say "Removing it from the boot menu"
sudo sdboot-manage remove   # its line in the boot menu
ok "removed from the boot menu"
say "Done"
