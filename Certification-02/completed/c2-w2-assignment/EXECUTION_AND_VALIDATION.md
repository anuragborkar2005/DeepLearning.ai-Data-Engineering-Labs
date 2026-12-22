# C2-W2-Assignment: Batch Data Processing from an API — Execution & Validation

## Original vs. Completed Status
- **Original folder:** [c2-w2-assignment](../../../c2-w2-assignment/C2_W2_Assignment.ipynb) (preserved untouched)
- **Completed files:**
  - [C2_W2_Assignment_completed.ipynb](C2_W2_Assignment_completed.ipynb) — Exercises 1 (`get_works_by_subject`) & 2 (`paginated_works_by_subject`) completed.
  - [src/endpoint.py](src/endpoint.py) — Exercise 3 (`get_authors` with paginated works fetching) completed.
  - [src/main.py](src/main.py) — Exercise 4 (`get_authors` loop) completed.
  - [test_endpoint.py](test_endpoint.py) — Unit test verifying `get_authors` URL construction and pagination.

## Validation Status
| Component | Status | Method |
|---|---|---|
| `src/endpoint.py`, `src/main.py` | Tested (syntax + unit test) | `py_compile` & `test_endpoint.py` (1/1 passed with mocked `requests`) |
| Live Open Library API calls | Untested locally | Requires outbound network access to `openlibrary.org` |

## Execution Instructions
```bash
cd Certification-02/completed/c2-w2-assignment
python3 src/main.py
```

## Expected Output
- Fetches programming works (2022–2026) from Open Library, deduplicates author keys, fetches each author's details + paginated works, and writes `author_items_<UTC_TIMESTAMP>.json`.
