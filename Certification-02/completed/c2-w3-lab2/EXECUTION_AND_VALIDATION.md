# C2-W3-Lab2: Implementing Monitoring with Amazon CloudWatch — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w3-lab2](../../../c2-w3-lab2/C2_W3_Lab_2_CloudWatch.md) (preserved untouched)
- **Completed & fixed files:**
  1. [terraform/modules/bastion_host/rds.tf](terraform/modules/bastion_host/rds.tf) — Restored missing `rds.tf` defining `aws_db_subnet_group` and `aws_db_instance.database`.
  2. [terraform/modules/bastion_host/outputs.tf](terraform/modules/bastion_host/outputs.tf) — Fixed `rds_instance_id` output from broken `data.aws_db_instance.database.id` to `aws_db_instance.database.id`.
  3. [terraform/main.tf](terraform/main.tf) — Uncommented `module "monitoring"`.
  4. [terraform/modules/monitoring/cloudwatch.tf](terraform/modules/monitoring/cloudwatch.tf) — Uncommented all CloudWatch Dashboard, SNS Topic/Subscription, EC2 Alarm, and RDS CPU Alarm resources, and filled `evaluation-periods 2`, `metric-name CPUUtilization`, `period 60`, `threshold 20`.

## Validation Status
| Component | Status | Method |
|---|---|---|
| Terraform HCL & `cloudwatch.tf` | Untested against live AWS | Requires `scripts/setup.sh`, email variable, and AWS sandbox credentials |

## Execution Instructions (AWS Sandbox)
1. Set `notification_email` in `terraform/variables.tf` (or `-var="notification_email=you@example.com"`).
2. Populate `backend.tf` via `setup.sh`, then run `terraform init && terraform apply -auto-approve`.
3. Confirm the SNS subscription email, then inspect the CloudWatch Dashboard and Alarms.

## Expected Output
- CloudWatch Dashboard displays Bastion EC2 & RDS metrics.
- SNS email alerts trigger when Bastion or RDS CPU exceeds threshold (`20%` over `2` periods of `60s`).
