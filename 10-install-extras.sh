#!/usr/bin/env bash
# Installs the simple extra apps in packages/extras.txt: the ones that need no setup. Run it any time.
# Apps that need setup have their own script, e.g. 09.
# sudo: needed to install packages.
source "$(dirname "$0")/lib.sh"

title "Installs your extra apps (the list is packages/extras.txt)."

mapfile -t pkgs < <(read_list extras.txt)
if [ "${#pkgs[@]}" -eq 0 ]; then skip "nothing is switched on in packages/extras.txt"; exit 0; fi
install "${pkgs[@]}"
say "Done"
