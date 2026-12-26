#!/usr/bin/env bash
# Installs Hyprland. Your own config comes from the dotfiles repo: 13-setup-dotfiles.sh.
# Without dotfiles, Hyprland makes a default config: Super+Q opens kitty and Super+R opens hyprlauncher.
# sudo: needed to install packages.
source "$(dirname "$0")/lib.sh"

title "Installs Hyprland, the desktop, and its screen sharing."

install hyprland xdg-desktop-portal-hyprland   # the second one is Hyprland's screen sharing
install kitty hyprlauncher   # only for the default config: remove this line once your dotfiles use other apps
say "Done. Super+Q opens a terminal, Super+R the launcher, Super+C closes a window"
