#!/usr/bin/env bash
# Builds the same small program with every framework. Needs vein, blood, node, go, cargo and uv.
# Then: python3 bench/measure.py
set -euo pipefail
cd "$(dirname "$0")"
[ -d vein ] || vein new greeter --about "Greets people" --repo a/b && [ -d vein ] || mv greeter vein
(cd vein && blood build greeter.main --lto full -o greeter)
(cd node && npm install)
(cd oclif && npm install && npx oclif manifest && npm prune --omit=dev)
(cd python && uv venv --python 3.13 v && uv pip install --python v/bin/python click==8.5.1 typer==0.31.1)
(cd clap && cargo build --release)
(cd cobra && { [ -f go.mod ] || go mod init greeter; } && go get github.com/spf13/cobra@v1.10.2 && go build -o greeter)
