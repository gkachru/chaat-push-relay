#!/bin/bash
# Refresh licenses/dependencies.txt, or check it without changing files.
set -euo pipefail
cd "$(dirname "$0")/.."
mode="${1:-}"
if [ "$#" -gt 1 ] || { [ -n "$mode" ] && [ "$mode" != --check ]; }; then
    echo 'Usage: packaging/generate-notices.sh [--check]' >&2
    exit 1
fi
if [ "$(cargo about --version)" != 'cargo-about 0.9.2' ]; then
    echo 'Install the pinned generator: cargo install cargo-about --locked --version 0.9.2' >&2
    exit 1
fi
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cargo about generate --locked --fail packaging/licenses.hbs -o "$work/dependencies.txt"
# Every crate must keep its upstream license text, not an SPDX template.
if grep -q 'SPDX template attribution:' "$work/dependencies.txt"; then
    grep 'SPDX template attribution:' "$work/dependencies.txt" >&2
    echo 'Missing upstream license notices; add a clarification to about.toml' >&2
    exit 1
fi
if [ "$mode" = --check ]; then
    diff -u licenses/dependencies.txt "$work/dependencies.txt"
else
    mkdir -p licenses
    cp "$work/dependencies.txt" licenses/dependencies.txt
fi
