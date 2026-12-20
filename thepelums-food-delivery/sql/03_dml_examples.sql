-- ============================================================
-- Online Food Delivery - CMPE343 term project
-- 03_dml_examples.sql : INSERT, UPDATE, DELETE and ALTER examples
-- Run 01_schema.sql and 02_data.sql first.
--
-- Part A runs inside a transaction and ends with ROLLBACK, so the
-- data stays the same for the queries. Change ROLLBACK to COMMIT if
-- you want to keep the changes.
-- ============================================================

USE delivery;

START TRANSACTION;

-- ---------- INSERT ----------
-- a new customer (phone is left out, so the default 'Unknown' is used)
INSERT INTO customers (name, birth_date, address)
VALUES ('Nadia Ersoy', '1999-09-09', '8 Mimoza Street');

SELECT customer_id, name, phone FROM customers ORDER BY customer_id DESC LIMIT 1;

-- a new order for this customer with two dishes and a payment
-- (delivery_fee, status and order_date use their default values)
INSERT INTO orders (customer_id, restaurant_id)
VALUES (LAST_INSERT_ID(), 1);

SET @new_order = LAST_INSERT_ID();

INSERT INTO order_details (order_id, item_id, quantity, unit_price)
VALUES (@new_order, 1, 2, 95.00),
       (@new_order, 11, 1, 65.00);

INSERT INTO payments (order_id, amount, method)
VALUES (@new_order, 2 * 95.00 + 65.00 + 15.00, 'card');

SELECT * FROM orders WHERE order_id = @new_order;

-- INSERT ... SELECT: copy the delivered orders of December into a new table
CREATE TEMPORARY TABLE december_orders AS SELECT * FROM orders WHERE 1 = 0;
INSERT INTO december_orders
SELECT * FROM orders WHERE status = 'delivered' AND order_date >= '2026-12-01';
SELECT order_id, customer_id, order_date FROM december_orders;

-- ---------- UPDATE ----------
-- 10% price increase for all desserts
UPDATE menu_items SET price = ROUND(price * 1.10, 2) WHERE category = 'Dessert';
SELECT item_name, price FROM menu_items WHERE category = 'Dessert';

-- the order that was on the way is now delivered
UPDATE orders
SET    status = 'delivered', delivered_date = ADDDATE(order_date, INTERVAL 45 MINUTE)
WHERE  order_id = 3;
SELECT order_id, order_date, delivered_date, status FROM orders WHERE order_id = 3;

-- a courier gets the pending order 4
UPDATE orders SET courier_id = 4, status = 'on_the_way' WHERE order_id = 4;

-- 5% raise for the bicycle couriers
UPDATE couriers SET salary = salary * 1.05 WHERE vehicle = 'bicycle';
SELECT name, vehicle, salary FROM couriers;

-- ---------- DELETE ----------
-- delete a customer who never ordered
DELETE FROM customers WHERE customer_id = 10;

-- delete a cancelled order: its order_details are deleted too (ON DELETE CASCADE)
SELECT COUNT(*) AS lines_before FROM order_details WHERE order_id = 6;
DELETE FROM orders WHERE order_id = 6 AND status = 'cancelled';
SELECT COUNT(*) AS lines_after FROM order_details WHERE order_id = 6;

-- delete a courier: the courier_id of his orders becomes NULL (ON DELETE SET NULL)
SELECT COUNT(*) AS orders_of_courier_5 FROM orders WHERE courier_id = 5;
DELETE FROM couriers WHERE courier_id = 5;
SELECT COUNT(*) AS orders_still_with_courier_5 FROM orders WHERE courier_id = 5;

-- These statements are rejected by the database (try them one by one):
--   DELETE FROM customers WHERE customer_id = 1;
--     -> fails because customer 1 still has orders (ON DELETE RESTRICT)
--   INSERT INTO reviews (order_id, rating) VALUES (1, 7);
--     -> fails because of CHECK (rating BETWEEN 1 AND 5)
--   UPDATE orders SET status = 'lost' WHERE order_id = 1;
--     -> fails because of the CHECK on status

ROLLBACK;

-- ---------- ALTER TABLE ----------
-- (ALTER cannot be rolled back, so we add the column and remove it again)
ALTER TABLE menu_items ADD COLUMN is_vegetarian TINYINT(1) NOT NULL DEFAULT 0;
UPDATE menu_items SET is_vegetarian = 1
WHERE item_name IN ('Margherita Pizza', 'Garlic Bread', 'Lentil Soup', 'Quinoa Bowl', 'Tiramisu');
SELECT item_name, is_vegetarian FROM menu_items WHERE is_vegetarian = 1;

ALTER TABLE menu_items ADD CONSTRAINT ck_menu_items_name CHECK (CHAR_LENGTH(item_name) >= 3);
ALTER TABLE menu_items DROP CONSTRAINT ck_menu_items_name;
ALTER TABLE menu_items DROP COLUMN is_vegetarian;

-- the data is back to the original state
SELECT (SELECT COUNT(*) FROM customers) AS customers,
       (SELECT COUNT(*) FROM orders)    AS orders,
       (SELECT COUNT(*) FROM couriers)  AS couriers;
