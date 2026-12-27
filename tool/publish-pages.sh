#!/usr/bin/env bash
# Publie le dossier pages/ sur la branche gh-pages (servie par GitHub Pages).
# Ne touche ni à la branche courante ni à l'arbre de travail.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -r pages/. "$tmp/"
git -C "$tmp" init -q -b gh-pages
git -C "$tmp" add -A
git -C "$tmp" -c user.name="$(git config user.name)" -c user.email="$(git config user.email)" \
  commit -q -m "pages: $(git rev-parse --short HEAD)"
git -C "$tmp" push -q -f "$(git remote get-url origin)" gh-pages
echo "publié : https://cwarped.github.io/FriendsLocalizer/join/"
