#!/usr/bin/env sh
set -eu

BASE_URL="${BASE_URL:-http://app:6713}"
CASE_SUFFIX=$(date +%s)-$$

TMP_DIR=$(mktemp -d)
RESPONSE_FILE="${TMP_DIR}/response.json"

# Given — in-memory backend, no setup required
echo "STEP: Given — in-memory backend, no setup required"

# Build request body with startDate after endDate
REQUEST_BODY="$(printf '{"title":"Bad Dates Event %s","startDate":"2027-05-10","endDate":"2027-05-05","location":"Nowhere"}' "$CASE_SUFFIX")"

# When — POST /api/events with invalid date range
echo "STEP: When — POST /api/events with startDate after endDate"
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

# Then — assert HTTP 400 and date-order error message
echo "STEP: Then — assert HTTP 400 and date-order error message"

[ "$HTTP_CODE" = "400" ] || { echo "ASSERTION_FAILED: expected HTTP 400 got ${HTTP_CODE}"; exit 1; }
echo "$RESPONSE_BODY" | grep -q 'Start date must be before or equal to the end date.' || { echo "ASSERTION_FAILED: date-order error message not found in response"; exit 1; }

# GET /api/events and assert the invalid event is NOT in the list
echo "STEP: When — GET /api/events to verify invalid event was not persisted"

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

if echo "$GET_BODY" | grep -q "Bad Dates Event ${CASE_SUFFIX}"; then
  echo "ASSERTION_FAILED: invalid event 'Bad Dates Event ${CASE_SUFFIX}' was persisted but should not have been"
  exit 1
fi

# Cleanup — remove temp files
echo "STEP: Cleanup — removing temp files"
rm -rf "$TMP_DIR"

echo "CODEVALID_TEST_ASSERTION_OK:create_event_start_date_after_end_date"
