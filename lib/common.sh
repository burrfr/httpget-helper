# shellcheck shell=bash

config_value() {
  local file=$1
  local key=$2
  local line value
  [ -r "$file" ] || return 1
  line=$(grep -m1 -E "${key}[[:space:]]*:" "$file" 2>/dev/null || true)
  [ -n "$line" ] || return 1
  value=${line#*:}
  value=$(printf '%s' "$value" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*,[[:space:]]*$//' -e 's/[[:space:]]*$//' -e 's/^"//' -e 's/"$//')
  printf '%s\n' "$value"
}
