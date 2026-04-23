#!/usr/bin/env bash
# seed.sh — create a full Amaru ecosystem on the running backend.
# Requires: curl, jq, and a running `docker compose up` stack.
# Exit codes: 0 = seed OK, 1 = failure.
#
# Creates:
#   - Psychologist 1 (owner): 2 applets (intake questionnaire + therapy sessions)
#   - Psychologist 2 (owner): 1 applet
#   - Patient (respondent): invited to Psychologist 1's first applet
#
# Outputs export lines for downstream scripts:
#   PSYCH1_EMAIL, PSYCH1_PASSWORD, PSYCH1_TOKEN, PSYCH1_OWNER_ID, PSYCH1_APPLET1_ID, PSYCH1_APPLET2_ID
#   PSYCH2_EMAIL, PSYCH2_PASSWORD, PSYCH2_TOKEN, PSYCH2_OWNER_ID, PSYCH2_APPLET_ID
#   PATIENT_EMAIL, PATIENT_PASSWORD, PATIENT_TOKEN, PATIENT_OWNER_ID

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

TS=$(date +%s)

# ---- Helper functions ----

register_user() {
  local email="$1" password="$2" first="$3" last="$4"
  local result
  result=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/users" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"${email}\",\"password\":\"${password}\",\"firstName\":\"${first}\",\"lastName\":\"${last}\"}")
  local code
  code=$(echo "$result" | tail -1)
  if [ "$code" != "201" ]; then
    echo "ERROR: POST /users for $email returned $code" >&2
    echo "$result" | sed '$d' >&2
    return 1
  fi
  echo "  Registered: $email" >&2
}

login_user() {
  local email="$1" password="$2"
  local result
  result=$(curl -s -X POST "$BASE_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"${email}\",\"password\":\"${password}\"}")

  local token owner_id
  token=$(echo "$result" | jq -r '.result.token.accessToken // empty')
  owner_id=$(echo "$result" | jq -r '.result.user.id // empty')

  if [ -z "$token" ] || [ -z "$owner_id" ]; then
    echo "ERROR: Login failed for $email" >&2
    echo "$result" >&2
    return 1
  fi

  echo "${token}|${owner_id}"
}

generate_applet() {
  local token="$1" owner_id="$2"
  local result code
  result=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/data/generate_applet" \
    -H "Authorization: Bearer $token" \
    -H "Content-Type: application/json" \
    -d "{\"encryption\":{\"public_key\":\"${PUBLIC_KEY}\",\"prime\":\"${PRIME}\",\"base\":\"${BASE}\",\"account_id\":\"${owner_id}\"}}")
  code=$(echo "$result" | tail -1)
  if [ "$code" != "201" ]; then
    echo "ERROR: POST /data/generate_applet returned $code" >&2
    echo "$result" | sed '$d' >&2
    return 1
  fi
}

get_applet_ids() {
  local token="$1" owner_id="$2"
  local result
  result=$(curl -s "$BASE_URL/workspaces/${owner_id}/applets" \
    -H "Authorization: Bearer $token")
  echo "$result" | jq -r '.result[].id'
}

invite_respondent() {
  local token="$1" applet_id="$2" email="$3" first="$4" last="$5"
  local result code
  result=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/invitations/${applet_id}/respondent" \
    -H "Authorization: Bearer $token" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"${email}\",\"firstName\":\"${first}\",\"lastName\":\"${last}\",\"secretUserId\":\"patient-${TS}\",\"nickname\":\"${first}\",\"tag\":\"seed-patient\",\"language\":\"es\"}")
  code=$(echo "$result" | tail -1)
  if [ "$code" != "200" ] && [ "$code" != "201" ]; then
    echo "WARNING: Invite respondent returned $code (may still work)" >&2
    echo "$result" | sed '$d' >&2
  else
    echo "  Invited $email as respondent to applet $applet_id" >&2
  fi
}

# ==================================================================
# PSYCHOLOGIST 1: Dra. Carmen López — Cognitive-behavioral, anxiety
# ==================================================================
echo "Creating Psychologist 1..." >&2

PSYCH1_EMAIL="psych1-${TS}@example.com"
PSYCH1_PASSWORD="PsychPass1${TS}"

register_user "$PSYCH1_EMAIL" "$PSYCH1_PASSWORD" "Carmen" "López"

PSYCH1_LOGIN=$(login_user "$PSYCH1_EMAIL" "$PSYCH1_PASSWORD")
PSYCH1_TOKEN=$(echo "$PSYCH1_LOGIN" | cut -d'|' -f1)
PSYCH1_OWNER_ID=$(echo "$PSYCH1_LOGIN" | cut -d'|' -f2)

# Generate 2 applets for Psychologist 1
generate_applet "$PSYCH1_TOKEN" "$PSYCH1_OWNER_ID"
generate_applet "$PSYCH1_TOKEN" "$PSYCH1_OWNER_ID"

PSYCH1_APPLET_IDS=$(get_applet_ids "$PSYCH1_TOKEN" "$PSYCH1_OWNER_ID")
PSYCH1_APPLET1_ID=$(echo "$PSYCH1_APPLET_IDS" | head -1)
PSYCH1_APPLET2_ID=$(echo "$PSYCH1_APPLET_IDS" | tail -1)

echo "  Psychologist 1: $PSYCH1_EMAIL (owner=$PSYCH1_OWNER_ID)" >&2
echo "  Applets: $PSYCH1_APPLET1_ID, $PSYCH1_APPLET2_ID" >&2

# ==================================================================
# PSYCHOLOGIST 2: Dra. Ana Sofía Ruiz — Gender perspective, trauma
# ==================================================================
echo "Creating Psychologist 2..." >&2

PSYCH2_EMAIL="psych2-${TS}@example.com"
PSYCH2_PASSWORD="PsychPass2${TS}"

register_user "$PSYCH2_EMAIL" "$PSYCH2_PASSWORD" "Ana Sofía" "Ruiz"

PSYCH2_LOGIN=$(login_user "$PSYCH2_EMAIL" "$PSYCH2_PASSWORD")
PSYCH2_TOKEN=$(echo "$PSYCH2_LOGIN" | cut -d'|' -f1)
PSYCH2_OWNER_ID=$(echo "$PSYCH2_LOGIN" | cut -d'|' -f2)

# Generate 1 applet for Psychologist 2
generate_applet "$PSYCH2_TOKEN" "$PSYCH2_OWNER_ID"

PSYCH2_APPLET_IDS=$(get_applet_ids "$PSYCH2_TOKEN" "$PSYCH2_OWNER_ID")
PSYCH2_APPLET_ID=$(echo "$PSYCH2_APPLET_IDS" | head -1)

echo "  Psychologist 2: $PSYCH2_EMAIL (owner=$PSYCH2_OWNER_ID)" >&2
echo "  Applet: $PSYCH2_APPLET_ID" >&2

# ==================================================================
# PATIENT: María García — Respondent
# ==================================================================
echo "Creating Patient..." >&2

PATIENT_EMAIL="patient-${TS}@example.com"
PATIENT_PASSWORD="PatientPass${TS}"

register_user "$PATIENT_EMAIL" "$PATIENT_PASSWORD" "María" "García"

PATIENT_LOGIN=$(login_user "$PATIENT_EMAIL" "$PATIENT_PASSWORD")
PATIENT_TOKEN=$(echo "$PATIENT_LOGIN" | cut -d'|' -f1)
PATIENT_OWNER_ID=$(echo "$PATIENT_LOGIN" | cut -d'|' -f2)

echo "  Patient: $PATIENT_EMAIL (id=$PATIENT_OWNER_ID)" >&2

# Invite patient as respondent to Psychologist 1's first applet
invite_respondent "$PSYCH1_TOKEN" "$PSYCH1_APPLET1_ID" "$PATIENT_EMAIL" "María" "García"

# ==================================================================
# OUTPUT — source-able by downstream scripts
# ==================================================================
echo ""
echo "# ---- Psychologist 1 ----"
echo "export PSYCH1_EMAIL=\"${PSYCH1_EMAIL}\""
echo "export PSYCH1_PASSWORD=\"${PSYCH1_PASSWORD}\""
echo "export PSYCH1_TOKEN=\"${PSYCH1_TOKEN}\""
echo "export PSYCH1_OWNER_ID=\"${PSYCH1_OWNER_ID}\""
echo "export PSYCH1_APPLET1_ID=\"${PSYCH1_APPLET1_ID}\""
echo "export PSYCH1_APPLET2_ID=\"${PSYCH1_APPLET2_ID}\""
echo ""
echo "# ---- Psychologist 2 ----"
echo "export PSYCH2_EMAIL=\"${PSYCH2_EMAIL}\""
echo "export PSYCH2_PASSWORD=\"${PSYCH2_PASSWORD}\""
echo "export PSYCH2_TOKEN=\"${PSYCH2_TOKEN}\""
echo "export PSYCH2_OWNER_ID=\"${PSYCH2_OWNER_ID}\""
echo "export PSYCH2_APPLET_ID=\"${PSYCH2_APPLET_ID}\""
echo ""
echo "# ---- Patient ----"
echo "export PATIENT_EMAIL=\"${PATIENT_EMAIL}\""
echo "export PATIENT_PASSWORD=\"${PATIENT_PASSWORD}\""
echo "export PATIENT_TOKEN=\"${PATIENT_TOKEN}\""
echo "export PATIENT_OWNER_ID=\"${PATIENT_OWNER_ID}\""
echo ""
echo "# Seed complete!"
echo "#   Psychologist 1: $PSYCH1_EMAIL (2 applets)"
echo "#   Psychologist 2: $PSYCH2_EMAIL (1 applet)"
echo "#   Patient: $PATIENT_EMAIL (invited to Psych1 applet $PSYCH1_APPLET1_ID)"
