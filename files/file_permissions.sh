#!/bin/bash

# Usage:
# ./file_permissions.sh ACTION PATH VALUE [MODE]

ACTION="${1:-}"
TARGET="${2:-}"
VALUE="${3:-}"
MODE="${4:---dry-run}"

LOG_DIR="$HOME/logs"
LOG_FILE="$LOG_DIR/file_permissions.log"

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


# Usage
usage() {
    echo "Usage:"
    echo ""
    echo "Inspect:"
    echo "  $0 inspect PATH"
    echo ""
    echo "Change permissions:"
    echo "  $0 chmod PATH PERMISSION [--dry-run|--execute]"
    echo ""
    echo "Change ownership:"
    echo "  $0 chown PATH OWNER[:GROUP] [--dry-run|--execute]"
    exit 1
}


# Validation
if [[ -z "$ACTION" || -z "$TARGET" ]]; then
    usage
fi

if [[ ! -e "$TARGET" ]]; then
    echo -e "${RED}Error: Target does not exist.${NC}"
    exit 1
fi

if [[ "$ACTION" == "inspect" ]]; then

    echo -e "${BLUE}====================================${NC}"
    echo -e "${BLUE}       FILE PERMISSION REPORT       ${NC}"
    echo -e "${BLUE}====================================${NC}"

    stat -c '
File        : %n
Permissions : %A
Numeric     : %a
Owner       : %U
Group       : %G
Size        : %s bytes
' "$TARGET"

    exit 0
fi

if [[ "$MODE" != "--dry-run" && "$MODE" != "--execute" ]]; then
    echo -e "${RED}Invalid mode.${NC}"
    exit 1
fi

if [[ -z "$VALUE" ]]; then
    echo -e "${RED}Error: Missing permission or ownership value.${NC}"
    exit 1
fi


# Permission Validation
if [[ "$ACTION" == "chmod" ]]; then
    if [[ ! "$VALUE" =~ ^([0-7]{3,4}|[ugoa]*[+=-][rwxXstugo]+)$ ]]; then
        echo -e "${RED}Invalid permission format.${NC}"
        exit 1
    fi
elif [[ "$ACTION" == "chown" ]]; then
    if [[ "$VALUE" == -* || "$VALUE" == *$'\n'* ]]; then
        echo -e "${RED}Invalid ownership format.${NC}"
        exit 1
    fi
else
    echo -e "${RED}Unknown action: $ACTION${NC}"
    usage
fi


# Display Operation
echo -e "${BLUE}====================================${NC}"
echo -e "${BLUE}      PERMISSION MANAGEMENT         ${NC}"
echo -e "${BLUE}====================================${NC}"

echo "Action : $ACTION"
echo "Target : $TARGET"
echo "Value  : $VALUE"
echo "Mode   : $MODE"


# Dry Run
if [[ "$MODE" == "--dry-run" ]]; then
    echo ""
    echo -e "${YELLOW}Dry-run: Operation preview only.${NC}"
    case "$ACTION" in
        chmod)
            echo "Would execute: chmod '$VALUE' '$TARGET'"
            ;;
        chown)
            echo "Would execute: chown '$VALUE' '$TARGET'"
            ;;
    esac
    exit 0
fi


# Confirmation
read -r -p "Apply this permission change? (yes/no): " CONFIRM
if [[ "$CONFIRM" != "yes" ]]; then
    echo -e "${RED}Operation cancelled.${NC}"
    exit 0
fi


# Execute Operation
case "$ACTION" in
    chmod)
        if chmod -- "$VALUE" "$TARGET"; then
            echo -e "${GREEN}Permissions updated successfully.${NC}"
            log_message "CHMOD: $VALUE -> $TARGET"
        else
            echo -e "${RED}Failed to change permissions.${NC}"
            log_message "CHMOD FAILED: $TARGET"
            exit 1
        fi
        ;;

    chown)
        if chown -- "$VALUE" "$TARGET"; then
            echo -e "${GREEN}Ownership updated successfully.${NC}"
            log_message "CHOWN: $VALUE -> $TARGET"
        else
            echo -e "${RED}Failed to change ownership.${NC}"
            log_message "CHOWN FAILED: $TARGET"
            exit 1
        fi
        ;;
esac

# Final Permission Report
echo ""
echo -e "${BLUE}Updated File Information:${NC}"

stat -c 'Permissions: %A (%a)
Owner       : %U
Group       : %G' "$TARGET"

echo ""
echo -e "${GREEN}Operation completed.${NC}"
