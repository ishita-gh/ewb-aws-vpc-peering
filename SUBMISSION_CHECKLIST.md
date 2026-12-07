# Student Deliverables & Cleanup Checklist

## Report PDF Requirements (`IshitaDixit_EWB_VPC_Peering.pdf`)
* [ ] **Cover page:** Your name, batch, project title, AWS Region (e.g., `ap-south-1`), and completion date.
* [ ] **Architecture & Inventory:** Architecture diagram plus actual VPC, subnet, route table, instance, and peering IDs along with private IPs.
* [ ] **Subnets & Route Tables:** Subnet CIDRs and all three route tables (`ewb-rt-a-public`, `ewb-rt-a-private`, `ewb-rt-b-private`) including explicit subnet associations.
* [ ] **Peering & Security Groups:** Active `ewb-a-b-peer` connection details and inbound rules for `ewb-sg-bastion`, `ewb-sg-app-a`, and `ewb-sg-app-b`.
* [ ] **Test Evidence (Labeled Screenshots / Terminal Output):**
  1. Baseline `ping -c 4 10.20.1.10` from `ewb-app-a` before peering/routes (no replies).
  2. Forward ping (`10.20.1.10` from `ewb-app-a`) and reverse ping (`10.10.2.10` from `ewb-app-b`) after peering and routes (4 replies, 0% packet loss).
  3. SSH to `ewb-app-b` via bastion (`ssh ewb-app-b`).
  4. Controlled failure (remove ICMP Echo request from `10.10.2.10/32` on `ewb-sg-app-b`, verify ping stops) and recovery (restore rule, verify ping resumes).
* [ ] **Explanations & Cleanup:** Short explanation of forward and return paths, what you learned, and cleanup verification.
* [ ] **Sanitization:** Confirm **no** private keys (`.pem`), passwords, or access tokens are included, and **no** public IPs are assigned to `ewb-app-a` or `ewb-app-b`.

## Cleanup Order (After Saving All Evidence)
1. **Compute & Credentials:** Terminate `ewb-bastion`, `ewb-app-a`, and `ewb-app-b`; confirm EBS volumes are deleted (and remove any leftover snapshots/volumes or Elastic IPs). Remove unused key pair / local `.pem` if no longer needed.
2. **Peering & Networking:** Delete peer routes and `ewb-a-b-peer`; delete lab security groups after ENIs detach; disassociate subnets and delete lab subnets and custom route tables; detach and delete `ewb-igw-a`; delete `ewb-vpc-a` and `ewb-vpc-b`.
3. **Verification:** Filter resources by `Project = EWB-VPC-Peering` in your lab Region and check Billing to confirm no lingering charges.
