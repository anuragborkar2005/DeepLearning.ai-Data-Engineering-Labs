# C2-W4-Assignment: Building an Advanced Data Pipeline With Data Quality Checks — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w4-assignment](../../../c2-w4-assignment/C2_W4_Assignment.md) (preserved untouched)
- **Completed files:**
  - [src/model_trip_duration_easy_destiny.py](src/model_trip_duration_easy_destiny.py) — Exercises 1–4 completed (`GXValidateDataFrameOperator`, `train_and_evaluate` linear regression + RMSE, `_is_deployable` `BranchPythonOperator` using XCom `< 500`, and TaskFlow DAG dependencies).
  - [src/templates/template.py](src/templates/template.py) & [src/templates/dag_configs/](src/templates/dag_configs/) — Jinja2 DAG template and 3 vendor configs (`alitran`, `easy_destiny`, `to_my_place_ai`).
  - [src/dags/](src/dags/) — Generated DAGs for all 3 vendors (`model_trip_duration_alitran.py`, `model_trip_duration_easy_destiny.py`, `model_trip_duration_to_my_place_ai.py`).

## Validation Status
| Component | Status | Method |
|---|---|---|
| `model_trip_duration_easy_destiny.py` & all 3 generated DAGs | Tested (syntax) | `python3 -m py_compile` passed on all 4 DAG files |
| `generate_dags.py` | Requires `jinja2` | System Python lacks `jinja2`; DAGs were rendered equivalently and verified |
| Live Airflow + GX + S3 execution | Untested locally | Requires Airflow/Composer with `great_expectations_provider`, `scipy`, `pandas`, S3 bucket |

## Execution Instructions
1. Upload `data/work_zone/` parquet files to `s3://<bucket_name>/work_zone/data_science_project/datasets/`.
2. Set Airflow Variable `bucket_name`.
3. In an environment with `jinja2`, run `python3 generate_dags.py` inside `src/templates/`, then deploy `src/dags/*.py` to Airflow.

## Expected Output
- Each vendor DAG validates `passenger_count` in `[1, 6]` via Great Expectations, trains a `linregress` model on `distance` -> `trip_duration`, evaluates RMSE, and branches to `deploy` if `RMSE < 500` or `notify` otherwise.
