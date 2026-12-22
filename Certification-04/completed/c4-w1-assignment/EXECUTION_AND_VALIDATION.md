# Execution & Validation — c4-w1-assignment (Data Modeling with dbt)

## Completed Files
- [C4_W1_Assignment_completed.ipynb](C4_W1_Assignment_completed.ipynb)
- [classicmodels_modeling/dbt_project.yml](classicmodels_modeling/dbt_project.yml)
- [classicmodels_modeling/packages.yml](classicmodels_modeling/packages.yml)
- [classicmodels_modeling/models/star_schema/](classicmodels_modeling/models/star_schema/schema.yml) (`fact_orders.sql`, `dim_customers.sql`, `dim_employees.sql`, `dim_offices.sql`, `dim_products.sql`, `dates.sql`, `dim_dates.sql`, `schema.yml`)
- [classicmodels_modeling/models/obt/](classicmodels_modeling/models/obt/schema.yml) (`orders_obt.sql`, `schema.yml`)

## Completions Applied
- Created the full `classicmodels_modeling` dbt project with Jinja-templated `{{ var("source_schema") }}` references and `dbt_utils.generate_surrogate_key()` surrogate keys.
- Added `dbt_date.get_date_dimension("2003-01-01", "2005-12-31")` in `dates.sql` and `{{ ref('dates') }}` in `dim_dates.sql`.
- Added `unique` and `not_null` tests in `star_schema/schema.yml` and `dbt_utils.unique_combination_of_columns` in `obt/schema.yml`.

## Validation
- Live `dbt deps`, `dbt run`, and `dbt test` require the lab Postgres RDS endpoint (`profiles.yml` with `<DATABASE_ENDPOINT>`).
