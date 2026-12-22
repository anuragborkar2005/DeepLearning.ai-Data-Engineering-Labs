# Practice Exercises — Cert 2 Module 3: DataOps (Terraform), CloudWatch, & Great Expectations

> **Solutions:** [03_dataops_observability_quality_solutions.md](03_dataops_observability_quality_solutions.md)

## Beginner Exercises (5)
1. What are the roles of `terraform init`, `terraform plan`, and `terraform apply`?
2. Why does `c2-w3-lab1/terraform/backend.tf` specify both `bucket` and `dynamodb_table`?
3. In `c2-w3-lab2/terraform/modules/monitoring/cloudwatch.tf`, what does `--evaluation-periods 2` with `--period 60` mean?
4. In Great Expectations (`c2-w3-assignment`), what does `trips.add_splitter_column_value("vendor_id")` do?
5. Write an expectation checking that `fare_amount` is never null and is between `0` and `5000`.

## Intermediate Exercises (5)
1. Explain why `db_master_password` output in `c2-w3-lab1` sets `sensitive = true`.
2. In `c2-w3-lab2`, why did `outputs.tf` fail when referencing `data.aws_db_instance.database.id` instead of `aws_db_instance.database.id`?
3. Write a Terraform `variable` block with a `validation` rule ensuring `environment` is one of `"dev"`, `"staging"`, or `"prod"`.
4. In Great Expectations, why do we pass a list of `{"batch_request": ..., "expectation_suite_name": ...}` to a Checkpoint instead of validating only one batch?
5. Write a Terraform `aws_cloudwatch_metric_alarm` resource in native HCL (replacing the `null_resource` local-exec CLI call in `cloudwatch.tf`).

## Advanced Exercises (3)
1. **Terraform Drift Detection:** Someone manually changed an RDS Security Group rule in the AWS Console. How do you detect and remediate this drift safely using `terraform plan -refresh-only` / `apply`?
2. **Custom GX Expectation:** Design a Great Expectations rule (or SQL/Pandas check) ensuring `dropoff_datetime >= pickup_datetime` across all rows.
3. **CI/CD DataOps Pipeline:** Design a GitHub Actions workflow that runs `terraform fmt -check`, `terraform validate`, `tflint`, and `terraform plan` on PRs, and `terraform apply` only on `main` with manual approval.

## Real-World Engineering Challenges (2)
1. **Corrupted Vendor Feed:** Vendor 2 starts sending `passenger_count = -5` and `congestion_surcharge = 999999`, while Vendor 1's data is clean. How does `add_splitter_column_value("vendor_id")` + GX Checkpoint let you quarantine Vendor 2 without blocking Vendor 1?
2. **Alert Fatigue:** Your RDS CPU alarm (`threshold = 20%`) pages on-call engineers 15 times a night during legitimate nightly ETL jobs. How do you tune CloudWatch alarms and composite alarms to eliminate false positives?

## Mini-Project (1)
Create a local Python data quality validator script (`quality_gate.py`) that reads `c2-w4-assignment/data/work_zone/data_science_project/train.parquet` (using `pandas` or `pyarrow` if available, or CSV/JSON synthetic data), validates:
1. Non-null `passenger_count` and `distance`.
2. `passenger_count` in `[1, 6]`.
3. `trip_duration > 0`.
Outputs a JSON Data Docs summary (`pass`/`fail` counts and offending row indices).
