#!/usr/bin/env bash
# Usage: bash tools/save.sh "what changed"
#   1. Records your installed packages in saved/
#   2. Stops if a file looks like it contains a password or token
#   3. Saves a version with git, and uploads it once GitHub is connected
# No sudo.
source "$(dirname "$0")/../lib.sh"

title "Saves a version of this repo."

cd "$REPO"; mkdir -p saved
[ -d .git ] || git init -q -b main
say "Recording the installed packages in saved/"
pacman -Qqen > saved/installed.txt
pacman -Qqem > saved/installed-aur.txt || true
ok "$(cat saved/*.txt | wc -l) packages recorded"

say "Checking for passwords and tokens"
git add -A
bad=$(git diff --cached --name-only -G'(ghp_|gho_|github_pat_|sk-ant-|BEGIN [A-Z ]*PRIVATE KEY|([Tt]oken|TOKEN|[Ss]ecret|SECRET|[Pp]assword|PASSWORD|API_KEY|api_key)["'"'"']? *[=:] *["'"'"']?[A-Za-z0-9])' -- . ':!tools/save.sh')
if [ -n "$bad" ]; then git reset -q; echo "$bad"; die "these files may contain a password or token. Nothing was saved."; fi
ok "none found"

say "Saving"
if git diff --cached --quiet; then skip "nothing changed since the last save"
else git commit -qm "${1:-Update scripts}"; ok "saved: $(git log -1 --format=%s)"; fi
if git remote get-url origin >/dev/null 2>&1; then
  say "Uploading to GitHub"
  git push -q -u origin main
  ok "uploaded"
else note "saved on this laptop only: GitHub is not connected yet"; fi
