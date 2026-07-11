#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${SCRIPT_DIR}/../config/commit-template.toml"

die() {
  printf 'commit-msg: %s\n' "$*" >&2
  exit 1
}

usage() {
  cat <<'USAGE'
Usage: check-commit-msg.sh [MESSAGE_FILE]

Validate the first non-comment line of a Git commit message.
Reads standard input when MESSAGE_FILE is omitted.
USAGE
}

if [[ $# -gt 1 ]]; then
  usage >&2
  exit 2
fi

if [[ $# -eq 1 ]]; then
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
  esac
fi

read_values() {
  local section="$1"
  [[ -f "$CONFIG" ]] || return 0
  awk -v wanted="$section" '
    /^\[/ { in_section = ($0 == "[" wanted "]"); next }
    in_section && /^[[:space:]]*values[[:space:]]*=/ {
      sub(/^[^=]*=[[:space:]]*\[/, "")
      sub(/\][[:space:]]*$/, "")
      gsub(/[" ]/, "")
      print
      exit
    }
  ' "$CONFIG"
}

read_max_length() {
  [[ -f "$CONFIG" ]] || { printf '72\n'; return; }
  awk '
    /^\[/ { in_section = ($0 == "[message]"); next }
    in_section && /^[[:space:]]*max_subject_length[[:space:]]*=/ {
      sub(/^[^=]*=[[:space:]]*/, "")
      gsub(/[[:space:]]/, "")
      print
      exit
    }
  ' "$CONFIG"
}

TYPES_CSV="$(read_values types | tr -d '[:space:]')"
SCOPES_CSV="$(read_values scopes | tr -d '[:space:]')"
MAX_LENGTH="$(read_max_length)"
TYPES_CSV="${TYPES_CSV:-feat,fix,docs,test,refactor,chore}"
SCOPES_CSV="${SCOPES_CSV:-cli,install,template,tests,docs,config}"
MAX_LENGTH="${MAX_LENGTH:-72}"

IFS=',' read -r -a TYPES <<< "$TYPES_CSV"
IFS=',' read -r -a SCOPES <<< "$SCOPES_CSV"

join_alternation() {
  local IFS='|'
  printf '%s' "$*"
}

TYPES_RE="$(join_alternation "${TYPES[@]}")"
SCOPES_RE="$(join_alternation "${SCOPES[@]}")"
PATTERN="^(${TYPES_RE})\((${SCOPES_RE})\): (.+)$"

if [[ $# -eq 1 && "$1" != "-" ]]; then
  MSG_FILE="$1"
  [[ -f "$MSG_FILE" ]] || die "message file not found: $MSG_FILE"
  SUBJECT="$(awk '!/^[[:space:]]*#/ && NF { print; exit }' "$MSG_FILE")"
else
  SUBJECT="$(awk '!/^[[:space:]]*#/ && NF { print; exit }')"
fi

[[ -n "$SUBJECT" ]] || die "no commit subject found"

if [[ ! "$SUBJECT" =~ $PATTERN ]]; then
  printf 'commit-msg: subject does not match type(scope): summary\n' >&2
  printf 'allowed types: %s\n' "$TYPES_CSV" >&2
  printf 'allowed scopes: %s\n' "$SCOPES_CSV" >&2
  exit 1
fi

if (( ${#SUBJECT} > MAX_LENGTH )); then
  die "subject is ${#SUBJECT} characters; limit is ${MAX_LENGTH}"
fi

printf 'commit-msg: valid %s\n' "$SUBJECT"
