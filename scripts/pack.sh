#!/usr/bin/env bash
# Packs a built program for a release. Usage: scripts/pack.sh PROGRAM NAME
set -euo pipefail
cd "$(dirname "$0")/.."
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
cp "$1" "$t/vein"; chmod 755 "$t/vein"
extra=; if [ -f LICENSE ]; then cp LICENSE "$t/"; extra=LICENSE; fi
COPYFILE_DISABLE=1 tar -czf "dist/$2.tar.gz" -C "$t" vein $extra
rm "$1"
cd dist
if command -v sha256sum >/dev/null; then sha256sum "$2.tar.gz"; else shasum -a 256 "$2.tar.gz"; fi > "$2.tar.gz.sha256"
