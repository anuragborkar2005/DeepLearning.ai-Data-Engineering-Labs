# Practice Exercises — Cert 1 Module 1: Data Engineering Lifecycle & Batch ETL

> **Solutions:** [01_lifecycle_batch_etl_solutions.md](01_lifecycle_batch_etl_solutions.md) (try solving on your own first!)

## Beginner Exercises (5)
1. **OLTP vs. OLAP:** Given `customers`, `orders`, and `orderdetails`, classify which tables become **Dimensions** and which becomes the **Fact** table, and state the grain of `fact_orders`.
2. **Parquet Inspection:** Write a Python snippet using `pyarrow.parquet` or `pandas` to read a Snappy-compressed Parquet file and print its schema and row count.
3. **SparkSQL Star Schema:** Write a SQL query that computes total `orderAmount` (`quantityOrdered * priceEach`) per `country` using `fact_orders` and `dim_locations`.
4. **Glue DynamicFrame:** Write a `glueContext.create_dynamic_frame.from_options(...)` call to read `classicmodels.employees` from a Glue MySQL connection.
5. **Athena Cost Estimation:** If a table has 10 TB of CSV data vs. 1.5 TB of Parquet (10 columns, you query 2 columns), estimate the Athena scan cost ($5/TB) for both.

## Intermediate Exercises (5)
1. **Fix `sparkSqlQuery` Mapping:** Explain why omitting `"customers": customers` in `mapping` is dangerous in SparkSQL and write a unit-testable `sparkSqlQuery` wrapper that validates all referenced aliases.
2. **Partitioned S3 Sink:** Modify `glueContext.getSink(...)` to partition `fact_orders` by `status` and `orderYear`.
3. **SCD Type 2 Design:** Design `dim_customers` to track historical changes to `creditLimit` using `effective_from`, `effective_to`, and `is_current` columns.
4. **Incremental Glue Bookmarks:** Explain what `transformation_ctx` does when Glue Job Bookmarks are enabled on a JDBC source with an auto-incrementing `orderNumber`.
5. **Athena Partition Projection:** Write an Athena `CREATE EXTERNAL TABLE` DDL with partition projection on `year` (`2020..2026`) so `MSCK REPAIR TABLE` is never needed.

## Advanced Exercises (3)
1. **Late-Arriving Dimensions:** In `fact_orders`, what happens if an order arrives before its `customerNumber` exists in `dim_customers`? Implement a SparkSQL strategy (surrogate key `-1` "Unknown" + backfill).
2. **Skewed Join Mitigation:** Suppose 80% of orders belong to a single `customerNumber`. How do you prevent Spark executor OOM during the `fact_orders` join (AQE skew join / salting)?
3. **Zero-ETL vs. Glue ETL:** Compare AWS Aurora Zero-ETL to Redshift vs. Glue PySpark ETL to S3/Athena on latency, transformation flexibility, and cost.

## Real-World Engineering Challenges (2)
1. **Schema Evolution Incident:** Upstream MySQL adds a `discount_code` column and renames `comments` to `order_notes`. Design a backward-compatible Glue + Athena schema evolution workflow that avoids breaking BI dashboards.
2. **Small Files Problem:** Your hourly Glue job writes 500 tiny 200 KB Parquet files per day, slowing Athena by 10x. Design an automated compaction strategy.

## Mini-Project (1)
**Local Star Schema Pipeline (PySpark / DuckDB / SQLite):**
Using `c1-w2/data/mysqlsampledatabase.sql` (or a Python script loading it into SQLite/DuckDB), build an end-to-end local ETL script that:
1. Extracts `customers`, `orders`, `orderdetails`, `products`.
2. Builds `dim_customers`, `dim_products`, `dim_locations`, `fact_orders`.
3. Exports each table to Parquet (or CSV) and outputs the top 5 countries by total revenue.
