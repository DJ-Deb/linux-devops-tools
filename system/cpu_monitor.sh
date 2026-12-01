#!/bin/bash

# Configuration
INTERVAL=2
CPU_THRESHOLD=80
LOG_FILE="cpu_monitor_$(date +%Y%m%d).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check dependencies
if ! command -v mpstat >/dev/null 2>&1; then
    echo "Error: mpstat is not installed."
    echo "Install using: sudo apt install sysstat"
    exit 1
fi

echo "=========================================="
echo "          CPU MONITORING"
echo "=========================================="
echo "Hostname  : $(hostname)"
echo "CPU Cores : $(nproc)"
echo "Interval  : ${INTERVAL}s"
echo "Threshold : ${CPU_THRESHOLD}%"
echo "Log File  : $LOG_FILE"
echo "Press Ctrl+C to stop monitoring."
echo "=========================================="

# Monitoring loop
while true; do

    # Get CPU statistics
    CPU_STATS=$(mpstat 1 1 | awk '/Average:/ && $2 == "all" {
        print $3, $5, $6, $12
    }')

    read -r USER SYSTEM IOWAIT IDLE <<< "$CPU_STATS"

    # Validate CPU statistics
    if [[ -z "$IDLE" ]]; then
        echo "Unable to read CPU statistics."
        sleep "$INTERVAL"
        continue
    fi

    # Calculate total CPU utilization
    CPU_USAGE=$(awk -v idle="$IDLE" \
        'BEGIN {printf "%.2f", 100-idle}')

    # Get load average
    LOAD=$(awk '{print $1, $2, $3}' /proc/loadavg)

    # Get timestamp
    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # Determine CPU health
    if awk -v usage="$CPU_USAGE" \
        -v threshold="$CPU_THRESHOLD" \
        'BEGIN {exit !(usage >= threshold)}'; then

        STATUS="CRITICAL"
        COLOR="$RED"
    else
        STATUS="HEALTHY"
        COLOR="$GREEN"
    fi

    # Display information
    echo ""
    echo "------------------------------------------"
    echo "Timestamp : $TIMESTAMP"
    echo "CPU Usage : ${CPU_USAGE}%"
    echo "User      : ${USER}%"
    echo "System    : ${SYSTEM}%"
    echo "I/O Wait  : ${IOWAIT}%"
    echo "Idle      : ${IDLE}%"
    echo "Load Avg  : $LOAD"
    echo -e "Status    : ${COLOR}${STATUS}${NC}"
    echo "------------------------------------------"

    # Save logs
    echo "$TIMESTAMP,${CPU_USAGE},${USER},${SYSTEM},${IOWAIT},${IDLE},$LOAD,$STATUS" \
        >> "$LOG_FILE"

    sleep "$INTERVAL"

done
