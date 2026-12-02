#!/bin/bash

# Configuration
TARGET_DIR="${1:-/tmp}"
DAYS_OLD="${2:-7}"
MODE="${3:---dry-run}"

LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/directory_cleanup.log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Create log directory
mkdir -p "$LOG_DIR"

# Logging function
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# Validate directory
if [[ ! -d "$TARGET_DIR" ]]; then
    echo -e "${RED}Error: Directory does not exist.${NC}"
    exit 1
fi

# Validate age
if ! [[ "$DAYS_OLD" =~ ^[0-9]+$ ]] || (( DAYS_OLD < 1 )); then
    echo -e "${RED}Error: DAYS_OLD must be a positive integer.${NC}"
    exit 1
fi

# Validate mode
if [[ "$MODE" != "--dry-run" && "$MODE" != "--execute" ]]; then
    echo -e "${RED}Invalid mode. Use --dry-run or --execute.${NC}"
    exit 1
fi

# Resolve target directory
TARGET_DIR="$(realpath "$TARGET_DIR")"

echo -e "${BLUE}====================================${NC}"
echo -e "${BLUE}       DIRECTORY CLEANUP            ${NC}"
echo -e "${BLUE}====================================${NC}"

echo -e "${YELLOW}Target Directory : $TARGET_DIR${NC}"
echo -e "${YELLOW}Older Than       : $DAYS_OLD days${NC}"
echo -e "${YELLOW}Mode             : $MODE${NC}"

echo ""

# Find old directories (excluding target itself)
mapfile -d '' OLD_DIRS < <(
    find "$TARGET_DIR" \
        -mindepth 1 \
        -depth \
        -type d \
        -mtime +"$DAYS_OLD" \
        -print0 2>/dev/null
)

if [[ ${#OLD_DIRS[@]} -eq 0 ]]; then
    echo -e "${GREEN}No old directories found.${NC}"
    exit 0
fi

echo -e "${YELLOW}Directories identified:${NC}"

for dir in "${OLD_DIRS[@]}"; do
    echo "$dir"
done

echo ""
echo -e "${BLUE}Total directories: ${#OLD_DIRS[@]}${NC}"

# Dry-run mode
if [[ "$MODE" == "--dry-run" ]]; then
    echo ""
    echo -e "${YELLOW}Dry-run enabled. No directories deleted.${NC}"
    exit 0
fi

# Confirmation
read -r -p "Are you sure you want to delete these directories? (yes/no): " CONFIRM

if [[ "$CONFIRM" != "yes" ]]; then
    echo -e "${RED}Cleanup cancelled.${NC}"
    exit 0
fi

# Delete directories
for dir in "${OLD_DIRS[@]}"; do

    if [[ -d "$dir" ]]; then
        if rm -rf -- "$dir"; then
            echo -e "${GREEN}Deleted: $dir${NC}"
            log_message "DELETED: $dir"
        else
            echo -e "${RED}Failed: $dir${NC}"
            log_message "FAILED: $dir"
        fi
    fi

done

echo ""
echo -e "${GREEN}Cleanup completed.${NC}"

log_message "Cleanup completed. Target: $TARGET_DIR"
