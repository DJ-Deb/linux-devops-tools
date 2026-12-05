#!/bin/bash

DOMAIN=$1

# Validate input
if [[ -z "$DOMAIN" ]]; then
    echo "Usage: $0 <domain>"
    exit 1
fi

# Check required dependency
if ! command -v dig &> /dev/null; then
    echo "ERROR: 'dig' is not installed."
    echo "Install using: sudo apt install dnsutils"
    exit 1
fi

echo "======================================"
echo " DNS Lookup: $DOMAIN"
echo "======================================"

# Resolve IPv4 records
echo -e "\n[A RECORD - IPv4]"
dig +short "$DOMAIN" A

# Resolve IPv6 records
echo -e "\n[AAAA RECORD - IPv6]"
dig +short "$DOMAIN" AAAA

# Resolve canonical name
echo -e "\n[CNAME RECORD]"
dig +short "$DOMAIN" CNAME

# Resolve mail servers
echo -e "\n[MX RECORD]"
dig +short "$DOMAIN" MX

# Resolve name servers
echo -e "\n[NS RECORD]"
dig +short "$DOMAIN" NS

# Resolve text records
echo -e "\n[TXT RECORD]"
dig +short "$DOMAIN" TXT

# Resolve SOA record
echo -e "\n[SOA RECORD]"
dig +short "$DOMAIN" SOA

echo -e "\n======================================"
echo " DNS Lookup Completed"
echo "======================================"
