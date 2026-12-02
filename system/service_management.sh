#!/bin/bash

# Configuration
LOG_FILE="service_management_$(date +%Y%m%d).log"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'



# Check Dependencies
if ! command -v systemctl >/dev/null 2>&1; then
    echo -e "${RED}Error: systemctl is not available.${NC}"
    exit 1
fi



# Logging Function
log_action() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" >> "$LOG_FILE"
}



# Validate Service
validate_service() {
    local service="$1"
    if [[ -z "$service" ]]; then
        echo -e "${RED}Error: Service name is required.${NC}"
        return 1
    fi

    if ! systemctl list-unit-files --type=service --no-legend \
        | awk '{print $1}' | grep -Fxq "${service}.service"; then
        echo -e "${RED}Service unit not found: ${service}${NC}"
        return 1
    fi
    return 0
}



# Start Service
start_service() {
    local service="$1"
    if ! validate_service "$service"; then
        return 1
    fi

    if systemctl start "$service"; then
        echo -e "${GREEN}Service started: $service${NC}"
        log_action "START service=$service result=SUCCESS"
    else
        echo -e "${RED}Failed to start service: $service${NC}"
        log_action "START service=$service result=FAILED"
        return 1
    fi
}



# Stop Service
stop_service() {
    local service="$1"
    if ! validate_service "$service"; then
        return 1
    fi

    echo -e "${YELLOW}Stopping service: $service${NC}"

    if systemctl stop "$service"; then
        echo -e "${GREEN}Service stopped: $service${NC}"
        log_action "STOP service=$service result=SUCCESS"
    else
        echo -e "${RED}Failed to stop service: $service${NC}"
        log_action "STOP service=$service result=FAILED"
        return 1
    fi
}



# Restart Service
restart_service() {
    local service="$1"

    if ! validate_service "$service"; then
        return 1
    fi

    if systemctl restart "$service"; then
        echo -e "${GREEN}Service restarted: $service${NC}"
        log_action "RESTART service=$service result=SUCCESS"
    else
        echo -e "${RED}Failed to restart service: $service${NC}"
        log_action "RESTART service=$service result=FAILED"
        return 1
    fi
}



# Reload Service
reload_service() {
    local service="$1"
    if ! validate_service "$service"; then
        return 1
    fi

    if systemctl reload "$service"; then
        echo -e "${GREEN}Service configuration reloaded: $service${NC}"
        log_action "RELOAD service=$service result=SUCCESS"
    else
        echo -e "${RED}Failed to reload service: $service${NC}"
        log_action "RELOAD service=$service result=FAILED"
        return 1
    fi
}



# Enable Service
enable_service() {
    local service="$1"
    if ! validate_service "$service"; then
        return 1
    fi

    if systemctl enable "$service"; then
        echo -e "${GREEN}Service enabled at boot: $service${NC}"
        log_action "ENABLE service=$service result=SUCCESS"
    else
        echo -e "${RED}Failed to enable service: $service${NC}"
        log_action "ENABLE service=$service result=FAILED"
        return 1
    fi
}



# Disable Service
disable_service() {
    local service="$1"
    if ! validate_service "$service"; then
        return 1
    fi

    if systemctl disable "$service"; then
        echo -e "${GREEN}Service disabled at boot: $service${NC}"
        log_action "DISABLE service=$service result=SUCCESS"
    else
        echo -e "${RED}Failed to disable service: $service${NC}"
        log_action "DISABLE service=$service result=FAILED"
        return 1
    fi
}



# Service Status
service_status() {
    local service="$1"
    if ! validate_service "$service"; then
        return 1
    fi
    systemctl status "$service" --no-pager
}



# List Running Services
list_services() {
    systemctl list-units \
        --type=service \
        --state=running \
        --no-pager
}



# Main Command Handler
OPERATION="$1"
SERVICE="$2"
case "$OPERATION" in
    start)
        start_service "$SERVICE"
        ;;

    stop)
        stop_service "$SERVICE"
        ;;

    restart)
        restart_service "$SERVICE"
        ;;

    reload)
        reload_service "$SERVICE"
        ;;

    enable)
        enable_service "$SERVICE"
        ;;

    disable)
        disable_service "$SERVICE"
        ;;

    status)
        service_status "$SERVICE"
        ;;

    list)
        list_services
        ;;

    *)
        echo "Usage: $0 {start|stop|restart|reload|enable|disable|status|list}"
        echo ""
        echo "Commands:"
        echo "  start <service>"
        echo "  stop <service>"
        echo "  restart <service>"
        echo "  reload <service>"
        echo "  enable <service>"
        echo "  disable <service>"
        echo "  status <service>"
        echo "  list"
        exit 1
        ;;
esac
