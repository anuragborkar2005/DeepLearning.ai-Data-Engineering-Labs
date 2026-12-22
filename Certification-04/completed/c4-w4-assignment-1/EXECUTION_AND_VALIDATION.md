# Execution & Validation — c4-w4-assignment-1 (Capstone Part 1)

## Completed Files
- [C4_W4_Assignment_1_completed.ipynb](C4_W4_Assignment_1_completed.ipynb)
- [terraform/](terraform/main.tf)

## Verification
- Reviewed `terraform/main.tf`, `modules/extract_job/glue.tf`, `modules/transform_job/glue.tf`, and `modules/serving/redshift.tf`.
- `python3 -m py_compile` passed on all Glue extract and transform scripts.
- Runtime placeholders (`<API-ENDPOINT>`, `<SCRIPTS_BUCKET>`, `<POSTGRES_ENDPOINT>`, `<REDSHIFT_ENDPOINT>`) are environment-specific per lab session and documented in the notebook.
