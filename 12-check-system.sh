#!/usr/bin/env bash
# Checks that scripts 01 to 11 did what they promised. Changes nothing, no sudo.
# The number behind a line is the script to run again.
# FAIL: a problem with the system itself. Fix it before you go on.
# warn: an app is missing or something small is off. You can carry on.
source "$(dirname "$0")/lib.sh"

title "Checks that scripts 01 to 11 worked. It changes nothing."

bad=0; warned=0; good=0
check(){  # check "text" command...   for the system: FAIL if it goes wrong
  local text=$1; shift
  if "$@" >/dev/null 2>&1; then ok "$text"; good=$((good+1))
  else printf '  \033[31mFAIL\033[0m  %s\n' "$text"; bad=$((bad+1)); fi
}
check_app(){  # the same, for apps: only a warning
  local text=$1; shift
  if "$@" >/dev/null 2>&1; then ok "$text"; good=$((good+1))
  else printf '  \033[33mwarn\033[0m  %s\n' "$text"; warned=$((warned+1)); fi
}
logind(){ busctl "$1" org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager "$2"; }
main_is_default(){ tr -d '\0' < /sys/firmware/efi/efivars/LoaderEntryDefault-* | grep -q 'linux-cachyos\.conf$'; }
failed_services(){ systemctl --failed --no-legend --plain | awk '{print $1}' | paste -sd ' '; }
can_hibernate(){ [[ $(logind call CanHibernate) == *yes* ]]; }
lid_hibernates(){ [[ $(logind get-property HandleLidSwitch) == *hibernate* ]]; }
kernel_is_current(){ [ -d "/usr/lib/modules/$(uname -r)" ]; }   # an update deletes the files of the running kernel
space_left(){ [ "$(df --output=avail -k / | tail -n 1)" -gt 5242880 ]; }

say "System packages"
for p in $(read_list essentials.txt); do check "$p (02)" installed "$p"; done
for p in hyprland xdg-desktop-portal-hyprland kitty hyprlauncher; do check "$p (03)" installed "$p"; done
check "noctalia (04)" installed noctalia
check "noctalia-greeter (05)" installed noctalia-greeter
# a removed package may come back because an app needs it: only count the ones nothing needs
mapfile -t left < <(read_list unused.txt | grep -xFf <(pacman -Qqtt) || true)
check_app "unused packages are gone (01)${left[*]:+: still here: ${left[*]}}" [ "${#left[@]}" -eq 0 ]

say "Apps"
check_app "yay (08)" installed yay
check_app "claude-desktop (09)" installed claude-desktop
check_app "Claude Desktop uses the keyring (09)" grep -q gnome-libsecret /usr/local/bin/claude-desktop
for p in $(read_list extras.txt); do check_app "$p (10)" installed "$p"; done
if [ -f "$REPO/packages/aur.txt" ]; then for p in $(read_list aur.txt); do check_app "$p (11)" installed "$p"; done; fi

say "Login"
check "graphical login starts at boot (05)" systemctl is-enabled greetd
check "login unlocks the keyring (05)" grep -q pam_gnome_keyring /etc/pam.d/greetd

say "Sleep"
check "the normal kernel starts by default (06)" main_is_default
check "zram swap is on" grep -q '^/dev/zram0 ' /proc/swaps
check "swap file is on (06)" grep -q '^/swapfile ' /proc/swaps
check "the system can hibernate (06)" can_hibernate
check "closing the lid hibernates (07)" lid_hibernates

say "Health"
check "network service is running" systemctl is-active NetworkManager
failed=$(failed_services)
if [ -z "$failed" ]; then check "no failed services" true
else check "failed services: $failed (details: systemctl status --failed)" false; fi
if kernel_is_current; then ok "no restart needed"; good=$((good+1))
else check_app "restart needed: the kernel was updated. Do not hibernate or close the lid before you restart" false; fi
check "more than 5 GB free on /" space_left

say "Result: $good ok, $warned warning(s), $bad failed"
[ "$bad" -eq 0 ] || die "$bad system check(s) failed. The number in brackets is the script to run again"
if [ "$warned" -eq 0 ]; then ok "everything is fine"
else note "the system is fine. For a warning with a number in brackets, run that script again"; fi
