# Small helpers shared by the other scripts. You never run this file yourself.
set -Eeuo pipefail
REPO=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

# Messages. title: what this script does. say: the step starting now. ok: it worked.
# skip: nothing to do. note: good to know, e.g. that a step is slow. die: stop with an error.
title(){ printf '\n\033[1;36m%s\n%s%s\n%s\033[0m\n' "$LINE" "${STEP:+$STEP: }" "$(basename "$0")" "$LINE"; printf '%s\n' "$*"; }
LINE=------------------------------------------------------------
say(){ printf '\n\033[1;32m==> %s\033[0m\n' "$*"; }
ok(){ printf '  \033[32mok\033[0m    %s\n' "$*"; }
skip(){ printf '  \033[2m--    %s\033[0m\n' "$*"; }
note(){ printf '  \033[33mnote\033[0m  %s\n' "$*"; }
die(){ printf '\n\033[1;31mSTOP: %s\033[0m\n' "$*" >&2; exit 1; }
# If any command fails, stop and say which one, instead of ending without a word.
trap 'die "$(basename "$0") failed at: $BASH_COMMAND"' ERR
[ "$(id -u)" -ne 0 ] || die "run this as your normal user, not with sudo"

# Print the package names from packages/FILE, ignoring comments and empty lines.
read_list(){ sed 's/#.*//' "$REPO/packages/$1" | awk 'NF{print $1}'; }

# Update the system, but only once per run: Arch does not support installing new apps on an old system.
# setup.sh sets UPDATED=yes after 02, so later scripts skip this. A script you run by itself still updates first.
update_system(){
  [ "${UPDATED:-}" != yes ] || return 0
  say "Updating the system"
  note "pacman shows its own progress below; big updates can take several minutes"
  sudo pacman -Syu --noconfirm || die "the system update failed, so nothing new was installed. Read pacman's message above"
  UPDATED=yes
  ok "the system is up to date"
}

# Install packages without asking.
install(){
  update_system
  say "Installing: $*"
  sudo pacman -S --needed --noconfirm "$@"
  ok "installed: $*"
}

installed(){ pacman -Qq "$1" >/dev/null 2>&1; }

# Can every installed kernel start and resume? Looks inside the boot images (sudo: /boot is private).
check_boot_images(){
  local preset k list want
  for preset in /etc/mkinitcpio.d/*.preset; do
    k=$(basename "$preset" .preset)
    note "looking inside the boot image of $k; this takes a few seconds"
    sudo test -s "/boot/vmlinuz-$k" || die "/boot has no kernel for $k: do not restart"
    list=$(sudo lsinitcpio "/boot/initramfs-$k.img") || die "the boot image of $k is unreadable: do not restart"
    for want in systemd-hibernate-resume.service systemd-hibernate-resume-generator /nvme.ko; do
      [[ $list == *"$want"* ]] || die "the boot image of $k lacks $want: do not restart"
    done
    ok "the boot image of $k is fine"
  done
}
