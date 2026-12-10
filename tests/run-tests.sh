#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

fail() {
  printf 'not ok - %s\n' "$1" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$1"
}

[[ -f "$ROOT_DIR/.gitmessage" ]] || fail "template exists"
pass "template exists"

mkdir -p "$TMP_DIR/home"
HOME="$TMP_DIR/home" "$ROOT_DIR/install.sh" >/dev/null
HOME="$TMP_DIR/home" "$ROOT_DIR/install.sh" >/dev/null
[[ -f "$TMP_DIR/home/.gitmessage" ]] || fail "global template installed"
pass "global template installed twice"

if ! cmp -s "$ROOT_DIR/.gitmessage" "$TMP_DIR/home/.gitmessage"; then
  fail "installed template matches source"
fi
pass "installed template matches source"

template_path="$(HOME="$TMP_DIR/home" git config --global --get commit.template || true)"
[[ "$template_path" == "$TMP_DIR/home/.gitmessage" ]] || fail "global commit.template set"
pass "global commit.template set"

valid="$TMP_DIR/valid.txt"
printf 'feat(cli): add scope hints\n' > "$valid"
"$ROOT_DIR/bin/check-commit-msg.sh" "$valid" >/dev/null
pass "accepts a valid subject"

commented="$TMP_DIR/commented.txt"
printf '# comment\n\nfix(template): handle empty input\n' > "$commented"
"$ROOT_DIR/bin/check-commit-msg.sh" "$commented" >/dev/null
pass "skips comment and blank lines"

bad_scope="$TMP_DIR/bad-scope.txt"
printf 'feat(unknown): use a known scope\n' > "$bad_scope"
if "$ROOT_DIR/bin/check-commit-msg.sh" "$bad_scope" >/dev/null 2>&1; then
  fail "rejects unknown scope"
fi
pass "rejects unknown scope"

bad_type="$TMP_DIR/bad-type.txt"
printf 'update(cli): use a known type\n' > "$bad_type"
if "$ROOT_DIR/bin/check-commit-msg.sh" "$bad_type" >/dev/null 2>&1; then
  fail "rejects unknown type"
fi
pass "rejects unknown type"

long_subject="$TMP_DIR/long.txt"
printf 'feat(cli): %s\n' "$(printf 'a%.0s' {1..80})" > "$long_subject"
if "$ROOT_DIR/bin/check-commit-msg.sh" "$long_subject" >/dev/null 2>&1; then
  fail "rejects long subject"
fi
pass "rejects long subject"

stdin_subject="$(printf 'docs(docs): explain scope hints\n' | "$ROOT_DIR/bin/check-commit-msg.sh")"
case "$stdin_subject" in
  *"valid docs(docs): explain scope hints"*) pass "reads standard input" ;;
  *) fail "reads standard input" ;;
esac

"$ROOT_DIR/tests/test-local-install.sh" >/dev/null
pass "local install mode"

printf 'all tests passed\n'
