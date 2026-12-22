# C1-W4: End-to-End Batch & Streaming ML Pipelines — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c1-w4](../../../c1-w4/C1_W4_Assignment.md) (preserved untouched)
- **Completed & fixed files:**
  1. [terraform/main.tf](terraform/main.tf) — Uncommented `module "etl"`, `module "vector_db"`, and `module "streaming_inference"`.
  2. [terraform/outputs.tf](terraform/outputs.tf) — Uncommented all ETL, Vector DB, and Streaming Inference outputs.
  3. [terraform/modules/etl/network.tf](terraform/modules/etl/network.tf) — Added missing `data "aws_subnet" "public_a"` and `data "aws_security_group" "db_sg"` referenced by `modules/etl/glue.tf`.
  4. [terraform/assets/transformation_lambda/main.py](terraform/assets/transformation_lambda/main.py) — Fixed runtime `TypeError` bug (`base64.b64encode(...).decode("utf-8")`) and completed `get_item_from_item` docstring.
  5. [test_transformation_lambda.py](test_transformation_lambda.py) — Added unit test verifying JSON-serializable Firehose record output.

## Validation Status
| Component | Status | Method |
|---|---|---|
| `de-c1-w4-etl-job.py` & `transformation_lambda/main.py` | Tested (syntax + unit test) | `python3 -m py_compile` & `test_transformation_lambda.py` (1 test passed, mocked `urllib3`) |
| `terraform/` | Partially checked | `backend.tf` requires `scripts/setup.sh` to populate `<terraform_state_bucket>` before `terraform init/validate` |
| `sql/embeddings.sql` | Untested against live RDS | Requires `<BUCKET_NAME>` replacement and `de-c1w4-vector-db` |

## Execution Instructions (AWS Sandbox)
1. **Setup & Terraform:**
   ```bash
   cd c1-w4
   source ./scripts/setup.sh
   cd terraform
   terraform init && terraform apply -auto-approve
   ```
2. **Run Batch ETL:**
   ```bash
   aws glue start-job-run --job-name de-c1-w4-etl-job
   ```
3. **Import Embeddings into pgvector RDS:**
   - Replace `<BUCKET_NAME>` in `sql/embeddings.sql` with your S3 data lake bucket, then run via `psql`.
4. **Configure `de-c1w4-model-inference` Lambda env vars:**
   - Set `VECTOR_DB_HOST`, `VECTOR_DB_USER`, `VECTOR_DB_PASSWORD`.
5. **Verify Streaming Pipeline:**
   - Kinesis -> Firehose (`de-c1w4-delivery-stream`) -> Transformation Lambda -> S3 recommendations bucket.

## Expected Output
- `s3://<datalake>/ratings_ml_training/` contains partitioned Parquet training data.
- `item_emb` and `user_emb` tables in PostgreSQL contain imported vector embeddings.
- S3 recommendations bucket receives JSON records enriched with `recommended_items` and `similar_items`.
