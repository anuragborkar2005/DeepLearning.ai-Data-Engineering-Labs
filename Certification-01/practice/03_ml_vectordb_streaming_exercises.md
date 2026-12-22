# Practice Exercises — Cert 1 Module 3: ML Batch, Vector DB (`pgvector`), & Streaming Pipelines

> **Solutions:** [03_ml_vectordb_streaming_solutions.md](03_ml_vectordb_streaming_solutions.md)

## Beginner Exercises (5)
1. What is a vector embedding, and why store it in PostgreSQL `pgvector` instead of plain S3 CSVs?
2. Write the SQL command to enable the `vector` extension in PostgreSQL.
3. Explain what `aws_s3.table_import_from_s3` does in `c1-w4/sql/embeddings.sql`.
4. Identify the bug in `base64.b64encode(json.dumps(payload).encode("utf-8"))` inside a Firehose Lambda.
5. In `c1-w4/terraform/main.tf`, what does `depends_on = [module.vector_db]` enforce?

## Intermediate Exercises (5)
1. Write a `pgvector` SQL query to find the top 5 most similar items to a given vector `[0.1, 0.2, 0.3]` using cosine distance (`<=>`).
2. Add error handling to `transformation_lambda/main.py` so a malformed record returns `"result": "ProcessingFailed"` instead of crashing the entire Firehose batch.
3. Explain why `c1-w4/terraform/modules/etl/glue.tf` failed without `data "aws_subnet" "public_a"` in `network.tf`.
4. Write a `unittest` case for `transformation_lambda/main.py` when `usr_emb` is returned as a dict vs. a list.
5. How does Firehose `BufferingHints` (`SizeInMBs`, `IntervalInSeconds`) trade off latency vs. S3 file count?

## Advanced Exercises (3)
1. Compare **IVFFlat** vs. **HNSW** indexes in `pgvector` for 10 million 768-dimensional embeddings (build time, memory, recall, query latency).
2. Design a **Dead-Letter Queue (DLQ) & Replay** architecture for failed records in Firehose (`ErrorOutputPrefix` in S3 -> Lambda/Glue replay).
3. Optimize `transformation_lambda/main.py`: currently it makes 3 sequential HTTP calls per record in a loop. How would you reduce latency by 5–10x?

## Real-World Engineering Challenges (2)
1. **Embedding Drift:** Your ML team retrains the recommendation model weekly, changing embedding dimensions from 64 to 128. Design a zero-downtime `pgvector` table/alias swap so live streaming inference never breaks.
2. **Cold-Start User Problem:** A brand-new user has an empty `browse_history` (`[]`), causing `random.choice(payload["browse_history"])` in `main.py` line 161 to raise `IndexError`. Fix and design a fallback strategy.

## Mini-Project (1)
Build a local Python script that:
1. Generates 100 synthetic 8-dimensional item embeddings and 10 user embeddings.
2. Implements exact cosine similarity search in pure Python/NumPy.
3. Simulates a Firehose batch event (`{"records": [...]}`), runs `lambda_handler` (with a local mock inference function), and verifies every output record decodes cleanly back to JSON.
