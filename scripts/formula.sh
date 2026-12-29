#!/usr/bin/env bash
# Writes a Homebrew formula for the downloads in dist/. Usage: scripts/formula.sh VERSION
# To offer `brew install OWNER/tap/vein`, copy it to Formula/vein.rb in a repository OWNER/homebrew-tap.
set -euo pipefail
cd "$(dirname "$0")/../dist"
url=https://github.com/kumarrishav/vein/releases/download/v$1
sum() { cut -d' ' -f1 "vein-$1.tar.gz.sha256"; }
one() { printf '    on_%s do\n      url "%s/vein-%s.tar.gz"\n      sha256 "%s"\n    end\n' "$1" "$url" "$2" "$(sum "$2")"; }
class=$(echo vein | awk -F- '{for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2)}')
{
  echo "class $class < Formula"
  echo "  desc \"Build and ship command-line programs in Blood\""
  echo "  homepage \"https://github.com/kumarrishav/vein\""
  echo "  version \"$1\""
  echo "  on_macos do"; one arm macos-arm64; one intel macos-x64; echo "  end"
  echo "  on_linux do"; one arm linux-arm64; one intel linux-x64; echo "  end"
  echo "  def install"
  echo "    bin.install \"vein\""
  echo "    generate_completions_from_executable(bin/\"vein\", \"--completions\")"
  echo "  end"
  echo "  test do"
  echo "    assert_match version.to_s, shell_output(\"#{bin}/vein --version\")"
  echo "  end"
  echo "end"
} > vein.rb
