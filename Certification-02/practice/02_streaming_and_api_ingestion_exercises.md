# Practice Exercises — Cert 2 Module 2: Streaming & Batch API Ingestion

> **Solutions:** [02_streaming_and_api_ingestion_solutions.md](02_streaming_and_api_ingestion_solutions.md)

## Beginner Exercises (5)
1. What is a Kinesis **Shard**, and what are its write/read throughput limits?
2. In `c2-w2-lab1/src/etl/consumer.py`, why is `PartitionKey=user_session["session_id"]` used in `put_record()`?
3. In `c2-w2-assignment/src/endpoint.py`, why do we use `f"{base_url}{author_key}.json"` without adding `/` between `base_url` and `author_key`?
4. Write a Python snippet using `requests.get` with a 10-second timeout and `response.raise_for_status()`.
5. What does `records_response["NextShardIterator"]` do in a Kinesis consumer loop?

## Intermediate Exercises (5)
1. Modify `consumer.py` to also compute `average_item_quantity` (`overall_product_quantity / total_different_products`, guarding against division by zero).
2. Add a `max_pages` safety cap to `get_authors()` so a broken API that never returns an empty `"entries"` list cannot loop forever.
3. Explain the difference between Kinesis `ShardIteratorType="TRIM_HORIZON"` and `"LATEST"`.
4. Write a `unittest` using `unittest.mock.patch` that verifies `get_paginated_works_by_subject` handles an HTTP error gracefully and returns `[]`.
5. How would you switch `main.py` from sequential `get_authors()` calls to concurrent fetching with `ThreadPoolExecutor(max_workers=5)`?

## Advanced Exercises (3)
1. **Checkpointing & Exactly-Once:** Design a DynamoDB checkpointing mechanism for `consumer.py` so a restarted consumer resumes from the last processed `SequenceNumber` without duplicates.
2. **Rate-Limit Aware Backoff:** Implement an HTTP client wrapper with exponential backoff + jitter on HTTP `429 Too Many Requests` (respecting the `Retry-After` header).
3. **Kinesis Resharding:** If traffic doubles from 1,500 records/sec to 3,000 records/sec on a 2-shard stream, explain how `UpdateShardCount` splits shards and how `consumer.py` must handle closed parent shards.

## Real-World Engineering Challenges (2)
1. **Duplicate API Records:** Offset-based pagination skips or duplicates books when new works are added to Open Library mid-run. Design an idempotent deduplication + upsert strategy in S3/PostgreSQL.
2. **Consumer Lag Spike:** Your Kinesis consumer falls 2 hours behind during a traffic surge because each `put_record` is called one-by-one. Refactor it to use `put_records` batching (up to 500 records/call).

## Mini-Project (1)
Build a local **Streaming + Batch Simulator** in Python:
- A producer generator emits 50 synthetic user session dicts (`USA`, `CA`, `UK`).
- A consumer function enriches each event (`processing_timestamp`, `overall_product_quantity`, `overall_in_shopping_cart`, `total_different_products`) and routes them into `usa_events.jsonl` vs `intl_events.jsonl`.
- Write a `unittest` verifying counts and routing accuracy.
