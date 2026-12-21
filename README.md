# Motorcycle Parts Sales Analysis (PostgreSQL)

SQL analysis of 1,000 orders from a motorcycle parts company with three warehouses, 1 June to 28 August 2021. The aim is to see where net revenue comes from once payment fees are taken off.

## Key findings

- **Net revenue was $284,208.** Wholesale was only 225 of the 1,000 orders but 55% of gross revenue.
- **Two product lines bring in almost half of net revenue:** Suspension & traction (25.2%) and Frame & body (23.9%).
- **Card fees are the main payment cost.** Credit cards charge 3% and made up $3,308 of the $4,905 paid in fees.
- **West is shrinking.** Its net revenue per day fell 12.7% in July and 11.6% in August. Central grew in both months.
- **Wholesale buyers do not get lower prices.** The average is $30.82 per unit against $30.72 for retail, and the gap stays small within every product line.

**A result to be careful with:** Transfer is the top payment method in every warehouse and month. That does not mean transfers are better. Every wholesale order is paid by transfer and no retail order is, so the ranking is really showing wholesale against retail.

## Database design

The source is one flat CSV. I split it into four tables so that the fee rate and names are stored once.

```mermaid
erDiagram
    warehouses ||--o{ orders : ships
    product_lines ||--o{ orders : contains
    payment_methods ||--o{ orders : "paid by"
    orders {
        text order_number PK
        date order_date
        text client_type
        int warehouse_id FK
        int product_line_id FK
        int payment_method_id FK
        int quantity
        numeric unit_price
        numeric total
    }
    warehouses {
        int warehouse_id PK
        text warehouse_name
    }
    product_lines {
        int product_line_id PK
        text product_line_name
    }
    payment_methods {
        int payment_method_id PK
        text method_name
        numeric fee_rate
    }
```

## Questions answered

| # | Question | SQL used |
|---|---|---|
| 1 | Net wholesale revenue by product line, month and warehouse | Joins, `DATE_TRUNC`, `GROUP BY` |
| 2 | Top payment method per warehouse and month | CTE, `RANK()` |
| 3 | Top 3 product lines per client type | CTE, `RANK()` with `PARTITION BY` |
| 4 | What each payment method costs in fees | Window function over an aggregate |
| 5 | Month to month trend per warehouse | Chained CTEs, `LAG()` |
| 6 | Which product lines bring in most revenue | Running total |
| 7 | Retail against wholesale order value and price | Aggregates, share of total |
| 8 | Wholesale discount check within each product line | `FILTER` |

## Decisions I made

- **The fee is a percentage.** `payment_fee` holds values like 0.03, so net revenue is `total * (1 - fee_rate)`. Subtracting the fee directly would take 3 cents off an order instead of 3%.
- **Trends use revenue per day.** August stops on the 28th, so monthly totals are not a fair comparison.
- **`RANK()` keeps ties.** Electrical system and Braking system tie for second place in retail with 862 units each.

## Project files

- `sql/01_schema.sql` creates the tables
- `sql/02_load_data.sql` loads the CSV and fills the tables
- `sql/03_data_checks.sql` checks row counts, dates and totals
- `sql/04_analysis.sql` answers the eight questions

## How to run it

You need PostgreSQL. Get the data by following `data/README.md`, then run this from the project folder:

```bash
createdb -U postgres motorcycle_parts
psql -U postgres -d motorcycle_parts -f sql/01_schema.sql
psql -U postgres -d motorcycle_parts -f sql/02_load_data.sql
psql -U postgres -d motorcycle_parts -f sql/03_data_checks.sql
psql -U postgres -d motorcycle_parts -f sql/04_analysis.sql
```

## Credit

The dataset and the briefs for questions 1 to 3 come from DataCamp's "Analyzing Motorcycle Part Sales" project and its extended challenges. The table design, data checks and questions 4 to 8 are additions.
