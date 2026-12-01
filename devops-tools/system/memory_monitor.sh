#!/bin/bash

# Configuration
INTERVAL=3
RAM_THRESHOLD=80
SWAP_THRESHOLD=70

LOG_FILE="memory_monitor_$(date +%Y%m%d).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check dependencies
for cmd in free awk date; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: $cmd is not installed."
        exit 1
    fi
done

# Create CSV log with header
if [ ! -f "$LOG_FILE" ]; then
    echo "timestamp,total_ram_mb,used_ram_mb,available_ram_mb,ram_usage_percent,total_swap_mb,used_swap_mb,free_swap_mb,swap_usage_percent,status" > "$LOG_FILE"
fi

echo "=========================================="
echo "       MEMORY MONITORING UTILITY"
echo "=========================================="
echo "Hostname       : $(hostname)"
echo "Total RAM      : $(free -h | awk '/^Mem:/ {print $2}')"
echo "Total Swap     : $(free -h | awk '/^Swap:/ {print $2}')"
echo "Interval       : ${INTERVAL}s"
echo "RAM Threshold  : ${RAM_THRESHOLD}%"
echo "Swap Threshold : ${SWAP_THRESHOLD}%"
echo "Log File       : $LOG_FILE"
echo "Press Ctrl+C to stop."
echo "=========================================="

# Monitoring loop
while true; do
    # Collect memory information in MB
    read -r TOTAL_RAM USED_RAM AVAILABLE_RAM TOTAL_SWAP USED_SWAP FREE_SWAP < <(
        free -m | awk '
        /^Mem:/ {
            total = $2
            used = $3
            available = $7
        }
        /^Swap:/ {
            swap_total = $2
            swap_used = $3
            swap_free = $4
        }
        END {
            print total, used, available, swap_total, swap_used, swap_free
        }'
    )

    # Calculate percentages
    RAM_USAGE=$(awk -v used="$USED_RAM" -v total="$TOTAL_RAM" \
        'BEGIN {if (total > 0) printf "%.2f", used/total*100; else print "0.00"}')

    SWAP_USAGE=$(awk -v used="$USED_SWAP" -v total="$TOTAL_SWAP" \
        'BEGIN {if (total > 0) printf "%.2f", used/total*100; else print "0.00"}')

    # Determine status
    RAM_STATUS="HEALTHY"
    SWAP_STATUS="HEALTHY"

    if awk -v usage="$RAM_USAGE" -v limit="$RAM_THRESHOLD" \
        'BEGIN {exit !(usage >= limit)}'; then
        RAM_STATUS="CRITICAL"
    fi

    if awk -v usage="$SWAP_USAGE" -v limit="$SWAP_THRESHOLD" \
        'BEGIN {exit !(usage >= limit)}'; then
        SWAP_STATUS="CRITICAL"
    fi

    # Overall status
    STATUS="HEALTHY"

    if [[ "$RAM_STATUS" == "CRITICAL" || "$SWAP_STATUS" == "CRITICAL" ]]; then
        STATUS="CRITICAL"
    fi

    # Timestamp
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # Display report
    echo ""
    echo "=========================================="
    echo "Timestamp : $TIMESTAMP"
    echo "=========================================="

    echo -e "\n[RAM INFORMATION]"
    echo "Total RAM     : ${TOTAL_RAM} MB"
    echo "Used RAM      : ${USED_RAM} MB"
    echo "Available RAM : ${AVAILABLE_RAM} MB"
    echo "RAM Usage     : ${RAM_USAGE}%"

    if [[ "$RAM_STATUS" == "CRITICAL" ]]; then
        echo -e "RAM Status    : ${RED}${RAM_STATUS}${NC}"
    else
        echo -e "RAM Status    : ${GREEN}${RAM_STATUS}${NC}"
    fi

    echo -e "\n[SWAP INFORMATION]"
    echo "Total Swap    : ${TOTAL_SWAP} MB"
    echo "Used Swap     : ${USED_SWAP} MB"
    echo "Free Swap     : ${FREE_SWAP} MB"
    echo "Swap Usage    : ${SWAP_USAGE}%"

    if [[ "$SWAP_STATUS" == "CRITICAL" ]]; then
        echo -e "Swap Status   : ${RED}${SWAP_STATUS}${NC}"
    else
        echo -e "Swap Status   : ${GREEN}${SWAP_STATUS}${NC}"
    fi

    echo -e "\n[OVERALL STATUS]"

    if [[ "$STATUS" == "CRITICAL" ]]; then
        echo -e "${RED}SERVER MEMORY STATUS: CRITICAL${NC}"
    else
        echo -e "${GREEN}SERVER MEMORY STATUS: HEALTHY${NC}"
    fi

    # Save CSV log
    echo "$TIMESTAMP,$TOTAL_RAM,$USED_RAM,$AVAILABLE_RAM,$RAM_USAGE,$TOTAL_SWAP,$USED_SWAP,$FREE_SWAP,$SWAP_USAGE,$STATUS" >> "$LOG_FILE"

    sleep "$INTERVAL"

done
