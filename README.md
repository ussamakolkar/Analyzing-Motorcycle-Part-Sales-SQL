# Motorcycle Parts Sales Analysis

SQL analysis of sales data from a company that sells motorcycle parts.

## Contents

- [Business problem](#business-problem)
- [Data](#data)
- [Question 1](#question-1)
- [Question 2](#question-2)
- [Question 3](#question-3)
- [Credit](#credit)

## Business problem

The company has three warehouses and sells to both retail and wholesale customers. It accepts credit card, cash and bank transfer, and each payment method has a different fee. The board, the finance team and the marketing team each want an answer from the sales data.

## Data

The database has one table called `sales`:

| Column | Data type | Description |
|---|---|---|
| `order_number` | `VARCHAR` | Unique order number |
| `date` | `DATE` | Order date, from June to August 2021 |
| `warehouse` | `VARCHAR` | `North`, `Central` or `West` |
| `client_type` | `VARCHAR` | `Retail` or `Wholesale` |
| `product_line` | `VARCHAR` | Type of product ordered |
| `quantity` | `INT` | Number of products ordered |
| `unit_price` | `FLOAT` | Price per product in dollars |
| `total` | `FLOAT` | Total price of the order in dollars |
| `payment` | `VARCHAR` | `Credit card`, `Transfer` or `Cash` |
| `payment_fee` | `FLOAT` | Percentage of `total` charged for the payment method |

---

## Question 1

**The board wants to understand wholesale revenue. Calculate net revenue for each product line, grouped by month and warehouse, for wholesale orders only.**

### Query

```sql
SELECT product_line,
    CASE WHEN EXTRACT('month' from date) = 6 THEN 'June'
        WHEN EXTRACT('month' from date) = 7 THEN 'July'
        WHEN EXTRACT('month' from date) = 8 THEN 'August'
    END as month,
    warehouse,
	SUM(total) - SUM(payment_fee) AS net_revenue
FROM sales
WHERE client_type = 'Wholesale'
GROUP BY product_line, warehouse, month
ORDER BY product_line, month, net_revenue DESC;
```

### Steps

- Use **WHERE** to keep only wholesale orders.
- Use **EXTRACT** to get the month number and **CASE** to turn it into a month name.
- Use **SUM** to get `net_revenue` from `total` and `payment_fee`.
- Use **GROUP BY** to group by product line, warehouse and month.

### Result

| product_line | month | warehouse | net_revenue |
|---|---|---|---:|
| Braking system | August | Central | 3039.41 |
| Braking system | August | West | 2500.67 |
| Braking system | August | North | 1770.84 |
| Braking system | July | Central | 3778.65 |
| Braking system | July | West | 3060.93 |
| Braking system | July | North | 2594.44 |
| Braking system | June | Central | 3684.89 |
| Braking system | June | North | 1487.77 |
| Braking system | June | West | 1212.75 |
| Electrical system | August | North | 4721.12 |

<details>
<summary><b>Show more</b></summary>

| product_line | month | warehouse | net_revenue |
|---|---|---|---:|
| Electrical system | August | Central | 3126.43 |
| Electrical system | August | West | 1241.84 |
| Electrical system | July | Central | 5577.62 |
| Electrical system | July | North | 1710.13 |
| Electrical system | July | West | 449.46 |
| Electrical system | June | Central | 2904.93 |
| Electrical system | June | North | 2022.5 |
| Engine | August | Central | 9528.71 |
| Engine | August | North | 2324.19 |
| Engine | July | Central | 1827.03 |

<details>
<summary><b>Show more</b></summary>

| product_line | month | warehouse | net_revenue |
|---|---|---|---:|
| Engine | July | North | 1007.14 |
| Engine | June | Central | 6548.85 |
| Frame & body | August | Central | 8657.99 |
| Frame & body | August | North | 7898.89 |
| Frame & body | August | West | 829.69 |
| Frame & body | July | North | 6154.61 |
| Frame & body | July | Central | 3135.13 |
| Frame & body | June | Central | 5111.34 |
| Frame & body | June | North | 4910.12 |
| Frame & body | June | West | 2779.74 |

<details>
<summary><b>Show more</b></summary>

| product_line | month | warehouse | net_revenue |
|---|---|---|---:|
| Miscellaneous | August | North | 1841.4 |
| Miscellaneous | August | Central | 1739.76 |
| Miscellaneous | August | West | 813.43 |
| Miscellaneous | July | Central | 3118.44 |
| Miscellaneous | July | North | 2404.65 |
| Miscellaneous | July | West | 1156.8 |
| Miscellaneous | June | West | 2280.97 |
| Miscellaneous | June | Central | 1878.07 |
| Miscellaneous | June | North | 513.99 |
| Suspension & traction | August | Central | 5416.7 |

<details>
<summary><b>Show more</b></summary>

| product_line | month | warehouse | net_revenue |
|---|---|---|---:|
| Suspension & traction | August | North | 4923.69 |
| Suspension & traction | August | West | 1080.79 |
| Suspension & traction | July | Central | 6456.72 |
| Suspension & traction | July | North | 3714.28 |
| Suspension & traction | July | West | 2939.32 |
| Suspension & traction | June | North | 8065.74 |
| Suspension & traction | June | Central | 3325 |
| Suspension & traction | June | West | 2372.52 |

</details>

</details>

</details>

</details>

---

## Question 2

**The finance team wants to compare payment methods. Calculate net revenue for each payment method by warehouse and month, and find the top one for each combination.**

### Query

```sql
WITH revenue_by_product_line AS (
    SELECT 
        CASE
            WHEN EXTRACT(month FROM date) = 6 THEN 'June'
            WHEN EXTRACT(month FROM date) = 7 THEN 'July'
            WHEN EXTRACT(month FROM date) = 8 THEN 'August'
        END AS month, 
        warehouse, 
        payment,
        SUM(total) - SUM(payment_fee) AS net_revenue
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
FROM revenue_by_product_line
ORDER BY warehouse, month, rank;
```

### Steps

- Create a **CTE** to get net revenue for each month, warehouse and payment method.
- Use **RANK()** with **PARTITION BY** month and warehouse to rank the payment methods in each group.
- The payment method with rank 1 is the top one.

### Result

| month | warehouse | payment | net_revenue | rank |
|---|---|---|---:|---:|
| August | Central | Transfer | 31509 | 1 |
| August | Central | Credit card | 15730.34 | 2 |
| August | Central | Cash | 2341.77 | 3 |
| July | Central | Transfer | 23893.59 | 1 |
| July | Central | Credit card | 21241.77 | 2 |
| July | Central | Cash | 3130.38 | 3 |
| June | Central | Transfer | 23453.08 | 1 |
| June | Central | Credit card | 18888.12 | 2 |
| June | Central | Cash | 1784.08 | 3 |
| August | North | Transfer | 23480.13 | 1 |

<details>
<summary><b>Show more</b></summary>

| month | warehouse | payment | net_revenue | rank |
|---|---|---|---:|---:|
| August | North | Credit card | 11084.88 | 2 |
| August | North | Cash | 3194.73 | 3 |
| July | North | Transfer | 17585.25 | 1 |
| July | North | Credit card | 10338.81 | 2 |
| July | North | Cash | 1196.57 | 3 |
| June | North | Transfer | 17000.12 | 1 |
| June | North | Credit card | 13180.04 | 2 |
| June | North | Cash | 3135.73 | 3 |
| August | West | Transfer | 6466.42 | 1 |
| August | West | Credit card | 5744.19 | 2 |

<details>
<summary><b>Show more</b></summary>

| month | warehouse | payment | net_revenue | rank |
|---|---|---|---:|---:|
| August | West | Cash | 686.78 | 3 |
| July | West | Transfer | 7606.51 | 1 |
| July | West | Credit card | 7119.2 | 2 |
| July | West | Cash | 1428.26 | 3 |
| June | West | Transfer | 8645.98 | 1 |
| June | West | Credit card | 6924.45 | 2 |
| June | West | Cash | 2300.8 | 3 |

</details>

</details>

Transfer ranks first for every warehouse in every month.

---

## Question 3

**The marketing team is planning a campaign. Find the most ordered product lines for retail and wholesale customers.**

### Query

```sql
SELECT product_line, SUM(quantity) AS total_quantity, client_type
FROM sales
GROUP BY product_line, client_type
ORDER BY total_quantity DESC
LIMIT 3;
```

### Steps

- Use **SUM(quantity)** to get the total units ordered.
- Use **GROUP BY** to group by product line and client type.
- Use **ORDER BY** and **LIMIT 3** to show the 3 highest totals.

### Result

| product_line | total_quantity | client_type |
|---|---:|---|
| Braking system | 1268 | Wholesale |
| Suspension & traction | 1128 | Wholesale |
| Suspension & traction | 1017 | Retail |

---

## Credit

The dataset and questions are from DataCamp's "Analyzing Motorcycle Part Sales" project.
