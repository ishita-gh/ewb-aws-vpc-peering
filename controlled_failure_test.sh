#!/usr/bin/env bash
set -euo pipefail

# Controlled Failure & Recovery Helper for EWB VPC Peering Lab
# Target peer IP from ewb-app-a -> ewb-app-b: 10.20.1.10

PEER_APP_B_IP="${1:-10.20.1.10}"

cat <<EOF
====================================================================
CONTROLLED FAILURE & RECOVERY PROCEDURE
====================================================================
1. BEFORE removing the rule:
   Run on ewb-app-a:
     ping -c 4 ${PEER_APP_B_IP}
   Expected: 4 replies, 0% packet loss.

2. IN AWS CONSOLE (Security Group: ewb-sg-app-b):
   Temporarily REMOVE ONLY the inbound rule:
     Type: Custom ICMP - IPv4 | Echo request (Type 8, Code 0)
     Source: 10.10.2.10/32
   (Keep the SSH TCP/22 rule from 10.10.1.10/32 in place.)

3. DURING CONTROLLED FAILURE:
   Run on ewb-app-a:
     ping -c 4 ${PEER_APP_B_IP}
   Expected: 100% packet loss / no echo replies because ewb-sg-app-b
   blocks inbound ICMP Echo request from App-A (10.10.2.10/32).

4. RESTORE RULE:
   Re-add the exact inbound ICMP Echo request rule on ewb-sg-app-b:
     Type: Custom ICMP - IPv4 | Echo request (Type 8, Code 0)
     Source: 10.10.2.10/32

5. AFTER RECOVERY:
   Run on ewb-app-a:
     ping -c 4 ${PEER_APP_B_IP}
   Expected: Replies resume (4 replies, 0% packet loss).
====================================================================
EOF
