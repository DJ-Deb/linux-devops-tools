#!/bin/bash


# System Health Monitoring Script
REPORT="system_health_$(date +%Y%m%d_%H%M%S).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Thresholds
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80

# Report Header
{
    echo "=========================================="
    echo "          SERVER HEALTH REPORT"
    echo "=========================================="
    echo "Hostname : $(hostname)"
    echo "Date     : $(date)"
    echo "OS       : $(grep '^PRETTY_NAME=' /etc/os-release | cut -d '"' -f 2)"
    echo "Uptime   : $(uptime -p)"
    echo "=========================================="

} | tee "$REPORT"

# Function to display health status
check_status() {
    local name="$1"
    local usage="$2"
    local threshold="$3"
    if [ "$usage" -ge "$threshold" ]; then
        echo -e "${RED}[CRITICAL]${NC} $name: ${usage}%"
        echo "[CRITICAL] $name: ${usage}%" >> "$REPORT"
    else
        echo -e "${GREEN}[HEALTHY]${NC} $name: ${usage}%"
        echo "[HEALTHY] $name: ${usage}%" >> "$REPORT"
    fi
}



# CPU Usage
echo -e "\n[CPU HEALTH]" | tee -a "$REPORT"

CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d '.' -f 1)

if [[ "$CPU_IDLE" =~ ^[0-9]+$ ]]; then
    CPU_USAGE=$((100 - CPU_IDLE))
    check_status "CPU Usage" "$CPU_USAGE" "$CPU_THRESHOLD" | tee -a "$REPORT"
else
    echo "[UNKNOWN] Unable to determine CPU usage" | tee -a "$REPORT"
fi



# Memory Usage
echo -e "\n[MEMORY HEALTH]" | tee -a "$REPORT"

MEMORY_USAGE=$(free | awk '/Mem:/ {
    if ($2 > 0) print int(($3 / $2) * 100)
}')

if [[ "$MEMORY_USAGE" =~ ^[0-9]+$ ]]; then
    check_status "Memory Usage" "$MEMORY_USAGE" "$MEM_THRESHOLD" | tee -a "$REPORT"
else
    echo "[UNKNOWN] Unable to determine memory usage" | tee -a "$REPORT"
fi



# Disk Usage
echo -e "\n[DISK HEALTH]" | tee -a "$REPORT"

df -hP -x tmpfs -x devtmpfs | awk 'NR > 1 {
    gsub("%", "", $5)
    printf "%-25s %s%%\n", $6, $5
    if ($5 >= 80)
        print "[CRITICAL] Disk usage on " $6 ": " $5 "%"
    else
        print "[HEALTHY] Disk usage on " $6 ": " $5 "%"
}' | tee -a "$REPORT"



# Load Average
echo -e "\n[LOAD AVERAGE]" | tee -a "$REPORT"

uptime | awk -F'load average:' '{print $2}' | tee -a "$REPORT"



# System Uptime
echo -e "\n[SYSTEM UPTIME]" | tee -a "$REPORT"

uptime -p | tee -a "$REPORT"



# Top 5 CPU Processes
echo -e "\n[TOP 5 CPU PROCESSES]" | tee -a "$REPORT"

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | tee -a "$REPORT"



# Top 5 Memory Processes
echo -e "\n[TOP 5 MEMORY PROCESSES]" | tee -a "$REPORT"

ps -eo pid,comm,%cpu,%mem --sort=-%mem | head -n 6 | tee -a "$REPORT"



# Failed Systemd Services
echo -e "\n[FAILED SERVICES]" | tee -a "$REPORT"

if command -v systemctl >/dev/null 2>&1; then
    FAILED_SERVICES=$(systemctl --failed --no-legend --plain)
    if [ -z "$FAILED_SERVICES" ]; then
        echo "[HEALTHY] No failed services" | tee -a "$REPORT"
    else
        echo "$FAILED_SERVICES" | tee -a "$REPORT"
    fi
else
    echo "[UNKNOWN] systemctl not available" | tee -a "$REPORT"
fi

# Final Report
echo -e "\n==========================================" | tee -a "$REPORT"
echo "Report saved to: $REPORT"
echo "=========================================="
