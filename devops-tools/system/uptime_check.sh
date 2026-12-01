#!/bin/bash

# Configuration
INTERVAL=5
LOAD_THRESHOLD=80

LOG_FILE="uptime_check_$(date +%Y%m%d).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check dependencies
for cmd in uptime awk date nproc; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: $cmd is not installed."
        exit 1
    fi
done

# Initialize log
if [ ! -f "$LOG_FILE" ]; then
    echo "timestamp,uptime,load_1m,load_5m,load_15m,cpu_cores,load_per_core,status" > "$LOG_FILE"
fi

echo "=========================================="
echo "       SYSTEM UPTIME MONITOR"
echo "=========================================="
echo "Hostname    : $(hostname)"
echo "CPU Cores   : $(nproc)"
echo "Interval    : ${INTERVAL}s"
echo "Log File    : $LOG_FILE"
echo "Press Ctrl+C to stop."
echo "=========================================="

# Monitoring loop
while true; do

    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # Get system uptime
    SYSTEM_UPTIME=$(uptime -p)

    # Get uptime in seconds
    UPTIME_SECONDS=$(awk '{print int($1)}' /proc/uptime)

    # Get load averages
    read -r LOAD_1 LOAD_5 LOAD_15 < <(
        awk '{print $1, $2, $3}' /proc/loadavg
    )

    # Get available CPU cores
    CPU_CORES=$(nproc)

    # Calculate load per CPU core (1-minute average)
    LOAD_PER_CORE=$(awk -v load="$LOAD_1" -v cores="$CPU_CORES" \
        'BEGIN {
            if (cores > 0)
                printf "%.2f", load/cores
            else
                print "0.00"
        }')

    # Determine system load status
    LOAD_PERCENT=$(awk -v load="$LOAD_1" -v cores="$CPU_CORES" \
        'BEGIN {
            if (cores > 0)
                printf "%.2f", (load/cores)*100
            else
                print "0.00"
        }')

    if awk -v load="$LOAD_PERCENT" -v threshold="$LOAD_THRESHOLD" \
        'BEGIN {exit !(load >= threshold)}'; then
        STATUS="HIGH LOAD"
        COLOR="$RED"
    else
        STATUS="NORMAL"
        COLOR="$GREEN"
    fi

    # Display report
    echo ""
    echo "=========================================="
    echo "SYSTEM STATUS - $TIMESTAMP"
    echo "=========================================="

    echo "[UPTIME INFORMATION]"
    echo "System Uptime  : $SYSTEM_UPTIME"
    echo "Uptime Seconds : $UPTIME_SECONDS"

    echo ""
    echo "[LOAD AVERAGES]"
    echo "1 Minute Load  : $LOAD_1"
    echo "5 Minute Load  : $LOAD_5"
    echo "15 Minute Load : $LOAD_15"

    echo ""
    echo "[CPU INFORMATION]"
    echo "CPU Cores      : $CPU_CORES"
    echo "Load Per Core  : $LOAD_PER_CORE"
    echo "Load Level     : ${LOAD_PERCENT}%"

    echo ""
    echo -e "System Status  : ${COLOR}${STATUS}${NC}"

    # Save report
    echo "$TIMESTAMP,\"$SYSTEM_UPTIME\",$LOAD_1,$LOAD_5,$LOAD_15,$CPU_CORES,$LOAD_PER_CORE,$STATUS" >> "$LOG_FILE"

    echo ""
    echo "=========================================="
    echo "Next check in ${INTERVAL} seconds..."
    echo "=========================================="

    sleep "$INTERVAL"

done
