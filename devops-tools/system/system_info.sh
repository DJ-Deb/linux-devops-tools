#!/bin/bash

echo "=========================================="
echo "          SYSTEM INFORMATION"
echo "=========================================="

# Operating System
echo -e "\n[OS INFORMATION]"
if [ -f /etc/os-release ]; then
    source /etc/os-release
    echo "OS Name       : $NAME"
    echo "OS Version    : $VERSION"
    echo "OS ID         : $ID"
else
    echo "OS Information: Not available"
fi

# Kernel Information
echo -e "\n[KERNEL INFORMATION]"
echo "Kernel        : $(uname -s)"
echo "Kernel Release: $(uname -r)"
echo "Kernel Version: $(uname -v)"

# Hostname
echo -e "\n[HOST INFORMATION]"
echo "Hostname      : $(hostname)"
echo "FQDN          : $(hostname -f 2>/dev/null || hostname)"

# Architecture
echo -e "\n[ARCHITECTURE]"
echo "Architecture  : $(uname -m)"
echo "CPU Type      : $(lscpu | grep -m 1 'Model name' | cut -d ':' -f 2 | xargs)"

echo "=========================================="
echo "       INFORMATION COMPLETED"
echo "=========================================="
