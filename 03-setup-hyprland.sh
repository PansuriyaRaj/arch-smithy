#!/usr/bin/env bash
# Installs Hyprland. Your own config comes from the dotfiles repo: 13-setup-dotfiles.sh.
# Without dotfiles, Hyprland makes a default config: Super+Q opens kitty, but Super+R (the launcher) does nothing.
# sudo: needed to install packages.
source "$(dirname "$0")/lib.sh"

title "Installs Hyprland, the desktop, and its screen sharing."

install hyprland xdg-desktop-portal-hyprland   # the second one is Hyprland's screen sharing
install kitty   # the terminal, for both the default config and the dotfiles
say "Done. The shortcuts depend on your dotfiles (13):
  Without them: Super+Q opens a terminal, Super+C closes a window
  With them:    Super+Enter opens a terminal, Super+Q closes a window, tapping Super opens the launcher"
