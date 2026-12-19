#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="$ROOT_DIR/sysinfo.sh"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

pass() { printf 'PASS: %s\n' "$1"; }
fail() { printf 'FAIL: %s\n' "$1" >&2; exit 1; }

bash -n "$SCRIPT" || fail "Bash syntax check"
pass "Bash syntax check"

help_output=$("$SCRIPT" --help) || fail "--help exits successfully"
[[ "$help_output" == *"Usage:"* ]] || fail "--help displays usage"
pass "--help"

version_output=$("$SCRIPT" --version) || fail "--version exits successfully"
[[ "$version_output" == *"1.0.0"* ]] || fail "--version displays version"
pass "--version"

if "$SCRIPT" --definitely-invalid >"$TMP_DIR/out" 2>"$TMP_DIR/err"; then
  fail "unknown option should fail"
fi
grep -q "unknown option" "$TMP_DIR/err" || fail "unknown option has a useful error"
pass "Unknown option handling"

output=$("$SCRIPT" --no-color) || fail "main report exits successfully"
for expected in "LINUX SYSTEM INFORMATION" "Hostname:" "Operating System:" "Kernel:" "Architecture:" "CPU:" "Memory:" "Root Disk:" "IP Address:" "Package Manager:"; do
  [[ "$output" == *"$expected"* ]] || fail "report contains $expected"
done
pass "Report contains expected system information"

printf '\nAll sysinfo tests passed.\n'
