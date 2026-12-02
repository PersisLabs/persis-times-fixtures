#!/usr/bin/env bash
# Hasilkan ulang semua fixture dan manifest.json.
#   ./generate.sh            # tulis ke fixtures/
#   ./generate.sh <dir>      # tulis ke <dir> (dipakai CI untuk verifikasi)
set -euo pipefail
export TZ=UTC  # DateTime(y, m, d) Dart memakai zona lokal; kunci agar hasil sama di semua mesin
cd "$(dirname "$0")/generator"
out="${1:-../fixtures}"
case "$out" in /*) ;; ../*) ;; *) out="../$out" ;; esac
mkdir -p "$out"
dart pub get >/dev/null
for f in bin/gen_*.dart; do dart run "$f" "$out"; done
if [ $# -eq 0 ]; then dart run bin/manifest.dart ../fixtures ../manifest.json; fi
