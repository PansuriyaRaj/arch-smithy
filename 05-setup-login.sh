#!/usr/bin/env bash
# Installs the Noctalia login screen and starts it at boot, replacing the text login.
source "$(dirname "$0")/lib.sh"

title "Sets up the graphical login screen, and unlocks saved app sign-ins when you log in."

install noctalia-greeter

say "Using the Noctalia login screen (sudo: these are system files)"
[ -e /etc/greetd/config.toml.bak ] || sudo cp /etc/greetd/config.toml /etc/greetd/config.toml.bak   # keep the original
# What to show at login (the noctalia-greeter package does not ship this file).
sudo tee /etc/greetd/config.toml >/dev/null <<'EOF'
[terminal]
vt = 1

[default_session]
command = "/usr/bin/noctalia-greeter-session"
user = "greeter"
EOF
ok "greetd will show the Noctalia login screen"
sudo usermod -d /var/lib/noctalia-greeter -s /usr/bin/nologin greeter     # its own locked-down user
sudo noctalia-greeter-apply-appearance --setup-system                     # create its settings files
ok "the login screen has its own user and settings"

say "Unlocking the password store (gnome-keyring) with your login password"
pam=/etc/pam.d/greetd   # "optional": if the keyring breaks, you can still log in
if ! grep -q pam_gnome_keyring "$pam"; then
  note "changing $pam; the original is kept as $pam.bak"
  [ -e "$pam.bak" ] || sudo cp "$pam" "$pam.bak"   # keep the original
  sudo sed -i -e '/^auth .*system-local-login/a -auth      optional     pam_gnome_keyring.so' \
    -e '/^session .*system-local-login/a -session   optional     pam_gnome_keyring.so auto_start' "$pam"
else skip "already set up"; fi
[ "$(grep -c pam_gnome_keyring "$pam")" -eq 2 ] || die "could not add the keyring to $pam"
ok "logging in unlocks the password store"

say "Showing the login screen at every boot"
sudo systemctl enable greetd                                              # start it at every boot
ok "greetd is switched on"
say "Done. The login screen appears after the next restart"
