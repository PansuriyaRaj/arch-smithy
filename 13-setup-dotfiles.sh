#!/usr/bin/env bash
# Downloads your dotfiles repo (app settings, shortcuts, theme) and runs its install.sh.
# This is the only link between the two repos: what is inside dotfiles is not decided here.
# Optional. Run it by hand after setup.sh, once the system check passes and before you restart. No GitHub sign-in needed: the repo is public. No sudo.
source "$(dirname "$0")/lib.sh"

title "Downloads your dotfiles (app settings, shortcuts, theme) and applies them."

dir=~/dotfiles
say "Getting the dotfiles"
if [ ! -e "$dir" ]; then
  url=$(git -C "$REPO" remote get-url origin) || die "cannot tell where to download from: $REPO is not connected to GitHub"
  url=${url%/*}/dotfiles.git   # same GitHub account as this repo
  note "downloading $url to $dir"
  git clone "$url" "$dir"
  ok "downloaded"
else skip "$dir is already here"; fi
[ -f "$dir/install.sh" ] || die "$dir has no install.sh"

say "Applying them"
bash "$dir/install.sh"
# Hyprland makes its own default file, so it is not enough that the file exists: it must come from the dotfiles
hypr=~/.config/hypr/hyprland.lua
[[ -f $hypr && $(readlink -f "$hypr") == "$(readlink -f "$dir")"/* ]] || die "$hypr does not come from $dir, so Hyprland would start without your settings. Check the output of install.sh above"
ok "the Hyprland config is in place"
say "Done"
