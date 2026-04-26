#!/usr/bin/env bash
# refresh_dataset.sh — trigger a refresh on a Power BI dataset and report the request id.
#
# This is the kind of script you wire into pipeline post-processing so a dataset refresh
# is part of the release path, not a manual click.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../../lib/common.sh"
load_env

if [[ "${MOCK_MODE:-0}" == "1" ]]; then
  cat "$REPO_ROOT/mocks/power_bi/refresh_dataset.json"
  exit 0
fi

require_var PBI_WORKSPACE_ID PBI_DATASET_ID

TOKEN=$("$REPO_ROOT/scripts/auth/get_token.sh" "https://analysis.windows.net/powerbi/api")

curl --fail --silent --show-error -i \
  -X POST "https://api.powerbi.com/v1.0/myorg/groups/${PBI_WORKSPACE_ID}/datasets/${PBI_DATASET_ID}/refreshes" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "Content-Type: application/json" \
  -d '{"notifyOption": "NoNotification"}'
