# Execution & Validation — c3-w1-lab1 (Storage Types)

## Completed Files
- [C3_W1_Lab_1_Storage_Types_completed.ipynb](C3_W1_Lab_1_Storage_Types_completed.ipynb)

## Completions Applied
- **Exercise 1:** Implemented `upload_file_to_s3()` using `boto3.client('s3')` and `upload_file()`.
- **Exercise 2:** Uploaded `./data/employees.csv` to `data/csv/employees.csv`.
- **Exercise 3:** Implemented `key_exists_in_s3()` using `head_object()`.
- **Exercise 4–5:** Implemented `read_csv_from_s3()` using `get_object()` + `StringIO` + `pd.read_csv()` and read `data/csv/employees.csv`.
- **Exercise 6–7:** Implemented `upload_pandas_to_s3()` using `put_object()` and uploaded the modified DataFrame.
- **Exercise 8:** Implemented `read_csv_version_from_s3()` passing `VersionId=version_id` to `get_object()`.

## Validation
- `ast.parse()` passed on all Python code cells.
- Live S3/EC2 BlockStorageServer calls require the AWS lab environment.
