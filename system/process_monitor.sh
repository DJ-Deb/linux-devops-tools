#!/bin/bash

# Configuration
INTERVAL=5
TOP_PROCESSES=10
CPU_THRESHOLD=80
MEM_THRESHOLD=80

LOG_FILE="process_monitor_$(date +%Y%m%d).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check dependencies
for cmd in ps awk date; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: $cmd is not installed."
        exit 1
    fi
done

# Initialize log
if [ ! -f "$LOG_FILE" ]; then
    echo "timestamp,pid,ppid,user,state,cpu_percent,memory_percent,command,status" > "$LOG_FILE"
fi

echo "=========================================="
echo "        PROCESS MONITORING"
echo "=========================================="
echo "Hostname       : $(hostname)"
echo "Total Processes: $(ps -e --no-headers | wc -l)"
echo "Interval       : ${INTERVAL}s"
echo "Top Processes  : $TOP_PROCESSES"
echo "CPU Threshold  : ${CPU_THRESHOLD}%"
echo "Memory Threshold: ${MEM_THRESHOLD}%"
echo "Log File       : $LOG_FILE"
echo "Press Ctrl+C to stop."
echo "=========================================="

# Monitoring loop
while true; do

    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    echo ""
    echo "=========================================="
    echo "PROCESS REPORT - $TIMESTAMP"
    echo "=========================================="

    # Overall process statistics
    echo -e "\n[PROCESS STATISTICS]"

    ps -e -o stat= | awk '
    {
        total++
        if ($1 ~ /^R/) running++
        if ($1 ~ /^S/) sleeping++
        if ($1 ~ /^D/) blocked++
        if ($1 ~ /^Z/) zombie++
        if ($1 ~ /^T/) stopped++
    }
    END {
        printf "Total Processes   : %d\n", total
        printf "Running Processes : %d\n", running
        printf "Sleeping Processes: %d\n", sleeping
        printf "Blocked Processes : %d\n", blocked
        printf "Zombie Processes  : %d\n", zombie
        printf "Stopped Processes : %d\n", stopped
    }'

    # Top CPU-consuming processes
    echo -e "\n[TOP CPU PROCESSES]"

    ps -eo pid,ppid,user,stat,%cpu,%mem,comm \
        --sort=-%cpu | head -n "$((TOP_PROCESSES + 1))"

    # Top memory-consuming processes
    echo -e "\n[TOP MEMORY PROCESSES]"

    ps -eo pid,ppid,user,stat,%cpu,%mem,comm \
        --sort=-%mem | head -n "$((TOP_PROCESSES + 1))"

    # Check high resource utilization and log processes
    echo -e "\n[RESOURCE ALERTS]"

    ALERT_FOUND=0

    while read -r PID PPID USER STATE CPU MEM COMMAND; do

        CPU_VALUE=${CPU%.*}
        MEM_VALUE=${MEM%.*}

        [[ "$CPU_VALUE" =~ ^[0-9]+$ ]] || continue
        [[ "$MEM_VALUE" =~ ^[0-9]+$ ]] || continue

        STATUS="HEALTHY"

        if (( CPU_VALUE >= CPU_THRESHOLD || MEM_VALUE >= MEM_THRESHOLD )); then
            STATUS="HIGH_USAGE"
            ALERT_FOUND=1
        fi

        if [[ "$STATUS" == "HIGH_USAGE" ]]; then
            echo -e "${RED}[ALERT]${NC} PID=$PID COMMAND=$COMMAND CPU=${CPU}% MEM=${MEM}%"

            echo "$TIMESTAMP,$PID,$PPID,$USER,$STATE,$CPU,$MEM,$COMMAND,$STATUS" >> "$LOG_FILE"
        fi

    done < <(
        ps -eo pid,ppid,user,stat,%cpu,%mem,comm --no-headers
    )

    if (( ALERT_FOUND == 0 )); then
        echo -e "${GREEN}No high resource-consuming processes.${NC}"
    fi

    # Zombie process detection
    echo -e "\n[ZOMBIE PROCESSES]"

    ZOMBIES=$(ps -eo pid,ppid,stat,comm | awk '$3 ~ /^Z/')

    if [[ -z "$ZOMBIES" ]]; then
        echo -e "${GREEN}No zombie processes found.${NC}"
    else
        echo -e "${YELLOW}$ZOMBIES${NC}"
    fi

    # Total process count
    echo -e "\n[TOTAL PROCESS COUNT]"
    ps -e --no-headers | wc -l

    echo ""
    echo "=========================================="
    echo "Next scan in ${INTERVAL} seconds..."
    echo "=========================================="

    sleep "$INTERVAL"

done
