#!/usr/bin/env bash
# smoke.sh — quick end-to-end health check for the Amaru backend stack.
# Requires: curl, jq, and a running `docker compose up` stack.
# Exit codes: 0 = all OK, 1 = one or more checks failed.

set -uo pipefail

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

echo "=== Amaru backend smoke test ==="
echo "Target: $BASE_URL"
echo ""

# --- 1. Liveness & readiness ---
echo "-- Endpoints --"
check "/liveness returns 200" \
  curl -sf "$BASE_URL/liveness"

check "/readiness returns 200" \
  curl -sf "$BASE_URL/readiness"

check "/docs returns 200" \
  curl -sf "$BASE_URL/docs"

# --- 2. Register a throw-away user ---
echo ""
echo "-- Auth round-trip --"
TS=$(date +%s)
EMAIL="smoke-${TS}@example.com"
PASSWORD="SmokeTestPass${TS}"

SIGNUP=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/users" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"${EMAIL}\",\"password\":\"${PASSWORD}\",\"firstName\":\"Smoke\",\"lastName\":\"Test\"}")

SIGNUP_CODE=$(echo "$SIGNUP" | tail -1)
SIGNUP_BODY=$(echo "$SIGNUP" | sed '$d')

if [ "$SIGNUP_CODE" = "201" ]; then
  echo "  [OK]  POST /users → 201 (user: $EMAIL)"
  ((PASS++))
else
  echo "  [FAIL] POST /users → $SIGNUP_CODE"
  echo "         Body: $SIGNUP_BODY"
  ((FAIL++))
fi

# --- 3. Login ---
LOGIN=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"${EMAIL}\",\"password\":\"${PASSWORD}\"}")

LOGIN_CODE=$(echo "$LOGIN" | tail -1)
LOGIN_BODY=$(echo "$LOGIN" | sed '$d')

if [ "$LOGIN_CODE" = "200" ]; then
  echo "  [OK]  POST /auth/login → 200"
  ((PASS++))
else
  echo "  [FAIL] POST /auth/login → $LOGIN_CODE"
  echo "         Body: $LOGIN_BODY"
  ((FAIL++))
fi

# Extract access token
ACCESS_TOKEN=$(echo "$LOGIN_BODY" | python3 -c "import sys,json; print(json.load(sys.stdin)['result']['token']['accessToken'])" 2>/dev/null || echo "")

if [ -z "$ACCESS_TOKEN" ]; then
  echo "  [FAIL] Could not extract access token from login response"
  ((FAIL++))
else
  echo "  [OK]  Access token extracted"
  ((PASS++))
fi

# --- 4. Protected endpoint ---
if [ -n "$ACCESS_TOKEN" ]; then
  ME=$(curl -s -w "\n%{http_code}" -X GET "$BASE_URL/users/me" \
    -H "Authorization: Bearer $ACCESS_TOKEN")
  ME_CODE=$(echo "$ME" | tail -1)

  if [ "$ME_CODE" = "200" ]; then
    echo "  [OK]  GET /users/me → 200 (authenticated)"
    PASS=$((PASS + 1))
  else
    echo "  [FAIL] GET /users/me → $ME_CODE"
    FAIL=$((FAIL + 1))
  fi
else
  echo "  [SKIP] GET /users/me (no token)"
fi

# --- 5. Unauthenticated access should be rejected ---
echo ""
echo "-- Negative checks --"
UNAUTH=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_URL/users/me")
if [ "$UNAUTH" = "403" ] || [ "$UNAUTH" = "401" ]; then
  echo "  [OK]  GET /users/me without token → $UNAUTH"
  ((PASS++))
else
  echo "  [FAIL] GET /users/me without token → $UNAUTH (expected 401 or 403)"
  ((FAIL++))
fi

# --- Summary ---
echo ""
echo "=== Results: $PASS passed, $FAIL failed ==="

if [ "$FAIL" -gt 0 ]; then
  exit 1
fi
