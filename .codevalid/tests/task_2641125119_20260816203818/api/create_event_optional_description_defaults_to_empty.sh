#!/usr/bin/env sh
set -eu

BASE_URL="${BASE_URL:-http://app:6713}"
CASE_SUFFIX=$(date +%s)-$$

TMP_DIR=$(mktemp -d)
RESPONSE_FILE="${TMP_DIR}/response.json"

# Given — in-memory backend, no setup required
echo "STEP: Given — in-memory backend, no setup required"

# Build request body with no description field
REQUEST_BODY="$(printf '{"title":"No Description Event %s","startDate":"2027-07-01","endDate":"2027-07-02","location":"Remote"}' "$CASE_SUFFIX")"

# When — POST /api/events without description
echo "STEP: When — POST /api/events without description field"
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

# Then — assert HTTP 201, description is empty string, registrationCount is 0, id is non-empty
echo "STEP: Then — assert HTTP 201, description empty string, registrationCount 0, non-empty id"

[ "$HTTP_CODE" = "201" ] || { echo "ASSERTION_FAILED: expected HTTP 201 got ${HTTP_CODE}"; exit 1; }
echo "$RESPONSE_BODY" | grep -q '"description":""' || { echo "ASSERTION_FAILED: description not empty string in response"; exit 1; }
echo "$RESPONSE_BODY" | grep -q '"registrationCount":0' || { echo "ASSERTION_FAILED: registrationCount not 0 in response"; exit 1; }

EVENT_ID=$(echo "$RESPONSE_BODY" | jq -r '.id // empty')
[ -n "$EVENT_ID" ] || { echo "ASSERTION_FAILED: id field is empty or missing"; exit 1; }
echo "Captured EVENT_ID: $EVENT_ID"

# Cleanup — remove temp files
echo "STEP: Cleanup — removing temp files"
rm -rf "$TMP_DIR"

echo "CODEVALID_TEST_ASSERTION_OK:create_event_optional_description_defaults_to_empty"
