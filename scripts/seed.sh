#!/usr/bin/env bash
# seed.sh — create a user and generate a test applet on the running backend.
# Requires: curl, jq, and a running `docker compose up` stack.
# Exit codes: 0 = seed OK, 1 = failure.
#
# Outputs export lines for downstream scripts:
#   SEED_EMAIL, SEED_TOKEN, SEED_OWNER_ID, SEED_APPLET_ID

set -uo pipefail

BASE_URL="${BASE_URL:-http://localhost:8000}"

# ---- Quick liveness check (fail fast if backend is down) ----
if ! curl -sf --connect-timeout 5 "$BASE_URL/liveness" >/dev/null 2>&1; then
  echo "ERROR: Backend not reachable at $BASE_URL" >&2
  exit 1
fi

# ---- Test encryption keys from src/apps/applets/tests/constants.py ----
# These are PUBLIC test fixtures — never use in production.
PUBLIC_KEY='[208,161,252,146,176,227,35,177,95,98,145,145,142,72,14,112,135,24,63,213,26,215,103,164,120,215,176,146,208,145,252,240,64,73,73,188,35,122,175,6,184,195,223,159,245,193,91,23,109,230,96,120,101,28,199,77,10,33,240,198,71,245,192,195,11,87,34,47,82,88,82,201,211,143,8,65,76,246,105,65,230,231,152,107,242,152,112,91,148,30,217,101,129,23,138,21,125,18,174,155,135,189,238,155,45,84,22,229,101,197,167,126,74,203,33,186,154,120,47,15,166,169,93,178,207,101,54,128]'
PRIME='[246,25,62,57,3,211,201,60,45,201,150,1,190,238,76,102,74,251,46,148,77,29,170,58,244,105,8,98,210,151,133,169,246,23,82,120,229,35,147,74,213,4,72,145,136,233,32,137,37,224,243,5,139,4,160,166,149,244,212,219,224,247,214,181,167,166,108,86,34,111,18,209,99,87,0,176,210,79,16,216,191,44,55,132,214,25,245,124,98,228,240,133,112,89,169,47,151,247,250,57,221,161,14,109,147,162,179,95,51,145,147,18,195,48,190,74,88,26,132,25,66,236,103,148,101,136,234,195]'
BASE='[2]'

# ---- 1. Register a timestamped user ----
TS=$(date +%s)
EMAIL="seed-${TS}@example.com"
PASSWORD="SeedTestPass${TS}"

SIGNUP=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/users" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"${EMAIL}\",\"password\":\"${PASSWORD}\",\"firstName\":\"Seed\",\"lastName\":\"User\"}")

SIGNUP_CODE=$(echo "$SIGNUP" | tail -1)
if [ "$SIGNUP_CODE" != "201" ]; then
  echo "ERROR: POST /users returned $SIGNUP_CODE" >&2
  echo "$SIGNUP" | sed '$d' >&2
  exit 1
fi

# ---- 2. Login ----
LOGIN=$(curl -s -X POST "$BASE_URL/auth/login" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"${EMAIL}\",\"password\":\"${PASSWORD}\"}")

ACCESS_TOKEN=$(echo "$LOGIN" | jq -r '.result.token.accessToken // empty')
OWNER_ID=$(echo "$LOGIN" | jq -r '.result.user.id // empty')

if [ -z "$ACCESS_TOKEN" ] || [ -z "$OWNER_ID" ]; then
  echo "ERROR: Login failed — could not extract token or owner ID" >&2
  echo "$LOGIN" >&2
  exit 1
fi

# ---- 3. Generate applet ----
GENERATE=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/data/generate_applet" \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"encryption\":{\"public_key\":\"${PUBLIC_KEY}\",\"prime\":\"${PRIME}\",\"base\":\"${BASE}\",\"account_id\":\"${OWNER_ID}\"}}")

GENERATE_CODE=$(echo "$GENERATE" | tail -1)
if [ "$GENERATE_CODE" != "201" ]; then
  echo "ERROR: POST /data/generate_applet returned $GENERATE_CODE" >&2
  echo "$GENERATE" | sed '$d' >&2
  exit 1
fi

# ---- 4. Discover applet ID (endpoint returns null body) ----
APPLETS=$(curl -s "$BASE_URL/workspaces/${OWNER_ID}/applets" \
  -H "Authorization: Bearer $ACCESS_TOKEN")

APPLET_ID=$(echo "$APPLETS" | jq -r '.result[0].id // empty')

if [ -z "$APPLET_ID" ]; then
  echo "ERROR: Could not find generated applet in workspace" >&2
  exit 1
fi

# ---- Output (source-able by downstream scripts) ----
echo "export SEED_EMAIL=\"${EMAIL}\""
echo "export SEED_TOKEN=\"${ACCESS_TOKEN}\""
echo "export SEED_OWNER_ID=\"${OWNER_ID}\""
echo "export SEED_APPLET_ID=\"${APPLET_ID}\""
echo ""
echo "# Seed complete: user=$EMAIL applet=$APPLET_ID"
