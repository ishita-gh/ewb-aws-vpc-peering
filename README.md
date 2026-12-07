# EWB AWS VPC Peering Lab Project

## Overview
This project implements a private **Amazon VPC Peering** topology connecting two non-overlapping Virtual Private Clouds (**VPC A** and **VPC B**) with a single public bastion host (**Jump Host**) in VPC A for SSH administration via **Proxy Jump**. Neither application workload (`ewb-app-a` or `ewb-app-b`) has a public IPv4 address or direct internet gateway route.

## Network & IP Address Plan
| Resource / Name Tag | VPC / Subnet | IPv4 CIDR / Address | Notes |
| :--- | :--- | :--- | :--- |
| `ewb-vpc-a` | VPC A | `10.10.0.0/16` | Has Internet Gateway (`ewb-igw-a`) |
| `ewb-a-public` | VPC A / Public Subnet | `10.10.1.0/24` | Explicit route `0.0.0.0/0 -> igw-ID` |
| `ewb-a-private` | VPC A / Private Subnet | `10.10.2.0/24` | Local + peer route (`10.20.0.0/16 -> pcx-ID`) |
| `ewb-vpc-b` | VPC B | `10.20.0.0/16` | No Internet Gateway |
| `ewb-b-private` | VPC B / Private Subnet | `10.20.1.0/24` | Local + peer route (`10.10.0.0/16 -> pcx-ID`) |
| `ewb-bastion` | `ewb-a-public` | `10.10.1.10` + Public IPv4 | Auto-assign Public IP enabled |
| `ewb-app-a` | `ewb-a-private` | `10.10.2.10` (No Public IP) | Private workload in VPC A |
| `ewb-app-b` | `ewb-b-private` | `10.20.1.10` (No Public IP) | Private workload in VPC B |

**Required Resource Tags:**
* `Project = EWB-VPC-Peering`
* `Student = Ishita Dixit`

## Repository Contents
* `ssh/config.example` — Template for `~/.ssh/config` using `ProxyJump` through `ewb-bastion`.
* `scripts/verify_peering.sh` — Helper script to run host identification and 4-packet ICMP checks (`ping -c 4`) inside `ewb-app-a` and `ewb-app-b`.
* `scripts/controlled_failure_test.sh` — Guided steps/commands for the controlled ICMP rule removal and restoration test.
* `docs/ARCHITECTURE_AND_RULES.md` — Route table entries, security group rules, and traffic flow explanation.
* `docs/VIVA_AND_TROUBLESHOOTING.md` — Answers to core viva questions and common troubleshooting steps.
* `docs/SUBMISSION_CHECKLIST.md` — Deliverables checklist (`YourName_EWB_VPC_Peering.pdf`) and cleanup steps.
