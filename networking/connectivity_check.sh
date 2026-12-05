#!/bin/bash

set -u

TIMEOUT=5
LOG_FILE="./connectivity_check.log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

check_dns() {
    local host="$1"

    if getent hosts "$host" > /dev/null 2>&1; then
        echo -e "${GREEN}[PASS]${NC} DNS resolution: $host"
        return 0
    else
        echo -e "${RED}[FAIL]${NC} DNS resolution: $host"
        return 1
    fi
}

check_ping() {
    local host="$1"

    if ping -c 1 -W "$TIMEOUT" "$host" > /dev/null 2>&1; then
        echo -e "${GREEN}[PASS]${NC} Ping: $host"
        return 0
    else
        echo -e "${RED}[FAIL]${NC} Ping: $host"
        return 1
    fi
}

check_port() {
    local host="$1"
    local port="$2"

    if nc -z -w "$TIMEOUT" "$host" "$port" > /dev/null 2>&1; then
        echo -e "${GREEN}[PASS]${NC} TCP: $host:$port"
        return 0
    else
        echo -e "${RED}[FAIL]${NC} TCP: $host:$port"
        return 1
    fi
}

usage() {
    echo "Usage:"
    echo "  $0 <host>"
    echo "  $0 <host> <port>"
    echo "  $0 <host> <port1> <port2> ..."
    exit 2
}

# Validate arguments
if [[ $# -lt 1 ]]; then
    usage
fi

HOST="$1"
shift

log "Starting connectivity check for $HOST"

FAILED=0

# DNS check
check_dns "$HOST" || FAILED=1

# Ping check
check_ping "$HOST" || FAILED=1

# TCP port checks
for PORT in "$@"; do
    if [[ ! "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
        echo -e "${YELLOW}[WARN]${NC} Invalid port: $PORT"
        FAILED=1
        continue
    fi
    check_port "$HOST" "$PORT" || FAILED=1
done

if (( FAILED == 0 )); then
    log "Connectivity check completed successfully."
    exit 0
else
    log "Connectivity check completed with failures."
    exit 1
fi
