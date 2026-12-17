-- =====================================================================
-- E-commerce Sales & Customer Analytics
-- 01_schema.sql : database schema (SQLite)
-- Star-like model: customers, products -> orders -> order_items
-- =====================================================================

PRAGMA foreign_keys = ON;

DROP VIEW  IF EXISTS vw_order_lines;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- ---------------------------------------------------------------------
-- Customers
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id         INTEGER PRIMARY KEY,
    customer_name       TEXT    NOT NULL,
    gender              TEXT    NOT NULL CHECK (gender IN ('Male', 'Female')),
    age                 INTEGER NOT NULL CHECK (age BETWEEN 16 AND 90),
    region              TEXT    NOT NULL,
    city                TEXT    NOT NULL,
    acquisition_channel TEXT    NOT NULL,
    signup_date         DATE    NOT NULL
);

-- ---------------------------------------------------------------------
-- Products
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_id   INTEGER PRIMARY KEY,
    product_name TEXT NOT NULL UNIQUE,
    category     TEXT NOT NULL,
    subcategory  TEXT NOT NULL,
    brand        TEXT NOT NULL,
    list_price   REAL NOT NULL CHECK (list_price > 0),
    unit_cost    REAL NOT NULL CHECK (unit_cost > 0)
);

-- ---------------------------------------------------------------------
-- Orders (one row per order)
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id       INTEGER PRIMARY KEY,
    customer_id    INTEGER NOT NULL REFERENCES customers (customer_id),
    order_date     DATE    NOT NULL,
    delivery_date  DATE,                       -- NULL when the order was cancelled
    status         TEXT    NOT NULL CHECK (status IN ('Delivered', 'Returned', 'Cancelled')),
    payment_method TEXT    NOT NULL,
    shipping_cost  REAL    NOT NULL DEFAULT 0 CHECK (shipping_cost >= 0)
);

-- ---------------------------------------------------------------------
-- Order items (one row per product in an order)
-- ---------------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id      INTEGER NOT NULL REFERENCES orders (order_id),
    product_id    INTEGER NOT NULL REFERENCES products (product_id),
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    unit_price    REAL    NOT NULL CHECK (unit_price > 0),
    discount      REAL    NOT NULL DEFAULT 0 CHECK (discount BETWEEN 0 AND 0.5),
    UNIQUE (order_id, product_id)
);

CREATE INDEX ix_orders_customer   ON orders (customer_id);
CREATE INDEX ix_orders_date       ON orders (order_date);
CREATE INDEX ix_items_order       ON order_items (order_id);
CREATE INDEX ix_items_product     ON order_items (product_id);

-- ---------------------------------------------------------------------
-- Reusable line-level view: revenue / cost / profit per order line.
-- Used by every analysis query and exported as the Power BI fact table.
-- ---------------------------------------------------------------------
CREATE VIEW vw_order_lines AS
SELECT oi.order_item_id,
       o.order_id,
       o.customer_id,
       oi.product_id,
       o.order_date,
       o.delivery_date,
       CAST(julianday(o.delivery_date) - julianday(o.order_date) AS INTEGER)        AS delivery_days,
       o.status,
       o.payment_method,
       oi.quantity,
       oi.unit_price,
       oi.discount,
       ROUND(oi.quantity * oi.unit_price * (1 - oi.discount), 2)                     AS revenue,
       ROUND(oi.quantity * p.unit_cost, 2)                                           AS cost,
       ROUND(oi.quantity * oi.unit_price * (1 - oi.discount) - oi.quantity * p.unit_cost, 2) AS profit
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id;
