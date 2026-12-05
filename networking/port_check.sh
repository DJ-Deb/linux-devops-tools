#!/bin/bash

PORT=$1

# Validate input
if [[ -z "$PORT" ]]; then
    echo "Usage: $0 <port>"
    exit 1
fi

if ! [[ "$PORT" =~ ^[0-9]+$ ]] || (( PORT < 1 || PORT > 65535 )); then
    echo "ERROR: Invalid port number: $PORT"
    exit 1
fi

# Check whether port is listening
if ss -lnt | awk '{print $4}' | grep -Eq "[:.]${PORT}$"; then
    echo "SUCCESS: Port $PORT is LISTENING"
    exit 0
else
    echo "WARNING: Port $PORT is NOT LISTENING"
    exit 2
fi
