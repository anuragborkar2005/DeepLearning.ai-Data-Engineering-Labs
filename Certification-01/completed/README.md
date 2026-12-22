# Certification 01 — Completed Assignments Summary

All original files in `c1-w2/`, `c1-w3/`, and `c1-w4/` are preserved untouched.

| Assignment | Topic | Status | Fixes / Completions Applied | Local Test Status |
|---|---|---|---|---|
| [c1-w2](c1-w2/EXECUTION_AND_VALIDATION.md) | Data Engineering Lifecycle & Batch ETL | Completed & Fixed | Fixed `fact_orders` `mapping` missing `"customers"` & `productslines` typo in `glue_job.py` | `py_compile` passed; AWS Glue/Athena untested locally |
| [c1-w3](c1-w3/EXECUTION_AND_VALIDATION.md) | Good Data Architecture & Scalability | Verified | Console/CLI assignment; execution checklist & commands documented | AWS Console/CLI untested locally |
| [c1-w4](c1-w4/EXECUTION_AND_VALIDATION.md) | End-to-End Batch & Streaming ML Pipelines | Completed & Fixed | Uncommented TF modules/outputs; fixed missing data sources in `etl/network.tf`; fixed `base64.b64encode(...).decode("utf-8")` runtime bug in Lambda | `py_compile` + `test_transformation_lambda.py` passed (1/1); AWS RDS/Kinesis untested locally |
