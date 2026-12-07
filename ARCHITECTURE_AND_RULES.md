# Architecture, Route Tables, and Security Group Rules

## Topology Summary
* **VPC A (`ewb-vpc-a`, `10.10.0.0/16`)**: Contains a public subnet (`ewb-a-public`, `10.10.1.0/24`) attached to an Internet Gateway (`ewb-igw-a`) hosting `ewb-bastion` (`10.10.1.10` + public IPv4), and a private subnet (`ewb-a-private`, `10.10.2.0/24`) hosting `ewb-app-a` (`10.10.2.10`, no public IPv4).
* **VPC B (`ewb-vpc-b`, `10.20.0.0/16`)**: Contains a private subnet (`ewb-b-private`, `10.20.1.0/24`) hosting `ewb-app-b` (`10.20.1.10`, no public IPv4). No Internet Gateway is attached to VPC B.
* **Peering Connection (`ewb-a-b-peer`, `pcx-...`)**: Connects `ewb-vpc-a` (Requester) and `ewb-vpc-b` (Accepter) in Active state within the same account and Region.

## Route Tables & Subnet Associations

### 1. `ewb-rt-a-private` (Associated with `ewb-a-private`)
| Destination | Target | Purpose |
| :--- | :--- | :--- |
| `10.10.0.0/16` | `local` | Default local routing within VPC A |
| `10.20.0.0/16` | `pcx-ID` | Forward path from `ewb-a-private` to VPC B |

### 2. `ewb-rt-b-private` (Associated with `ewb-b-private`)
| Destination | Target | Purpose |
| :--- | :--- | :--- |
| `10.20.0.0/16` | `local` | Default local routing within VPC B |
| `10.10.0.0/16` | `pcx-ID` | Return path from VPC B back to VPC A |

### 3. `ewb-rt-a-public` (Associated with `ewb-a-public`)
| Destination | Target | Purpose |
| :--- | :--- | :--- |
| `10.10.0.0/16` | `local` | Bastion access to local VPC A resources (e.g., `ewb-app-a`) |
| `0.0.0.0/0` | `igw-ID` | Internet access for `ewb-bastion` |
| `10.20.0.0/16` | `pcx-ID` | Allows `ewb-bastion` (`10.10.1.10`) to reach `ewb-app-b` (`10.20.1.10`) during SSH Proxy Jump |

> **Longest Prefix Match:** Because `10.20.0.0/16` (`pcx-ID`) is more specific than `0.0.0.0/0` (`igw-ID`), traffic destined for VPC B uses the peering connection rather than the Internet Gateway.

## Inbound Security Group Rules
*(Outbound rules use the default allow-all rule in this lab; AWS Security Groups are stateful, and Network ACLs remain default allow-all.)*

| Security Group | VPC | Type / Port | Source |
| :--- | :--- | :--- | :--- |
| `ewb-sg-bastion` | VPC A | SSH / TCP `22` | `<Your Current Public IPv4>/32` |
| `ewb-sg-app-a` | VPC A | SSH / TCP `22` | `10.10.1.10/32` (`ewb-bastion` private IP) |
| `ewb-sg-app-a` | VPC A | Custom ICMP - IPv4 (Echo request, Type 8, Code 0) | `10.20.1.10/32` (`ewb-app-b` private IP) |
| `ewb-sg-app-b` | VPC B | SSH / TCP `22` | `10.10.1.10/32` (`ewb-bastion` private IP) |
| `ewb-sg-app-b` | VPC B | Custom ICMP - IPv4 (Echo request, Type 8, Code 0) | `10.10.2.10/32` (`ewb-app-a` private IP) |
