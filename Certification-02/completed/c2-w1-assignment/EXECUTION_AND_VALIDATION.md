# C2-W1-Assignment: Troubleshooting Database Connectivity on AWS — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w1-assignment](../../../c2-w1-assignment/C2_W1_Assignment.md) (preserved untouched)
- **Files:**
  - `sql/ratings_table_ddl.sql` — Complete DDL for `ratings_training`.
  - `sql/copy_data.sql` — Complete `\copy` command to load `ratings_ml_training_dataset.csv`.
  - `scratchpad.txt` — Contains RDS endpoint `de-c2w1a1-rds.cmn8u6s40i2a.us-east-1.rds.amazonaws.com`.

## Validation Status
| Component | Status | Method |
|---|---|---|
| `ratings_table_ddl.sql` & `copy_data.sql` | Verified by inspection | Standard PostgreSQL DDL + `psql \copy` syntax |
| AWS EC2 / RDS / S3 troubleshooting | Untested locally | Requires live AWS sandbox with VPC/SG/S3 bucket policy |

## Execution Instructions (AWS Sandbox)
1. Diagnose and fix S3 bucket policy (`s3:GetObject` / `s3:ListBucket` access) and download `scripts/download_from_s3.py` on the EC2 instance.
2. Troubleshoot Security Group inbound rules (`5432` PostgreSQL from EC2 SG) and VPC connectivity to RDS (`de-c2w1a1-rds`).
3. Connect via `psql` and run `sql/ratings_table_ddl.sql` followed by `sql/copy_data.sql`.

## Expected Output
- `download_from_s3.py` successfully fetches `data/ratings_ml_training_dataset.csv` from S3.
- `psql` creates `ratings_training` and loads all rows via `\copy`.
