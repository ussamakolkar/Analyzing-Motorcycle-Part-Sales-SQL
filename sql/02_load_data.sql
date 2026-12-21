-- Run with psql from the project root, with the file saved as data/sales.csv.
\copy staging_sales FROM 'data/sales.csv' WITH (FORMAT csv, HEADER true)

INSERT INTO warehouses (warehouse_name)
SELECT DISTINCT warehouse FROM staging_sales ORDER BY warehouse;

INSERT INTO product_lines (product_line_name)
SELECT DISTINCT product_line FROM staging_sales ORDER BY product_line;

INSERT INTO payment_methods (method_name, fee_rate)
SELECT DISTINCT payment, payment_fee FROM staging_sales ORDER BY payment;

INSERT INTO orders
SELECT s.order_number,
       s.order_date::DATE,
       s.client_type,
       w.warehouse_id,
       pl.product_line_id,
       pm.payment_method_id,
       s.quantity,
       s.unit_price,
       s.total
FROM staging_sales s
JOIN warehouses w       ON w.warehouse_name = s.warehouse
JOIN product_lines pl   ON pl.product_line_name = s.product_line
JOIN payment_methods pm ON pm.method_name = s.payment;
