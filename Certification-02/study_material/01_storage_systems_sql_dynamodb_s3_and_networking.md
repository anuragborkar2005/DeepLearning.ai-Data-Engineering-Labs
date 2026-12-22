# Certification 02 — Module 1: Storage Systems (SQL, DynamoDB, S3) & Database Connectivity

> **Linked Labs & Assignment:**
> - [c2-w1-lab1 (SQL)](../completed/c2-w1-lab1/EXECUTION_AND_VALIDATION.md)
> - [c2-w1-lab2 (DynamoDB)](../completed/c2-w1-lab2/EXECUTION_AND_VALIDATION.md)
> - [c2-w1-lab3 (S3)](../completed/c2-w1-lab3/EXECUTION_AND_VALIDATION.md)
> - [c2-w1-assignment (RDS/VPC/S3 Troubleshooting)](../completed/c2-w1-assignment/EXECUTION_AND_VALIDATION.md)

---

## Concept 1: Relational SQL, Amazon DynamoDB NoSQL, Amazon S3, & VPC Connectivity

*(Note: S3 Data Lake concepts from Cert 1 are extended here with Bucket Policies, Public Access Blocks, and Versioning; see [Cert 1 Module 1](../../Certification-01/study_material/01_data_engineering_lifecycle_and_batch_etl.md) for Parquet/Athena fundamentals.)*

### 1. Basic Explanation
Data engineers choose storage based on access patterns:
- **Relational SQL (RDS PostgreSQL/MySQL):** Structured tables, ACID transactions, complex `JOIN`s and `GROUP BY` analytics.
- **NoSQL Key-Value / Document (DynamoDB):** Single-digit millisecond reads/writes at massive scale using Partition Keys (`PK`) and Sort Keys (`SK`).
- **Object Storage (Amazon S3):** Virtually unlimited, 11-nines durable storage for structured (CSV/Parquet), semi-structured (JSON), and unstructured (images) data.

### 2. Detailed Technical Explanation
- **SQL Execution Order:** `FROM` -> `JOIN` -> `WHERE` -> `GROUP BY` -> `HAVING` -> `SELECT` -> `ORDER BY` -> `LIMIT`. Understanding this explains why `WHERE` filters before grouping and aliases in `SELECT` are available in `ORDER BY`.
- **DynamoDB Key Design & Operations:**
  - `Query` uses the Partition Key (and optional Sort Key condition + `ScanIndexForward=True/False`) to read a contiguous B-tree slice in O(log N + k).
  - `Scan` reads every item in the table (O(N))—avoid in production hot paths.
  - `TransactWriteItems` provides all-or-nothing ACID writes across up to 100 items/tables.
- **S3 Security Layers:** Access requires **both** the IAM/Bucket Policy allowing the action **and** S3 Block Public Access settings not blocking public policies/ACLs.
- **RDS Connectivity Troubleshooting:** Requires: (1) VPC routing/subnet reachability, (2) RDS Security Group allowing inbound TCP `5432` (PostgreSQL) or `3306` (MySQL) from the client EC2 Security Group, and (3) valid DB credentials + S3 bucket policy for data loading (`\copy`).

### 3. Internal Working
- **DynamoDB Storage:** Partitions data across SSD-backed storage nodes using a consistent hash of the **Partition Key**. Items with the same `PK` are stored sorted by `SK`.
- **S3 Versioning:** Every `PUT` to the same key creates a new immutable `VersionId`; `DELETE` inserts a **Delete Marker** rather than erasing older versions.

### 4. Architecture and Diagrams
```mermaid
flowchart LR
    EC2["EC2 Client"] -->|S3 Bucket Policy + IAM| S3["Amazon S3 (CSV / JSON / Images + Versioning)"]
    EC2 -->|TCP 5432 via SG| RDS["Amazon RDS PostgreSQL (ratings_training)"]
    App["App / Boto3"] -->|PK + SK Query / TransactWrite| DDB["Amazon DynamoDB (ProductCatalog, Thread, Reply)"]
```

### 5. Real-World Applications
- **RDS:** Financial ledgers, ERP systems, ML training metadata tables (`ratings_training`).
- **DynamoDB:** Shopping carts, user session stores, high-throughput forum/comment threads (`Id` + `ReplyDateTime`).
- **S3:** Data lake landing zones, ML artifact repositories, static media hosting.

### 6. Complete Code Examples
**DynamoDB Query (Most Recent Reply) & Atomic Update:**
```python
kwargs = {
    "ReturnConsumedCapacity": "TOTAL",
    "KeyConditionExpression": "Id = :Id",
    "ExpressionAttributeValues": {":Id": {"S": "Amazon DynamoDB#DynamoDB Thread 1"}},
    "Limit": 1,
    "ScanIndexForward": False,
}
response = query_db(table_name=reply_table["table_name"], **kwargs)
```
**SQL Multi-Table Join & Aggregation:**
```sql
SELECT category.name AS category, COUNT(film_category.film_id) AS films_count
FROM category
JOIN film_category ON category.category_id = film_category.category_id
JOIN film ON film_category.film_id = film.film_id
GROUP BY category.name
ORDER BY films_count;
```

### 7. Line-by-Line Explanation of Important Code
- `KeyConditionExpression: "Id = :Id"`: Filters by Partition Key using an expression placeholder `:Id` (preventing injection).
- `ScanIndexForward: False` + `Limit: 1`: Reverses Sort Key order and stops after the first item—returning the most recent reply in 1 RCU.
- `ORDER BY films_count`: Uses the column alias defined in `SELECT` to sort ascending.

### 8. Execution Instructions
- **SQL Lab:** Open [C2_W1_Lab1_SQL_completed.ipynb](../completed/c2-w1-lab1/C2_W1_Lab1_SQL_completed.ipynb) and run against Sakila DB (verified locally in SQLite).
- **DynamoDB / S3 Labs:** Run [C2_W1_Lab_2_DynamoDB_completed.ipynb](../completed/c2-w1-lab2/C2_W1_Lab_2_DynamoDB_completed.ipynb) and [C2_W1_Lab_3_S3_completed.ipynb](../completed/c2-w1-lab3/C2_W1_Lab_3_S3_completed.ipynb) in your AWS sandbox.

### 9. Expected Output
- SQLite test: `All 12 SQL exercises executed successfully in SQLite!`
- DynamoDB: `Items` list containing 1 reply; `ConsumedCapacity` printed.
- S3: `aws s3 ls $BUCKET_NAME/json/` lists `delivery-stream-one-record.json`.

### 10. Common Errors and Debugging
- **`ValidationException: The provided key element does not match the schema`:** Passing `{'S': '201'}` when the DynamoDB key type is Number `{'N': '201'}`.
- **`psql: connection timed out`:** RDS Security Group lacks inbound rule for port `5432` from the EC2 instance's Security Group.
- **`AccessDenied` on `put_bucket_policy`:** S3 Block Public Access (`BlockPublicPolicy=True`) is still enabled on the bucket.

### 11. Best Practices
- Prefer `Query` over `Scan` in DynamoDB; use `batch_write_item` (up to 25 items/call) for bulk loads.
- Enable **S3 Versioning** and **Lifecycle Policies** (Glacier transition) on critical data lake buckets.
- Always use `psql \copy` (client-side) rather than `COPY` (server-side) when loading local CSVs from EC2 into RDS.

### 12. Security and Performance Considerations
- **Security:** Keep S3 Block Public Access enabled unless serving intentionally public assets; use VPC Endpoints for S3 so traffic never traverses the public internet.
- **Performance:** In DynamoDB, distribute writes evenly across Partition Keys to avoid **hot partitions** (1,000 WCU / 3,000 RCU per partition limit).

### 13. Interview Questions and Answers
1. **Q: When should you choose DynamoDB over RDS PostgreSQL?**
   - **A:** Choose DynamoDB for predictable key-value/sort-key access patterns requiring single-digit-ms latency at any scale; choose RDS for ad-hoc SQL joins, complex aggregations, and relational integrity.
2. **Q: Why does `Query` with `ScanIndexForward=False` and `Limit=1` save cost?**
   - **A:** DynamoDB reads only the single latest item from the B-tree sort key index instead of scanning all replies, minimizing Read Capacity Units (RCUs).
