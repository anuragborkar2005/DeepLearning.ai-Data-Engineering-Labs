# Execution & Validation — c4-w3-assignment (PySpark Star Schema)

## Completed Files
- [C4_W3_Assignment_completed.ipynb](C4_W3_Assignment_completed.ipynb)

## Completions Applied
- Completed Spark SQL queries, `surrogateUDF()` calls, and `.write.jdbc(...)` writes for `star_schema.dim_customers`, `star_schema.dim_products`, `star_schema.dim_offices`, `star_schema.dim_employees`, `star_schema.dim_dates`, and `star_schema.fact_orders`.
- Completed `get_quarter_of_year()` Python UDF and `date_dim_df` column derivations (`day_of_month`, `day_of_year`, `week_of_year`, `month_of_year`, `year_number`).

## Validation
- `ast.parse()` passed on all Python code cells.
- Live Spark/EMR execution and JDBC writes require the AWS EMR Studio lab environment.
