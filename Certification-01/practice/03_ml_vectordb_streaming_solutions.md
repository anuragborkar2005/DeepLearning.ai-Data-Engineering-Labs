# Solutions — Cert 1 Module 3: ML Batch, Vector DB (`pgvector`), & Streaming Pipelines

## Beginner Solutions
1. An embedding is a dense numeric vector capturing semantic similarity. `pgvector` supports indexed nearest-neighbor search (`<->`, `<=>`) in milliseconds, unlike scanning raw CSVs.
2. `CREATE EXTENSION IF NOT EXISTS vector;`
3. Imports a CSV directly from S3 into a PostgreSQL table using RDS's `aws_s3` extension and IAM role.
4. `b64encode()` returns `bytes`, which causes `TypeError: Object of type bytes is not JSON serializable` when Lambda serializes the return dict. Fix: append `.decode("utf-8")`.
5. Ensures `module.vector_db` finishes provisioning before `module.streaming_inference` starts.

## Intermediate Solutions
1. `SELECT id, embedding <=> '[0.1,0.2,0.3]' AS dist FROM item_emb ORDER BY dist LIMIT 5;`
2. Wrap the per-record `try...except Exception:` block to append `{"recordId": record["recordId"], "result": "ProcessingFailed", "data": record["data"]}`.
3. `glue.tf` referenced `data.aws_subnet.public_a.id` and `data.aws_security_group.db_sg.id`, which were missing from `modules/etl/network.tf`.
4. Mock `fake_request` to return `{"embedding": [0.1, 0.2]}` and assert `lambda_handler` handles `not isinstance(usr_emb, list)`.
5. Larger buffer = fewer, larger S3 files (better for Athena) but higher end-to-end streaming latency; smaller buffer = lower latency, more small files.

## Advanced Solutions
1. **HNSW** builds a hierarchical navigable small-world graph: faster queries & higher recall without training, at higher memory/build cost. **IVFFlat** uses k-means centroids: lower memory, faster build, requires `VACUUM`/`ANALYZE` and tuning `lists`/`probes`.
2. Firehose writes failed records to `s3://bucket/errors/`; an EventBridge/S3 trigger invokes a replay Lambda or Glue job after the root cause is fixed.
3. Move `http = urllib3.PoolManager()` to module scope; batch multiple users/items into a single `/batch_inference` call or parallelize per-record HTTP calls with `ThreadPoolExecutor`.

## Real-World Challenges
1. **Embedding Drift:** Create a new table `item_emb_v2 (id TEXT, embedding vector(128))`, bulk load via `aws_s3.table_import_from_s3`, build HNSW index, and atomically swap a PostgreSQL `VIEW` (`CREATE OR REPLACE VIEW item_emb_live AS SELECT * FROM item_emb_v2;`) or update model version config.
2. **Cold-Start Fix:** Guard `if payload.get("browse_history"): ... else: similar_items = get_popular_items(...)` so `random.choice([])` never raises `IndexError`.

## Mini-Project Solution Outline
Use `np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b))` for cosine similarity, encode synthetic events with `base64.b64encode(...).decode("utf-8")`, invoke `lambda_handler`, and assert `json.loads(base64.b64decode(rec["data"]))` contains `"recommended_items"`.
