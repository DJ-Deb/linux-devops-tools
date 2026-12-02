#!/bin/bash

# Configuration
TARGET_DIR="${1:-/tmp}"
DAYS_OLD="${2:-7}"
MODE="${3:---dry-run}"

LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/disk_cleanup.log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'


# Logging
mkdir -p "$LOG_DIR"
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}


# Validation
if [[ ! -d "$TARGET_DIR" ]]; then
    echo -e "${RED}Error: Target directory does not exist.${NC}"
    exit 1
fi

if ! [[ "$DAYS_OLD" =~ ^[0-9]+$ ]] || (( DAYS_OLD < 1 )); then
    echo -e "${RED}Error: DAYS_OLD must be positive.${NC}"
    exit 1
fi

if [[ "$MODE" != "--dry-run" && "$MODE" != "--execute" ]]; then
    echo -e "${RED}Invalid mode. Use --dry-run or --execute.${NC}"
    exit 1
fi

for cmd in find du df realpath; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo -e "${RED}Missing dependency: $cmd${NC}"
        exit 1
    fi
done

TARGET_DIR=$(realpath "$TARGET_DIR")

# Prevent cleanup of root directory
if [[ "$TARGET_DIR" == "/" ]]; then
    echo -e "${RED}Error: Cleaning the root directory is not allowed.${NC}"
    exit 1
fi


# Disk Usage Before Cleanup
echo -e "${BLUE}====================================${NC}"
echo -e "${BLUE}           DISK CLEANUP             ${NC}"
echo -e "${BLUE}====================================${NC}"
echo "Target Directory : $TARGET_DIR"
echo "Older Than       : $DAYS_OLD days"
echo "Mode             : $MODE"
echo ""
echo -e "${YELLOW}Disk usage before cleanup:${NC}"

df -h "$TARGET_DIR"


# Find Unnecessary Files
declare -a CLEANUP_FILES=()

# Old temporary files
while IFS= read -r -d '' file; do
    CLEANUP_FILES+=("$file")
done < <(
    find "$TARGET_DIR" -type f \
        \( -name "*.tmp" -o -name "*.temp" -o -name "*.bak" \) \
        -mtime +"$DAYS_OLD" -print0 2>/dev/null
)

# Old compressed logs
while IFS= read -r -d '' file; do
    CLEANUP_FILES+=("$file")
done < <(
    find "$TARGET_DIR" -type f \
        \( -name "*.gz" -o -name "*.zip" \) \
        -mtime +"$DAYS_OLD" -print0 2>/dev/null
)

# Remove duplicate paths
declare -A SEEN_FILES=()
UNIQUE_FILES=()

for file in "${CLEANUP_FILES[@]}"; do
    if [[ -z "${SEEN_FILES[$file]+exists}" ]]; then
        SEEN_FILES["$file"]=1
        UNIQUE_FILES+=("$file")
    fi
done

CLEANUP_FILES=("${UNIQUE_FILES[@]}")


# Display Cleanup Candidates
if (( ${#CLEANUP_FILES[@]} == 0 )); then
    echo -e "${GREEN}No unnecessary files found.${NC}"
    exit 0
fi

echo ""
echo -e "${YELLOW}Files identified for cleanup:${NC}"

for file in "${CLEANUP_FILES[@]}"; do
    echo "$file"
done

echo ""
echo "Total files: ${#CLEANUP_FILES[@]}"


# Dry Run
if [[ "$MODE" == "--dry-run" ]]; then
    echo ""
    echo -e "${YELLOW}Dry-run enabled. No files deleted.${NC}"
    exit 0
fi

# Confirmation
read -r -p "Are you sure you want to delete these files? (yes/no): " CONFIRM
if [[ "$CONFIRM" != "yes" ]]; then
    echo -e "${RED}Cleanup cancelled.${NC}"
    exit 0
fi


# Delete Unnecessary Files
TOTAL_FREED=0

echo ""

for file in "${CLEANUP_FILES[@]}"; do
    if [[ -f "$file" ]]; then
        FILE_SIZE=$(stat -c '%s' "$file" 2>/dev/null || echo 0)
        if rm -- "$file"; then
            TOTAL_FREED=$((TOTAL_FREED + FILE_SIZE))
            echo -e "${GREEN}Deleted: $file${NC}"
            log_message "DELETED: $file ($FILE_SIZE bytes)"
        else
            echo -e "${RED}Failed: $file${NC}"
            log_message "FAILED: $file"
        fi
    fi
done


# Disk Usage After Cleanup
echo ""
echo -e "${GREEN}Cleanup completed.${NC}"
echo "Space reclaimed: $(numfmt --to=iec --suffix=B "$TOTAL_FREED")"
echo ""
echo -e "${YELLOW}Disk usage after cleanup:${NC}"

df -h "$TARGET_DIR"

log_message "CLEANUP COMPLETED: $TARGET_DIR"
log_message "TOTAL SPACE RECLAIMED: $TOTAL_FREED bytes"
