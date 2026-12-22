# Practice Exercises — Cert 2 Module 4: Apache Airflow Orchestration

> **Solutions:** [04_airflow_orchestration_solutions.md](04_airflow_orchestration_solutions.md)

## Beginner Exercises (5)
1. What does `catchup=False` do on an Airflow `@dag(...)` definition?
2. Write a dependency chain where `start` fans out to `extract_a` and `extract_b` in parallel, then joins at `transform`, then `load`.
3. Why did `c2-w4-lab1/src/user_sessions.py` fail with HTTP 404 before our fix, and how was it fixed?
4. What is the difference between an Airflow **Variable** and an Airflow **Connection**?
5. In `c2-w4-lab2/src/simple_dag.py`, what does `{{ macros.ds_format(ds, "%Y-%m-%d", "%Y/%m/%d") }}` evaluate to for `2026-12-11`?

## Intermediate Exercises (5)
1. Explain why `end_task` in `model_trip_duration_easy_destiny.py` uses `trigger_rule="none_failed_or_skipped"`.
2. Rewrite a classic `PythonOperator` + `xcom_push` / `xcom_pull` pair using the **TaskFlow API (`@task`)**.
3. Why should `Variable.get(...)` NOT be called at the top level (module scope) of a DAG file?
4. In `c2-w4-assignment/src/templates/generate_dags.py`, what does `protect_undefineds()` do and why is it essential for `{{ var.value.bucket_name }}`?
5. How do you test an Airflow DAG file's import and cycle-freedom without running tasks?

## Advanced Exercises (3)
1. **Dynamic Task Mapping (`.expand()`):** Instead of generating 50 separate DAG files for 50 vendors, how would you process all vendors dynamically inside a *single* DAG using Airflow 2.3+ `.expand()`?
2. **Idempotent Backfills:** Your `user_sessions` DAG failed for 3 days (`2026-12-08` to `2026-12-10`). How do you ensure `airflow dags backfill` overwrites partitions cleanly without duplicating rows?
3. **Sensor vs. Deferrable Operator:** Compare a standard `S3KeySensor(mode="poke")` vs. `S3KeySensor(deferrable=True)` on worker slot utilization and cost.

## Real-World Engineering Challenges (2)
1. **Scheduler CPU Spike:** Your Airflow environment has 200 DAGs, and the Scheduler CPU hits 100% because DAG files import `pandas`, `scipy`, and query RDS at module top level. Refactor the DAGs to fix this.
2. **Silent Model Degradation:** In `model_trip_duration_easy_destiny.py`, `RMSE < 500` passes even when `train.parquet` has only 3 rows (overfitting!). Add a Great Expectations `ExpectTableRowCountToBeBetween` check and a minimum R² check.

## Mini-Project (1)
Extend `c2-w4-assignment/src/templates/` by:
1. Adding a 4th vendor config `config_swift_rides.json` with a configurable `rmse_threshold` parameter (e.g., `450` instead of hardcoded `500`) in `template.py`.
2. Updating `generate_dags.py` (or a Python render script) to generate all 4 DAGs and verifying all 4 pass `python3 -m py_compile`.
