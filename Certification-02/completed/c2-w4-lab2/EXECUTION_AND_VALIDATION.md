# C2-W4-Lab2: Airflow 101 Best Practices — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w4-lab2](../../../c2-w4-lab2/C2_W4_Lab2_Airflow_Best_Practices.md) (preserved untouched)
- **Completed files:**
  - [src/simple_dag.py](src/simple_dag.py) — Exercises 1–8 completed (`schedule="@daily"`, Jinja `ds_format`, `SqlToS3Operator`, `Variable.get`, XCom push/pull, task dependencies).
  - [src/grouped_tasks_dag.py](src/grouped_tasks_dag.py) — Exercises 9–10 completed (`TaskGroup` dependencies & `s3_to_rds` operator chaining).

## Validation Status
| Component | Status | Method |
|---|---|---|
| `simple_dag.py` & `grouped_tasks_dag.py` | Tested (syntax) | `python3 -m py_compile` passed |
| Live Airflow DAG execution | Untested locally | Requires Airflow with AWS S3 & PostgreSQL connections + Airflow Variables |

## Execution Instructions
1. Configure Airflow Connection (`mysql_rds` / `postgres_rds`) and Airflow Variables (`bucket_name`, etc.).
2. Deploy `simple_dag.py` and `grouped_tasks_dag.py` to Airflow `dags/` and trigger in the UI.

## Expected Output
- `simple_dag` extracts DB table to S3, transforms & counts valid records via XCom, and writes metrics.
- `grouped_tasks_dag` groups extract/transform/load tasks cleanly in the Airflow Graph view.
