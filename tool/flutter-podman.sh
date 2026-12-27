#!/usr/bin/env bash
# Lance flutter/dart dans le conteneur officieux cirruslabs (SDK Flutter +
# SDK Android), sans rien installer sur l'hôte. Exemples :
#   tool/flutter-podman.sh flutter test
#   tool/flutter-podman.sh flutter build apk --debug
# Les caches (pub, gradle) vivent dans des volumes podman nommés.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
exec podman run --rm --security-opt label=disable --network host \
  -v "$ROOT":/app -w /app \
  -v fl-pub-cache:/root/.pub-cache \
  -v fl-gradle:/root/.gradle \
  -v fl-android-sdk:/opt/android-sdk-linux \
  -v fl-android-home:/root/.android \
  ghcr.io/cirruslabs/flutter:stable "$@"
