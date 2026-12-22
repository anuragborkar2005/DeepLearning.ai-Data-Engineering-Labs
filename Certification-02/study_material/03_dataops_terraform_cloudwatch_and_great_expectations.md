# Certification 02 — Module 3: DataOps (Terraform), Observability (CloudWatch), & Data Quality (Great Expectations)

> **Linked Labs & Assignment:**
> - [c2-w3-lab1 (Terraform)](../completed/c2-w3-lab1/EXECUTION_AND_VALIDATION.md)
> - [c2-w3-lab2 (CloudWatch)](../completed/c2-w3-lab2/EXECUTION_AND_VALIDATION.md)
> - [c2-w3-assignment (Great Expectations)](../completed/c2-w3-assignment/EXECUTION_AND_VALIDATION.md)

---

## Concept 1: Infrastructure as Code (Terraform), CloudWatch Monitoring, & Great Expectations

### 1. Basic Explanation
Production data platforms require three operational pillars:
1. **DataOps / IaC (Terraform):** Reproducible, version-controlled cloud infrastructure using modules, remote state (S3), and state locking (DynamoDB).
2. **Observability (CloudWatch + SNS):** Dashboards and metric alarms that page engineers when CPU/memory/latency cross thresholds.
3. **Data Quality (Great Expectations):** Automated assertions ("Expectations") on tables/DataFrames before bad data corrupts downstream ML models or dashboards.

### 2. Detailed Technical Explanation
- **Terraform State & Locking:** `backend "s3"` stores `terraform.tfstate` centrally; `dynamodb_table` acquires a distributed lock during `plan`/`apply` to prevent concurrent state corruption.
- **CloudWatch Alarms:** Evaluates a metric (e.g., `AWS/RDS` `CPUUtilization`, `Maximum`) over `period` (60s) for `evaluation-periods` (2 consecutive minutes) against `threshold` (`> 20%`), publishing state transitions to an **SNS Topic** (`--alarm-actions`).
- **Great Expectations (GX) Workflow:**
  1. **Data Source & Asset:** Connect to SQL/Pandas (`trips` table).
  2. **Splitter & Batch Request:** Split data (e.g., `add_splitter_column_value("vendor_id")`) to validate per-vendor batches.
  3. **Expectation Suite & Validator:** Define rules (`expect_column_values_to_not_be_null`, `expect_column_values_to_be_between`).
  4. **Checkpoint & Data Docs:** Run validations across all batches and generate HTML quality reports.

### 3. Internal Working
- **Terraform DAG:** Terraform builds a dependency graph from resource references (`aws_db_instance.database.id`) and explicit `depends_on`, executing independent resources in parallel.
- **GX Validator:** Translates Python expectation calls into SQL `SELECT COUNT(*)` / `MIN` / `MAX` pushdown queries on RDS—avoiding pulling the entire table into Python memory.

### 4. Architecture and Diagrams
```mermaid
flowchart TB
    TF["Terraform (S3 State + DynamoDB Lock)"] -->|Provisions| Infra["VPC + Bastion EC2 + RDS MySQL/PG"]
    Infra -->|Metrics| CW["CloudWatch Dashboard & CPU Alarms"]
    CW -->|Threshold Breached| SNS["SNS Email Notification"]
    Infra -->|SQL Pushdown| GX["Great Expectations Checkpoint"]
    GX --> Docs["HTML Data Docs (Pass/Fail)"]
```

### 5. Real-World Applications
- Multi-environment data platform deployments (`dev`/`staging`/`prod`) via Terraform modules.
- Automated data-quality gates blocking corrupted taxi/payment batches before warehouse ingestion.

### 6. Complete Code Examples
**Great Expectations Checkpoint Setup (`c2-w3-assignment`):**
```python
trips.add_splitter_column_value("vendor_id")
batch_request = trips.build_batch_request()
batches = trips.get_batch_list_from_batch_request(batch_request)

context.add_or_update_expectation_suite(expectation_suite_name=expectation_suite_name)
validator = context.get_validator(
    batch_request_list=batch_request_list,
    expectation_suite_name=expectation_suite_name,
)
validator.expect_column_values_to_not_be_null(column="pickup_datetime")
validator.expect_column_values_to_not_be_null(column="passenger_count")
validator.expect_column_values_to_be_between(column="congestion_surcharge", min_value=0, max_value=1000)

validations = [
    {"batch_request": batch.batch_request, "expectation_suite_name": expectation_suite_name}
    for batch in batches
]
context.add_or_update_checkpoint(checkpoint=checkpoint)
```

### 7. Line-by-Line Explanation of Important Code
- `add_splitter_column_value("vendor_id")`: Partitions the SQL asset logically by `vendor_id` so each vendor is validated independently.
- `expect_column_values_to_be_between(..., min_value=0, max_value=1000)`: Catches negative surcharges or sensor/entry outliers.
- `validations = [{"batch_request": batch.batch_request, ...} for batch in batches]`: Pairs every vendor batch with the shared expectation suite for the Checkpoint run.

### 8. Execution Instructions
- **Terraform:** See [c2-w3-lab1](../completed/c2-w3-lab1/EXECUTION_AND_VALIDATION.md) and [c2-w3-lab2](../completed/c2-w3-lab2/EXECUTION_AND_VALIDATION.md).
- **Great Expectations:** Open [C2_W3_Assignment_completed.ipynb](../completed/c2-w3-assignment/C2_W3_Assignment_completed.ipynb) after `source scripts/setup.sh`.

### 9. Expected Output
- Terraform provisions Bastion EC2, RDS, CloudWatch Dashboard, and SNS-backed alarms.
- GX Checkpoint outputs validation status per `vendor_id` and builds Data Docs.

### 10. Common Errors and Debugging
- **`Error: Reference to undeclared resource data.aws_db_instance.database`:** Fixed in our completed `c2-w3-lab2/terraform/modules/bastion_host/outputs.tf` by referencing `aws_db_instance.database.id` and restoring `rds.tf`.
- **Terraform State Lock Error:** Previous `apply` crashed leaving a lock in DynamoDB; inspect carefully before running `terraform force-unlock <LOCK_ID>`.

### 11. Best Practices
- Never commit `terraform.tfstate` or `*.tfvars` containing secrets to Git.
- Always use `sensitive = true` on password outputs (`db_master_password`).
- Run GX Checkpoints **before** downstream ML training or warehouse publishing (Circuit Breaker pattern).

### 12. Security and Performance Considerations
- **Security:** Encrypt Terraform S3 state bucket with SSE-KMS and enable versioning.
- **Performance:** Use GX SQL splitters rather than loading millions of rows into Pandas for validation.

### 13. Interview Questions and Answers
1. **Q: Why use a DynamoDB table with Terraform's S3 backend?**
   - **A:** S3 provides remote state storage, while DynamoDB provides atomic distributed locking so two engineers/CI jobs cannot run `terraform apply` simultaneously and corrupt state.
2. **Q: What is the difference between an Expectation Suite and a Checkpoint in Great Expectations?**
   - **A:** An Expectation Suite defines *what* rules data must satisfy; a Checkpoint bundles one or more `(batch_request, expectation_suite)` pairs with actions (like generating Data Docs or sending Slack alerts) to execute validation.
