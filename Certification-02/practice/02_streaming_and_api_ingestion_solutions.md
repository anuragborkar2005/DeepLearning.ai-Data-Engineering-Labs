# Solutions — Cert 2 Module 2: Streaming & Batch API Ingestion

## Beginner Solutions
1. A Shard is the base throughput unit of a Kinesis Data Stream: **1 MB/s or 1,000 records/s write** and **2 MB/s read**.
2. Ensures all events for the same `session_id` hash to the same shard, preserving strict per-session event ordering.
3. `author_key` already starts with `"/authors/..."`, so adding another `/` would produce a double slash `//authors/...`.
4. `resp = requests.get(url, timeout=10); resp.raise_for_status()`
5. Provides the cursor for the next `get_records()` call so the consumer advances through the shard without re-reading old records.

## Intermediate Solutions
1. `total = len(user_session["browse_history"]); user_session["average_item_quantity"] = overall_product_quantity / total if total else 0`
2. Add `page = 0` and `while len(works_response_json.get("entries", [])) > 0 and page < max_pages: ... page += 1`.
3. `TRIM_HORIZON` reads from the oldest retained record in the shard; `LATEST` reads only new records arriving after iterator creation.
4. Mock `requests.get.side_effect = requests.exceptions.RequestException("boom")` and assert `get_paginated_works_by_subject("https://example.com") == []`.
5. Use `with ThreadPoolExecutor(max_workers=5) as ex: futures = {ex.submit(get_authors, BASE_URL, k, **kwargs): k for k in author_keys}` and collect results as they complete.

## Advanced Solutions
1. Store `(stream_name, shard_id) -> last_sequence_number` in DynamoDB after each batch; on restart, request `ShardIteratorType="AFTER_SEQUENCE_NUMBER", StartingSequenceNumber=last_seq`.
2. Loop up to `max_retries`: on `status_code == 429`, sleep `int(resp.headers.get("Retry-After", 2 ** attempt)) + random.uniform(0, 1)`.
3. `UpdateShardCount(TargetShardCount=4)` splits shards; parent shards eventually return `NextShardIterator = None` once drained, signaling the consumer to call `list_shards` and switch to child shards.

## Real-World Challenges
1. **Deduplication:** Deduplicate in-memory or in staging by `work["key"]` (`/works/OL...W`) and `MERGE` / `ON CONFLICT (work_key) DO UPDATE` into PostgreSQL/Iceberg.
2. **Batching:** Buffer up to 500 records (or 5 MB) per destination stream and call `kinesis.put_records(StreamName=..., Records=batch)`, retrying any `FailedRecordCount > 0` items.

## Mini-Project Solution Outline
Reuse the exact enrichment logic from `Certification-02/completed/c2-w2-lab1/src/etl/consumer.py` (`poll_shards`) against an in-memory list of events, writing JSON lines to two files and asserting `usa_count + intl_count == 50`.
