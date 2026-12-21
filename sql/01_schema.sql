-- Creates the tables. Safe to re-run: it drops and rebuilds everything.
DROP TABLE IF EXISTS orders, payment_methods, product_lines, warehouses, staging_sales;

-- Raw copy of the CSV, one column per CSV column.
CREATE TABLE staging_sales (
    row_index     INT,
    order_number  TEXT,
    order_date    TIMESTAMP,
    warehouse     TEXT,
    client_type   TEXT,
    product_line  TEXT,
    quantity      INT,
    unit_price    NUMERIC(10, 2),
    total         NUMERIC(10, 2),
    payment       TEXT,
    payment_fee   NUMERIC(5, 4)
);

CREATE TABLE warehouses (
    warehouse_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    warehouse_name TEXT NOT NULL UNIQUE
);

CREATE TABLE product_lines (
    product_line_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_line_name TEXT NOT NULL UNIQUE
);

-- The fee depends only on the payment method, so it is stored once here.
-- fee_rate is a fraction: 0.03 means 3% of the order total.
CREATE TABLE payment_methods (
    payment_method_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    method_name       TEXT NOT NULL UNIQUE,
    fee_rate          NUMERIC(5, 4) NOT NULL CHECK (fee_rate BETWEEN 0 AND 1)
);

CREATE TABLE orders (
    order_number      TEXT PRIMARY KEY,
    order_date        DATE NOT NULL,
    client_type       TEXT NOT NULL CHECK (client_type IN ('Retail', 'Wholesale')),
    warehouse_id      INT NOT NULL REFERENCES warehouses,
    product_line_id   INT NOT NULL REFERENCES product_lines,
    payment_method_id INT NOT NULL REFERENCES payment_methods,
    quantity          INT NOT NULL CHECK (quantity > 0),
    unit_price        NUMERIC(10, 2) NOT NULL,
    total             NUMERIC(10, 2) NOT NULL
);
