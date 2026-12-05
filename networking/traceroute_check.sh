#!/bin/bash

set -u

MAX_HOPS=30
TIMEOUT=3
PROBES=3
LOG_FILE="./traceroute_check.log"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

usage() {
    echo "Usage:"
    echo "  $0 <destination>"
    echo "  $0 <destination> <max_hops>"
    echo "  $0 <destination> <max_hops> <timeout>"
    echo
    echo "Examples:"
    echo "  $0 google.com"
    echo "  $0 8.8.8.8 20"
    echo "  $0 example.com 30 5"
    exit 2
}

check_dependencies() {
    if ! command -v traceroute >/dev/null 2>&1 &&
       ! command -v tracepath >/dev/null 2>&1; then
        echo -e "${RED}[ERROR]${NC} Install traceroute or tracepath."
        exit 1
    fi
}

validate_arguments() {
    if [[ $# -lt 1 || $# -gt 3 ]]; then
        usage
    fi

    if [[ ! "$1" =~ ^[a-zA-Z0-9._:-]+$ ]]; then
        echo "Invalid destination."
        exit 2
    fi

    if [[ $# -ge 2 ]]; then
        if [[ ! "$2" =~ ^[0-9]+$ ]] || (( $2 < 1 || $2 > 255 )); then
            echo "Invalid maximum hop count."
            exit 2
        fi
        MAX_HOPS="$2"
    fi

    if [[ $# -ge 3 ]]; then
        if [[ ! "$3" =~ ^[0-9]+$ ]] || (( $3 < 1 || $3 > 60 )); then
            echo "Invalid timeout. Use 1-60 seconds."
            exit 2
        fi
        TIMEOUT="$3"
    fi
}

run_traceroute() {
    local destination="$1"
    local output

    echo -e "\n${CYAN}========== TRACEROUTE DIAGNOSTICS ==========${NC}"
    echo "Destination : $destination"
    echo "Maximum hops: $MAX_HOPS"
    echo "Timeout     : ${TIMEOUT}s"
    echo "Probes      : $PROBES"
    echo

    if command -v traceroute >/dev/null 2>&1; then

        output=$(traceroute \
            -n \
            -m "$MAX_HOPS" \
            -w "$TIMEOUT" \
            -q "$PROBES" \
            "$destination" 2>&1)

    else

        output=$(tracepath \
            -m "$MAX_HOPS" \
            "$destination" 2>&1)

    fi

    local status=$?

    echo "$output"

    {
        echo
        echo "=========================================="
        echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Destination: $destination"
        echo "$output"
    } >> "$LOG_FILE"

    if (( status == 0 )); then
        echo -e "\n${GREEN}[INFO]${NC} Trace completed."
    else
        echo -e "\n${YELLOW}[WARN]${NC} Trace returned an error (exit code: $status)."
    fi
}

main() {
    validate_arguments "$@"
    check_dependencies

    echo -e "${CYAN}Starting network path analysis...${NC}"

    run_traceroute "$1"
}

main "$@"
