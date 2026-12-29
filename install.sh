#!/bin/sh
# Installs vein from its GitHub releases.
#   VERSION=0.1.0     a certain version instead of the latest
#   INSTALL_DIR=DIR   where to put it (default: ~/.local/bin)
set -eu
repo=kumarrishav/vein
die() { echo "vein install: $*" >&2; exit 1; }

# Everything is in a function, so that a download that breaks off runs nothing.
main() {
  case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) name=vein-macos-arm64;;
    Darwin-x86_64) name=vein-macos-x64;;
    Linux-x86_64) name=vein-linux-x64;;
    Linux-aarch64|Linux-arm64) name=vein-linux-arm64;;
    *) die "there is no download for $(uname -s) on $(uname -m)";;
  esac
  base=https://github.com/$repo/releases
  if [ -n "${VERSION:-}" ]; then base=$base/download/v${VERSION#v}; else base=$base/latest/download; fi
  base=${DOWNLOAD_URL:-$base}
  dir=${INSTALL_DIR:-$HOME/.local/bin}
  t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
  for f in "$name.tar.gz" "$name.tar.gz.sha256"; do
    curl -fsSL --retry 3 -o "$t/$f" "$base/$f" || die "can't download $base/$f"
  done
  (
    cd "$t"
    if command -v sha256sum >/dev/null; then sha256sum -c "$name.tar.gz.sha256"; else shasum -a 256 -c "$name.tar.gz.sha256"; fi >/dev/null 2>&1
  ) || die "the download is damaged; try again"
  tar -xzf "$t/$name.tar.gz" -C "$t" vein
  v=$("$t/vein" --version 2>&1) || die "it doesn't run on this system: $v"
  mkdir -p "$dir"
  # Moved into place in one step, also while an older one is running.
  cp "$t/vein" "$dir/.vein.$$" && mv -f "$dir/.vein.$$" "$dir/vein" || die "can't write to $dir; set INSTALL_DIR"
  echo "installed $v in $dir"
  case ":$PATH:" in *":$dir:"*) ;; *) echo "add it to your PATH: export PATH=\"$dir:\$PATH\"";; esac
}
main
