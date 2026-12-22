# C2-W1-Lab2: Interacting With Amazon DynamoDB — Execution & Validation

## Original vs. Completed Status
- **Original file:** [C2_W1_Lab_2_DynamoDB.ipynb](../../../c2-w1-lab2/C2_W1_Lab_2_DynamoDB.ipynb) (preserved untouched)
- **Completed file:** [C2_W1_Lab_2_DynamoDB_completed.ipynb](C2_W1_Lab_2_DynamoDB_completed.ipynb) — all 11 exercises (`create_table`, `put_item`, `batch_write_item`, `scan`, `get_item`, `query` with `Limit`/`ScanIndexForward`, `update_item` list append/remove, `delete_item`, `transact_write_items`) completed.

## Validation Status
| Component | Status | Method |
|---|---|---|
| All 11 Python/boto3 exercise cells | Tested (syntax) | `ast.parse()` passed on every modified cell |
| Live DynamoDB API calls | Untested locally | Requires AWS sandbox credentials & DynamoDB access |

## Execution Instructions
1. Ensure AWS credentials are configured (`aws sts get-caller-identity`).
2. Open [C2_W1_Lab_2_DynamoDB_completed.ipynb](C2_W1_Lab_2_DynamoDB_completed.ipynb) and run cells sequentially.

## Expected Output
- 4 DynamoDB tables (`ProductCatalog`, `Forum`, `Thread`, `Reply`) created and populated from `data/aws_sample_data/`.
- Query, scan, list-append/remove updates, item deletion, and atomic `transact_write_items` succeed with HTTP 200 metadata.
