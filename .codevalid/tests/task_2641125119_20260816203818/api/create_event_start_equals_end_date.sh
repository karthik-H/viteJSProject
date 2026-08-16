#!/usr/bin/env sh
set -eu

BASE_URL="${BASE_URL:-http://app:6713}"
CASE_SUFFIX=$(date +%s)-$$

TMP_DIR=$(mktemp -d)
RESPONSE_FILE="${TMP_DIR}/response.json"

# Given — in-memory backend, no setup required
echo "STEP: Given — in-memory backend, no setup required"

# Build request body with identical startDate and endDate
REQUEST_BODY="$(printf '{"title":"Single Day Event %s","startDate":"2027-06-15","endDate":"2027-06-15","location":"City Hall"}' "$CASE_SUFFIX")"

# When — POST /api/events with startDate == endDate
echo "STEP: When — POST /api/events with startDate equal to endDate"
echo "REQUEST_HEADERS: Content-Type: application/json"
echo "REQUEST_BODY: $REQUEST_BODY"

HTTP_CODE=$(curl -s -o "$RESPONSE_FILE" -w '%{http_code}' \
  -X POST \
  -H 'Content-Type: application/json' \
  -d "$REQUEST_BODY" \
  "$BASE_URL/api/events")

RESPONSE_BODY=$(cat "$RESPONSE_FILE")
echo "RESPONSE_HEADERS: HTTP $HTTP_CODE"
echo "RESPONSE_BODY: $RESPONSE_BODY"

# Then — assert HTTP 201 and all expected body fields
echo "STEP: Then — assert HTTP 201, date fields, registrationCount, and non-empty id"

[ "$HTTP_CODE" = "201" ] || { echo "ASSERTION_FAILED: expected HTTP 201 got ${HTTP_CODE}"; exit 1; }
echo "$RESPONSE_BODY" | grep -q '"startDate":"2027-06-15"' || { echo "ASSERTION_FAILED: startDate not found in response"; exit 1; }
echo "$RESPONSE_BODY" | grep -q '"endDate":"2027-06-15"' || { echo "ASSERTION_FAILED: endDate not found in response"; exit 1; }
echo "$RESPONSE_BODY" | grep -q '"registrationCount":0' || { echo "ASSERTION_FAILED: registrationCount not 0 in response"; exit 1; }

EVENT_ID=$(echo "$RESPONSE_BODY" | jq -r '.id // empty')
[ -n "$EVENT_ID" ] || { echo "ASSERTION_FAILED: id field is empty or missing"; exit 1; }
echo "Captured EVENT_ID: $EVENT_ID"

# GET /api/events and assert event appears in list
echo "STEP: When — GET /api/events to verify event appears in list"

GET_RESPONSE_FILE="${TMP_DIR}/get_response.json"
echo "REQUEST_HEADERS: (none)"
echo "REQUEST_BODY: (none)"

GET_CODE=$(curl -s -o "$GET_RESPONSE_FILE" -w '%{http_code}' \
  -X GET \
  "$BASE_URL/api/events")

GET_BODY=$(cat "$GET_RESPONSE_FILE")
echo "RESPONSE_HEADERS: HTTP $GET_CODE"
echo "RESPONSE_BODY: $GET_BODY"

[ "$GET_CODE" = "200" ] || { echo "ASSERTION_FAILED: expected HTTP 200 from GET /api/events got ${GET_CODE}"; exit 1; }
echo "$GET_BODY" | grep -q "\"id\":\"${EVENT_ID}\"" || { echo "ASSERTION_FAILED: EVENT_ID not found in GET /api/events list"; exit 1; }

# Cleanup — remove temp files
echo "STEP: Cleanup — removing temp files"
rm -rf "$TMP_DIR"

echo "CODEVALID_TEST_ASSERTION_OK:create_event_start_equals_end_date"
