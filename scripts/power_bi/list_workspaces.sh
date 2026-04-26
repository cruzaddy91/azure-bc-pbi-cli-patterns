#!/usr/bin/env bash
# list_workspaces.sh — list Power BI workspaces (groups) the service principal can see.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  cat "$REPO_ROOT/mocks/power_bi/list_workspaces.json"
  exit 0
fi

TOKEN=$("$REPO_ROOT/scripts/auth/get_token.sh" "https://analysis.windows.net/powerbi/api")

curl --fail --silent --show-error \
  "https://api.powerbi.com/v1.0/myorg/groups" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Accept: application/json"
