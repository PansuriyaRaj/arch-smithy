# arch-smithy

Small scripts that set up my laptop: CachyOS, Hyprland and Noctalia.

This repo sets up the system: packages, login, sleep and system files.
App settings, shortcuts and the theme are in a second repo, `dotfiles`. Script 13 downloads and applies it.

## New install

1. In the CachyOS installer, choose:
   - No Desktop
   - ext4, and systemd-boot as the boot manager
   - untick the shell packages and plymouth (`packages/unused.txt` says why)
2. Restart, log in, and connect to the internet.
3. Download this repo:

   ```bash
   sudo pacman -Syu git
   git clone https://github.com/PansuriyaRaj/arch-smithy.git ~/arch-smithy
   ```

4. Run the setup. It finishes with a system check.

   ```bash
   bash ~/arch-smithy/setup.sh
   ```

5. Optional: if the check shows no FAIL lines, apply the dotfiles before you restart. Without them you get the
   default Hyprland: Super+Q opens a terminal and Super+C closes a window, but there is no launcher or bar.

   ```bash
   bash ~/arch-smithy/13-setup-dotfiles.sh
   ```

6. Restart and choose Hyprland at login. Then:

   ```bash
   bash ~/arch-smithy/14-setup-git.sh
   ```

7. Save your work and test `systemctl hibernate`. If your windows come back, you can remove the spare kernel:

   ```bash
   bash ~/arch-smithy/15-remove-spare-kernel.sh
   ```

## What is here

| | |
|---|---|
| `setup.sh` | runs 01 to 12 in order, ending with the system check |
| 13 to 15 | run by hand: 13 (optional) before the restart, 14 and 15 after it |
| `lib.sh` | helpers shared by the scripts |
| `packages/` | what to install and what to remove |
| `saved/` | the packages installed at the last save |
| `tools/save.sh` | saves a version, and uploads it once GitHub is connected |
| `tools/backup.sh` | copies home to an external drive before a reinstall |

Each script also runs on its own, and is safe to run again.

## Everyday use

- **Add an app:** put its name in `packages/extras.txt` and run 10, or for an AUR app in `packages/aur.txt` (create it) and run 11.
- **Something is broken:** run 12. The number behind a FAIL or warn line is the script to run again.
- **Save:** `bash ~/arch-smithy/tools/save.sh "what changed"`. **This also uploads.**
