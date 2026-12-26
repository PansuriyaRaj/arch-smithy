#!/usr/bin/env bash
# Sets up a new system: runs 01 to 12, so it ends with the system check. The dotfiles (13) are up to you.
# A problem in 01 to 07 or in the check stops it. A failed app (08 to 11) does not: the check lists it.
# Safe to run again if something stops it. sudo: asks for your password once, then keeps it for this run.
source "$(dirname "$0")/lib.sh"

title "Sets up the whole system by running scripts 01 to 12, one after the other."
note "sudo asks for your password once"
sudo -v
while sleep 60; do sudo -n -v || exit; done >/dev/null 2>&1 &
trap 'kill $! 2>/dev/null || true' EXIT

run(){ STEP="Step $(basename "$1" | cut -c1-2) of 12" bash "$1"; }

for s in "$REPO"/0[1-7]-*.sh; do
  run "$s" || die "$(basename "$s") did not finish. Fix the problem shown above, then run setup.sh again"
  if [[ $s == */02-* ]]; then export UPDATED=yes; fi   # 02 has just updated the system: the others only install
done
for s in "$REPO"/0[89]-*.sh "$REPO"/1[01]-*.sh; do
  run "$s" || note "$(basename "$s") did not finish. Carrying on: you can run it again later"
done
say "Checking the boot images"
check_boot_images

run "$REPO/12-check-system.sh" || die "the system check failed. Fix the FAIL lines above, then run 12-check-system.sh again before you go on"

if [ ! -d "/usr/lib/modules/$(uname -r)" ]; then
  note "the kernel was updated: do not hibernate, close the lid or unplug the internet before you restart"
fi

say "All done. Next:
  1. Optional: bash 13-setup-dotfiles.sh   (your own settings; without it you get the default Hyprland)
  2. Restart, and choose Hyprland at login
  3. bash 14-setup-git.sh
  4. Save your work, then test: systemctl hibernate
  5. If your windows came back: bash 15-remove-spare-kernel.sh"
