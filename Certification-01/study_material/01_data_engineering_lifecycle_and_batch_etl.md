# Certification 01 — Module 1: Data Engineering Lifecycle & Batch ETL (AWS Glue, Star Schema, S3, Athena)

> **Linked Assignment:** [c1-w2](../../c1-w2/C1_W2_Assignment.md) | [Completed & Fixed Code](../completed/c1-w2/EXECUTION_AND_VALIDATION.md)

---

## Concept 1: The Data Engineering Lifecycle & Star Schema Batch ETL with AWS Glue

### 1. Basic Explanation
Data engineering transforms raw operational data (like an order-entry MySQL database) into clean, analytics-ready tables. In **c1-w2**, we extract normalized OLTP tables (`customers`, `orders`, `orderdetails`, `products`, `productlines`) from Amazon RDS MySQL using **AWS Glue**, reshape them into a **Star Schema** (`dim_customers`, `dim_products`, `dim_locations`, `fact_orders`), store them as compressed **Parquet** files in **Amazon S3**, and query them serverlessly with **Amazon Athena**.

### 2. Detailed Technical Explanation
- **OLTP vs. OLAP Modeling:** Operational databases use 3NF (Third Normal Form) to minimize write anomalies. Analytical warehouses use **dimensional modeling (Star Schema)** to minimize `JOIN` depth and optimize columnar scans.
- **AWS Glue DynamicFrame vs. Spark DataFrame:** AWS Glue wraps Apache Spark (`GlueContext`) with `DynamicFrame`, which tracks schema inconsistencies and supports `transformation_ctx` for **Job Bookmarks** (incremental processing).
- **Apache Parquet + Snappy:** Columnar storage format with predicate pushdown, dictionary encoding, and Snappy compression—dramatically reducing S3 bytes scanned by Athena.

### 3. Internal Working
1. **Glue Connection (`de-c1w2-rds-connection`):** Stores JDBC URL, credentials, and VPC subnet/security-group ENI configuration so Glue workers can reach RDS inside the VPC.
2. **Spark Driver & Executors:** Glue provisions DPUs (Data Processing Units). `create_dynamic_frame.from_options` opens JDBC connections to MySQL, reads partitions into Spark memory, and converts `DynamicFrame`s to Spark temporary views via `sparkSqlQuery()`.
3. **Catalog & S3 Sink:** `glueContext.getSink(..., updateBehavior="UPDATE_IN_DATABASE")` writes Snappy-compressed Parquet files to `s3://<data-lake>/gold/<table_name>/` and registers/updates table schemas in the **AWS Glue Data Catalog**.
4. **Athena Query Engine:** Presto/Trino-based serverless SQL engine reads table metadata from Glue Data Catalog and executes distributed columnar reads directly against S3 Parquet.

### 4. Architecture and Diagrams
```mermaid
flowchart LR
    RDS["Amazon RDS MySQL (classicmodels OLTP)"] -->|JDBC via Glue VPC ENI| Glue["AWS Glue ETL Job (PySpark + SparkSQL)"]
    Glue -->|Parquet + Snappy| S3["Amazon S3 Gold Zone"]
    Glue -->|Schema Metadata| Catalog["AWS Glue Data Catalog"]
    S3 --> Athena["Amazon Athena (Serverless SQL)"]
    Catalog --> Athena
    Athena -->|awswrangler| NB["Jupyter Dashboard (seaborn + ipywidgets)"]
```

### 5. Real-World Applications
- Nightly financial/e-commerce reporting pipelines (ERP/CRM -> Star Schema -> BI dashboards).
- Building governed Bronze/Silver/Gold data lakes where multiple analytics teams query S3 without provisioning database clusters.

### 6. Complete Code Examples
See [glue_job.py](../completed/c1-w2/terraform/assets/glue_job.py) (including our fix adding `"customers": customers` to `fact_orders` `mapping`). Key pattern:
```python
def sparkSqlQuery(glueContext, query, mapping, transformation_ctx) -> DynamicFrame:
    for alias, frame in mapping.items():
        frame.toDF().createOrReplaceTempView(alias)
    result = spark.sql(query)
    return DynamicFrame.fromDF(result, glueContext, transformation_ctx)
```

### 7. Line-by-Line Explanation of Important Code
- `frame.toDF().createOrReplaceTempView(alias)`: Converts each Glue `DynamicFrame` into a Spark `DataFrame` and registers it under `alias` in the SparkSession catalog.
- `spark.sql(query)`: Executes Catalyst-optimized SQL across the registered views.
- `DynamicFrame.fromDF(result, glueContext, transformation_ctx)`: Converts the result back to a `DynamicFrame` with a unique `transformation_ctx` for Glue bookmarking.
- `mapping={"orders": orders, "orderdetails": orderdetails, "products": products, "customers": customers, "location": dim_locations}`: Explicitly declares every table referenced in `sql_query_fact_orders` (fixing the bug where `customers` was omitted from `mapping`).

### 8. Execution Instructions
```bash
cd c1-w2
source scripts/setup.sh
cd terraform && terraform init && terraform apply -auto-approve
aws glue start-job-run --job-name de-c1w2-etl-job
aws glue start-crawler --name de-c1w2-s3-crawler
```
Then run all cells in `c1-w2/C1_W2_Dashboard.ipynb`.

### 9. Expected Output
- Glue Job status: `SUCCEEDED`.
- S3 Gold bucket contains `dim_customers/`, `dim_products/`, `dim_locations/`, `fact_orders/` `.snappy.parquet` files.
- Athena queries return aggregated revenue and order metrics rendered in `seaborn` charts.

### 10. Common Errors and Debugging
- **`AnalysisException: Table or view not found: customers`:** Missing `"customers": customers` in `sparkSqlQuery` `mapping`.
- **Glue JDBC Timeout:** Security group on RDS does not allow self-referencing inbound traffic on port `3306` from the Glue Connection ENI, or subnet lacks a NAT/S3 VPC endpoint.
- **`AccessDenied` on S3:** Glue IAM role lacks `s3:PutObject`/`s3:GetObject` on the Gold bucket.

### 11. Best Practices
- Always pass every referenced view explicitly in `mapping`—never rely on side effects from earlier `sparkSqlQuery` calls.
- Use **Parquet + Snappy** and partition large fact tables by `orderYear`/`orderMonth` for Athena cost reduction.
- Enable **Glue Job Bookmarks** for incremental loads in production.

### 12. Security and Performance Considerations
- **Security:** Store RDS credentials in **AWS Secrets Manager** rather than plaintext Terraform variables; restrict Glue IAM role to specific S3 bucket ARNs.
- **Performance:** Athena charges **$5 per TB scanned**—columnar Parquet + partitioning + `SELECT col1, col2` (never `SELECT *` in production) cuts cost and latency by 80–99%.

### 13. Interview Questions and Answers
1. **Q: Why use a Star Schema in S3/Athena instead of querying 3NF tables directly?**
   - **A:** Star schemas pre-join normalized entities into wide dimensions and a central fact table, reducing runtime `JOIN` shuffles and improving columnar compression/scan speed.
2. **Q: What is the difference between a Glue `DynamicFrame` and a Spark `DataFrame`?**
   - **A:** `DynamicFrame` handles schema-on-read/inconsistent types (`ResolveChoice`) and integrates with Glue Job Bookmarks via `transformation_ctx`; `DataFrame` has richer SQL/Catalyst APIs.
3. **Q: How does Athena know where your S3 data lives?**
   - **A:** It reads table definitions, S3 prefixes, SerDes, and partition locations from the **AWS Glue Data Catalog**.
