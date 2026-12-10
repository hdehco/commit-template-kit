#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

repo="$TMP_DIR/repo"
mkdir -p "$repo"
git -C "$repo" init -q

(
  cd "$repo"
  "$ROOT_DIR/install.sh" --local >/dev/null
)

[[ -f "$repo/.gitmessage" ]] || { printf 'local template missing\n' >&2; exit 1; }
template_path="$(git -C "$repo" config --local --get commit.template)"
[[ "$template_path" == ".gitmessage" ]] || { printf 'local config mismatch\n' >&2; exit 1; }
printf 'local install test passed\n'
