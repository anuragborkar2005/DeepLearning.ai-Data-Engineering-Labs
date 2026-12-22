# C2-W2-Lab1: Streaming Ingestion with Amazon Kinesis — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w2-lab1](../../../c2-w2-lab1/C2_W2_Lab_1_Streaming_Ingestion.ipynb) (preserved untouched)
- **Completed files:**
  - [C2_W2_Lab_1_Streaming_Ingestion_completed.ipynb](C2_W2_Lab_1_Streaming_Ingestion_completed.ipynb) — S3 buckets, Kinesis Data Streams, and Kinesis Firehose delivery stream calls completed.
  - [src/etl/consumer.py](src/etl/consumer.py) — Completed `poll_shards()` steps 2.2.3–2.2.8 (`processing_timestamp`, `overall_product_quantity`, `overall_in_shopping_cart`, `total_different_products`, and `USA` vs `International` routing).

## Validation Status
| Component | Status | Method |
|---|---|---|
| `consumer.py` & notebook code cells | Tested (syntax) | `python3 -m py_compile` & `ast.parse()` passed |
| Live Kinesis / Firehose / S3 | Untested locally | Requires AWS sandbox credentials |

## Execution Instructions (AWS Sandbox)
1. Run [C2_W2_Lab_1_Streaming_Ingestion_completed.ipynb](C2_W2_Lab_1_Streaming_Ingestion_completed.ipynb) to create S3 buckets, Kinesis Data Streams, and Firehose delivery streams.
2. Start the producer (`python src/cli/producer_from_cli.py`) and consumer (`python src/etl/consumer.py`).

## Expected Output
- Producer emits simulated user session JSON events to the source Kinesis stream.
- Consumer enriches each event with cart/browse metrics and routes `"USA"` vs `"International"` records to their respective Firehose -> S3 buckets.
