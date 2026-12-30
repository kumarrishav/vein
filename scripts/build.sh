#!/usr/bin/env bash
# Builds the release programs this machine can build, into dist/. On Linux it needs Docker.
# `--lto full` makes the program smaller and faster; it only costs time here. Adding `--opt z` makes
# it much smaller still, but heavy work slower.
set -euo pipefail
cd "$(dirname "$0")/.."
blood_version=$(sed -n 's/.*toolchain: "\(.*\)".*/\1/p' workspace.blood)
mkdir -p dist
PATH=$PATH:$HOME/.blood/bin
if [ "$(uname -s)" = Darwin ]; then
  blood build vein.tool.main --lto full -o dist/vein
  dist/vein --version
  scripts/pack.sh dist/vein vein-macos-arm64
  blood build vein.tool.main --lto full -o dist/vein --target x86_64-apple-darwin
  scripts/pack.sh dist/vein vein-macos-x64
  exit
fi
# An older Debian is used on purpose: a program built there also starts on newer systems.
container=vein-build-$$; trap 'docker rm -f $container >/dev/null 2>&1 || true' EXIT
docker run --name $container -e BLOOD_VERSION="$blood_version" -v "$PWD:/src:ro" debian:12 bash -euo pipefail -c '
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq curl ca-certificates git clang-16 lld-16 > /dev/null
  ln -s /usr/bin/clang-16 /usr/local/bin/clang
  # Packed relocations would need a newer glibc.
  real=$(readlink -f /usr/bin/ld.lld-16)
  printf "#!/bin/bash\nexec -a ld.lld %s \"\$@\" --pack-dyn-relocs=none -z nopack-relative-relocs\n" "$real" > /usr/local/bin/ld.lld
  chmod +x /usr/local/bin/ld.lld
  ln -sf /usr/local/bin/ld.lld /usr/bin/ld.lld
  rm -f /usr/lib/llvm-16/bin/ld.lld; ln -s /usr/local/bin/ld.lld /usr/lib/llvm-16/bin/ld.lld
  curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version "$BLOOD_VERSION"
  export PATH=$HOME/.blood/bin:$PATH
  mkdir /b; cd /src; tar --exclude=./.git --exclude=./dist --exclude=./.blood -cf - . | tar -xf - -C /b; cd /b
  blood pkg fetch
  blood test
  blood build vein.tool.main --lto full -o /vein
  /vein --version'
docker cp -q $container:/vein dist/vein
case "$(uname -m)" in x86_64) arch=x64;; *) arch=arm64;; esac
scripts/pack.sh dist/vein vein-linux-$arch
