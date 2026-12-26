#!/usr/bin/env bash
# Sets up git and connects this laptop to your GitHub account.
# Run it by hand from the desktop, after the restart: it asks questions, and signs in through a browser.
# sudo: needed to install git and github-cli.
source "$(dirname "$0")/lib.sh"

title "Sets up git and signs in to GitHub."

install git github-cli

say "Your name and email for git"
if [ -z "$(git config --global user.name || true)" ]; then
  read -rp "Name to show on your saves: " name
  [ -n "$name" ] || die "no name given"
  git config --global user.name "$name"
fi
if [ -z "$(git config --global user.email || true)" ]; then
  echo "Use GitHub's private address, so your real one stays out of the history."
  read -rp "Noreply email (GitHub > Settings > Emails): " email
  [[ $email == *@users.noreply.github.com ]] || die "that is not a noreply address: it ends in @users.noreply.github.com"
  git config --global user.email "$email"
fi
ok "name: $(git config --global user.name)"
ok "email: $(git config --global user.email)"
git config --global init.defaultBranch main

say "Signing in to GitHub"
note "checking whether you are signed in already"
if gh auth status >/dev/null 2>&1; then skip "already signed in"
else
  note "it shows a code: type it in on the page that opens"
  gh auth login --hostname github.com --git-protocol https --web
fi
gh auth setup-git   # lets git upload with that sign-in
ok "git can upload to GitHub"
say "Done"
