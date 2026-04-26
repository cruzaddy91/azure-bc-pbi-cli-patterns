#!/usr/bin/env bash
# list_datasets.sh — list datasets in a given Power BI workspace.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  cat "$REPO_ROOT/mocks/power_bi/list_datasets.json"
  exit 0
fi

require_var PBI_WORKSPACE_ID

TOKEN=$("$REPO_ROOT/scripts/auth/get_token.sh" "https://analysis.windows.net/powerbi/api")

curl --fail --silent --show-error \
  "https://api.powerbi.com/v1.0/myorg/groups/${PBI_WORKSPACE_ID}/datasets" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Accept: application/json"
