#!/usr/bin/env bash
# Updates the system and installs packages/essentials.txt: basics that work with any desktop.
# sudo: needed to install packages and switch on Bluetooth.
source "$(dirname "$0")/lib.sh"

title "Updates the system and installs the basics (the list is packages/essentials.txt)."

mapfile -t pkgs < <(read_list essentials.txt)
install "${pkgs[@]}"

say "Starting Bluetooth at every boot"
sudo systemctl enable bluetooth   # does nothing on a laptop without a Bluetooth adapter
ok "Bluetooth is switched on"
say "Done"
