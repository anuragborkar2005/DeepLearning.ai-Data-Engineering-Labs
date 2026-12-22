# Certification 02 — Module 4: Workflow Orchestration with Apache Airflow

> **Linked Labs & Assignment:**
> - [c2-w4-lab1 (Airflow 101)](../completed/c2-w4-lab1/EXECUTION_AND_VALIDATION.md)
> - [c2-w4-lab2 (Airflow Best Practices)](../completed/c2-w4-lab2/EXECUTION_AND_VALIDATION.md)
> - [c2-w4-assignment (Advanced ML Pipeline + GX + Dynamic DAGs)](../completed/c2-w4-assignment/EXECUTION_AND_VALIDATION.md)

---

## Concept 1: Airflow DAGs, Best Practices (XCom, Variables, TaskGroups), & Dynamic DAG Generation

### 1. Basic Explanation
**Apache Airflow** orchestrates multi-step data pipelines as **DAGs (Directed Acyclic Graphs)** where each node is a **Task** (Python, SQL, S3, Great Expectations) and edges define execution dependencies (`>>`). In Week 4, you progress from basic Python/S3 DAGs (`c2-w4-lab1`) to production best practices (`c2-w4-lab2`: Jinja macros, Variables, XCom, `TaskGroup`) and finally an ML training pipeline with Great Expectations data quality checks, conditional branching (`BranchPythonOperator`), and **Jinja2 dynamic DAG generation** (`c2-w4-assignment`).

### 2. Detailed Technical Explanation
- **Core Airflow Components:**
  - **Scheduler:** Parses DAG files, evaluates schedules/dependencies, and queues task instances.
  - **Executor / Workers:** Executes queued tasks (LocalExecutor, CeleryExecutor, or KubernetesExecutor).
  - **Metadata DB:** Tracks DAG runs, task states, **Variables**, **Connections**, and **XComs**.
- **Best Practices (`c2-w4-lab2`):**
  - **Airflow Variables & Connections:** Store config/credentials outside code (`Variable.get("bucket_name")`, `sql_conn_id`).
  - **Jinja Templating (`{{ ds }}`, `{{ macros.ds_format(...) }}`, `{{ var.value.bucket_name }}`):** Evaluated at task runtime, enabling idempotent date-partitioned runs.
  - **XCom (`xcom_push` / `xcom_pull`):** Pass small metadata (e.g., `valid_records` count or model `performance` RMSE)—never large DataFrames.
  - **`TaskGroup`:** Visually organizes related tasks in the UI without SubDAG deadlocks.
- **Dynamic DAG Generation (`c2-w4-assignment`):** Instead of copy-pasting DAGs per vendor (`alitran`, `easy_destiny`, `to_my_place_ai`), maintain one `template.py` + JSON configs (`config_*.json`) and render DAGs via `generate_dags.py` using `protect_undefineds()` so Airflow runtime Jinja (`{{ var.value.bucket_name }}`) is preserved with `{% raw %}`.

### 3. Internal Working
1. **TaskFlow API (`@dag`, `@task`):** Automatically wraps Python functions into `PythonOperator`s and wires XCom returns between tasks.
2. **`BranchPythonOperator` (`_is_deployable`):** Pulls RMSE from `train_and_evaluate` via `ti.xcom_pull(task_ids="train_and_evaluate")`; returns `"deploy"` if `performance < 500` else `"notify"`. Downstream `end_task` uses `trigger_rule="none_failed_or_skipped"` so it runs regardless of which branch was skipped!

### 4. Architecture and Diagrams
```mermaid
flowchart LR
    Start["start_task"] --> GX["GXValidateDataFrameOperator (passenger_count 1..6)"]
    GX --> Train["@task train_and_evaluate (linregress -> RMSE via XCom)"]
    Train --> Branch{"BranchPythonOperator (_is_deployable)"}
    Branch -->|"RMSE < 500"| Deploy["@task deploy"]
    Branch -->|"RMSE >= 500"| Notify["@task notify"]
    Deploy --> End["end_task (trigger_rule=none_failed_or_skipped)"]
    Notify --> End
```

### 5. Real-World Applications
- Multi-tenant ML training pipelines (one template -> 50+ customer-specific DAGs).
- Daily ELT pipelines with data quality circuit breakers and Slack/email alerting.

### 6. Complete Code Examples
See [model_trip_duration_easy_destiny.py](../completed/c2-w4-assignment/src/model_trip_duration_easy_destiny.py) and [template.py](../completed/c2-w4-assignment/src/templates/template.py). Key dependency chain:
```python
(
    start_task
    >> data_quality_task
    >> train_and_evaluate(
        bucket_name="{{ var.value.bucket_name }}",
        vendor_name="easy_destiny",
    )
    >> is_deployable_task
    >> [deploy(), notify("Not deployed")]
    >> end_task
)
```

### 7. Line-by-Line Explanation of Important Code
- `context_type="ephemeral"` in `GXValidateDataFrameOperator`: Runs Great Expectations in-memory without mutating the Airflow instance's persistent GX config.
- `trigger_rule="none_failed_or_skipped"` on `end_task`: Crucial after a `BranchPythonOperator`—the default `all_success` would cause `end_task` to be skipped because one branch is always skipped!
- `protect_undefineds()` in `generate_dags.py`: Wraps `{{ var.value.bucket_name }}` in `{% raw %}...{% endraw %}` so build-time Jinja2 doesn't strip Airflow's runtime Jinja2 expressions.

### 8. Execution Instructions
```bash
python3 -m py_compile \
  Certification-02/completed/c2-w4-lab1/src/user_sessions.py \
  Certification-02/completed/c2-w4-lab2/src/simple_dag.py \
  Certification-02/completed/c2-w4-lab2/src/grouped_tasks_dag.py \
  Certification-02/completed/c2-w4-assignment/src/dags/*.py
```

### 9. Expected Output
- All 7 DAG files compile cleanly with 0 syntax errors.
- In Airflow, each vendor DAG validates `train.parquet`, trains linear regression, logs RMSE, and routes to `deploy` or `notify`.

### 10. Common Errors and Debugging
- **`end_task` gets marked `skipped` after branching:** Forgot `trigger_rule="none_failed_or_skipped"`.
- **404 Error in `c2-w4-lab1` (`user_sessions.py`):** Endpoint was `/platform_sessions` instead of `/sessions` (fixed in our completed copy).
- **Build-time Jinja2 strips `{{ var.value.bucket_name }}`:** Forgot `{% raw %}` protection in the DAG generator.

### 11. Best Practices
- Keep top-level DAG files lightweight—never run DB queries or `Variable.get()` at module top-level (use Jinja `{{ var.value.* }}` or call `Variable.get()` inside task callables) so the Scheduler doesn't hammer the Metadata DB every parse cycle.
- Design tasks to be **idempotent** using `{{ ds }}` / `{{ data_interval_start }}` so retries and backfills are safe.

### 12. Security and Performance Considerations
- **Security:** Store secrets in Airflow Connections / Secrets Manager backend (never in plain Variables or DAG code).
- **Performance:** Offload heavy compute (Spark, ML training) from Airflow workers to AWS Glue, EMR, or SageMaker—Airflow should *orchestrate*, not *compute*.

### 13. Interview Questions and Answers
1. **Q: Why shouldn't you pass a Pandas DataFrame via Airflow XCom?**
   - **A:** XComs are stored in Airflow's metadata database (with strict size limits, e.g., 48 KB–few MB). Pass S3/GCS URIs or scalar metrics (like RMSE) instead.
2. **Q: Why is `trigger_rule="none_failed_or_skipped"` needed after `BranchPythonOperator`?**
   - **A:** Because `BranchPythonOperator` marks the unchosen branch as `skipped`. With the default `all_success` rule, any downstream join task would also be skipped.
