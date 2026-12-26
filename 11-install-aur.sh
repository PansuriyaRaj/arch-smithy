#!/usr/bin/env bash
# Installs the apps in packages/aur.txt, one name per line. There is no such file while you use no AUR apps.
# AUR apps are uploaded by users, so yay stops to show you what each one does.
# sudo: needed to install packages.
source "$(dirname "$0")/lib.sh"

title "Installs your AUR apps (the list is packages/aur.txt)."

if [ ! -f "$REPO/packages/aur.txt" ]; then skip "no AUR apps: packages/aur.txt does not exist"; exit 0; fi
installed yay || die "yay is not set up: run 08-setup-aur.sh first"
mapfile -t pkgs < <(read_list aur.txt)
if [ "${#pkgs[@]}" -eq 0 ]; then skip "nothing is listed in packages/aur.txt"; exit 0; fi

update_system
say "Installing from the AUR: ${pkgs[*]}"
note "yay stops to ask you questions; building an app can take several minutes"
yay -S --needed "${pkgs[@]}"
ok "installed: ${pkgs[*]}"
say "Done"
