# Practice Exercises — Cert 2 Module 1: Storage Systems (SQL, DynamoDB, S3) & Connectivity

> **Solutions:** [01_storage_sql_dynamodb_s3_solutions.md](01_storage_sql_dynamodb_s3_solutions.md)

## Beginner Exercises (5)
1. **SQL Joins:** Write a SQL query on Sakila (`film`, `language`) to list each film title and its language name.
2. **SQL Aggregation:** Write a SQL query to find the top 3 `rating` categories by average film `length`.
3. **DynamoDB Types:** What is the difference between `{"S": "201"}` and `{"N": "201"}` in boto3 DynamoDB calls?
4. **S3 CLI:** Write an `aws s3` command to sync a local folder `./data` to `s3://my-bucket/raw/` without deleting destination files.
5. **RDS Connectivity:** Which TCP port must be open on an RDS PostgreSQL Security Group for `psql` from an EC2 instance?

## Intermediate Exercises (5)
1. **DynamoDB Query vs. Scan:** Rewrite a DynamoDB `Scan` filtering `Id == "Amazon DynamoDB#Thread 1"` into an efficient `Query` with `KeyConditionExpression`.
2. **DynamoDB List Update:** Write an `UpdateExpression` to prepend `"Black"` or append `"Green"` to the `Color` list attribute in `ProductCatalog` for `Id=201`.
3. **S3 Bucket Policy:** Write a JSON S3 Bucket Policy granting `s3:GetObject` publicly **only** for objects under `images/*`.
4. **SQL `HAVING`:** Write a SQL query finding film categories that have **more than 60 films**, ordered descending.
5. **PostgreSQL `\copy`:** Why does `psql \copy` work when loading a CSV from your EC2 client into RDS, whereas server-side `COPY ... FROM '/home/ec2-user/...'` fails?

## Advanced Exercises (3)
1. **DynamoDB Single-Table Design:** Design one DynamoDB table (`PK`, `SK`, and 1 GSI) to serve `Forum`, `Thread`, and `Reply` queries in a single `Query` call.
2. **S3 Delete Markers & Recovery:** Explain what happens when you `DELETE` an object in a versioned S3 bucket and how to restore it via CLI/boto3.
3. **DynamoDB Transactions:** Write a `transact_write_items` payload that atomically decrements inventory in `ProductCatalog` (with a `ConditionExpression` preventing negative stock) and inserts an order item.

## Real-World Engineering Challenges (2)
1. **Hot Partition Throttling:** Your DynamoDB table uses `order_date` (`2026-12-11`) as the Partition Key and hits `ProvisionedThroughputExceededException` at 10,000 writes/sec. Redesign the key schema.
2. **VPC Connectivity Outage:** An EC2 ETL worker cannot connect to RDS (`Connection timed out`) even though both are in the same VPC. List the 4-step systematic network checklist to diagnose and fix it.

## Mini-Project (1)
Build a local Python CLI using `sqlite3` that loads `c2-w1-lab1/data/sakilladatabase.sql` (or a subset of tables), executes 5 analytical queries (top categories, active staff locations, rental duration stats), and exports the results to JSON and CSV.
