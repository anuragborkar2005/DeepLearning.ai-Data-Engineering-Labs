# Execution & Validation — c3-w2-assignment (Data Lakehouse with Lake Formation & Iceberg)

## Completed Files
- [C3_W2_Assignment_completed.ipynb](C3_W2_Assignment_completed.ipynb)
- [terraform/](terraform/main.tf)

## Completions & Fixes Applied
- **Terraform (`main.tf`, `outputs.tf`):** Uncommented `transform_etl` and `alter_table` modules and their outputs.
- **Terraform (`modules/landing_etl/glue.tf`):** Completed `JDBC_CONNECTION_URL`, `USERNAME`, and `PASSWORD`.
- **Terraform (`modules/transform_etl/glue.tf`):** Completed `ratings_to_iceberg_job` arguments (`--job-language = "python"`, `--datalake-formats = "iceberg"`, `timeout = 7`, `number_of_workers = 2`).
- **Glue Scripts:**
  - `de_c3w2a1_batch_transform.py`: Completed `add_metadata()` (`"classic_models_mysql"`, `TimestampType()`) and `enforce_schema()` (`IntegerType`, `DoubleType`, `DateType`).
  - `de_c3w2a1_json_transform.py`: Completed `SqlQuery1` joining `ratings`, `products`, and `customers`.
  - `de_c3_w2a1_ratings_to_iceberg.py`: Completed `SqlQuery0` (`max(ingest_ts)`) and updated `SqlQuery1` `MERGE` to include `t1.ratingtimestamp = t2.ratingtimestamp`.
  - `de_c3w2a1_json_ingress.py`: Updated S3 path to `ratings_with_timestamp/`.

## Validation
- `python3 -m py_compile` passed on all Glue job scripts.
- Live Terraform apply, Glue jobs, Lake Formation, and Athena queries require the AWS lab environment.
