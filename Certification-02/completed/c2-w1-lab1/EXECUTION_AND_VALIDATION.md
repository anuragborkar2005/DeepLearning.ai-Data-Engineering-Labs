# C2-W1-Lab1: Interacting With a Relational Database Using SQL — Execution & Validation

## Original vs. Completed Status
- **Original file:** [C2_W1_Lab1_SQL.ipynb](../../../c2-w1-lab1/C2_W1_Lab1_SQL.ipynb) (preserved untouched)
- **Completed file:** [C2_W1_Lab1_SQL_completed.ipynb](C2_W1_Lab1_SQL_completed.ipynb) — all 12 SQL exercises (`CREATE TABLE`, `SELECT`, `WHERE`, `INSERT`, `UPDATE`, `DELETE`, `AS`, `JOIN`, multi-table `JOIN`, `GROUP BY`, `ORDER BY`) completed.

## Validation Status
| Component | Status | Method |
|---|---|---|
| All 12 SQL exercises | Tested locally | Executed all 12 SQL statements against an in-memory SQLite database with matching Sakila schema |
| Jupyter `%%sql` / RDS MySQL | Untested against live RDS | Requires AWS sandbox MySQL/RDS connection |

## Execution Instructions
1. Open [C2_W1_Lab1_SQL_completed.ipynb](C2_W1_Lab1_SQL_completed.ipynb) in Jupyter / VS Code.
2. Configure the `%sql` connection string to your MySQL/Sakila RDS instance and run all cells.

## Expected Output
- `category_copy` created, populated with 3 rows, updated, and `category_id = 20` deleted.
- Film, store, active staff, address/city/country joins, and rating/category aggregations return expected tabular results.
