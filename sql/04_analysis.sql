-- Net revenue = total * (1 - fee_rate), because the fee is a percentage.

-- Q1. Net wholesale revenue by product line, month and warehouse
SELECT pl.product_line_name                          AS product_line,
       TO_CHAR(DATE_TRUNC('month', o.order_date), 'FMMonth') AS month,
       w.warehouse_name                              AS warehouse,
       ROUND(SUM(o.total * (1 - pm.fee_rate)), 2)    AS net_revenue
FROM orders o
JOIN product_lines pl   USING (product_line_id)
JOIN warehouses w       USING (warehouse_id)
JOIN payment_methods pm USING (payment_method_id)
WHERE o.client_type = 'Wholesale'
GROUP BY pl.product_line_name, DATE_TRUNC('month', o.order_date), w.warehouse_name
ORDER BY pl.product_line_name, DATE_TRUNC('month', o.order_date), net_revenue DESC;

-- Q2. Top payment method by net revenue for each warehouse and month
WITH ranked AS (
    SELECT w.warehouse_name                           AS warehouse,
           DATE_TRUNC('month', o.order_date)          AS month_start,
           pm.method_name                             AS payment_method,
           ROUND(SUM(o.total * (1 - pm.fee_rate)), 2) AS net_revenue,
           RANK() OVER (
               PARTITION BY w.warehouse_name, DATE_TRUNC('month', o.order_date)
               ORDER BY SUM(o.total * (1 - pm.fee_rate)) DESC
           ) AS revenue_rank
    FROM orders o
    JOIN warehouses w       USING (warehouse_id)
    JOIN payment_methods pm USING (payment_method_id)
    GROUP BY w.warehouse_name, DATE_TRUNC('month', o.order_date), pm.method_name
)
SELECT warehouse,
       TO_CHAR(month_start, 'FMMonth') AS month,
       payment_method,
       net_revenue
FROM ranked
WHERE revenue_rank = 1
ORDER BY warehouse, month_start;

-- Q3. Top 3 product lines by units sold for each client type
WITH ranked AS (
    SELECT o.client_type,
           pl.product_line_name AS product_line,
           SUM(o.quantity)      AS units_sold,
           RANK() OVER (
               PARTITION BY o.client_type
               ORDER BY SUM(o.quantity) DESC
           ) AS units_rank
    FROM orders o
    JOIN product_lines pl USING (product_line_id)
    GROUP BY o.client_type, pl.product_line_name
)
SELECT client_type, units_rank, product_line, units_sold
FROM ranked
WHERE units_rank <= 3
ORDER BY client_type, units_rank;

-- Q4. What does each payment method cost in fees?
SELECT pm.method_name                               AS payment_method,
       pm.fee_rate,
       SUM(o.total)                                 AS gross_revenue,
       ROUND(SUM(o.total * pm.fee_rate), 2)         AS fees_paid,
       ROUND(100 * SUM(o.total * pm.fee_rate)
             / SUM(SUM(o.total * pm.fee_rate)) OVER (), 1) AS pct_of_all_fees
FROM orders o
JOIN payment_methods pm USING (payment_method_id)
GROUP BY pm.method_name, pm.fee_rate
ORDER BY fees_paid DESC;

-- Q5. How is each warehouse trending month to month?
-- Uses revenue per day, because August only has data up to the 28th.
WITH days AS (
    SELECT DATE_TRUNC('month', order_date)      AS month_start,
           MAX(EXTRACT(DAY FROM order_date))    AS days_covered
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
),
monthly AS (
    SELECT w.warehouse_name                  AS warehouse,
           DATE_TRUNC('month', o.order_date) AS month_start,
           SUM(o.total * (1 - pm.fee_rate))  AS net_revenue
    FROM orders o
    JOIN warehouses w       USING (warehouse_id)
    JOIN payment_methods pm USING (payment_method_id)
    GROUP BY w.warehouse_name, DATE_TRUNC('month', o.order_date)
),
daily AS (
    SELECT m.warehouse, m.month_start, m.net_revenue,
           m.net_revenue / d.days_covered AS revenue_per_day
    FROM monthly m
    JOIN days d USING (month_start)
)
SELECT warehouse,
       TO_CHAR(month_start, 'FMMonth') AS month,
       ROUND(net_revenue, 2)           AS net_revenue,
       ROUND(revenue_per_day, 2)       AS revenue_per_day,
       ROUND(100 * (revenue_per_day / LAG(revenue_per_day) OVER (
           PARTITION BY warehouse ORDER BY month_start) - 1), 1) AS pct_change
FROM daily
ORDER BY warehouse, month_start;

-- Q6. Which product lines bring in most of the revenue?
WITH product_revenue AS (
    SELECT pl.product_line_name             AS product_line,
           SUM(o.total * (1 - pm.fee_rate)) AS net_revenue
    FROM orders o
    JOIN product_lines pl   USING (product_line_id)
    JOIN payment_methods pm USING (payment_method_id)
    GROUP BY pl.product_line_name
)
SELECT product_line,
       ROUND(net_revenue, 2) AS net_revenue,
       ROUND(100 * net_revenue / SUM(net_revenue) OVER (), 1) AS pct_of_total,
       ROUND(100 * SUM(net_revenue) OVER (ORDER BY net_revenue DESC)
             / SUM(net_revenue) OVER (), 1) AS running_pct
FROM product_revenue
ORDER BY net_revenue DESC;

-- Q7. How do retail and wholesale compare, and do wholesale buyers pay less per unit?
SELECT o.client_type,
       COUNT(*)                                   AS orders,
       ROUND(AVG(o.total), 2)                     AS avg_order_value,
       ROUND(SUM(o.total) / SUM(o.quantity), 2)   AS avg_price_per_unit,
       ROUND(100 * SUM(o.total) / SUM(SUM(o.total)) OVER (), 1) AS pct_of_gross_revenue
FROM orders o
GROUP BY o.client_type
ORDER BY o.client_type;

-- Q8. Same price check within each product line, so product mix cannot hide a discount
SELECT pl.product_line_name AS product_line,
       ROUND(SUM(o.total) FILTER (WHERE o.client_type = 'Retail')
             / SUM(o.quantity) FILTER (WHERE o.client_type = 'Retail'), 2)    AS retail_price,
       ROUND(SUM(o.total) FILTER (WHERE o.client_type = 'Wholesale')
             / SUM(o.quantity) FILTER (WHERE o.client_type = 'Wholesale'), 2) AS wholesale_price
FROM orders o
JOIN product_lines pl USING (product_line_id)
GROUP BY pl.product_line_name
ORDER BY pl.product_line_name;
