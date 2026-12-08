#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
sqlite_version=3.9.2
sqlite_checksum=e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9

if [[ ! -f web/sqlite3.wasm ]] || ! printf '%s  web/sqlite3.wasm\n' "$sqlite_checksum" | sha256sum --check --status; then
  wasm_download=$(mktemp)
  trap 'rm -f "$wasm_download"' EXIT
  curl --fail --silent --show-error --location \
    "https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-$sqlite_version/sqlite3.wasm" \
    --output "$wasm_download"
  printf '%s  %s\n' "$sqlite_checksum" "$wasm_download" | sha256sum --check --status
  mv "$wasm_download" web/sqlite3.wasm
fi

flutter pub get
dart compile js -O2 --no-source-maps -o web/learner_query_worker.js tool/learner_query_worker.dart
rm -f web/learner_query_worker.js.deps
flutter build web --no-pub --release --no-web-resources-cdn --no-wasm-dry-run

# Check that the browser receives the exact PNGs bundled by the native app.
for directory in assets/art/backgrounds assets/art/cast assets/art/npcs assets/art/staged assets/art/story; do
  for image in "$directory"/*.png; do
    cmp "$image" "build/web/assets/$image"
  done
done
