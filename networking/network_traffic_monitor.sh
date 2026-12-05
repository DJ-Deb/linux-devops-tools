#!/bin/bash

set -u

INTERVAL=2
LOG_FILE="./network_traffic.log"
INTERFACE="${1:-all}"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

# Check dependencies
if ! command -v awk >/dev/null 2>&1; then
    echo "Error: awk is required."
    exit 1
fi

# Get network interfaces
get_interfaces() {
    if [[ "$INTERFACE" == "all" ]]; then
        ls /sys/class/net/
    else
        if [[ ! -d "/sys/class/net/$INTERFACE" ]]; then
            echo "Error: Interface $INTERFACE not found."
            exit 1
        fi
        echo "$INTERFACE"
    fi
}

# Read RX and TX bytes
get_traffic() {
    local iface="$1"

    local rx tx

    rx=$(cat "/sys/class/net/$iface/statistics/rx_bytes")
    tx=$(cat "/sys/class/net/$iface/statistics/tx_bytes")

    echo "$rx $tx"
}

# Convert bytes to readable format
format_bytes() {
    awk -v bytes="$1" 'BEGIN {
        if (bytes >= 1073741824)
            printf "%.2f GB", bytes / 1073741824
        else if (bytes >= 1048576)
            printf "%.2f MB", bytes / 1048576
        else if (bytes >= 1024)
            printf "%.2f KB", bytes / 1024
        else
            printf "%.2f B", bytes
    }'
}

# Main monitoring loop
monitor_traffic() {

    local interfaces
    interfaces=$(get_interfaces)

    declare -A PREV_RX
    declare -A PREV_TX
    declare -A TOTAL_RX
    declare -A TOTAL_TX

    for iface in $interfaces; do
        read -r rx tx <<< "$(get_traffic "$iface")"

        PREV_RX[$iface]=$rx
        PREV_TX[$iface]=$tx
        TOTAL_RX[$iface]=0
        TOTAL_TX[$iface]=0
    done

    echo "Network Traffic Monitor"
    echo "Monitoring interval: ${INTERVAL}s"
    echo "Press Ctrl+C to stop."
    echo

    echo "Timestamp,Interface,RX_KBps,TX_KBps,RX_Total,TX_Total" >> "$LOG_FILE"

    while true; do

        sleep "$INTERVAL"

        clear

        echo -e "${CYAN}========== NETWORK TRAFFIC MONITOR ==========${NC}"
        echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"
        echo "Interval: ${INTERVAL}s"
        echo

        printf "%-12s %-15s %-15s %-15s %-15s\n" \
            "INTERFACE" "INCOMING" "OUTGOING" "TOTAL RX" "TOTAL TX"

        echo "--------------------------------------------------------------------------"

        for iface in $interfaces; do
            read -r rx tx <<< "$(get_traffic "$iface")"

            rx_diff=$((rx - PREV_RX[$iface]))
            tx_diff=$((tx - PREV_TX[$iface]))

            rx_speed=$(awk -v b="$rx_diff" -v t="$INTERVAL" \
                'BEGIN {printf "%.2f", b / t / 1024}')

            tx_speed=$(awk -v b="$tx_diff" -v t="$INTERVAL" \
                'BEGIN {printf "%.2f", b / t / 1024}')

            TOTAL_RX[$iface]=$((TOTAL_RX[$iface] + rx_diff))
            TOTAL_TX[$iface]=$((TOTAL_TX[$iface] + tx_diff))

            rx_total=$(format_bytes "${TOTAL_RX[$iface]}")
            tx_total=$(format_bytes "${TOTAL_TX[$iface]}")

            printf "%-12s %-15s %-15s %-15s %-15s\n" \
                "$iface" "${rx_speed} KB/s" "${tx_speed} KB/s" \
                "$rx_total" "$tx_total"

            echo "$(date '+%Y-%m-%d %H:%M:%S'),$iface,$rx_speed,$tx_speed,$rx_total,$tx_total" >> "$LOG_FILE"

            PREV_RX[$iface]=$rx
            PREV_TX[$iface]=$tx
        done

        echo
        echo -e "${GREEN}Monitoring active...${NC}"
        echo "Log file: $LOG_FILE"

    done
}

monitor_traffic
