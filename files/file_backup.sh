#!/bin/bash

# Configuration
SOURCE_PATH="${1:-}"
BACKUP_DIR="${2:-$HOME/backups}"
RETENTION_COUNT="${3:-5}"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')

LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/file_backup.log"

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
if [[ -z "$SOURCE_PATH" ]]; then
    echo -e "${RED}Usage: $0 SOURCE_PATH [BACKUP_DIR] [RETENTION_COUNT]${NC}"
    exit 1
fi

if [[ ! -e "$SOURCE_PATH" ]]; then
    echo -e "${RED}Error: Source does not exist.${NC}"
    exit 1
fi

if [[ ! -r "$SOURCE_PATH" ]]; then
    echo -e "${RED}Error: Source is not readable.${NC}"
    exit 1
fi

if ! [[ "$RETENTION_COUNT" =~ ^[0-9]+$ ]] || (( RETENTION_COUNT < 1 )); then
    echo -e "${RED}Error: Retention count must be at least 1.${NC}"
    exit 1
fi

if ! command -v tar >/dev/null 2>&1; then
    echo -e "${RED}Error: tar command not found.${NC}"
    exit 1
fi

if ! command -v gzip >/dev/null 2>&1; then
    echo -e "${RED}Error: gzip command not found.${NC}"
    exit 1
fi

# Prepare Backup
SOURCE_PATH=$(realpath "$SOURCE_PATH")
SOURCE_PARENT=$(dirname "$SOURCE_PATH")
SOURCE_NAME=$(basename "$SOURCE_PATH")

mkdir -p "$BACKUP_DIR" || exit 1
BACKUP_DIR=$(realpath "$BACKUP_DIR")

# Prevent backing up a directory into itself
if [[ -d "$SOURCE_PATH" && "$BACKUP_DIR" == "$SOURCE_PATH/"* ]]; then
    echo -e "${RED}Error: Backup directory cannot be inside source directory.${NC}"
    exit 1
fi

BACKUP_FILE="${BACKUP_DIR}/${SOURCE_NAME}_${TIMESTAMP}.tar.gz"
TEMP_FILE="${BACKUP_FILE}.tmp"

echo -e "${BLUE}====================================${NC}"
echo -e "${BLUE}          FILE BACKUP               ${NC}"
echo -e "${BLUE}====================================${NC}"

echo "Source      : $SOURCE_PATH"
echo "Backup Dir  : $BACKUP_DIR"
echo "Retention   : $RETENTION_COUNT backups"
echo ""

log_message "BACKUP STARTED: $SOURCE_PATH"

# Create Backup
if tar -czf "$TEMP_FILE" -C "$SOURCE_PARENT" "$SOURCE_NAME"; then
    # Verify archive integrity
    if tar -tzf "$TEMP_FILE" >/dev/null 2>&1; then
        mv "$TEMP_FILE" "$BACKUP_FILE"
        BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
        echo -e "${GREEN}Backup successful!${NC}"
        echo "Backup File : $BACKUP_FILE"
        echo "Backup Size : $BACKUP_SIZE"
        log_message "SUCCESS: $BACKUP_FILE ($BACKUP_SIZE)"
    else
        rm -f "$TEMP_FILE"
        echo -e "${RED}Error: Backup verification failed.${NC}"
        log_message "FAILED: Verification failed for $SOURCE_PATH"
        exit 1
    fi
else
    rm -f "$TEMP_FILE"
    echo -e "${RED}Error: Backup creation failed.${NC}"
    log_message "FAILED: Backup creation for $SOURCE_PATH"
    exit 1
fi


# Backup Retention
echo ""
echo -e "${YELLOW}Applying retention policy...${NC}"

shopt -s nullglob
BACKUPS=( "$BACKUP_DIR/${SOURCE_NAME}_"*.tar.gz )

if (( ${#BACKUPS[@]} > RETENTION_COUNT )); then

    # Sort backup names chronologically
    mapfile -t SORTED_BACKUPS < <(
        printf '%s\n' "${BACKUPS[@]}" | sort
    )

    DELETE_COUNT=$(( ${#SORTED_BACKUPS[@]} - RETENTION_COUNT ))

    for (( i=0; i<DELETE_COUNT; i++ )); do
        rm -- "${SORTED_BACKUPS[$i]}"
        log_message "OLD BACKUP REMOVED: ${SORTED_BACKUPS[$i]}"
        echo "Removed: ${SORTED_BACKUPS[$i]}"
    done
fi

echo ""
echo -e "${GREEN}Backup process completed.${NC}"

log_message "BACKUP COMPLETED: $BACKUP_FILE"
