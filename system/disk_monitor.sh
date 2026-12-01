#!/bin/bash

# Configuration
INTERVAL=10
DISK_THRESHOLD=80
INODE_THRESHOLD=80

LOG_FILE="disk_monitor_$(date +%Y%m%d).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check dependencies
for cmd in df awk date; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: $cmd is not installed."
        exit 1
    fi
done

# Initialize CSV log
if [ ! -f "$LOG_FILE" ]; then
    echo "timestamp,filesystem,mount_point,total,used,available,disk_usage,inode_usage,status" > "$LOG_FILE"
fi

echo "=========================================="
echo "          DISK MONITORING"
echo "=========================================="
echo "Hostname        : $(hostname)"
echo "Interval        : ${INTERVAL}s"
echo "Disk Threshold  : ${DISK_THRESHOLD}%"
echo "Inode Threshold : ${INODE_THRESHOLD}%"
echo "Log File        : $LOG_FILE"
echo "Press Ctrl+C to stop."
echo "=========================================="

# Monitoring loop
while true; do

    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    echo ""
    echo "=========================================="
    echo "DISK HEALTH REPORT - $TIMESTAMP"
    echo "=========================================="

    # Read mounted filesystem information
    while read -r FILESYSTEM TOTAL USED AVAILABLE DISK_PERCENT MOUNT; do

        # Remove percentage sign
        DISK_USAGE=${DISK_PERCENT%\%}

        # Skip invalid values
        [[ "$DISK_USAGE" =~ ^[0-9]+$ ]] || continue

        # Get inode usage for this filesystem
        INODE_USAGE=$(df -Pi "$MOUNT" | awk 'NR==2 {
            gsub("%", "", $5)
            print $5
        }')

        [[ "$INODE_USAGE" =~ ^[0-9]+$ ]] || INODE_USAGE=0

        # Determine disk status
        DISK_STATUS="HEALTHY"
        INODE_STATUS="HEALTHY"

        if (( DISK_USAGE >= DISK_THRESHOLD )); then
            DISK_STATUS="CRITICAL"
        fi

        if (( INODE_USAGE >= INODE_THRESHOLD )); then
            INODE_STATUS="CRITICAL"
        fi

        STATUS="HEALTHY"

        if [[ "$DISK_STATUS" == "CRITICAL" || "$INODE_STATUS" == "CRITICAL" ]]; then
            STATUS="CRITICAL"
        fi

        # Display filesystem information
        echo ""
        echo "Filesystem    : $FILESYSTEM"
        echo "Mount Point   : $MOUNT"
        echo "Total Space   : $TOTAL"
        echo "Used Space    : $USED"
        echo "Available     : $AVAILABLE"
        echo "Disk Usage    : ${DISK_USAGE}%"
        echo "Inode Usage   : ${INODE_USAGE}%"

        if [[ "$STATUS" == "CRITICAL" ]]; then
            echo -e "Status        : ${RED}${STATUS}${NC}"
        else
            echo -e "Status        : ${GREEN}${STATUS}${NC}"
        fi

        # Write CSV report
        echo "$TIMESTAMP,$FILESYSTEM,$MOUNT,$TOTAL,$USED,$AVAILABLE,$DISK_USAGE,$INODE_USAGE,$STATUS" >> "$LOG_FILE"

    done < <(
        df -hP -x tmpfs -x devtmpfs | awk 'NR > 1 {
            print $1, $2, $3, $4, $5, $6
        }'
    )

    echo ""
    echo "=========================================="
    echo "Next scan in ${INTERVAL} seconds..."
    echo "=========================================="

    sleep "$INTERVAL"

done
