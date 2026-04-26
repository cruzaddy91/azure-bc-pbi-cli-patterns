#!/usr/bin/env bash
# test_smoke.sh — verify every example script runs in MOCK_MODE and produces non-empty output.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export MOCK_MODE=1

PASS=0
FAIL=0

run_test() {
  local label="$1"; shift
  printf "%-55s" "$label"
  local out
  if out=$("$@" 2>&1) && [[ -n "$out" ]]; then
    echo "OK"
    PASS=$((PASS + 1))
  else
    echo "FAIL"
    echo "  output: $out"
    FAIL=$((FAIL + 1))
  fi
}

run_test "get_token (BC scope)"          "$REPO_ROOT/scripts/auth/get_token.sh" https://api.businesscentral.dynamics.com
run_test "azure/list_resources"          "$REPO_ROOT/scripts/azure/list_resources.sh"
run_test "azure/list_synapse_pools"      "$REPO_ROOT/scripts/azure/list_synapse_pools.sh"
run_test "business_central/list_companies" "$REPO_ROOT/scripts/business_central/list_companies.sh"
run_test "business_central/get_items"    "$REPO_ROOT/scripts/business_central/get_items.sh"
run_test "power_bi/list_workspaces"      "$REPO_ROOT/scripts/power_bi/list_workspaces.sh"
run_test "power_bi/list_datasets"        "$REPO_ROOT/scripts/power_bi/list_datasets.sh"
run_test "power_bi/refresh_dataset"      "$REPO_ROOT/scripts/power_bi/refresh_dataset.sh"

echo ""
echo "$PASS passed, $FAIL failed"
exit $FAIL
