#!/usr/bin/env bash
# Installs Claude Desktop and makes it keep its sign-in and secrets in gnome-keyring.
# sudo: needed to install it and to add one small file in /usr/local/bin.
source "$(dirname "$0")/lib.sh"

title "Installs Claude Desktop and makes it store its sign-in safely."

installed gnome-keyring || die "gnome-keyring is missing: run 02-install-essentials.sh first"
grep -q pam_gnome_keyring /etc/pam.d/greetd || die "login does not unlock the keyring: run 05-setup-login.sh first"
install claude-desktop

say "Telling Claude Desktop to use the keyring"
# It does not recognise Hyprland, so it needs this option. This file is found before the real program.
printf '%s\n' '#!/bin/sh' 'exec /usr/bin/claude-desktop --password-store=gnome-libsecret "$@"' | sudo tee /usr/local/bin/claude-desktop >/dev/null
sudo chmod 755 /usr/local/bin/claude-desktop
ok "created /usr/local/bin/claude-desktop, which starts it with the keyring"
say "Done. Quit Claude Desktop completely and open it again"
