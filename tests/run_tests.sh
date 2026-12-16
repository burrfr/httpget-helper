#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
BIN="$ROOT_DIR/bin/httpget"
CONFIG="$ROOT_DIR/config/httpget.yml"
. "$ROOT_DIR/lib/common.sh"

failures=0

check() {
  local label=$1
  local expected=$2
  local actual=$3
  if [ "$expected" = "$actual" ]; then
    printf 'ok %s\n' "$label"
  else
    printf 'not ok %s: expected %s got %s\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  fi
}

assert_contains() {
  local label=$1
  local needle=$2
  local haystack=$3
  case "$haystack" in
    *"$needle"*)
      printf 'ok %s\n' "$label"
      ;;
    *)
      printf 'not ok %s: missing %s\n' "$label" "$needle" >&2
      failures=$((failures + 1))
      ;;
  esac
}

check "config timeout" "15" "$(config_value "$CONFIG" timeout)"
check "config user agent" "httpget/0.1" "$(config_value "$CONFIG" user_agent)"
check "config follow" "true" "$(config_value "$CONFIG" follow_redirects)"

dry=$("$BIN" --dry-run --method POST --data 'name=audit' --timeout 3 http://127.0.0.1:8080/health)
assert_contains "dry run method" "--request POST" "$dry"
assert_contains "dry run data" "--data name=audit" "$dry"
assert_contains "dry run timeout" "--max-time 3" "$dry"
assert_contains "dry run url" "http://127.0.0.1:8080/health" "$dry"

missing_dry=$("$BIN" --dry-run --config "$ROOT_DIR/config/missing.yml" http://127.0.0.1:8080/health)
assert_contains "missing config timeout" "--max-time 15" "$missing_dry"
assert_contains "missing config agent" "--user-agent httpget/0.1" "$missing_dry"

set +e
"$BIN" >/dev/null 2>&1
missing_rc=$?
"$BIN" --bogus >/dev/null 2>&1
option_rc=$?
set -e
check "missing url exits 2" "2" "$missing_rc"
check "unknown option exits 2" "2" "$option_rc"

if [ "$failures" -ne 0 ]; then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi
printf 'all tests passed\n'
