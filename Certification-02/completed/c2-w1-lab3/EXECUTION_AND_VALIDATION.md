# C2-W1-Lab3: Interacting With Amazon S3 — Execution & Validation

## Original vs. Completed Status
- **Original file:** [C2_W1_Lab_3_S3.ipynb](../../../c2-w1-lab3/C2_W1_Lab_3_S3.ipynb) (preserved untouched)
- **Completed file:** [C2_W1_Lab_3_S3_completed.ipynb](C2_W1_Lab_3_S3_completed.ipynb) — Exercises 2, 3, and 4 completed (`upload_file_to_s3` for JSON, `!aws s3 ls $BUCKET_NAME/json/`, `!aws s3 ls $BUCKET_NAME/images/`).

## Validation Status
| Component | Status | Method |
|---|---|---|
| Modified Python cell (Exercise 2) | Tested (syntax) | `ast.parse()` passed |
| Live S3 operations & CLI | Untested locally | Requires AWS sandbox credentials & S3 bucket |

## Execution Instructions
1. Configure AWS credentials (`aws sts get-caller-identity`).
2. Open [C2_W1_Lab_3_S3_completed.ipynb](C2_W1_Lab_3_S3_completed.ipynb) and run cells sequentially.

## Expected Output
- CSV, JSON, and image objects uploaded to S3 under `csv/`, `json/`, and `images/`.
- Public access block and bucket policy allow browser read access to `images/*`, and `list_object_versions` displays object version history.
