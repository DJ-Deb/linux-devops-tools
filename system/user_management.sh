#!/bin/bash

# Configuration
LOG_FILE="user_management_$(date +%Y%m%d).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'



# Root Permission Check
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}Error: Run this script as root.${NC}"
    echo "Usage: sudo $0 <operation> <username>"
    exit 1
fi



# Logging Function
log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$LOG_FILE"
}



# Validate Username
validate_username() {
    local username="$1"
    if [[ ! "$username" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]]; then
        echo -e "${RED}Invalid username: $username${NC}"
        return 1
    fi
    return 0
}



# Check User Exists
user_exists() {
    id "$1" >/dev/null 2>&1
}



# Create User
create_user() {
    local username="$1"
    if user_exists "$username"; then
        echo -e "${YELLOW}User already exists: $username${NC}"
        return 1
    fi

    if ! validate_username "$username"; then
        return 1
    fi

    if useradd -m -s /bin/bash "$username"; then
        echo -e "${GREEN}User created: $username${NC}"
        passwd "$username"
        log_action "CREATED user=$username"
    else
        echo -e "${RED}Failed to create user: $username${NC}"
        return 1
    fi
}



# Modify User
modify_user() {
    local username="$1"
    local new_shell="$2"
    if ! user_exists "$username"; then
        echo -e "${RED}User does not exist: $username${NC}"
        return 1
    fi

    if [[ -z "$new_shell" ]]; then
        echo "Usage: $0 modify <username> <new_shell>"
        return 1
    fi

    if [[ ! -x "$new_shell" ]]; then
        echo -e "${RED}Shell does not exist or is not executable.${NC}"
        return 1
    fi

    if usermod -s "$new_shell" "$username"; then
        echo -e "${GREEN}Shell updated for $username${NC}"
        log_action "MODIFIED user=$username shell=$new_shell"
    else
        echo -e "${RED}Failed to modify user.${NC}"
        return 1
    fi
}



# Delete User
delete_user() {
    local username="$1"

    if ! user_exists "$username"; then
        echo -e "${RED}User does not exist: $username${NC}"
        return 1
    fi

    echo -e "${YELLOW}WARNING: This will delete user $username.${NC}"
    read -r -p "Are you sure? (yes/no): " confirmation

    if [[ "$confirmation" == "yes" ]]; then

        if userdel -r "$username"; then
            echo -e "${GREEN}User deleted: $username${NC}"
            log_action "DELETED user=$username"
        else
            echo -e "${RED}Failed to delete user.${NC}"
            return 1
        fi

    else
        echo "Deletion cancelled."
    fi
}



# Add User to Group
add_to_group() {
    local username="$1"
    local group="$2"
    if ! user_exists "$username"; then
        echo -e "${RED}User does not exist.${NC}"
        return 1
    fi

    if ! getent group "$group" >/dev/null; then
        echo -e "${RED}Group does not exist: $group${NC}"
        return 1
    fi

    if usermod -aG "$group" "$username"; then
        echo -e "${GREEN}$username added to $group${NC}"
        log_action "GROUP_ADDED user=$username group=$group"
    else
        echo -e "${RED}Failed to add user to group.${NC}"
        return 1
    fi
}



# Lock User
lock_user() {
    local username="$1"
    if ! user_exists "$username"; then
        echo "User does not exist."
        return 1
    fi

    if passwd -l "$username"; then
        echo -e "${GREEN}User locked: $username${NC}"
        log_action "LOCKED user=$username"
    fi
}



# Unlock User
unlock_user() {
    local username="$1"
    if ! user_exists "$username"; then
        echo "User does not exist."
        return 1
    fi

    if passwd -u "$username"; then
        echo -e "${GREEN}User unlocked: $username${NC}"
        log_action "UNLOCKED user=$username"
    fi
}



# Display User Information
show_user() {
    local username="$1"

    if ! user_exists "$username"; then
        echo -e "${RED}User does not exist.${NC}"
        return 1
    fi

    echo "=========================================="
    echo "USER INFORMATION"
    echo "=========================================="

    id "$username"
    getent passwd "$username"
    groups "$username"

    echo "=========================================="
}



# List All Users
list_users() {
    echo "=========================================="
    echo "SYSTEM USERS"
    echo "=========================================="

    awk -F: '$3 >= 1000 && $3 < 65534 {
        printf "%-20s UID: %-8s HOME: %s\n", $1, $3, $6
    }' /etc/passwd
}



# Main Command Handler
OPERATION="$1"
USERNAME="$2"

case "$OPERATION" in
    create)
        create_user "$USERNAME"
        ;;

    modify)
        modify_user "$USERNAME" "$3"
        ;;

    delete)
        delete_user "$USERNAME"
        ;;

    add-group)
        add_to_group "$USERNAME" "$3"
        ;;

    lock)
        lock_user "$USERNAME"
        ;;

    unlock)
        unlock_user "$USERNAME"
        ;;

    info)
        show_user "$USERNAME"
        ;;

    list)
        list_users
        ;;

    *)
        echo "Usage: $0 {create|modify|delete|add-group|lock|unlock|info|list}"
        echo ""
        echo "Commands:"
        echo "  create <username>"
        echo "  modify <username> <shell>"
        echo "  delete <username>"
        echo "  add-group <username> <group>"
        echo "  lock <username>"
        echo "  unlock <username>"
        echo "  info <username>"
        echo "  list"
        exit 1
        ;;
esac
