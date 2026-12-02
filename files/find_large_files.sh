
#!/bin/bash

# ==========================================
# Find Large Files
# ==========================================

# Configuration
SEARCH_DIR="${1:-/}"
MIN_SIZE="${2:-100M}"
TOP_LIMIT="${3:-20}"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Check root directory
if [ ! -d "$SEARCH_DIR" ]; then
    echo -e "${RED}Error: Directory does not exist.${NC}"
    exit 1
fi

# Check dependencies
if ! command -v find >/dev/null 2>&1; then
    echo -e "${RED}Error: find command not available.${NC}"
    exit 1
fi

echo -e "${BLUE}====================================${NC}"
echo -e "${BLUE}       LARGE FILE SCANNER           ${NC}"
echo -e "${BLUE}====================================${NC}"

echo -e "${YELLOW}Search Directory : $SEARCH_DIR${NC}"
echo -e "${YELLOW}Minimum Size     : $MIN_SIZE${NC}"
echo -e "${YELLOW}Top Results      : $TOP_LIMIT${NC}"

echo ""
echo -e "${GREEN}Searching for large files...${NC}"
echo ""

# Find and display large files
find "$SEARCH_DIR" -type f -size +"$MIN_SIZE" \
    -printf '%s %p\n' 2>/dev/null |
    sort -nr |
    head -n "$TOP_LIMIT" |
    while read -r size file; do

        human_size=$(numfmt --to=iec --suffix=B "$size")

        echo -e "${GREEN}$human_size${NC}  $file"

    done

echo ""
echo -e "${BLUE}Scan completed.${NC}"
