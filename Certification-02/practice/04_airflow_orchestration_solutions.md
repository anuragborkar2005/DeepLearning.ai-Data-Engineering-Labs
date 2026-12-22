# Solutions — Cert 2 Module 4: Apache Airflow Orchestration

## Beginner Solutions
1. Prevents Airflow from backfilling all historical intervals between `start_date` and today when the DAG is first unpaused.
2. `start >> [extract_a, extract_b] >> transform >> load`
3. It requested `/platform_sessions` instead of `/sessions`; changing the URL path to `/sessions` fixed the 404.
4. **Variables** store general key-value config (JSON/strings); **Connections** store typed credentials/hosts/ports (encrypted in Metadata DB) for external systems.
5. `2026/12/11`.

## Intermediate Solutions
1. After `BranchPythonOperator`, one branch (`deploy` or `notify`) is `skipped`. Default `all_success` would skip `end_task`; `none_failed_or_skipped` runs `end_task` as long as the chosen branch succeeded.
2. Return the value from `@task def train(): return performance` and pass `perf = train()` directly into `@task.branch def is_deployable(perf): ...`.
3. The Airflow Scheduler parses every DAG file every ~30 seconds; top-level `Variable.get()` opens a Metadata DB connection on every parse cycle, causing DB exhaustion. Use `{{ var.value.* }}` or call `Variable.get()` inside the task.
4. Wraps undefined Jinja expressions like `{{ var.value.bucket_name }}` in `{% raw %}...{% endraw %}` so build-time Jinja2 leaves them intact for Airflow runtime rendering.
5. Run `python3 your_dag.py` (checks imports/syntax/DAG validation) or `DagBag().process_file(...)` in pytest asserting `len(dagbag.import_errors) == 0`.

## Advanced Solutions
1. `@task def list_vendors(): return ["alitran", "easy_destiny", "to_my_place_ai"]` followed by `train_and_evaluate.expand(vendor_name=list_vendors())`.
2. Use `{{ ds }}` in S3 output keys (`s3://bucket/processed/dt={{ ds }}/`) with overwrite semantics, or `DELETE FROM table WHERE dt = '{{ ds }}'` before `INSERT`.
3. `mode="poke"` holds a worker slot sleeping; `deferrable=True` suspends the task in the lightweight **Triggerer** process, freeing the worker slot completely.

## Real-World Challenges
1. **Scheduler CPU:** Move heavy imports (`pandas`, `scipy`) *inside* `@task` functions (or use `ExternalPythonOperator`/ECS/Glue) and eliminate all top-level DB/API/Variable calls.
2. **Silent Degradation:** Add `gxe.ExpectTableRowCountToBeBetween(min_value=100, max_value=None)` to the `ExpectationSuite`, and check `model.rvalue ** 2 >= 0.5` alongside `performance < 500`.

## Mini-Project Solution Outline
Replace `500` in `template.py` with `{{ rmse_threshold }}`, add `"rmse_threshold": 500` (and `450` for `swift_rides`) to each `config_*.json`, render all 4 DAGs, and run `python3 -m py_compile src/dags/*.py`.
