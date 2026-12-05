#!/bin/bash

set -u

LOG_FILE="./route_check.log"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

check_dependencies() {
    if ! command -v ip >/dev/null 2>&1; then
        echo "Error: iproute2 is required."
        exit 1
    fi
}

# Display IPv4 routing table
show_ipv4_routes() {
    echo -e "\n${CYAN}========== IPV4 ROUTING TABLE ==========${NC}"

    ip -4 route show
}

# Display IPv6 routing table
show_ipv6_routes() {
    echo -e "\n${CYAN}========== IPV6 ROUTING TABLE ==========${NC}"

    ip -6 route show
}

# Display default gateway
show_default_gateway() {
    echo -e "\n${CYAN}========== DEFAULT GATEWAY ==========${NC}"

    local gateways

    gateways=$(ip -4 route show default)

    if [[ -z "$gateways" ]]; then
        echo -e "${RED}[FAIL] No IPv4 default gateway configured.${NC}"
        return 1
    fi

    while IFS= read -r route; do
        echo "$route"

        local gateway interface

        gateway=$(awk '{
            for (i=1; i<=NF; i++)
                if ($i == "via") print $(i+1)
        }' <<< "$route")

        interface=$(awk '{
            for (i=1; i<=NF; i++)
                if ($i == "dev") print $(i+1)
        }' <<< "$route")

        if [[ -n "$gateway" ]]; then
            echo "Gateway: $gateway"
        else
            echo "Gateway: Directly connected route"
        fi

        if [[ -n "$interface" ]]; then
            echo "Interface: $interface"
        fi

        if [[ -n "$gateway" ]]; then
            if ping -c 1 -W 2 "$gateway" >/dev/null 2>&1; then
                echo -e "${GREEN}[PASS] Gateway reachable${NC}"
            else
                echo -e "${YELLOW}[WARN] Gateway did not respond to ping${NC}"
            fi
        fi

    done <<< "$gateways"
}

# Inspect route to destination
check_destination_route() {
    local destination="$1"

    echo -e "\n${CYAN}========== DESTINATION ROUTE ==========${NC}"
    echo "Destination: $destination"

    ip route get "$destination"
}

# Display network interfaces
show_interfaces() {
    echo -e "\n${CYAN}========== NETWORK INTERFACES ==========${NC}"

    ip -br addr
}

# Display routing rules
show_rules() {
    echo -e "\n${CYAN}========== ROUTING RULES ==========${NC}"

    ip rule show
}

# Usage information
usage() {
    echo "Usage:"
    echo "  $0"
    echo "  $0 <destination_ip>"
    echo
    echo "Examples:"
    echo "  $0"
    echo "  $0 8.8.8.8"
    exit 2
}

main() {
    check_dependencies

    if [[ $# -gt 1 ]]; then
        usage
    fi

    log "Starting network routing inspection"

    show_interfaces
    show_ipv4_routes
    show_ipv6_routes
    show_default_gateway
    show_rules

    if [[ $# -eq 1 ]]; then
        check_destination_route "$1"
    fi

    log "Routing inspection completed"
}

main "$@"
