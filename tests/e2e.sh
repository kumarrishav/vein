#!/usr/bin/env bash
# Creates a program with ./vein and takes it all the way to an installed release, in a temporary
# folder, with a local repository in place of GitHub. Usage: blood build vein.tool.main -o ./vein && tests/e2e.sh
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd); vein=$root/vein
t=$(mktemp -d); t=$(cd "$t" && pwd -P); trap 'rm -rf "$t"' EXIT
ok() { echo "ok   $1"; }
die() { echo "FAIL $1" >&2; exit 1; }
has() { case "$2" in *"$3"*) ok "$1";; *) die "$1: no '$3' in: $2";; esac; }
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com XDG_CONFIG_HOME=$t/config

# The library as others get it: from a Git repository.
mkdir "$t/vein.git"; cp -R "$root/lib" "$t/vein.git/"; cp "$root/.gitignore" "$t/vein.git/"
git -C "$t/vein.git" init -q -b main; git -C "$t/vein.git" add -A; git -C "$t/vein.git" commit -qm lib

cd "$t"
"$vein" new my-tool --about "Greets people" --repo someone/my-tool --vein-git "file://$t/vein.git" 2>&1 | tail -8
[ -x my-tool/install.sh ] || die "install.sh runs"
has "refuses to overwrite" "$("$vein" new my-tool 2>&1 || true)" "exists already"
has "refuses a bad name" "$("$vein" new ../x 2>&1 || true)" "a name starts with a lower-case letter"
cd my-tool
for f in $(find . -name '*.sh' -not -path './.git/*'); do bash -n "$f"; done; ok "the scripts parse"
if command -v ruby >/dev/null; then ruby -ryaml -e 'ARGV.each { |f| YAML.load_file(f) }' .github/workflows/*.yml; ok "the workflows parse"; fi
if grep -rn '@[A-Z]*@' . --include='*' --exclude-dir=.git --exclude-dir=.blood; then die "a placeholder is left"; fi

echo MIT > LICENSE; git add -A; git commit -qm start; git init -q --bare "$t/origin.git"; git remote add origin "$t/origin.git"; git push -q origin main
out=$("$vein" check 2>&1) || die "check: $out"; has "a new program is ready to release" "$out" "Ready to release"
"$vein" install --dir "$t/bin" 2>&1 | tail -2
tool=$t/bin/my-tool
[ "$("$tool" greet Ann -l)" = "HELLO, ANN!" ] && ok "it runs"
[ "$("$tool" --version)" = "my-tool 0.1.0" ] && ok "it knows its version"
has "json" "$("$tool" --json list)" '{"greeting":"Hello","language":"English"}'
has "asking without a terminal" "$("$tool" greet 2>&1 </dev/null || true)" "cannot ask"
mkdir -p "$t/config/my-tool"; printf '[greet]\nloud = true\n' > "$t/config/my-tool/config.toml"
[ "$("$tool" greet Bo)" = "HELLO, BO!" ] && ok "defaults from the configuration file"
"$tool" list | head -1 >/dev/null; ok "a closed pipe is no error"
for s in bash zsh fish; do "$tool" --completions $s > "$t/c.$s"; done; bash -n "$t/c.bash"; if command -v zsh >/dev/null; then zsh -n "$t/c.zsh"; fi; ok "completions"

"$vein" docs 2>&1 | tail -1; has "Markdown" "$(cat docs/my-tool.md)" "## my-tool greet"
if command -v man >/dev/null; then has "man page" "$(man ./docs/my-tool.1 2>/dev/null | col -b)" "Greets people"; fi
has "releases only what is committed" "$("$vein" -y release minor 2>&1 || true)" "not committed"
git add -A; git commit -qm docs

# A broken program is not released, and its version stays.
sed -i.bak 's/HELLO, ANN/HELLO, BOB/' main_tests.blood; rm main_tests.blood.bak; git commit -qam broken
out=$("$vein" -y release minor 2>&1 || true); has "failing tests stop a release" "$out" "not released"
[ -z "$(git status --porcelain)" ] && [ -z "$(git tag)" ] && ok "and nothing was changed"
git revert --no-edit HEAD >/dev/null
has "a release needs a yes" "$("$vein" release minor 2>&1 </dev/null || true)" "cannot ask"
"$vein" -y release minor 2>&1 | tail -3
[ "$(git -C "$t/origin.git" tag)" = v0.2.0 ] && [ "$(git -C "$t/origin.git" show main:package.blood | grep -c 0.2.0)" = 1 ] && ok "the tag and version are on origin"

# What GitHub does next.
if [ "$(uname -s)" = Darwin ]; then
  scripts/build.sh > "$t/log" 2>&1 || { cat "$t/log"; die "scripts/build.sh"; }; ls dist | tr '\n' ' '; echo
  DOWNLOAD_URL=file://$PWD/dist INSTALL_DIR=$t/inst ./install.sh | head -1
  [ "$("$t/inst/my-tool" --version)" = "my-tool 0.2.0" ] && ok "the install script works"
  echo x >> dist/my-tool-macos-arm64.tar.gz
  has "a damaged download is refused" "$(DOWNLOAD_URL=file://$PWD/dist INSTALL_DIR=$t/inst ./install.sh 2>&1 || true)" "damaged"
  for n in linux-x64 linux-arm64; do cp dist/my-tool-macos-x64.tar.gz.sha256 dist/my-tool-$n.tar.gz.sha256; done
  scripts/formula.sh 0.2.0; if command -v ruby >/dev/null; then ruby -c dist/my-tool.rb >/dev/null; fi; has "Homebrew formula" "$(cat dist/my-tool.rb)" "class MyTool < Formula"
fi
# With KEEP=DIR the program is left there, for example to try its Linux build.
if [ -n "${KEEP:-}" ]; then mkdir -p "$KEEP"; cp -R "$t/my-tool" "$t/vein.git" "$KEEP/"; fi
echo "all done"
