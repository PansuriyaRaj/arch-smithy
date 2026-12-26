#!/usr/bin/env bash
# Makes hibernation work: a swap file to save memory in, and starting again from it.
# What closing the lid does is in 07-setup-lid.sh.
# sudo: used throughout, because these are all system files.
source "$(dirname "$0")/lib.sh"

title "Makes hibernation work: the laptop saves your open windows to disk and switches off."

SWAP_SIZE=8G                          # must hold your RAM; only used when the file is first created

say "1/2 Swap file (used only after zram is full)"
[ ! -e /swapfile.new ] || sudo rm -f /swapfile.new   # left by an interrupted run
if [ ! -e /swapfile ]; then   # renamed only when finished, so /swapfile is always complete
  note "creating a $SWAP_SIZE file; this can take a minute"
  sudo install -m 600 /dev/null /swapfile.new
  sudo mkswap -U clear --size "$SWAP_SIZE" --file /swapfile.new
  sudo mv /swapfile.new /swapfile
  ok "created /swapfile"
else skip "/swapfile already exists"; fi
grep -q '^/swapfile ' /etc/fstab || echo '/swapfile none swap defaults,pri=10 0 0' | sudo tee -a /etc/fstab >/dev/null
ok "it is switched on at every boot (/etc/fstab)"
sudo systemctl daemon-reload
sudo swapon -a
grep -q '^/swapfile ' /proc/swaps || die "the swap file is not active"
ok "the swap file is in use"

say "2/2 Resuming after hibernation"
conf=/etc/mkinitcpio.conf
pending=$conf.rebuild-pending         # exists until the boot images are rebuilt successfully
if grep -qE '^HOOKS=.*\budev\b' "$conf" && ! grep -qE '^HOOKS=.*\bresume\b' "$conf"; then
  note "changing $conf; the original is kept as $conf.bak"
  sudo cp "$conf" "$conf.bak"
  sudo touch "$pending"
  sudo sed -i '/^HOOKS=/s/ filesystems/ filesystems resume/' "$conf"
fi
grep -qE '^HOOKS=.*\b(resume|systemd)\b' "$conf" || die "could not add the resume hook to $conf"
ok "the boot settings can resume"
if [ -e "$pending" ]; then
  note "rebuilding the boot images; this can take a minute. Do not switch off the laptop"
  sudo mkinitcpio -P
  sudo rm "$pending"
  ok "boot images rebuilt"
else skip "the boot images need no rebuild"; fi

# Resuming only works if the same kernel starts again, so make it the default in the boot menu.
sudo bootctl set-default linux-cachyos.conf
ok "the normal kernel starts by default"

say "Done. After the next restart, save your work and test with: systemctl hibernate"
