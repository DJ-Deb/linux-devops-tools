#!/bin/bash

# Configuration
SOURCE_DIR="${1:-}"
ARCHIVE_DIR="${2:-}"
DAYS_OLD="${3:-30}"
MODE="${4:---dry-run}"

LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/archive_files.log"

TIMESTAMP=$(date '+%Y%m%d_%H%M%S')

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
if [[ -z "$SOURCE_DIR" || -z "$ARCHIVE_DIR" ]]; then
    echo "Usage: $0 SOURCE_DIR ARCHIVE_DIR DAYS_OLD [MODE]"
    exit 1
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
    echo -e "${RED}Error: Source directory does not exist.${NC}"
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

for cmd in find tar gzip sha256sum; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo -e "${RED}Missing dependency: $cmd${NC}"
        exit 1
    fi
done

SOURCE_DIR=$(realpath "$SOURCE_DIR")
mkdir -p "$ARCHIVE_DIR" || exit 1
ARCHIVE_DIR=$(realpath "$ARCHIVE_DIR")

# Prevent archive directory from being inside source
if [[ "$ARCHIVE_DIR" == "$SOURCE_DIR" || "$ARCHIVE_DIR" == "$SOURCE_DIR/"* ]]; then
    echo -e "${RED}Error: Archive directory must be outside source directory.${NC}"
    exit 1
fi


# Find Old Files
mapfile -d '' OLD_FILES < <(
    find "$SOURCE_DIR" \
        -type f \
        -mtime +"$DAYS_OLD" \
        -print0 2>/dev/null
)

echo -e "${BLUE}====================================${NC}"
echo -e "${BLUE}          FILE ARCHIVER             ${NC}"
echo -e "${BLUE}====================================${NC}"

echo "Source Directory : $SOURCE_DIR"
echo "Archive Directory: $ARCHIVE_DIR"
echo "Older Than       : $DAYS_OLD days"
echo "Mode             : $MODE"

if (( ${#OLD_FILES[@]} == 0 )); then
    echo -e "${GREEN}No old files found.${NC}"
    exit 0
fi

echo ""
echo -e "${YELLOW}Files identified:${NC}"
for file in "${OLD_FILES[@]}"; do
    echo "$file"
done

echo ""
echo "Total files: ${#OLD_FILES[@]}"


# Dry Run
if [[ "$MODE" == "--dry-run" ]]; then
    echo ""
    echo -e "${YELLOW}Dry-run enabled. No files compressed or deleted.${NC}"
    exit 0
fi


# Confirmation
read -r -p "Continue with archiving? (yes/no): " CONFIRM
if [[ "$CONFIRM" != "yes" ]]; then
    echo "Operation cancelled."
    exit 0
fi


# Create Archive
ARCHIVE_FILE="$ARCHIVE_DIR/old_files_$TIMESTAMP.tar.gz"
TEMP_FILE="$ARCHIVE_FILE.tmp"

echo ""
echo -e "${BLUE}Creating archive...${NC}"

if ! tar -czf "$TEMP_FILE" \
    --null -T <(printf '%s\0' "${OLD_FILES[@]}"); then
    rm -f "$TEMP_FILE"
    echo -e "${RED}Archive creation failed.${NC}"
    log_message "FAILED: Archive creation"
    exit 1
fi


# Verify Archive
if ! tar -tzf "$TEMP_FILE" >/dev/null 2>&1; then
    rm -f "$TEMP_FILE"
    echo -e "${RED}Archive verification failed.${NC}"
    log_message "FAILED: Archive verification"
    exit 1
fi

# Publish archive
if ! mv -- "$TEMP_FILE" "$ARCHIVE_FILE"; then
    rm -f "$TEMP_FILE"
    echo -e "${RED}Could not publish archive.${NC}"
    exit 1
fi

echo -e "${GREEN}Archive created successfully.${NC}"


# Generate Checksum
sha256sum "$ARCHIVE_FILE" > "$ARCHIVE_FILE.sha256"
ARCHIVE_SIZE=$(du -h "$ARCHIVE_FILE" | cut -f1)
echo "Archive : $ARCHIVE_FILE"
echo "Size    : $ARCHIVE_SIZE"


# Remove Original Files
read -r -p "Delete original files after archiving? (yes/no): " DELETE_CONFIRM

if [[ "$DELETE_CONFIRM" == "yes" ]]; then
    echo ""
    echo -e "${YELLOW}Removing original files...${NC}"
    # Delete only files whose archived content
    # matches the original content.
    for file in "${OLD_FILES[@]}"; do
        if [[ -f "$file" ]]; then
            if tar -xOzf "$ARCHIVE_FILE" \
                -- "$file" 2>/dev/null |
                cmp -s - "$file"; then
                rm -- "$file"
                log_message "DELETED: $file"
                echo "Removed: $file"
            else
                echo -e "${RED}Skipped: $file (verification mismatch)${NC}"
                log_message "SKIPPED: $file"
            fi
        fi
    done
else
    echo "Original files retained."
fi

echo ""
echo -e "${GREEN}Archiving completed.${NC}"

log_message "ARCHIVE COMPLETED: $ARCHIVE_FILE"
