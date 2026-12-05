#!/bin/bash

DOMAIN=$1
PORT=${2:-443}

WARNING_DAYS=30

# Validate arguments
if [[ -z "$DOMAIN" ]]; then
    echo "Usage: $0 <domain> [port]"
    exit 1
fi

if ! [[ "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
    echo "ERROR: Invalid port number."
    exit 1
fi

# Check OpenSSL dependency
if ! command -v openssl &> /dev/null; then
    echo "ERROR: OpenSSL is not installed."
    exit 1
fi

echo "=========================================="
echo "       SSL CERTIFICATE CHECK"
echo "=========================================="

echo "Domain : $DOMAIN"
echo "Port   : $PORT"

# Retrieve certificate expiration date
EXPIRY_DATE=$(
    timeout 15 openssl s_client \
        -connect "${DOMAIN}:${PORT}" \
        -servername "$DOMAIN" \
        </dev/null 2>/dev/null |
    openssl x509 -noout -enddate 2>/dev/null |
    cut -d= -f2
)

# Validate certificate retrieval
if [[ -z "$EXPIRY_DATE" ]]; then
    echo "ERROR: Unable to retrieve SSL certificate."
    exit 2
fi

# Convert expiration date to Unix timestamp
EXPIRY_TIMESTAMP=$(date -d "$EXPIRY_DATE" +%s 2>/dev/null)

if [[ -z "$EXPIRY_TIMESTAMP" ]]; then
    echo "ERROR: Unable to parse certificate expiration date."
    exit 2
fi

CURRENT_TIMESTAMP=$(date +%s)

# Calculate remaining days
REMAINING_SECONDS=$((EXPIRY_TIMESTAMP - CURRENT_TIMESTAMP))
REMAINING_DAYS=$((REMAINING_SECONDS / 86400))

echo ""
echo "Expiration Date : $EXPIRY_DATE"
echo "Days Remaining  : $REMAINING_DAYS"

# Check expiration status
if (( REMAINING_SECONDS <= 0 )); then
    echo "STATUS          : EXPIRED"
    exit 3
elif (( REMAINING_DAYS <= WARNING_DAYS )); then
    echo "STATUS          : WARNING"
    echo "ALERT: Certificate expires within $WARNING_DAYS days."
    exit 4
else
    echo "STATUS          : VALID"
    echo "SSL certificate is healthy."
    exit 0
fi
