# Pharmacy Analytics with dbt

A dbt project that turns the raw exports of an online pharmacy into a tested, documented star schema for reporting.
It rebuilds my university course work ([Course-Work-LR-2024](https://github.com/anastasis3/Course-Work-LR-2024)), where the same
pipeline was written as plain SQL scripts in PostgreSQL, as a modern analytics engineering project.

**Stack:** dbt Core, DuckDB (runs locally, no server needed), SQL, Git

## Layers

```mermaid
flowchart LR
    subgraph raw [raw: seeds]
        RU[raw_users] & RP[raw_products] & RC[raw_categories] & RO[raw_order_lines] & RR[raw_reviews] & MAP[legacy_medicine_id_map]
    end
    subgraph staging [staging: views]
        SU[stg_users] & SP[stg_products] & SC[stg_categories] & SOL[stg_order_lines] & SO[stg_orders] & SR[stg_reviews]
    end
    subgraph marts [marts: tables]
        DC[dim_customers] & DP[dim_products] & DD[dim_date] & FOL[fct_order_lines] & FR[fct_reviews] & RPT[rpt_monthly_sales]
    end
    RU --> SU --> DC
    RP --> SP --> DP
    RC --> SC --> DP
    RO --> SOL --> FOL
    MAP --> SOL
    SOL --> SO --> DD
    RR --> SR --> FR
    FOL & DP & DD --> RPT
```

| Layer | What happens there |
|---|---|
| **raw** (seeds) | CSV exports loaded as they are, including their problems: mixed delimiters, a `M/D/YYYY` date format, order headers repeated on every line, products referenced by name in reviews. |
| **staging** (views) | Cleaning and typing: trimming, lower-casing emails, parsing dates, surrogate keys for products, mapping legacy medicine ids, and deduplicating order headers with `ROW_NUMBER`. **Password hashes and phone numbers are dropped here**, so they never reach the marts. |
| **marts** (tables) | Star schema for BI: `fct_order_lines` (grain: one row per order line), `fct_reviews` (one row per review), dimensions for customers, products and dates, and `rpt_monthly_sales` (revenue by month and category). |
| **snapshots** | `customers_snapshot` keeps SCD Type 2 history of customer address and role. |

## Tests

69 nodes run on every `dbt build`, including 48 data tests:

- `unique` and `not_null` on every primary key
- `relationships` from facts to dimensions and from staging tables to each other
- `accepted_values` on the user role
- Custom generic tests: `value_between` (ratings 1–5, quantities) and a unique combination of columns for the line-level grain
- Two singular **data quality checks** with `severity: warn`

### What the data quality checks found

The warnings are real issues in the source data, kept visible on purpose:

| Check | Finding |
|---|---|
| `assert_order_total_matches_lines` | 3 of 4 orders have a reported total that differs from the sum of their lines (for example, order 3: 18.98 reported vs 9.98 from lines). |
| `assert_unit_price_matches_list_price` | 1 order line sold Ibuprofen at 4.99 while the catalogue price is 5.99. |

In a real team these would go to the data owner rather than being silently "fixed" in the model.

## Run it

```bash
python -m pip install dbt-duckdb
dbt build --profiles-dir .          # seeds, models, snapshot and tests
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .     # documentation site with the lineage graph
```

To see SCD Type 2 in action, change a customer's address in `seeds/raw_users.csv` and run `dbt build --profiles-dir .` again: the snapshot closes the old row (`dbt_valid_to`) and adds a new one.

## Project structure

```
seeds/       raw CSV exports + seed configs (_seeds.yml)
models/
  staging/   stg_* views + tests and docs (_staging.yml)
  marts/     dim_*, fct_*, rpt_* tables + tests and docs (_marts.yml)
snapshots/   customers_snapshot (SCD Type 2)
tests/       singular data quality tests
macros/      custom generic tests, schema naming
```

## Author

Anastasiya Kupreichyk · [github.com/anastasis3](https://github.com/anastasis3)
