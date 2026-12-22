# Execution & Validation — c3-w2-lab1 (Data Lake with AWS Glue)

## Completed Files
- [C3_W2_Lab_1_Data_Lake_completed.ipynb](C3_W2_Lab_1_Data_Lake_completed.ipynb)
- [terraform/assets/de-c3w2-reviews-transform-job.py](terraform/assets/de-c3w2-reviews-transform-job.py)
- [terraform/assets/de-c3w2-metadata-transform-job.py](terraform/assets/de-c3w2-metadata-transform-job.py)

## Completions & Fixes Applied
- **Exercises 1–4:** Completed `read_data_sample()` calls, `process_review()`, and `process_metadata()` (added `.reset_index(drop=True)` before `pd.concat` to prevent index misalignment after `dropna()`).
- **Exercises 5–6:** Implemented `transform()` in both Glue job scripts.
- **Exercise 7:** Completed `glue_client.create_crawler()` with `Role='de-c3w2lab1-glue-role'` and S3 targets using `BUCKET_NAME`.

## Validation
- `ast.parse()` passed on all notebook Python cells.
- `python3 -m py_compile` passed on both Glue job scripts.
- Terraform deployment and Glue job execution require the AWS lab environment (`scripts/setup.sh`).
