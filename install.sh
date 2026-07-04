#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_SRC="${SCRIPT_DIR}/.gitmessage"
MODE="global"

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--local]

  --local   install into the current repository instead of the global config
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --local)
      MODE="local"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'install: unknown argument: %s\n' "$1" >&2
      exit 2
      ;;
  esac
done

if [[ ! -f "$TEMPLATE_SRC" ]]; then
  printf 'install: missing template: %s\n' "$TEMPLATE_SRC" >&2
  exit 1
fi

install_template() {
  local src="$1"
  local dest="$2"

  if [[ "$src" -ef "$dest" ]]; then
    printf 'Template already in place at %s\n' "$dest"
    return
  fi

  cp "$src" "$dest"
  printf 'Installed commit template at %s\n' "$dest"
}

if [[ "$MODE" == "local" ]]; then
  if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    printf 'install: --local requires a Git repository\n' >&2
    exit 1
  fi

  DEST=".gitmessage"
  install_template "$TEMPLATE_SRC" "$DEST"
  git config --local commit.template "$DEST"
  printf 'Set commit.template for the current repository\n'
else
  DEST="${HOME}/.gitmessage"
  install_template "$TEMPLATE_SRC" "$DEST"
  git config --global commit.template "$DEST"
  printf 'Set commit.template for global Git config\n'
fi
