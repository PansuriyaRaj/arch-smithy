#!/usr/bin/env bash
# Installs Noctalia: bar, launcher, notifications, lock screen.
# Its settings, and starting it with Hyprland, come from the dotfiles repo: 13-setup-dotfiles.sh.
# sudo: needed to install packages.
source "$(dirname "$0")/lib.sh"

title "Installs Noctalia: the bar, launcher, notifications and lock screen."

install noctalia
say "Done. Its settings come later, from 13-setup-dotfiles.sh"
