#!/usr/bin/env bash
# Run this first. Run the setup scripts after it.
# Removes what the CachyOS installer adds but this laptop does not use: packages/unused.txt.
# The spare LTS kernel is not in that file: 15-remove-spare-kernel.sh removes it once sleep works.
# sudo: needed to remove packages.
source "$(dirname "$0")/lib.sh"

title "Removes packages this laptop does not use (the list is packages/unused.txt)."

[[ $(uname -r) != *lts* ]] || die "you are running the LTS kernel: reboot into the normal one first"
installed linux-cachyos || die "the normal kernel is not installed: keeping everything"

say "Looking for unused packages"
pkgs=()
for p in $(read_list unused.txt); do
  if installed "$p"; then pkgs+=("$p"); fi
done
if [ "${#pkgs[@]}" -eq 0 ]; then ok "none are installed: nothing to remove"; exit 0; fi

ok "found ${#pkgs[@]}"

say "Removing: ${pkgs[*]}"
# turn the firewall off first, or it leaves a dead startup link behind
if [[ " ${pkgs[*]} " == *" ufw "* ]]; then note "turning the firewall (ufw) off first"; sudo systemctl disable --now ufw; fi
# the same for plocate's daily timer, or it shows up as a failed service
if [[ " ${pkgs[*]} " == *" plocate "* ]]; then note "stopping the plocate timer first"; sudo systemctl disable --now plocate-updatedb.timer; fi
# -u skips anything another package still needs, instead of stopping with an error
sudo pacman -Rsu --noconfirm "${pkgs[@]}"
ok "unused packages removed"
say "Done. Now run the setup scripts, before you restart"
