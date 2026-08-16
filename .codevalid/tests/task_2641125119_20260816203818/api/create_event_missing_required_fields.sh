#!/usr/bin/env sh
set -eu

BASE_URL="${BASE_URL:-http://app:6713}"

TMP_DIR=$(mktemp -d)
RESPONSE_FILE="${TMP_DIR}/response.json"

REQUIRED_MSG='Title, start date, end date, and location are required.'

# Given — in-memory backend, no setup required
echo "STEP: Given — in-memory backend, no setup required"

# Sub-case A — missing title
echo "STEP: When — Sub-case A: POST /api/events missing title"
REQUEST_BODY_A='{"startDate":"2027-04-01","endDate":"2027-04-03","location":"Anywhere"}'
echo "REQUEST_HEADERS: Content-Type: application/json"
echo "REQUEST_BODY: $REQUEST_BODY_A"

HTTP_CODE_A=$(curl -s -o "$RESPONSE_FILE" -w '%{http_code}' \
  -X POST \
  -H 'Content-Type: application/json' \
  -d "$REQUEST_BODY_A" \
  "$BASE_URL/api/events")

RESPONSE_A=$(cat "$RESPONSE_FILE")
echo "RESPONSE_HEADERS: HTTP $HTTP_CODE_A"
echo "RESPONSE_BODY: $RESPONSE_A"

echo "STEP: Then — Sub-case A: assert HTTP 400 and required-fields message"
[ "$HTTP_CODE_A" = "400" ] || { echo "ASSERTION_FAILED: Sub-case A expected HTTP 400 got ${HTTP_CODE_A}"; exit 1; }
echo "$RESPONSE_A" | grep -q "$REQUIRED_MSG" || { echo "ASSERTION_FAILED: Sub-case A required-fields message not found in response"; exit 1; }

# Sub-case B — missing startDate
echo "STEP: When — Sub-case B: POST /api/events missing startDate"
REQUEST_BODY_B='{"title":"No Start","endDate":"2027-04-03","location":"Anywhere"}'
echo "REQUEST_HEADERS: Content-Type: application/json"
echo "REQUEST_BODY: $REQUEST_BODY_B"

HTTP_CODE_B=$(curl -s -o "$RESPONSE_FILE" -w '%{http_code}' \
  -X POST \
  -H 'Content-Type: application/json' \
  -d "$REQUEST_BODY_B" \
  "$BASE_URL/api/events")

RESPONSE_B=$(cat "$RESPONSE_FILE")
echo "RESPONSE_HEADERS: HTTP $HTTP_CODE_B"
echo "RESPONSE_BODY: $RESPONSE_B"

echo "STEP: Then — Sub-case B: assert HTTP 400 and required-fields message"
[ "$HTTP_CODE_B" = "400" ] || { echo "ASSERTION_FAILED: Sub-case B expected HTTP 400 got ${HTTP_CODE_B}"; exit 1; }
echo "$RESPONSE_B" | grep -q "$REQUIRED_MSG" || { echo "ASSERTION_FAILED: Sub-case B required-fields message not found in response"; exit 1; }

# Sub-case C — missing endDate
echo "STEP: When — Sub-case C: POST /api/events missing endDate"
REQUEST_BODY_C='{"title":"No End","startDate":"2027-04-01","location":"Anywhere"}'
echo "REQUEST_HEADERS: Content-Type: application/json"
echo "REQUEST_BODY: $REQUEST_BODY_C"

HTTP_CODE_C=$(curl -s -o "$RESPONSE_FILE" -w '%{http_code}' \
  -X POST \
  -H 'Content-Type: application/json' \
  -d "$REQUEST_BODY_C" \
  "$BASE_URL/api/events")

RESPONSE_C=$(cat "$RESPONSE_FILE")
echo "RESPONSE_HEADERS: HTTP $HTTP_CODE_C"
echo "RESPONSE_BODY: $RESPONSE_C"

echo "STEP: Then — Sub-case C: assert HTTP 400 and required-fields message"
[ "$HTTP_CODE_C" = "400" ] || { echo "ASSERTION_FAILED: Sub-case C expected HTTP 400 got ${HTTP_CODE_C}"; exit 1; }
echo "$RESPONSE_C" | grep -q "$REQUIRED_MSG" || { echo "ASSERTION_FAILED: Sub-case C required-fields message not found in response"; exit 1; }

# Sub-case D — missing location
echo "STEP: When — Sub-case D: POST /api/events missing location"
REQUEST_BODY_D='{"title":"No Location","startDate":"2027-04-01","endDate":"2027-04-03"}'
echo "REQUEST_HEADERS: Content-Type: application/json"
echo "REQUEST_BODY: $REQUEST_BODY_D"

HTTP_CODE_D=$(curl -s -o "$RESPONSE_FILE" -w '%{http_code}' \
  -X POST \
  -H 'Content-Type: application/json' \
  -d "$REQUEST_BODY_D" \
  "$BASE_URL/api/events")

RESPONSE_D=$(cat "$RESPONSE_FILE")
echo "RESPONSE_HEADERS: HTTP $HTTP_CODE_D"
echo "RESPONSE_BODY: $RESPONSE_D"

echo "STEP: Then — Sub-case D: assert HTTP 400 and required-fields message"
[ "$HTTP_CODE_D" = "400" ] || { echo "ASSERTION_FAILED: Sub-case D expected HTTP 400 got ${HTTP_CODE_D}"; exit 1; }
echo "$RESPONSE_D" | grep -q "$REQUIRED_MSG" || { echo "ASSERTION_FAILED: Sub-case D required-fields message not found in response"; exit 1; }

# Sub-case E — empty body
echo "STEP: When — Sub-case E: POST /api/events with empty body {}"
REQUEST_BODY_E='{}'
echo "REQUEST_HEADERS: Content-Type: application/json"
echo "REQUEST_BODY: $REQUEST_BODY_E"

HTTP_CODE_E=$(curl -s -o "$RESPONSE_FILE" -w '%{http_code}' \
  -X POST \
  -H 'Content-Type: application/json' \
  -d "$REQUEST_BODY_E" \
  "$BASE_URL/api/events")

RESPONSE_E=$(cat "$RESPONSE_FILE")
echo "RESPONSE_HEADERS: HTTP $HTTP_CODE_E"
echo "RESPONSE_BODY: $RESPONSE_E"

echo "STEP: Then — Sub-case E: assert HTTP 400 and required-fields message"
[ "$HTTP_CODE_E" = "400" ] || { echo "ASSERTION_FAILED: Sub-case E expected HTTP 400 got ${HTTP_CODE_E}"; exit 1; }
echo "$RESPONSE_E" | grep -q "$REQUIRED_MSG" || { echo "ASSERTION_FAILED: Sub-case E required-fields message not found in response"; exit 1; }

# Cleanup — remove temp files
echo "STEP: Cleanup — removing temp files"
rm -rf "$TMP_DIR"

echo "CODEVALID_TEST_ASSERTION_OK:create_event_missing_required_fields"
