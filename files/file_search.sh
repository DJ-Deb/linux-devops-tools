#!/bin/bash

set -Eeuo pipefail

# File Search Utility
SCRIPT_NAME=$(basename "$0")
LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/file_search.log"

mkdir -p "$LOG_DIR"

log() {
    local message="$1"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" | tee -a "$LOG_FILE"
}

usage() {
    cat <<EOF
Usage:
  $SCRIPT_NAME <directory> <pattern> [options]

Options:
  --type f|d       Search files or directories
  --min-size SIZE  Minimum file size (e.g. 100M, 1G)
  --max-size SIZE  Maximum file size (e.g. 500M)
  --mtime DAYS     Modified within the last DAYS
  --iname          Case-insensitive name matching
  --help           Display help

Examples:
  $SCRIPT_NAME /var/log "*.log"
  $SCRIPT_NAME /home "*.txt" --type f
  $SCRIPT_NAME /var/log "*.log" --mtime 7
  $SCRIPT_NAME /home "*.pdf" --min-size 10M
  $SCRIPT_NAME /home "backup*" --iname
EOF
}


# Validate Arguments
if [[ $# -lt 2 ]]; then
    usage
    exit 1
fi

if [[ "$1" == "--help" ]]; then
    usage
    exit 0
fi

SEARCH_DIR="$1"
PATTERN="$2"

if [[ ! -d "$SEARCH_DIR" ]]; then
    echo "Error: Directory does not exist: $SEARCH_DIR"
    exit 1
fi

shift 2

TYPE=""
MIN_SIZE=""
MAX_SIZE=""
MTIME=""
CASE_INSENSITIVE=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --type)
            [[ $# -ge 2 ]] || { echo "Missing value for --type"; exit 1; }
            TYPE="$2"
            shift 2
            ;;
        --min-size)
            [[ $# -ge 2 ]] || { echo "Missing value for --min-size"; exit 1; }
            MIN_SIZE="$2"
            shift 2
            ;;
        --max-size)
            [[ $# -ge 2 ]] || { echo "Missing value for --max-size"; exit 1; }
            MAX_SIZE="$2"
            shift 2
            ;;
        --mtime)
            [[ $# -ge 2 ]] || { echo "Missing value for --mtime"; exit 1; }
            MTIME="$2"
            shift 2
            ;;
        --iname)
            CASE_INSENSITIVE=true
            shift
            ;;
        --help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
done

if [[ -n "$TYPE" && "$TYPE" != "f" && "$TYPE" != "d" ]]; then
    echo "Error: --type must be f or d"
    exit 1
fi

if [[ -n "$MTIME" && ! "$MTIME" =~ ^[0-9]+$ ]]; then
    echo "Error: --mtime must be a non-negative number"
    exit 1
fi

# Validate size values accepted by GNU find.
validate_size() {
    [[ "$1" =~ ^[0-9]+([cwbkMGTP])?$ ]]
}

if [[ -n "$MIN_SIZE" ]] && ! validate_size "$MIN_SIZE"; then
    echo "Error: Invalid minimum size: $MIN_SIZE"
    exit 1
fi

if [[ -n "$MAX_SIZE" ]] && ! validate_size "$MAX_SIZE"; then
    echo "Error: Invalid maximum size: $MAX_SIZE"
    exit 1
fi


# Build Find Command
FIND_ARGS=("$SEARCH_DIR")

if [[ -n "$TYPE" ]]; then
    FIND_ARGS+=(-type "$TYPE")
fi

if [[ "$CASE_INSENSITIVE" == true ]]; then
    FIND_ARGS+=(-iname "$PATTERN")
else
    FIND_ARGS+=(-name "$PATTERN")
fi

if [[ -n "$MIN_SIZE" ]]; then
    FIND_ARGS+=(-size +"$MIN_SIZE")
fi

if [[ -n "$MAX_SIZE" ]]; then
    FIND_ARGS+=(-size -"$MAX_SIZE")
fi

if [[ -n "$MTIME" ]]; then
    FIND_ARGS+=(-mtime "-$((MTIME + 1))")
fi


# Execute Search
echo "=========================================="
echo " File Search Utility"
echo "=========================================="
echo "Directory : $SEARCH_DIR"
echo "Pattern   : $PATTERN"
echo "=========================================="

log "Searching directory=$SEARCH_DIR pattern=$PATTERN"

FOUND=0

while IFS= read -r -d '' FILE; do
    printf '%s\n' "$FILE"
    FOUND=$((FOUND + 1))
done < <(find "${FIND_ARGS[@]}" -print0)

echo "=========================================="
echo "Total matches: $FOUND"

log "Search completed. Matches=$FOUND"
