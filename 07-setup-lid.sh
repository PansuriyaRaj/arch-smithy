#!/usr/bin/env bash
# What closing the lid does. Change a value below and run it again; it applies straight away.
# sudo: needed to write three small system files and apply them.
source "$(dirname "$0")/lib.sh"

title "Sets what happens when you close the lid."

LID=suspend-then-hibernate    # lid closed: sleep first, hibernate later
LID_WITH_MONITOR=ignore       # lid closed with a monitor connected: stay awake
HIBERNATE_AFTER=20min         # how long to sleep before hibernating

grep -q '^/swapfile ' /proc/swaps || die "hibernation is not set up: run 06-setup-hibernation.sh first"

say "Lid and sleep settings"
sudo mkdir -p /etc/systemd/logind.conf.d /etc/systemd/sleep.conf.d
printf '[Login]\nHandleLidSwitch=%s\nHandleLidSwitchExternalPower=%s\nHandleLidSwitchDocked=%s\n' "$LID" "$LID" "$LID_WITH_MONITOR" | sudo tee /etc/systemd/logind.conf.d/lid.conf >/dev/null
ok "lid closed: $LID"
ok "lid closed with a monitor connected: $LID_WITH_MONITOR"
printf '[Sleep]\nHibernateDelaySec=%s\n' "$HIBERNATE_AFTER" | sudo tee /etc/systemd/sleep.conf.d/hibernate.conf >/dev/null
ok "hibernates after sleeping for $HIBERNATE_AFTER"
sudo systemctl reload systemd-logind
ok "the new settings are active"

say "Stopping the wireless keyboard and mouse from waking the laptop"
# Otherwise a bumped mouse wakes it in a bag. 04ca:00bd is the Dell receiver (see lsusb). The rule runs
# at startup and when the receiver is plugged in, after the keyboard driver has switched waking on.
sudo tee /etc/udev/rules.d/90-no-receiver-wakeup.rules >/dev/null <<'EOF'
ACTION=="add|bind", SUBSYSTEM=="usb", DRIVER=="usbhid", ATTRS{idVendor}=="04ca", ATTRS{idProduct}=="00bd", RUN+="/bin/sh -c 'echo disabled > /sys$devpath/../power/wakeup'"
EOF
sudo udevadm control --reload
sudo udevadm trigger --action=bind --subsystem-match=usb --property-match=DRIVER=usbhid   # apply it now
ok "the wireless receiver can no longer wake it"
say "Done"
