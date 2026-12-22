# C2-W3-Lab1: Implementing DataOps with Terraform — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w3-lab1](../../../c2-w3-lab1/C2_W3_Lab1_Terrafrom.md) (preserved untouched)
- **Completed files:** [terraform/](terraform/) — populated from `c2-w3-lab1/terraform_solution/` with all `variables.tf`, `network.tf`, `rds.tf`, `ec2.tf`, and `outputs.tf` definitions complete.

## Validation Status
| Component | Status | Method |
|---|---|---|
| Terraform HCL syntax | Untested against live AWS | Requires `terraform.tfvars` VPC/subnet IDs + `backend.tf` S3 state bucket & DynamoDB lock table |

## Execution Instructions (AWS Sandbox)
1. Update `terraform/backend.tf` and `terraform/terraform.tfvars` with your AWS sandbox state bucket, VPC ID, and subnet IDs.
2. Run:
   ```bash
   cd terraform
   terraform init
   terraform plan
   terraform apply -auto-approve
   ```
3. Destroy when finished: `terraform destroy -auto-approve`.

## Expected Output
- Provisions VPC data lookups, EC2 Bastion Host (`t3.nano` + generated TLS keypair), Security Groups, and RDS PostgreSQL instance (`db.t3.micro`).
- Outputs `bastion_host_dns`, `db_host`, `db_port`, and `db_master_username`.
