#!/usr/bin/env bash
# common.sh — shared helpers for every script in this repo.
#
# Source this from a script with:
#   source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
#
# Provides:
#   load_env                  Loads .env (or fails loudly with a hint)
#   require_var <name>...     Fails if any named env var is empty
#   mock_or_live <mock-path> <curl-args...>
#                             Routes to a fixture file in MOCK_MODE=1, otherwise curl

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

load_env() {
  if [[ -f "$REPO_ROOT/.env" ]]; then
    set -a
    # shellcheck disable=SC1091
    . "$REPO_ROOT/.env"
    set +a
  fi
  : "${MOCK_MODE:=0}"
}

require_var() {
  local missing=()
  for var in "$@"; do
    if [[ -z "${!var:-}" ]]; then
      missing+=("$var")
    fi
  done
  if (( ${#missing[@]} > 0 )); then
    echo "Error: missing required env vars: ${missing[*]}" >&2
    echo "Hint: copy .env.example to .env and fill them in, or run with MOCK_MODE=1." >&2
    exit 2
  fi
}

mock_or_live() {
  local mock_path="$1"; shift
  if [[ "${MOCK_MODE:-0}" == "1" ]]; then
    local fixture="$REPO_ROOT/mocks/$mock_path"
    if [[ ! -f "$fixture" ]]; then
      echo "Error: missing mock fixture: $fixture" >&2
      exit 3
    fi
    cat "$fixture"
  else
    curl --fail --silent --show-error "$@"
  fi
}
