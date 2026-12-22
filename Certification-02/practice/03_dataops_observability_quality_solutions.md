# Solutions — Cert 2 Module 3: DataOps (Terraform), CloudWatch, & Great Expectations

## Beginner Solutions
1. `init` downloads providers and initializes backend; `plan` computes the execution diff without changing resources; `apply` executes the plan.
2. `bucket` stores `terraform.tfstate` remotely; `dynamodb_table` provides distributed state locking.
3. The metric must breach the threshold for **2 consecutive 60-second periods** (2 minutes) before triggering `ALARM`.
4. Splits the `trips` table asset into logical batches—one per distinct `vendor_id`.
5. `validator.expect_column_values_to_not_be_null(column="fare_amount")` and `validator.expect_column_values_to_be_between(column="fare_amount", min_value=0, max_value=5000)`.

## Intermediate Solutions
1. Prevents Terraform from printing the plaintext DB password in CLI stdout/logs.
2. `database` was defined as a managed `resource "aws_db_instance" "database"`, not a `data` source—referencing `data.aws_db_instance.database` fails unless a `data` block exists.
3. ```hcl
   variable "environment" {
     type = string
     validation {
       condition     = contains(["dev", "staging", "prod"], var.environment)
       error_message = "Must be dev, staging, or prod."
     }
   }
   ```
4. So every vendor batch (`batches`) is validated independently and reported per-batch in Data Docs.
5. Use `resource "aws_cloudwatch_metric_alarm" "rds_cpu"` with `comparison_operator = "GreaterThanThreshold"`, `evaluation_periods = 2`, `metric_name = "CPUUtilization"`, `namespace = "AWS/RDS"`, `period = 60`, `statistic = "Maximum"`, `threshold = 20`, `alarm_actions = [aws_sns_topic.alerts.arn]`.

## Advanced Solutions
1. Run `terraform plan` to see the exact diff against state; either `terraform apply` to revert the Console change back to IaC, or `terraform apply -refresh-only` if the manual change should be adopted into state (followed by updating `.tf` files).
2. Use `validator.expect_column_pair_values_a_to_be_greater_than_b(column_A="dropoff_datetime", column_B="pickup_datetime", or_equal=True)`.
3. PR job: `fmt -check` -> `validate` -> `plan` (comment diff on PR); Merge to `main`: environment protection rule requiring reviewer approval before `apply`.

## Real-World Challenges
1. **Quarantine:** Inspect `checkpoint_result.run_results` per `batch_request` (`vendor_id`); route passing vendor batches to Gold and failing vendor batches to a Quarantine S3 prefix + SNS alert.
2. **Alert Fatigue:** Raise `threshold` to `80%`, increase `evaluation_periods = 5`, or use a **CloudWatch Composite Alarm** (`CPU > 80% AND FreeableMemory < 200MB`) or Anomaly Detection bands.

## Mini-Project Solution Outline
Read the parquet/synthetic rows, run boolean masks for each expectation, compute `success_percent`, and write a structured `quality_report.json` with `status: "PASSED" | "FAILED"`.
