# Certification 02 — Completed Labs & Assignments Summary

All original files in `c2-w1-*`, `c2-w2-*`, `c2-w3-*`, and `c2-w4-*` are preserved untouched.

| Module | Topic | Status | Local Test Status |
|---|---|---|---|
| [c2-w1-lab1](c2-w1-lab1/EXECUTION_AND_VALIDATION.md) | SQL & Relational Databases | Completed (12/12 exercises) | All 12 SQL queries executed in SQLite |
| [c2-w1-lab2](c2-w1-lab2/EXECUTION_AND_VALIDATION.md) | Amazon DynamoDB NoSQL | Completed (11/11 exercises) | `ast.parse()` passed; AWS API untested locally |
| [c2-w1-lab3](c2-w1-lab3/EXECUTION_AND_VALIDATION.md) | Amazon S3 Object Storage | Completed (Exercises 2–4) | `ast.parse()` passed; AWS S3 untested locally |
| [c2-w1-assignment](c2-w1-assignment/EXECUTION_AND_VALIDATION.md) | Database Connectivity Troubleshooting | Verified | SQL DDL/copy reviewed; AWS VPC/RDS untested locally |
| [c2-w2-lab1](c2-w2-lab1/EXECUTION_AND_VALIDATION.md) | Streaming Ingestion (Kinesis) | Completed (Notebook + `consumer.py`) | `py_compile` & `ast.parse()` passed; Kinesis untested locally |
| [c2-w2-assignment](c2-w2-assignment/EXECUTION_AND_VALIDATION.md) | Batch API Processing (Open Library) | Completed (Exercises 1–4) | `py_compile` + `test_endpoint.py` (1/1 passed, mocked `requests`) |
| [c2-w3-lab1](c2-w3-lab1/EXECUTION_AND_VALIDATION.md) | DataOps with Terraform | Completed (`terraform/`) | Requires AWS VPC/subnet IDs & state bucket |
| [c2-w3-lab2](c2-w3-lab2/EXECUTION_AND_VALIDATION.md) | Monitoring with CloudWatch | Completed & Fixed (restored `rds.tf`, fixed `outputs.tf`, uncommented `cloudwatch.tf`) | Requires `setup.sh` & AWS sandbox |
| [c2-w3-assignment](c2-w3-assignment/EXECUTION_AND_VALIDATION.md) | Data Quality with Great Expectations | Completed (6/6 exercises) | `ast.parse()` passed; live GX/RDS untested locally |
| [c2-w4-lab1](c2-w4-lab1/EXECUTION_AND_VALIDATION.md) | Airflow 101 Pipeline | Completed (Exercises 1–9 + `/sessions` fix) | `py_compile` passed; Airflow untested locally |
| [c2-w4-lab2](c2-w4-lab2/EXECUTION_AND_VALIDATION.md) | Airflow Best Practices | Completed (`simple_dag.py` + `grouped_tasks_dag.py`) | `py_compile` passed; Airflow untested locally |
| [c2-w4-assignment](c2-w4-assignment/EXECUTION_AND_VALIDATION.md) | Advanced Airflow + GX + Dynamic DAGs | Completed (Exercises 1–4 + template + 3 generated DAGs) | `py_compile` passed on all 4 DAGs; Airflow untested locally |
