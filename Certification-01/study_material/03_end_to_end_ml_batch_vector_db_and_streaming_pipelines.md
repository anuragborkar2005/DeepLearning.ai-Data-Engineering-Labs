# Certification 01 — Module 3: End-to-End ML Batch, Vector DB (`pgvector`), and Streaming Inference Pipelines

> **Linked Assignment:** [c1-w4](../../c1-w4/C1_W4_Assignment.md) | [Completed & Fixed Code](../completed/c1-w4/EXECUTION_AND_VALIDATION.md)

---

## Concept 1: Hybrid Batch + Streaming ML Recommendation Architecture

### 1. Basic Explanation
Modern data systems combine **batch pipelines** (preparing historical ML training data and loading embeddings into a vector database) with **streaming pipelines** (enriching live user events with real-time recommendations). In **c1-w4**, you deploy:
1. A **Glue Batch ETL job** writing ML training data (`ratings_ml_training/`).
2. An **RDS PostgreSQL (`pgvector`) Vector DB** storing user and item embeddings imported from S3.
3. A **Kinesis Data Firehose + AWS Lambda** streaming inference pipeline that enriches live order events with recommendations.

### 2. Detailed Technical Explanation
- **Vector Databases (`pgvector`):** Stores dense floating-point vectors (`vector(N)`) alongside relational IDs and supports Approximate Nearest Neighbor (ANN) or exact cosine/L2 similarity search (`<->`, `<=>`).
- **Kinesis Data Firehose Transformation Lambda:** Firehose buffers streaming records from Kinesis Data Streams, invokes a synchronous Lambda function with batches of base64-encoded records, and expects each returned record to contain `recordId`, `result` (`Ok`, `Dropped`, or `ProcessingFailed`), and base64-encoded `data` (as a **UTF-8 string**, not raw `bytes`).

### 3. Internal Working
1. **Batch ETL:** Glue extracts `classicmodels.ratings`, partitions by `country`, and writes Parquet to S3.
2. **Vector Import:** `aws_s3.table_import_from_s3()` pulls CSV embeddings from S3 directly into PostgreSQL `item_emb` and `user_emb` tables using the RDS `s3Import` IAM role.
3. **Streaming Inference:**
   - Firehose reads from Kinesis Data Stream -> invokes `de-c1w4-transformation-lambda`.
   - Lambda decodes base64 JSON, calls the Inference API (`/user_embeddings`, `/items_from_user`, `/items_from_item`), attaches `recommended_items` and `similar_items`, re-encodes to base64 UTF-8 string, and returns `{"records": output}` to Firehose.
   - Firehose delivers enriched JSON to the S3 recommendations bucket.

### 4. Architecture and Diagrams
```mermaid
flowchart LR
    subgraph Batch["Batch ML & Vector Store"]
        RDS_Src["RDS MySQL (ratings)"] -->|Glue ETL| S3_ML["S3 (ratings_ml_training/)"]
        S3_Emb["S3 (embeddings/*.csv)"] -->|aws_s3.table_import_from_s3| PG["RDS PostgreSQL + pgvector"]
    end
    subgraph Streaming["Real-Time Inference"]
        KDS["Kinesis Data Stream"] --> FH["Kinesis Data Firehose"]
        FH <-->|Base64 Batch| TLambda["Transformation Lambda"]
        TLambda <-->|HTTP| InfLambda["Model Inference Lambda"]
        InfLambda <-->|Vector Similarity| PG
        FH --> S3_Rec["S3 Recommendations Bucket"]
    end
```

### 5. Real-World Applications
- Real-time e-commerce product recommendations ("Users who bought X also liked Y").
- RAG (Retrieval-Augmented Generation) pipelines combining batch document embedding ingestion with live streaming query enrichment.

### 6. Complete Code Examples
See our fixed [transformation_lambda/main.py](../completed/c1-w4/terraform/assets/transformation_lambda/main.py) and unit test [test_transformation_lambda.py](../completed/c1-w4/test_transformation_lambda.py):
```python
output_record = {
    "recordId": record["recordId"],
    "result": "Ok",
    "data": base64.b64encode(json.dumps(payload).encode("utf-8")).decode("utf-8"),
}
```

### 7. Line-by-Line Explanation of Important Code
- `decode_record(record["data"])`: Base64-decodes Firehose's incoming record payload and parses JSON.
- `base64.b64encode(json.dumps(payload).encode("utf-8")).decode("utf-8")`: Encodes the enriched dict to JSON bytes, base64-encodes it, and **decodes to `str`** so Lambda's JSON serializer succeeds (fixing the `TypeError: Object of type bytes is not JSON serializable` bug in the starter code).

### 8. Execution Instructions
See [c1-w4/EXECUTION_AND_VALIDATION.md](../completed/c1-w4/EXECUTION_AND_VALIDATION.md). Run unit test locally:
```bash
python3 Certification-01/completed/c1-w4/test_transformation_lambda.py -v
```

### 9. Expected Output
- Local unit test: `Ran 1 test in 0.002s — OK`.
- AWS: `s3://<recommendations_bucket>/` receives JSON objects with `recommended_items` and `similar_items`.

### 10. Common Errors and Debugging
- **`TypeError: Object of type bytes is not JSON serializable`:** Forgot `.decode("utf-8")` after `base64.b64encode(...)`.
- **`Error: Reference to undeclared resource data.aws_subnet.public_a`:** Missing data sources in `modules/etl/network.tf` (fixed in our completed copy!).
- **Firehose Lambda Timeout:** Firehose transformation Lambda has a strict timeout/payload limit (6 MB); keep `buffering_size` (e.g., 1–3 MB) below the Lambda payload ceiling.

### 11. Best Practices
- Reuse `urllib3.PoolManager()` at module scope (outside `lambda_handler`) for HTTP connection pooling across warm Lambda invocations.
- Always test Lambda handlers locally with mocked HTTP/AWS clients before `terraform apply`.

### 12. Security and Performance Considerations
- **Security:** Never hardcode `VECTOR_DB_PASSWORD` in code; inject via Lambda environment variables (encrypted with KMS) or Secrets Manager.
- **Performance:** Create an HNSW or IVFFlat index in `pgvector` for sub-10ms similarity queries at scale.

### 13. Interview Questions and Answers
1. **Q: Why must Firehose Lambda return `data` as a base64-encoded UTF-8 string?**
   - **A:** Firehose expects a JSON response from Lambda; Python `bytes` cannot be serialized to JSON, and base64 safely transports arbitrary binary/UTF-8 payloads.
2. **Q: How does `depends_on` in Terraform help in multi-module pipelines?**
   - **A:** It enforces explicit creation order (e.g., `vector_db` after `etl`, `streaming_inference` after `vector_db`) when implicit attribute references don't exist between modules.
