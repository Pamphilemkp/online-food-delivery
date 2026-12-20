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
SET @new_customer = LAST_INSERT_ID();
SELECT customer_id, name, phone FROM customers WHERE customer_id = @new_customer;

-- a new order for this customer with two dishes
-- (delivery_fee, status and order_date use their default values)
INSERT INTO orders (customer_id, restaurant_id) VALUES (@new_customer, 1);
SET @new_order = LAST_INSERT_ID();

INSERT INTO order_details (order_id, item_id, quantity, unit_price)
VALUES (@new_order, 1, 2, 95.00),
       (@new_order, 3, 1, 40.00);

SELECT * FROM orders WHERE order_id = @new_order;
SELECT * FROM order_details WHERE order_id = @new_order;

-- INSERT ... SELECT: copy the delivered orders into a temporary table
CREATE TEMPORARY TABLE delivered_orders AS SELECT * FROM orders WHERE 1 = 0;
INSERT INTO delivered_orders SELECT * FROM orders WHERE status = 'delivered';
SELECT order_id, customer_id, order_date FROM delivered_orders;

-- ---------- UPDATE ----------
-- 10% price increase for all desserts
UPDATE menu_items SET price = ROUND(price * 1.10, 2) WHERE category = 'Dessert';
SELECT item_name, price FROM menu_items WHERE category = 'Dessert';

-- order 3 is delivered 45 minutes after it was made
UPDATE orders
SET    status = 'delivered', delivered_date = ADDDATE(order_date, INTERVAL 45 MINUTE)
WHERE  order_id = 3;
SELECT order_id, order_date, delivered_date, status FROM orders WHERE order_id = 3;

-- the pending order 4 gets a courier
UPDATE orders SET courier_id = 2, status = 'on_the_way' WHERE order_id = 4;
SELECT order_id, courier_id, status FROM orders WHERE order_id = 4;

-- 5% raise for the bicycle couriers
UPDATE couriers SET salary = salary * 1.05 WHERE vehicle = 'bicycle';
SELECT name, vehicle, salary FROM couriers;

-- ---------- DELETE ----------
-- delete a customer who never ordered
DELETE FROM customers WHERE customer_id = 4;

-- delete an order: its order_details are deleted too (ON DELETE CASCADE)
SELECT COUNT(*) AS lines_before FROM order_details WHERE order_id = 2;
DELETE FROM orders WHERE order_id = 2;
SELECT COUNT(*) AS lines_after FROM order_details WHERE order_id = 2;

-- delete a courier: the courier_id of his orders becomes NULL (ON DELETE SET NULL)
SELECT order_id, courier_id FROM orders WHERE courier_id = 1;
DELETE FROM couriers WHERE courier_id = 1;
SELECT order_id, courier_id FROM orders WHERE order_id IN (1, 3);

-- These statements are rejected by the database (try them one by one):
--   DELETE FROM customers WHERE customer_id = 1;
--     -> fails because customer 1 still has orders (ON DELETE RESTRICT)
--   INSERT INTO order_details (order_id, item_id, quantity, unit_price) VALUES (1, 2, 0, 120);
--     -> fails because of CHECK (quantity > 0)
--   UPDATE orders SET status = 'lost' WHERE order_id = 1;
--     -> fails because of the CHECK on status

ROLLBACK;

-- ---------- ALTER TABLE ----------
-- (ALTER cannot be rolled back, so we add the column and remove it again)
ALTER TABLE menu_items ADD COLUMN is_vegetarian TINYINT(1) NOT NULL DEFAULT 0;
UPDATE menu_items SET is_vegetarian = 1
WHERE item_name IN ('Margherita Pizza', 'Garlic Bread', 'Chocolate Cake', 'Cheesecake');
SELECT item_name, is_vegetarian FROM menu_items WHERE is_vegetarian = 1;

ALTER TABLE menu_items ADD CONSTRAINT ck_menu_items_name CHECK (CHAR_LENGTH(item_name) >= 3);
ALTER TABLE menu_items DROP CONSTRAINT ck_menu_items_name;
ALTER TABLE menu_items DROP COLUMN is_vegetarian;

-- the data is back to the original state
SELECT (SELECT COUNT(*) FROM customers) AS customers,
       (SELECT COUNT(*) FROM orders)    AS orders,
       (SELECT COUNT(*) FROM couriers)  AS couriers;
