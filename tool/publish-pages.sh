#!/usr/bin/env bash
# Publie le dossier pages/ sur la branche gh-pages (servie par GitHub Pages),
# avec l'APK arm64 du dernier `tool/fl apk-release` sous le nom fixe
# FriendsLocalizer.apk (lien « Installer l'app » de la page d'invitation).
# Ne touche ni à la branche courante ni à l'arbre de travail.
#
# L'APK doit TOUJOURS être signé avec la même clé (volume podman
# fl-android-home, copie de secours hors dépôt) : sinon Android refuse la mise
# à jour chez ceux qui ont déjà l'app.
set -euo pipefail
cd "$(dirname "$0")/.."
apk=build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
[ -f "$apk" ] || { echo "APK absent : lancer tool/fl apk-release d'abord" >&2; exit 1; }
version="$(sed -n 's/^version: *\([0-9.]*\).*/\1/p' pubspec.yaml)"
build="$(sed -n 's/^version: *[0-9.]*+\([0-9]*\).*/\1/p' pubspec.yaml)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -r pages/. "$tmp/"
cp "$apk" "$tmp/FriendsLocalizer.apk"
sed -i "s/__APP_VERSION__/$version/; s/__APP_BUILD__/$build/" "$tmp/join/index.html"
# Lu par l'app (lib/app/update.dart) pour proposer la mise à jour.
# « ?v=<build> » : l'adresse change à chaque version, donc ni le navigateur ni
# le serveur de GitHub ne peuvent resservir l'ancien APK gardé en cache
# (constaté : 0.2.2 téléchargée trois minutes après la publication de la 0.2.3).
printf '{"build": %s, "name": "%s", "url": "https://cwarped.github.io/FriendsLocalizer/FriendsLocalizer.apk?v=%s"}\n' \
  "$build" "$version" "$build" > "$tmp/version.json"
git -C "$tmp" init -q -b gh-pages
git -C "$tmp" add -A
git -C "$tmp" -c user.name="$(git config user.name)" -c user.email="$(git config user.email)" \
  commit -q -m "pages: $(git rev-parse --short HEAD), app $version"
git -C "$tmp" push -q -f "$(git remote get-url origin)" gh-pages
echo "publié : https://cwarped.github.io/FriendsLocalizer/join/ (app $version, build $build)"
sha256sum "$apk"
