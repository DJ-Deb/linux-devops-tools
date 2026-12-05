#!/bin/bash

set -euo pipefail

ACTION=${1:-}

# Check root privileges
if [[ $EUID -ne 0 ]]; then
    echo "ERROR: Run this script using sudo."
    exit 1
fi

# Check UFW dependency
if ! command -v ufw &>/dev/null; then
    echo "ERROR: UFW is not installed."
    exit 1
fi

# Validate port
validate_port() {
    local port=$1

    if ! [[ "$port" =~ ^[0-9]+$ ]] ||
       (( port < 1 || port > 65535 )); then
        echo "ERROR: Invalid port: $port"
        exit 1
    fi
}

# Validate protocol
validate_protocol() {
    local protocol=${1:-tcp}

    if [[ "$protocol" != "tcp" && "$protocol" != "udp" ]]; then
        echo "ERROR: Protocol must be tcp or udp."
        exit 1
    fi
}

# Validate IPv4 address
validate_ip() {
    local ip=$1

    if ! python3 -c '
import ipaddress, sys
try:
    ip = ipaddress.ip_address(sys.argv[1])
    sys.exit(0 if ip.version == 4 else 1)
except ValueError:
    sys.exit(1)
' "$ip"; then
        echo "ERROR: Invalid IPv4 address: $ip"
        exit 1
    fi
}

case "$ACTION" in

    status)
        ufw status verbose
        ;;

    enable)
        echo "Enabling firewall..."
        ufw --force enable
        ;;

    disable)
        echo "Disabling firewall..."
        ufw disable
        ;;

    allow)
        PORT=${2:-}
        PROTOCOL=${3:-tcp}

        [[ -n "$PORT" ]] || {
            echo "Usage: $0 allow <port> [tcp|udp]"
            exit 1
        }

        validate_port "$PORT"
        validate_protocol "$PROTOCOL"

        ufw allow "$PORT/$PROTOCOL"
        echo "Allowed port $PORT/$PROTOCOL"
        ;;

    deny)
        PORT=${2:-}
        PROTOCOL=${3:-tcp}

        [[ -n "$PORT" ]] || {
            echo "Usage: $0 deny <port> [tcp|udp]"
            exit 1
        }

        validate_port "$PORT"
        validate_protocol "$PROTOCOL"

        ufw deny "$PORT/$PROTOCOL"
        echo "Denied port $PORT/$PROTOCOL"
        ;;

    delete)
        PORT=${2:-}
        PROTOCOL=${3:-tcp}

        [[ -n "$PORT" ]] || {
            echo "Usage: $0 delete <port> [tcp|udp]"
            exit 1
        }

        validate_port "$PORT"
        validate_protocol "$PROTOCOL"

        ufw --force delete allow "$PORT/$PROTOCOL" ||
        ufw --force delete deny "$PORT/$PROTOCOL"

        echo "Deleted matching firewall rule for $PORT/$PROTOCOL"
        ;;

    allow-ip)
        IP=${2:-}

        [[ -n "$IP" ]] || {
            echo "Usage: $0 allow-ip <ip>"
            exit 1
        }

        validate_ip "$IP"

        ufw allow from "$IP"
        echo "Allowed IP: $IP"
        ;;

    deny-ip)
        IP=${2:-}

        [[ -n "$IP" ]] || {
            echo "Usage: $0 deny-ip <ip>"
            exit 1
        }

        validate_ip "$IP"

        ufw deny from "$IP"
        echo "Denied IP: $IP"
        ;;

    reset)
        read -r -p "Reset ALL firewall rules? (yes/no): " CONFIRM

        if [[ "$CONFIRM" == "yes" ]]; then
            ufw --force reset
            echo "Firewall rules reset."
        else
            echo "Reset cancelled."
        fi
        ;;

    *)
        echo "Usage:"
        echo "  $0 status"
        echo "  $0 enable"
        echo "  $0 disable"
        echo "  $0 allow <port> [tcp|udp]"
        echo "  $0 deny <port> [tcp|udp]"
        echo "  $0 delete <port> [tcp|udp]"
        echo "  $0 allow-ip <ip>"
        echo "  $0 deny-ip <ip>"
        echo "  $0 reset"
        exit 1
        ;;
esac
