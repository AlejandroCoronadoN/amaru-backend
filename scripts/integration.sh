#!/usr/bin/env bash
# integration.sh — seed data then verify read endpoints return it.
# Requires: curl, jq, and a running `docker compose up` stack.
# Exit codes: 0 = all OK, 1 = one or more checks failed.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_URL="${BASE_URL:-http://localhost:8000}"
PASS=0
FAIL=0

check() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "  [OK]  $label"
    PASS=$((PASS + 1))
  else
    echo "  [FAIL] $label"
    FAIL=$((FAIL + 1))
  fi
}

# ---- Seed ----
echo "=== Amaru backend integration test ==="
echo "Target: $BASE_URL"
echo ""
echo "-- Seeding --"

SEED_OUTPUT=$("$SCRIPT_DIR/seed.sh" 2>&1)
SEED_EXIT=$?

if [ "$SEED_EXIT" -ne 0 ]; then
  echo "  [FAIL] seed.sh exited $SEED_EXIT"
  echo "$SEED_OUTPUT" | sed 's/^/         /'
  FAIL=$((FAIL + 1))
  echo ""
  echo "=== Results: $PASS passed, $FAIL failed ==="
  exit 1
fi

# Source the export lines from seed.sh output
eval "$(echo "$SEED_OUTPUT" | grep '^export ')"

echo "  [OK]  Seeded: user=$SEED_EMAIL applet=$SEED_APPLET_ID"
PASS=$((PASS + 1))

# ---- Read checks ----
echo ""
echo "-- Read endpoints --"

# Workspaces
check "GET /workspaces returns ≥1 workspace" \
  bash -c "curl -sf '$BASE_URL/workspaces' -H 'Authorization: Bearer $SEED_TOKEN' | jq -e '.count >= 1'"

# Applet list
check "GET /workspaces/{owner}/applets returns ≥1 applet" \
  bash -c "curl -sf '$BASE_URL/workspaces/$SEED_OWNER_ID/applets' -H 'Authorization: Bearer $SEED_TOKEN' | jq -e '.count >= 1'"

# Applet detail — check activities array is non-empty
check "GET /applets/{id} returns applet with activities" \
  bash -c "curl -sf '$BASE_URL/applets/$SEED_APPLET_ID' -H 'Authorization: Bearer $SEED_TOKEN' | jq -e '.result.activities | length > 0'"

# Applet detail — check activityFlows array exists
check "GET /applets/{id} includes activityFlows" \
  bash -c "curl -sf '$BASE_URL/applets/$SEED_APPLET_ID' -H 'Authorization: Bearer $SEED_TOKEN' | jq -e '.result.activityFlows'"

# Activities endpoint
check "GET /activities/applet/{id} returns ≥1 activity" \
  bash -c "curl -sf '$BASE_URL/activities/applet/$SEED_APPLET_ID' -H 'Authorization: Bearer $SEED_TOKEN' | jq -e '.result.activitiesDetails | length > 0'"

# ---- Summary ----
echo ""
echo "=== Results: $PASS passed, $FAIL failed ==="

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
