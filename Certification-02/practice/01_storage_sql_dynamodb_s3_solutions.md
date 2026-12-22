# Solutions — Cert 2 Module 1: Storage Systems (SQL, DynamoDB, S3) & Connectivity

## Beginner Solutions
1. `SELECT f.title, l.name AS language FROM film f JOIN language l ON f.language_id = l.language_id;`
2. `SELECT rating, AVG(length) AS avg_len FROM film GROUP BY rating ORDER BY avg_len DESC LIMIT 3;`
3. `"S"` is a String attribute; `"N"` is a Number attribute (sent as string in JSON wire format). Mixing them causes `ValidationException`.
4. `aws s3 sync ./data s3://my-bucket/raw/`
5. TCP port `5432` (PostgreSQL).

## Intermediate Solutions
1. `client.query(TableName=t, KeyConditionExpression="Id = :id", ExpressionAttributeValues={":id": {"S": "Amazon DynamoDB#Thread 1"}})`
2. `UpdateExpression="SET #C = list_append(#C, :vals)"`, `ExpressionAttributeNames={"#C": "Color"}`, `ExpressionAttributeValues={":vals": {"L": [{"S": "Green"}]}}`
3. `"Effect": "Allow", "Principal": "*", "Action": "s3:GetObject", "Resource": "arn:aws:s3:::BUCKET/images/*"`
4. `SELECT c.name, COUNT(fc.film_id) AS cnt FROM category c JOIN film_category fc ON c.category_id = fc.category_id GROUP BY c.name HAVING COUNT(fc.film_id) > 60 ORDER BY cnt DESC;`
5. RDS does not have access to the EC2 local filesystem; `psql \copy` streams the file from the client over the PostgreSQL wire protocol.

## Advanced Solutions
1. `PK = "FORUM#<name>"`, `SK = "THREAD#<id>"` or `"REPLY#<ts>"`; GSI1 (`PK = "USER#<id>"`, `SK = "TS#<ts>"`) for user activity queries.
2. S3 inserts a Delete Marker as the latest version; delete the Delete Marker (`delete_object(Bucket=..., Key=..., VersionId=delete_marker_id)`) to restore the previous version.
3. Combine `{"Update": {"TableName": "ProductCatalog", "Key": ..., "ConditionExpression": "Stock >= :q", "UpdateExpression": "SET Stock = Stock - :q", ...}}` and `{"Put": {"TableName": "Orders", ...}}` in `transact_write_items`.

## Real-World Challenges
1. **Hot Partition:** Add a high-cardinality suffix (`write_sharding`: `2026-12-11#<0..9>`) or use `order_id` (UUID) as `PK` with a GSI on `order_date`.
2. **4-Step Network Checklist:** (1) RDS SG allows inbound 5432 from EC2 SG; (2) EC2 SG allows outbound 5432; (3) Subnet route tables & NACLs allow bidirectional traffic (including ephemeral ports `1024-65535` for NACLs); (4) DNS resolution (`enableDnsSupport` / `enableDnsHostnames`) if using hostname.

## Mini-Project Solution Outline
Use `sqlite3.connect(":memory:")`, run `CREATE TABLE` + `INSERT` statements, execute queries with `cur.fetchall()`, and write outputs with `csv.writer` and `json.dump`.
