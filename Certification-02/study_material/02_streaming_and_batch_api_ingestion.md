# Certification 02 — Module 2: Streaming Ingestion (Kinesis) & Batch API Ingestion

> **Linked Lab & Assignment:**
> - [c2-w2-lab1 (Kinesis Streaming)](../completed/c2-w2-lab1/EXECUTION_AND_VALIDATION.md)
> - [c2-w2-assignment (Batch API Ingestion)](../completed/c2-w2-assignment/EXECUTION_AND_VALIDATION.md)

---

## Concept 1: Real-Time Streaming with Kinesis Data Streams & Batch API Pagination

*(For Kinesis Firehose + Lambda transformation details, see [Cert 1 Module 3](../../Certification-01/study_material/03_end_to_end_ml_batch_vector_db_and_streaming_pipelines.md).)*

### 1. Basic Explanation
Data enters platforms in two main ways:
- **Streaming Ingestion (`c2-w2-lab1`):** Continuous events (e.g., user clickstreams) pushed into **Amazon Kinesis Data Streams**, read shard-by-shard by a Python consumer, enriched with session metrics, and routed to regional Firehose/S3 buckets (`USA` vs `International`).
- **Batch API Ingestion (`c2-w2-assignment`):** Periodically pulling data from REST APIs (like Open Library) using **offset/limit pagination** until all pages are collected.

### 2. Detailed Technical Explanation
- **Kinesis Shards & Iterators:** A Kinesis stream is partitioned into **shards** (each supporting 1 MB/s or 1,000 records/s write, 2 MB/s read). Consumers obtain a `ShardIterator` (`TRIM_HORIZON` or `LATEST`), call `get_records(ShardIterator=..., Limit=200)`, and advance using `NextShardIterator`.
- **PartitionKey Routing:** `put_record(StreamName=..., Data=..., PartitionKey=session_id)` hashes `PartitionKey` (MD5) to deterministically assign a shard—preserving per-session event ordering.
- **API Pagination Strategies:**
  1. **Offset/Limit (`?offset=0&limit=50`):** Simple, but can skip/duplicate rows if underlying data mutates mid-crawl.
  2. **Cursor/Token (`next_page_token`):** Consistent across mutations.

### 3. Internal Working
1. **Streaming Consumer (`src/etl/consumer.py`):**
   - Calls `list_shards()` to discover all shards and initializes iterators.
   - Polls each shard in a loop, decodes UTF-8 JSON, adds `processing_timestamp`, computes `overall_product_quantity`, `overall_in_shopping_cart`, and `total_different_products`, and routes via `StreamName = kinesis_dest_stream_names["USA"] if user_session["country"] == "USA" else kinesis_dest_stream_names["International"]`.
2. **Batch API Client (`src/endpoint.py`):**
   - `get_paginated_works_by_subject()` increments `offset += limit` until `"works"` is empty.
   - `get_authors()` fetches author metadata (`/authors/OL1A.json`) and loops over `/authors/OL1A/works.json?offset=...&limit=...` until `"entries"` is empty.

### 4. Architecture and Diagrams
```mermaid
flowchart LR
    Prod["Producer CLI"] -->|PutRecord| KDS_In["Source Kinesis Stream (2 Shards)"]
    KDS_In -->|GetRecords + NextShardIterator| Consumer["Python ETL Consumer (Enrich & Route)"]
    Consumer -->|country == USA| KDS_USA["USA Stream"] --> FH_USA["Firehose"] --> S3_USA["S3 USA Bucket"]
    Consumer -->|country != USA| KDS_INT["Intl Stream"] --> FH_INT["Firehose"] --> S3_INT["S3 Intl Bucket"]
```

### 5. Real-World Applications
- Real-time regional compliance routing (GDPR EU vs. US data residency).
- Periodic ELT connectors (Fivetran/Airbyte-style) extracting SaaS APIs (Stripe, GitHub, Open Library) to S3/warehouses.

### 6. Complete Code Examples
See [consumer.py](../completed/c2-w2-lab1/src/etl/consumer.py) and [endpoint.py](../completed/c2-w2-assignment/src/endpoint.py). Key pagination loop:
```python
while len(works_response_json.get("entries", [])) > 0:
    works_url = f"{author_works_url}?offset={offset}&limit={limit}"
    works_response = requests.get(url=works_url)
    works_response_json = works_response.json()
    works_data.extend(works_response_json.get("entries", []))
    offset = offset + limit
```

### 7. Line-by-Line Explanation of Important Code
- `works_response_json = {"entries": [1]}`: Sentinel value so the `while` loop executes at least once before inspecting the first real API response.
- `works_response_json.get("entries", [])`: Safely returns `[]` if `"entries"` is missing, terminating the loop cleanly.
- `offset = offset + limit`: Advances the page window for the next GET request.

### 8. Execution Instructions
```bash
python3 Certification-02/completed/c2-w2-assignment/test_endpoint.py -v
```
For live API extraction:
```bash
cd Certification-02/completed/c2-w2-assignment && python3 src/main.py
```

### 9. Expected Output
- Unit test: `test_get_authors_paginates_works ... ok` (`Ran 1 test in 0.002s`).
- Live run: Writes `author_items_<UTC_TIMESTAMP>.json` with deduplicated authors and all their paginated works.

### 10. Common Errors and Debugging
- **Infinite Pagination Loop:** Forgetting `offset += limit` or checking `len(works_data) > 0` instead of `len(works_response_json.get("entries", [])) > 0`.
- **Double Slash in URL (`https://openlibrary.org//authors/OL1A.json`):** `author_key` already begins with `/authors/`, so concatenate `{base_url}{author_key}.json` without an extra `/`.
- **Kinesis `ExpiredIteratorException`:** Consumer took > 5 minutes between `get_records` calls on the same shard iterator.

### 11. Best Practices
- Always set `timeout=(5, 30)` and exponential backoff retries (`urllib3.util.retry.Retry`) on HTTP requests in production.
- Persist Kinesis sequence numbers (checkpointing in DynamoDB via KCL) so restarts don't reprocess or lose records.

### 12. Security and Performance Considerations
- **Security:** Validate/sanitize external API payloads before downstream storage; use HTTPS and API tokens stored in Secrets Manager.
- **Performance:** Use `requests.Session()` for TCP/TLS connection reuse across hundreds of author API calls, or `asyncio`/`ThreadPoolExecutor` respecting rate limits.

### 13. Interview Questions and Answers
1. **Q: How does Kinesis guarantee ordering of events for a specific user session?**
   - **A:** By using `session_id` as the `PartitionKey`—Kinesis hashes it to the same shard, and records within a single shard are strictly ordered by sequence number.
2. **Q: What are the downsides of offset/limit pagination vs. cursor pagination?**
   - **A:** Offset/limit degrades at high offsets (`OFFSET 100000` scans/discards rows) and can duplicate or skip items if records are inserted/deleted during pagination.
