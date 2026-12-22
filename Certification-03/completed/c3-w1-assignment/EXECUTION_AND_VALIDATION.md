# Execution & Validation — c3-w1-assignment (Graph Databases with Neo4j)

## Completed Files
- [C3_W1_Assignment_completed.ipynb](C3_W1_Assignment_completed.ipynb)

## Completions Applied
- **Exercises 1–7:** Completed Cypher `MATCH`, `DISTINCT labels(n)`, `TYPE(r)`, `properties()`, and `WHERE r.dist > 1000` queries.
- **Exercises 8–13:** Completed `CREATE` route relationship (`CLR` -> `BWC`, `dist: 12`), `SET a.elev = -128`, and `DELETE` queries.
- **Exercises 14–16:** Completed aggregation (`count(r)`), `WITH` filtering (`count_routes=1 and a.country = 'US'`), and variable-length path (`[:Route*..2]`) queries.
- **Exercise 17 (Optional):** Completed `CREATE VECTOR INDEX` Cypher statement for `Airport` nodes on `n.embedding`.

## Validation
- `ast.parse()` passed on all Python code cells.
- Live Neo4j queries require the Neo4j server in the lab environment.
