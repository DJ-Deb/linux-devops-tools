#!/bin/bash

# Configuration
LOG_DIR="${1:-}"
MAX_SIZE="${2:-100M}"
RETENTION_COUNT="${3:-7}"
MODE="${4:---dry-run}"

ARCHIVE_DIR=""
SCRIPT_LOG_DIR="$HOME/logs"
SCRIPT_LOG="$SCRIPT_LOG_DIR/log_rotation.log"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'


# Logging
mkdir -p "$SCRIPT_LOG_DIR"

log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$SCRIPT_LOG"
}


# Validation
if [[ -z "$LOG_DIR" ]]; then
    echo "Usage: $0 LOG_DIR [MAX_SIZE] [RETENTION_COUNT] [MODE]"
    exit 1
fi

if [[ ! -d "$LOG_DIR" ]]; then
    echo -e "${RED}Error: Log directory does not exist.${NC}"
    exit 1
fi

if ! [[ "$RETENTION_COUNT" =~ ^[0-9]+$ ]] || (( RETENTION_COUNT < 1 )); then
    echo -e "${RED}Error: Retention count must be at least 1.${NC}"
    exit 1
fi

if [[ "$MODE" != "--dry-run" && "$MODE" != "--execute" ]]; then
    echo -e "${RED}Invalid mode.${NC}"
    exit 1
fi

for cmd in find stat gzip gunzip; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo -e "${RED}Missing dependency: $cmd${NC}"
        exit 1
    fi
done

# Validate size format
if ! [[ "$MAX_SIZE" =~ ^[1-9][0-9]*[KMG]?$ ]]; then
    echo -e "${RED}Invalid size. Use values like 100K, 100M, 1G.${NC}"
    exit 1
fi

LOG_DIR=$(realpath "$LOG_DIR")
ARCHIVE_DIR="$LOG_DIR/archive"


# Display Configuration
echo -e "${BLUE}====================================${NC}"
echo -e "${BLUE}          LOG ROTATION              ${NC}"
echo -e "${BLUE}====================================${NC}"

echo "Log Directory : $LOG_DIR"
echo "Max Size      : $MAX_SIZE"
echo "Retention     : $RETENTION_COUNT"
echo "Mode          : $MODE"


# Find Large Log Files
declare -a LOG_FILES=()

while IFS= read -r -d '' file; do

    # Exclude archived logs
    [[ "$file" == "$ARCHIVE_DIR/"* ]] && continue

    # Only process regular files
    [[ -f "$file" ]] || continue

    # Check size
    if [[ $(stat -c '%s' "$file") -ge $(numfmt --from=iec "$MAX_SIZE") ]]; then
        LOG_FILES+=("$file")
    fi
done < <(find "$LOG_DIR" -type f -name "*.log" -print0 2>/dev/null)

if (( ${#LOG_FILES[@]} == 0 )); then
    echo -e "${GREEN}No logs require rotation.${NC}"
    exit 0
fi

echo ""
echo -e "${YELLOW}Logs requiring rotation:${NC}"

for file in "${LOG_FILES[@]}"; do
    echo "$file ($(du -h "$file" | cut -f1))"
done


# Dry Run
if [[ "$MODE" == "--dry-run" ]]; then
    echo ""
    echo -e "${YELLOW}Dry-run enabled. No logs rotated.${NC}"
    exit 0
fi


# Confirmation
read -r -p "Continue with log rotation? (yes/no): " CONFIRM

if [[ "$CONFIRM" != "yes" ]]; then
    echo "Operation cancelled."
    exit 0
fi

mkdir -p "$ARCHIVE_DIR" || exit 1


# Rotate Logs
for file in "${LOG_FILES[@]}"; do
    if [[ ! -f "$file" ]]; then
        continue
    fi

    BASE_NAME=$(basename "$file")
    ARCHIVE_FILE="$ARCHIVE_DIR/${BASE_NAME%.log}_${TIMESTAMP}.log"

    echo ""
    echo -e "${BLUE}Rotating: $file${NC}"
    # Copy current log and truncate original
    if cp -- "$file" "$ARCHIVE_FILE"; then
        if gzip "$ARCHIVE_FILE"; then
            # Remove copied content from original
            # only after successful compression.
            : > "$file"
            echo -e "${GREEN}Rotated successfully.${NC}"
            log_message "ROTATED: $file"
        else
            rm -f "$ARCHIVE_FILE"
            echo -e "${RED}Compression failed: $file${NC}"
            log_message "FAILED: $file"
        fi
    else
        rm -f "$ARCHIVE_FILE"
        echo -e "${RED}Copy failed: $file${NC}"
        log_message "FAILED: $file"
    fi
done


# Apply Retention Policy
echo ""
echo -e "${YELLOW}Applying retention policy...${NC}"

shopt -s nullglob

for archive in "$ARCHIVE_DIR"/*.log_*.gz; do
    :
done

# Sort archive files by modification time.
mapfile -t ARCHIVES < <(
    find "$ARCHIVE_DIR" -maxdepth 1 -type f -name "*.log_*.gz" \
        -printf '%T@ %p\n' |
        sort -nr |
        cut -d' ' -f2-
)

if (( ${#ARCHIVES[@]} > RETENTION_COUNT )); then
    for (( i=RETENTION_COUNT; i<${#ARCHIVES[@]}; i++ )); do
        rm -- "${ARCHIVES[$i]}"
        echo "Removed: ${ARCHIVES[$i]}"
        log_message "EXPIRED: ${ARCHIVES[$i]}"
    done
fi

echo ""
echo -e "${GREEN}Log rotation completed.${NC}"

log_message "ROTATION COMPLETED: $LOG_DIR"
