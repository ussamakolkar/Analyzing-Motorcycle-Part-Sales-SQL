# Motorcycle Parts Sales Analysis

SQL analysis of 1,000 orders from a motorcycle parts company with three warehouses (North, Central and West), from June to August 2021.

**Tools:** PostgreSQL, DataCamp DataLab

**SQL used:** `CASE`, `EXTRACT`, `GROUP BY`, CTEs, `RANK()`, `PARTITION BY`

## Contents

- [Key findings](#key-findings)
- [Business problem](#business-problem)
- [Data](#data)
- [Question 1: Wholesale net revenue](#question-1)
- [Question 2: Top payment method](#question-2)
- [Question 3: Top 3 product lines](#question-3)
- [Credit](#credit)

## Key findings

- **Wholesale net revenue was $158,046** after payment fees. Central brought in the most at $78,068, then North at $57,486 and West at $22,492.
- **Frame & body was the biggest wholesale product line** at $39,083, just ahead of Suspension & traction at $37,912.
- **Transfer was the top payment method** for every warehouse in every month, because every wholesale order was paid that way.
- **Best sellers differ by customer.** Retail customers ordered the most Suspension & traction parts, and wholesale customers ordered the most Braking system parts.

## Business problem

The company sells to retail and wholesale customers and takes credit card, cash and bank transfer. Each payment method has a different fee. The board, finance and marketing teams each have a question about the sales data.

## Data

One table called `sales`, with one row per order:

| Column | What it holds |
|---|---|
| `order_number` | Unique order ID |
| `date` | Order date |
| `warehouse` | North, Central or West |
| `client_type` | Retail or Wholesale |
| `product_line` | Type of part |
| `quantity` | Units ordered |
| `unit_price` | Price per unit in dollars |
| `total` | Order total in dollars |
| `payment` | Credit card, Transfer or Cash |
| `payment_fee` | Fee as a fraction of the total, so 0.03 means 3% |

The data covers 1 June to 28 August 2021, so August is not a full month.

---

## Question 1

**What is the net revenue from wholesale orders for each product line, by month and warehouse?**

```sql
SELECT product_line,
    CASE WHEN EXTRACT('month' from date) = 6 THEN 'June'
        WHEN EXTRACT('month' from date) = 7 THEN 'July'
        WHEN EXTRACT('month' from date) = 8 THEN 'August'
    END as month,
    warehouse,
    ROUND(SUM(total * (1 - payment_fee))::numeric, 2) AS net_revenue
FROM sales
WHERE client_type = 'Wholesale'
GROUP BY product_line, warehouse, month
ORDER BY product_line, month, net_revenue DESC;
```

#### Steps

- Use **WHERE** to keep only wholesale orders.
- Use **EXTRACT** to get the month number from the date, and **CASE** to turn it into a month name.
- Work out net revenue with `total * (1 - payment_fee)`. The fee is a percentage, so a fee of 0.01 means 1% of the order is lost.
- Use **SUM** and **GROUP BY** to add it up for each product line, month and warehouse.

#### Output

First 10 rows:

| product_line | month | warehouse | net_revenue |
|---|---|---|---:|
| Braking system | August | Central | 3009.10 |
| Braking system | August | West | 2475.71 |
| Braking system | August | North | 1753.19 |
| Braking system | July | Central | 3740.94 |
| Braking system | July | West | 3030.39 |
| Braking system | July | North | 2568.55 |
| Braking system | June | Central | 3648.14 |
| Braking system | June | North | 1472.93 |
| Braking system | June | West | 1200.64 |
| Electrical system | August | North | 4673.99 |

<details>
<summary>Show all 48 rows</summary>

| product_line | month | warehouse | net_revenue |
|---|---|---|---:|
| Braking system | August | Central | 3009.10 |
| Braking system | August | West | 2475.71 |
| Braking system | August | North | 1753.19 |
| Braking system | July | Central | 3740.94 |
| Braking system | July | West | 3030.39 |
| Braking system | July | North | 2568.55 |
| Braking system | June | Central | 3648.14 |
| Braking system | June | North | 1472.93 |
| Braking system | June | West | 1200.64 |
| Electrical system | August | North | 4673.99 |
| Electrical system | August | Central | 3095.22 |
| Electrical system | August | West | 1229.45 |
| Electrical system | July | Central | 5521.94 |
| Electrical system | July | North | 1693.06 |
| Electrical system | July | West | 444.98 |
| Electrical system | June | Central | 2875.93 |
| Electrical system | June | North | 2002.30 |
| Engine | August | Central | 9433.48 |
| Engine | August | North | 2300.96 |
| Engine | July | Central | 1808.77 |
| Engine | July | North | 997.08 |
| Engine | June | Central | 6483.40 |
| Frame & body | August | Central | 8571.50 |
| Frame & body | August | North | 7819.95 |
| Frame & body | August | West | 821.40 |
| Frame & body | July | North | 6093.11 |
| Frame & body | July | Central | 3103.82 |
| Frame & body | June | Central | 5060.29 |
| Frame & body | June | North | 4861.08 |
| Frame & body | June | West | 2751.96 |
| Miscellaneous | August | North | 1823.03 |
| Miscellaneous | August | Central | 1722.40 |
| Miscellaneous | August | West | 805.31 |
| Miscellaneous | July | Central | 3087.31 |
| Miscellaneous | July | North | 2380.63 |
| Miscellaneous | July | West | 1145.26 |
| Miscellaneous | June | West | 2258.20 |
| Miscellaneous | June | Central | 1859.34 |
| Miscellaneous | June | North | 508.86 |
| Suspension & traction | August | Central | 5362.59 |
| Suspension & traction | August | North | 4874.51 |
| Suspension & traction | August | West | 1069.99 |
| Suspension & traction | July | Central | 6392.23 |
| Suspension & traction | July | North | 3677.21 |
| Suspension & traction | July | West | 2909.98 |
| Suspension & traction | June | North | 7985.17 |
| Suspension & traction | June | Central | 3291.80 |
| Suspension & traction | June | West | 2348.83 |

</details>

#### Answer

Central's Engine sales in August were the highest, at $9,433.48. West had no wholesale Engine orders.

---

## Question 2

**Which payment method brings in the most net revenue for each warehouse in each month?**

```sql
WITH revenue_by_payment AS (
    SELECT
        CASE
            WHEN EXTRACT(month FROM date) = 6 THEN 'June'
            WHEN EXTRACT(month FROM date) = 7 THEN 'July'
            WHEN EXTRACT(month FROM date) = 8 THEN 'August'
        END AS month,
        warehouse,
        payment,
        ROUND(SUM(total * (1 - payment_fee))::numeric, 2) AS net_revenue
    FROM sales
    WHERE EXTRACT(month FROM date) IN (6, 7, 8)
    GROUP BY
        CASE
            WHEN EXTRACT(month FROM date) = 6 THEN 'June'
            WHEN EXTRACT(month FROM date) = 7 THEN 'July'
            WHEN EXTRACT(month FROM date) = 8 THEN 'August'
        END,
        warehouse,
        payment
)

SELECT
    month,
    warehouse,
    payment,
    net_revenue,
    RANK() OVER(PARTITION BY month, warehouse ORDER BY net_revenue DESC) AS rank
FROM revenue_by_payment
ORDER BY warehouse, month, rank;
```

#### Steps

- Create a CTE called `revenue_by_payment` to get net revenue for each month, warehouse and payment method.
- Use **RANK()** to put the payment methods in order from highest to lowest net revenue.
- Use **PARTITION BY** month and warehouse so the ranking starts again for each combination.
- The top payment method is the one with rank 1.

#### Output

| month | warehouse | payment | net_revenue | rank |
|---|---|---|---:|---:|
| August | Central | Transfer | 31194.29 | 1 |
| August | Central | Credit card | 15261.08 | 2 |
| August | Central | Cash | 2341.77 | 3 |
| July | Central | Transfer | 23655.01 | 1 |
| July | Central | Credit card | 20608.01 | 2 |
| July | Central | Cash | 3130.38 | 3 |
| June | Central | Transfer | 23218.90 | 1 |
| June | Central | Credit card | 18324.71 | 2 |
| June | Central | Cash | 1784.08 | 3 |
| August | North | Transfer | 23245.63 | 1 |
| August | North | Credit card | 10754.49 | 2 |
| August | North | Cash | 3194.73 | 3 |
| July | North | Transfer | 17409.64 | 1 |
| July | North | Credit card | 10030.65 | 2 |
| July | North | Cash | 1196.57 | 3 |
| June | North | Transfer | 16830.35 | 1 |
| June | North | Credit card | 12786.88 | 2 |
| June | North | Cash | 3135.73 | 3 |
| August | West | Transfer | 6401.86 | 1 |
| August | West | Credit card | 5572.91 | 2 |
| August | West | Cash | 686.78 | 3 |
| July | West | Transfer | 7530.60 | 1 |
| July | West | Credit card | 6906.73 | 2 |
| July | West | Cash | 1428.26 | 3 |
| June | West | Transfer | 8559.64 | 1 |
| June | West | Credit card | 6717.97 | 2 |
| June | West | Cash | 2300.80 | 3 |

#### Answer

Transfer ranks first for every warehouse in every month. This is because every wholesale order was paid by transfer, and wholesale orders are much larger. It does not prove that transfer is a more profitable way to pay.

---

## Question 3

**What are the 3 most ordered product lines for retail and for wholesale customers?**

```sql
WITH ranked_products AS (
    SELECT product_line,
        SUM(quantity) AS total_quantity,
        client_type,
        RANK() OVER(PARTITION BY client_type ORDER BY SUM(quantity) DESC) AS rank
    FROM sales
    GROUP BY product_line, client_type
)

SELECT product_line, total_quantity, client_type, rank
FROM ranked_products
WHERE rank <= 3
ORDER BY client_type, rank;
```

#### Steps

- Create a CTE called `ranked_products` and use **SUM(quantity)** to count the units ordered.
- Use **RANK()** with **PARTITION BY** client type, so retail and wholesale are ranked separately.
- Use **WHERE** to keep ranks 1 to 3. Using `LIMIT 3` would only give 3 rows in total, not 3 for each client type.

#### Output

| product_line | total_quantity | client_type | rank |
|---|---:|---|---:|
| Suspension & traction | 1017 | Retail | 1 |
| Braking system | 862 | Retail | 2 |
| Electrical system | 862 | Retail | 2 |
| Braking system | 1268 | Wholesale | 1 |
| Suspension & traction | 1128 | Wholesale | 2 |
| Frame & body | 932 | Wholesale | 3 |

#### Answer

Suspension & traction is the most ordered product line for retail, and Braking system is the most ordered for wholesale. Electrical system and Braking system tie for second place in retail.

---

## Credit

The dataset and questions come from DataCamp's "Analyzing Motorcycle Part Sales" project, and Question 1 builds on its solution.
