#!/bin/bash

URL=$1
EXPECTED_STATUS=${2:-200}
TIMEOUT=10

# Validate arguments
if [[ -z "$URL" ]]; then
    echo "Usage: $0 <URL> [EXPECTED_STATUS_CODE]"
    exit 1
fi

if ! [[ "$EXPECTED_STATUS" =~ ^[1-5][0-9][0-9]$ ]]; then
    echo "ERROR: Invalid HTTP status code."
    exit 1
fi

# Check dependency
if ! command -v curl &> /dev/null; then
    echo "ERROR: curl is not installed."
    exit 1
fi

echo "=========================================="
echo "          HTTP HEALTH CHECK"
echo "=========================================="

echo "URL             : $URL"
echo "Expected Status: $EXPECTED_STATUS"
echo "Timeout         : ${TIMEOUT}s"

# Perform HTTP request
RESPONSE=$(curl -L -sS -o /dev/null \
    --connect-timeout "$TIMEOUT" \
    --max-time "$TIMEOUT" \
    -w "%{http_code} %{time_total} %{remote_ip}" \
    "$URL" 2>/dev/null)

CURL_STATUS=$?

if [[ $CURL_STATUS -ne 0 ]]; then
    echo ""
    echo "STATUS          : UNAVAILABLE"
    echo "ERROR           : Connection failed"
    echo "CURL EXIT CODE  : $CURL_STATUS"
    exit 2
fi

# Extract response information
HTTP_STATUS=$(awk '{print $1}' <<< "$RESPONSE")
RESPONSE_TIME=$(awk '{print $2}' <<< "$RESPONSE")
REMOTE_IP=$(awk '{print $3}' <<< "$RESPONSE")

echo ""
echo "HTTP Status     : $HTTP_STATUS"
echo "Response Time   : ${RESPONSE_TIME}s"
echo "Remote IP       : $REMOTE_IP"

# Compare expected and actual status
if [[ "$HTTP_STATUS" == "$EXPECTED_STATUS" ]]; then
    echo ""
    echo "STATUS          : HEALTHY"
    echo "Endpoint is responding successfully."
    exit 0
else
    echo ""
    echo "STATUS          : UNHEALTHY"
    echo "Expected HTTP $EXPECTED_STATUS, received HTTP $HTTP_STATUS."
    exit 3
fi
