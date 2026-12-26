#!/usr/bin/env bash
# Usage: bash tools/backup.sh /run/media/raj/NAME   straight to the external drive
#    or: bash tools/backup.sh --local               into ~/backup-to-copy, to copy over yourself
# Needs no sudo.
source "$(dirname "$0")/../lib.sh"
umask 077   # the archives contain exported passwords

title "Backs up your home folder and Claude chats."

say "Checking the destination"
dest=${1:-}; local=no
if [ "$dest" = --local ]; then local=yes; dest=$HOME/backup-to-copy; mkdir -p "$dest"; fi
[ -d "$dest" ] || die "give the external drive's folder, e.g. /run/media/raj/NAME"
src=$(findmnt -no SOURCE -T "$dest"); fs=$(findmnt -no FSTYPE -T "$dest")
if [ "$local" = no ]; then
  case $src in /dev/nvme0n1*) die "$dest is on the internal SSD ($src), not an external drive";; esac
fi
case $fs in vfat|msdos) die "$dest is FAT32, which cannot hold files over 4 GB";; esac
[ -w "$dest" ] || die "cannot write to $dest"
note "measuring your home folder; this can take a minute"
need=$(du -sk --exclude=.cache --exclude='*.iso' --exclude=backup-to-copy "$HOME" | cut -f1)
free=$(df -k --output=avail "$dest" | tail -1)
[ "$free" -gt "$need" ] || die "needs up to $((need/1048576+1)) GB free on $dest"
ok "$dest has enough space"

# tar exits 1 when a file changes while being read (open apps); only 2 and up are real failures
pack(){ local rc=0; tar --checkpoint=10000 --checkpoint-action=dot "$@" || rc=$?; [ "$rc" -le 1 ] || die "tar failed ($rc)"; echo; }

pacman -Qqe > ~/old-packages.txt

say "Backing up your home folder"
note "close your browsers first. This can take many minutes: each dot is about 100 MB"
pack --exclude=.cache --exclude='*.iso' --exclude=./backup-to-copy -czf "$dest/home-backup.tar.gz" -C "$HOME" .
ok "saved home-backup.tar.gz"

say "Backing up Claude conversations"
dirs=(.claude)
for d in .config/Claude/claude-code-sessions .config/Claude/local-agent-mode-sessions; do
  [ ! -d "$HOME/$d" ] || dirs+=("$d")
done
pack --exclude=.credentials.json -czf "$dest/claude-backup.tar.gz" -C "$HOME" "${dirs[@]}"
ok "saved claude-backup.tar.gz"

say "Copying this repo"
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
rm -rf "$dest/arch-smithy"
cp -r "$repo" "$dest/arch-smithy"
note "finishing the writing to disk; do not unplug the drive"
sync
ok "copied"

say "Checking the backup"
note "reading everything back; this can take many minutes"
gzip -t "$dest/home-backup.tar.gz" "$dest/claude-backup.tar.gz" || die "a backup file is damaged"
ok "the files are not damaged"
have=$(find ~/.claude/projects -name '*.jsonl' | wc -l)
got=$(tar -tzf "$dest/claude-backup.tar.gz" | grep -c 'projects/.*\.jsonl$' || true)
[ "$got" -ge "$have" ] || die "only $got of $have conversation files were saved"
ok "all conversation files are in it"
ls -lh "$dest"/*-backup.tar.gz
note "writing checksums to SHA256SUMS"
(cd "$dest" && sha256sum home-backup.tar.gz claude-backup.tar.gz > SHA256SUMS)
if [ "$local" = no ]; then say "BACKUP OK: $got conversation files saved"; exit 0; fi
say "LOCAL COPY OK: $got conversation files saved in $dest"
note "NOT SAFE YET: the wipe deletes this folder. Copy it to the external drive, then check the copy."
