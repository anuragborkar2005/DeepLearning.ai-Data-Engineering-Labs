# Execution & Validation — c4-w4-assignment-2 (Capstone Part 2)

## Completed Files
- [C4_W4_Assignment_2_completed.ipynb](C4_W4_Assignment_2_completed.ipynb)
- [terraform/](terraform/main.tf)
- [dbt_modeling/](dbt_modeling/dbt_project.yml)
- [dags/](dags/deftunes_api_pipeline.py)

## Completions Applied
- **Data Quality Rulesets (`terraform/modules/data_quality/glue.tf`):** Completed `sessions_dq_ruleset` and `users_dq_ruleset` with the required Glue Data Quality rules.
- **Ingestion Dates (`terraform/modules/extract_job/glue.tf`, `terraform/modules/transform_job/glue.tf`):** Replaced `<INGEST_DATE_YYYY-MM-DD>` placeholders with `"2020-02-01"`.
- **Airflow DAGs (`dags/deftunes_api_pipeline.py`, `dags/deftunes_songs_pipeline.py`):** Preserved with session-specific placeholders (`<DATA-LAKE-BUCKET>`, `<SCRIPTS-BUCKET>`, `<API-ENDPOINT>`, `<GLUE-EXECUTION-ROLE>`) documented for deployment.

## Validation
- `python3 -m py_compile` passed on all Glue scripts and both Airflow DAGs.
- Live Terraform, Glue Data Quality, Airflow, and Redshift/Superset steps require the AWS lab environment.
