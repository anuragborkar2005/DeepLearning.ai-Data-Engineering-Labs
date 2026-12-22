# C2-W4-Lab1: Airflow 101 — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w4-lab1](../../../c2-w4-lab1/C2_W4_Lab_1_Airflow_101.md) (preserved untouched)
- **Completed file:** [src/user_sessions.py](src/user_sessions.py) — all 9 exercises completed, including the Section 5 `/sessions` endpoint fix (replacing `/platform_sessions`).

## Validation Status
| Component | Status | Method |
|---|---|---|
| `src/user_sessions.py` | Tested (syntax) | `python3 -m py_compile` passed |
| Live Airflow DAG execution | Untested locally | Requires Apache Airflow environment, S3 bucket (`RAW_DATA_BUCKET`), and `API_ENDPOINT` |

## Execution Instructions
1. Replace `<RAW-DATA-BUCKET>` and `<API_ENDPOINT>` in `src/user_sessions.py` with your lab values.
2. Copy to Airflow `dags/` folder and trigger `user_sessions` in the Airflow UI.

## Expected Output
- `get_new_users` and `get_sessions` fetch daily JSON data and write to S3; `join_data` merges them; `transform_data` aggregates per-user session metrics; `save_to_s3` writes final output.
