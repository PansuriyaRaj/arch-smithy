#!/usr/bin/env bash
# Installs Hyprland. Your own config comes from the dotfiles repo: 13-setup-dotfiles.sh.
# Without dotfiles, Hyprland makes a default config: Super+Q opens kitty, but Super+R (the launcher) does nothing.
# sudo: needed to install packages.
source "$(dirname "$0")/lib.sh"

title "Installs Hyprland, the desktop, and its screen sharing."

install hyprland xdg-desktop-portal-hyprland   # the second one is Hyprland's screen sharing
install kitty   # the terminal, for both the default config and the dotfiles
say "Done. Super+Q opens a terminal, Super+C closes a window. Super+R opens the launcher once 13 has added your dotfiles"
