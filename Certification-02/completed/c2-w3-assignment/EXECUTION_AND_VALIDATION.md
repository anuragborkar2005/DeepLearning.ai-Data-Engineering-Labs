# C2-W3-Assignment: Testing Data Quality with Great Expectations — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w3-assignment](../../../c2-w3-assignment/C2_W3_Assignment.ipynb) (preserved untouched)
- **Completed file:** [C2_W3_Assignment_completed.ipynb](C2_W3_Assignment_completed.ipynb) — all 6 Great Expectations exercises completed (`add_splitter_column_value("vendor_id")`, `build_batch_request()`, `get_batch_list_from_batch_request()`, `add_or_update_expectation_suite()`, `get_validator()`, 3 column expectations, `validations` list comprehension, `add_or_update_checkpoint()`).

## Validation Status
| Component | Status | Method |
|---|---|---|
| All 6 Python/GX exercise cells | Tested (syntax) | `ast.parse()` passed on every modified cell |
| Live GX Checkpoint against RDS | Untested locally | Requires `great_expectations`, RDS MySQL `taxi_trips` DB, and `scripts/setup.sh` |

## Execution Instructions (AWS Sandbox)
1. Run `source scripts/setup.sh` in `c2-w3-assignment/` to initialize DB env vars.
2. Open [C2_W3_Assignment_completed.ipynb](C2_W3_Assignment_completed.ipynb) and run all cells.

## Expected Output
- Great Expectations splits `trips` by `vendor_id`, validates `pickup_datetime` (not null), `passenger_count` (not null), and `congestion_surcharge` (`0..1000`), and generates HTML Data Docs via the Checkpoint.
