#!/usr/bin/env bash
set -euo pipefail

# Run this script INSIDE a private instance (ewb-app-a or ewb-app-b)
# Usage: ./verify_peering.sh <PEER_PRIVATE_IP>
# Example on ewb-app-a: ./verify_peering.sh 10.20.1.10
# Example on ewb-app-b: ./verify_peering.sh 10.10.2.10

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <PEER_PRIVATE_IP>"
    exit 1
fi

PEER_IP="$1"

echo "=== Host Identification ==="
echo -n "Hostname: "
hostname
echo -n "IP Addresses: "
hostname -I

echo ""
echo "=== ICMP Connectivity Test to ${PEER_IP} ==="
ping -c 4 "${PEER_IP}"
