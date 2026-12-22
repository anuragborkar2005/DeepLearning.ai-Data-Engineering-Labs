# C1-W2: Data Engineering Lifecycle & Batch ETL — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c1-w2](../../../c1-w2/C1_W2_Assignment.md) (preserved untouched)
- **Completed fixes:** [glue_job.py](terraform/assets/glue_job.py)
  1. Added `"customers": customers` to `fact_orders` `sparkSqlQuery` `mapping` dict (lines 179–185) so `left join customers using (customerNumber)` does not rely implicitly on an earlier Spark temp view.
  2. Fixed typo `transformation_ctx="productslines"` -> `"productlines"` (line 77).
- **Dashboard:** [C1_W2_Dashboard.ipynb](../../../c1-w2/C1_W2_Dashboard.ipynb) — all 4 code cells are complete.

## Validation Status
| Component | Status | Method |
|---|---|---|
| `glue_job.py` | Tested (syntax) | `python3 -m py_compile` passed |
| Terraform (`c1-w2/terraform/`) | Untested against live AWS | Requires `scripts/setup.sh` + AWS sandbox credentials |
| `C1_W2_Dashboard.ipynb` | Untested against live Athena | Requires Glue job output in S3 + Athena database |

## Execution Instructions (AWS Sandbox)
1. **Configure environment & backend:**
   ```bash
   cd c1-w2
   source scripts/setup.sh
   ```
2. **Deploy Glue & IAM infrastructure:**
   ```bash
   cd terraform
   terraform init
   terraform plan
   terraform apply -auto-approve
   ```
3. **Run Glue ETL Job & Crawler:**
   ```bash
   aws glue start-job-run --job-name de-c1w2-etl-job
   aws glue start-crawler --name de-c1w2-s3-crawler
   ```
4. **Run Dashboard:** Open `C1_W2_Dashboard.ipynb`, select the Python kernel, and run all cells.

## Expected Output
- S3 Gold bucket contains Parquet datasets for `dim_customers/`, `dim_products/`, `dim_locations/`, and `fact_orders/`.
- AWS Glue Data Catalog database `de-c1w2-analytics-db` lists the 4 tables.
- `C1_W2_Dashboard.ipynb` renders interactive category/date charts via `awswrangler`, `seaborn`, and `ipywidgets`.
