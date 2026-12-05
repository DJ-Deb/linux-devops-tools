#!/bin/bash

INTERFACE=$1

# Check required dependency
if ! command -v ip &> /dev/null; then
    echo "ERROR: 'ip' command is not installed."
    exit 1
fi

# Validate requested interface
if [[ -n "$INTERFACE" ]] && ! ip link show "$INTERFACE" &> /dev/null; then
    echo "ERROR: Interface '$INTERFACE' does not exist."
    exit 1
fi

# Get interfaces
if [[ -n "$INTERFACE" ]]; then
    INTERFACES=("$INTERFACE")
else
    mapfile -t INTERFACES < <(
        ip -o link show | awk -F': ' '{print $2}' | sed 's/@.*//'
    )
fi

echo "=========================================="
echo "       NETWORK INTERFACE MONITOR"
echo "=========================================="

for IFACE in "${INTERFACES[@]}"; do
    echo -e "\n------------------------------------------"
    echo "Interface: $IFACE"
    echo "------------------------------------------"

    # Interface state
    STATE=$(cat "/sys/class/net/$IFACE/operstate" 2>/dev/null)

    # MAC address
    MAC=$(cat "/sys/class/net/$IFACE/address" 2>/dev/null)

    # IP addresses
    IPV4=$(ip -4 -o addr show "$IFACE" | awk '{print $4}')
    IPV6=$(ip -6 -o addr show "$IFACE" | awk '{print $4}')

    # Traffic statistics
    RX_BYTES=$(cat "/sys/class/net/$IFACE/statistics/rx_bytes")
    TX_BYTES=$(cat "/sys/class/net/$IFACE/statistics/tx_bytes")

    RX_PACKETS=$(cat "/sys/class/net/$IFACE/statistics/rx_packets")
    TX_PACKETS=$(cat "/sys/class/net/$IFACE/statistics/tx_packets")

    RX_ERRORS=$(cat "/sys/class/net/$IFACE/statistics/rx_errors")
    TX_ERRORS=$(cat "/sys/class/net/$IFACE/statistics/tx_errors")

    RX_DROPPED=$(cat "/sys/class/net/$IFACE/statistics/rx_dropped")
    TX_DROPPED=$(cat "/sys/class/net/$IFACE/statistics/tx_dropped")

    # Convert bytes to MB
    RX_MB=$(awk "BEGIN {printf \"%.2f\", $RX_BYTES / 1048576}")
    TX_MB=$(awk "BEGIN {printf \"%.2f\", $TX_BYTES / 1048576}")

    echo "Status          : $STATE"
    echo "MAC Address     : $MAC"
    echo "IPv4 Address    : ${IPV4:-Not assigned}"
    echo "IPv6 Address    : ${IPV6:-Not assigned}"

    echo ""
    echo "----- Traffic Statistics -----"
    echo "Received        : $RX_MB MB"
    echo "Transmitted     : $TX_MB MB"
    echo "RX Packets      : $RX_PACKETS"
    echo "TX Packets      : $TX_PACKETS"

    echo ""
    echo "----- Error Statistics -----"
    echo "RX Errors       : $RX_ERRORS"
    echo "TX Errors       : $TX_ERRORS"
    echo "RX Dropped      : $RX_DROPPED"
    echo "TX Dropped      : $TX_DROPPED"
done

echo -e "\n=========================================="
echo "       MONITORING COMPLETED"
echo "=========================================="
