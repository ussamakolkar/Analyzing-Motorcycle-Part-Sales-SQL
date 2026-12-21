-- Checks to run before trusting any result.

-- 1. Did every row make it from the CSV into orders?
SELECT (SELECT COUNT(*) FROM staging_sales) AS csv_rows,
       (SELECT COUNT(*) FROM orders)        AS order_rows;

-- 2. What dates are covered? August stops early, which matters for trends.
SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order
FROM orders;

-- 3. Does total match quantity * unit_price? Small gaps are rounding.
SELECT COUNT(*) FILTER (WHERE ABS(total - quantity * unit_price) > 0.25) AS mismatched_orders,
       MAX(ABS(total - quantity * unit_price))                           AS largest_gap
FROM orders;

-- 4. Which payment methods does each client type use?
SELECT o.client_type, pm.method_name, pm.fee_rate, COUNT(*) AS orders
FROM orders o
JOIN payment_methods pm USING (payment_method_id)
GROUP BY o.client_type, pm.method_name, pm.fee_rate
ORDER BY o.client_type, orders DESC;
