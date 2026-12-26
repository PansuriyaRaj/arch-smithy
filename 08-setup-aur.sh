#!/usr/bin/env bash
# Sets up yay, which installs and updates apps from the AUR. The apps themselves: 11-install-aur.sh.
# From then on, update everything, AUR apps included, with: yay -Syu
# sudo: needed to install packages.
source "$(dirname "$0")/lib.sh"

title "Sets up yay, which installs and updates apps from the AUR."

install base-devel git yay   # base-devel: the tools that build AUR apps

say "Setting up yay"
# after installing an app, remove its build files and the packages only needed to build it
yay -Y --save --cleanafter --removemake
ok "yay cleans up after each install"
say "Done. Update everything from now on with: yay -Syu"
