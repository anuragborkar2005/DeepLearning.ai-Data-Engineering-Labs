# Solutions — Cert 1 Module 1: Data Engineering Lifecycle & Batch ETL

## Beginner Solutions
1. **OLTP vs. OLAP:** `dim_customers` (from `customers`), `dim_products` (from `products` + `productlines`), `dim_locations` (from `customers` address fields) are Dimensions; `fact_orders` is the Fact table at the **order line-item grain** (`orderNumber` + `productCode`).
2. **Parquet Inspection:**
   ```python
   import pandas as pd
   df = pd.read_parquet("fact_orders.parquet")
   print(df.dtypes, len(df))
   ```
3. **SparkSQL Star Schema:**
   ```sql
   SELECT l.country, SUM(f.orderAmount) AS total_revenue
   FROM fact_orders f
   JOIN dim_locations l ON f.postalCode = l.postalCode
   GROUP BY l.country
   ORDER BY total_revenue DESC;
   ```
4. **Glue DynamicFrame:**
   ```python
   employees = glueContext.create_dynamic_frame.from_options(
       connection_type="mysql",
       connection_options={"useConnectionProperties": "true", "dbtable": "classicmodels.employees", "connectionName": args["glue_connection"]},
       transformation_ctx="employees",
   )
   ```
5. **Athena Cost:** CSV = `10 TB * $5 = $50.00`. Parquet reading 2 of 10 uniform columns = `(1.5 * 0.2) TB * $5 = $1.50` (~97% savings).

## Intermediate Solutions
1. **Mapping Fix:** Spark temp views persist for the entire `SparkSession`. Relying on an earlier call's side effect breaks if transformation order changes or functions run in separate tests. Always pass `"customers": customers` in `mapping`.
2. **Partitioned Sink:** Set `partitionKeys=["status", "orderYear"]` in `glueContext.getSink(...)`.
3. **SCD Type 2:** Add `customer_sk` (surrogate key), `effective_from`, `effective_to` (`9999-12-31` for active), `is_current` (`BOOLEAN`).
4. **Bookmarks:** Glue tracks the maximum `orderNumber` (when configured as bookmark key) in `transformation_ctx` state and only fetches new rows on the next run.
5. **Partition Projection:** Add `TBLPROPERTIES ('projection.enabled'='true', 'projection.year.type'='integer', 'projection.year.range'='2020,2026', 'storage.location.template'='s3://bucket/gold/fact_orders/year=${year}')`.

## Advanced Solutions
1. **Late-Arriving Dimensions:** `LEFT JOIN dim_customers` and `COALESCE(c.customer_sk, -1)` so fact rows aren't dropped; run a periodic reconciliation job to update `-1` once the customer record arrives.
2. **Skewed Join:** Enable Spark 3 AQE (`spark.sql.adaptive.enabled=true`, `spark.sql.adaptive.skewJoin.enabled=true`) or salt the join key with `rand() % 10`.
3. **Zero-ETL vs. Glue:** Zero-ETL offers near-real-time replication with no pipeline code, but limited complex multi-source transformation; Glue offers arbitrary PySpark transformations and open Parquet/Iceberg lakehouse storage.

## Real-World Challenges
1. **Schema Evolution:** Write to **Apache Iceberg** or Glue Parquet with `mergeSchema=true`; expose stable **Athena Views** that alias `order_notes AS comments` so downstream BI tools don't break.
2. **Small Files:** Run a scheduled compaction job (e.g., Iceberg `rewrite_data_files` or Glue `coalesce`/`repartition` targeting 128–256 MB files per partition).

## Mini-Project Reference Approach
Use `sqlite3` or `duckdb` in Python to execute `c1-w2/data/mysqlsampledatabase.sql` (adapting MySQL syntax if needed) or `spark.sql`, materialize `fact_orders` joined with `dim_locations`, and print `GROUP BY country ORDER BY total_revenue DESC LIMIT 5`.
