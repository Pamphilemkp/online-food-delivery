-- =====================================================================
-- CMPE343 Term Project - Online Food Delivery Platform
-- File    : 03_dml_operations.sql   (DML - INSERT / UPDATE / DELETE / ALTER)
-- Purpose : Demonstrates data manipulation. Run after 01 and 02.
--
-- The script runs inside ONE transaction that ends with ROLLBACK, so the
-- sample data used by 04_queries.sql stays unchanged. Every step is followed
-- by a SELECT that shows the effect. To keep the changes permanently,
-- replace the final ROLLBACK with COMMIT.
-- =====================================================================
BEGIN;

-- ---------------------------------------------------------------------
-- A. INSERT
-- ---------------------------------------------------------------------
-- A1. Register a new customer: person (supertype), phone (multivalued
--     attribute) and customer (subtype) rows.
INSERT INTO person (person_id, first_name, last_name, email, date_of_birth)
VALUES (23, 'Nadia', 'Ersoy', 'nadia.ersoy@example.com', '1999-09-09');

INSERT INTO person_phone (person_id, phone_number)
VALUES (23, '+90 533 555 0123'),
       (23, '+90 392 555 0456');

INSERT INTO customer (person_id, address_street, address_city, address_postal_code)
VALUES (23, '8 Mimoza Street', 'Nicosia', '99010');

SELECT p.person_id, p.first_name, p.last_name, p.registered_date,
       c.loyalty_points, c.address_city
FROM   person p JOIN customer c ON c.person_id = p.person_id
WHERE  p.person_id = 23;

-- A2. Place a new order for the new customer (order + two lines + payment).
--     Status, delivery_fee and order_datetime use their DEFAULT values.
INSERT INTO orders (order_id, customer_id, restaurant_id, promo_code)
VALUES (49, 23, 2, 'WELCOME10');

INSERT INTO order_line (order_id, line_no, item_id, quantity, unit_price)
VALUES (49, 1, 8, 2, 8.50),    -- 2 x Margherita
       (49, 2, 11, 1, 4.80);   -- 1 x Tiramisu

INSERT INTO payment (payment_id, order_id, amount, payment_method)
VALUES (47, 49, ROUND((2 * 8.50 + 4.80) * 0.90 + 2.50, 2), 'Credit Card');

SELECT o.order_id, o.status, o.delivery_fee, o.order_datetime IS NOT NULL AS has_default_time,
       pay.amount, pay.payment_status
FROM   orders o JOIN payment pay ON pay.order_id = o.order_id
WHERE  o.order_id = 49;

-- A3. INSERT ... SELECT: store a spending summary calculated from existing data.
CREATE TABLE customer_spend_summary (
    customer_id  INTEGER       PRIMARY KEY,
    orders       INTEGER       NOT NULL,
    total_spent  NUMERIC(10,2) NOT NULL
);

INSERT INTO customer_spend_summary (customer_id, orders, total_spent)
SELECT o.customer_id, COUNT(DISTINCT o.order_id), SUM(ol.quantity * ol.unit_price)
FROM   orders o
JOIN   order_line ol ON ol.order_id = o.order_id
WHERE  o.status <> 'Cancelled'
GROUP BY o.customer_id;

SELECT * FROM customer_spend_summary ORDER BY total_spent DESC LIMIT 5;

-- ---------------------------------------------------------------------
-- B. UPDATE
-- ---------------------------------------------------------------------
-- B1. Raise the price of all Sweet Corner desserts by 10 %.
UPDATE menu_item
SET    price = ROUND(price * 1.10, 2)
WHERE  restaurant_id = (SELECT restaurant_id FROM restaurant WHERE name = 'Sweet Corner')
  AND  category_id   = (SELECT category_id   FROM category   WHERE category_name = 'Dessert');

SELECT item_id, item_name, price FROM menu_item WHERE restaurant_id = 6 AND category_id = 4 ORDER BY item_id;

-- B2. Courier 17 delivers the order that was "On the way".
UPDATE orders
SET    status = 'Delivered',
       delivered_datetime = order_datetime + INTERVAL '35 minutes'
WHERE  order_id = 48;

UPDATE payment
SET    payment_status = 'Paid'
WHERE  order_id = 48;

SELECT o.order_id, o.status, o.delivered_datetime, pay.payment_status
FROM   orders o JOIN payment pay ON pay.order_id = o.order_id WHERE o.order_id = 48;

-- B3. Award loyalty points: 1 point per whole currency unit spent
--     (correlated subquery inside UPDATE).
UPDATE customer c
SET    loyalty_points = loyalty_points + COALESCE(
           (SELECT FLOOR(s.total_spent)::int
            FROM   customer_spend_summary s
            WHERE  s.customer_id = c.person_id), 0);

SELECT c.person_id, p.first_name, c.loyalty_points
FROM   customer c JOIN person p ON p.person_id = c.person_id
ORDER BY c.loyalty_points DESC LIMIT 5;

-- B4. Give bicycle couriers a 5 % raise.
UPDATE courier SET hourly_rate = ROUND(hourly_rate * 1.05, 2) WHERE vehicle_type = 'Bicycle';
SELECT person_id, vehicle_type, hourly_rate FROM courier WHERE vehicle_type = 'Bicycle';

-- ---------------------------------------------------------------------
-- C. DELETE   (effect of the ON DELETE rules chosen in the schema)
-- ---------------------------------------------------------------------
-- C1. Remove a customer that never ordered. ON DELETE CASCADE on the ISA
--     tables removes the customer row and the phone numbers as well.
DELETE FROM person WHERE person_id = 16;
SELECT (SELECT COUNT(*) FROM person   WHERE person_id = 16) AS person_rows,
       (SELECT COUNT(*) FROM customer WHERE person_id = 16) AS customer_rows,
       (SELECT COUNT(*) FROM person_phone WHERE person_id = 16) AS phone_rows;

-- C2. Delete a cancelled, unpaid order. Its order lines are removed
--     automatically (weak entity: ON DELETE CASCADE).
SELECT COUNT(*) AS lines_before FROM order_line WHERE order_id = 23;
DELETE FROM orders WHERE order_id = 23 AND status = 'Cancelled';
SELECT COUNT(*) AS lines_after  FROM order_line WHERE order_id = 23;

-- C3. Delete the expired promo code. Orders that used it are kept and their
--     promo_code becomes NULL (ON DELETE SET NULL).
SELECT COUNT(*) AS orders_with_code_before FROM orders WHERE promo_code = 'SUMMER20';
DELETE FROM promo_code WHERE promo_code = 'SUMMER20';
SELECT COUNT(*) AS orders_with_code_after  FROM orders WHERE promo_code = 'SUMMER20';

-- C4. Referential integrity: a customer who has orders cannot be deleted.
--     The foreign key from orders to customer rejects the statement.
DO $$
BEGIN
    DELETE FROM customer WHERE person_id = 1;
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE 'Delete rejected by foreign key fk_orders_customer (customer 1 has orders) - as intended.';
END $$;

-- ---------------------------------------------------------------------
-- D. ALTER TABLE  (add a column, add and drop a constraint)
-- ---------------------------------------------------------------------
ALTER TABLE menu_item ADD COLUMN is_vegetarian BOOLEAN NOT NULL DEFAULT FALSE;
UPDATE menu_item SET is_vegetarian = TRUE
WHERE  item_name IN ('Lentil Soup', 'Hummus Plate', 'Margherita', 'Greek Salad', 'Quinoa Bowl', 'Edamame');

ALTER TABLE menu_item ADD CONSTRAINT ck_menu_item_name_len CHECK (LENGTH(item_name) >= 3);
ALTER TABLE menu_item DROP CONSTRAINT ck_menu_item_name_len;

SELECT item_name, is_vegetarian FROM menu_item WHERE is_vegetarian ORDER BY item_name;

-- ---------------------------------------------------------------------
-- E. Check constraint in action: an invalid rating is rejected
-- ---------------------------------------------------------------------
DO $$
BEGIN
    INSERT INTO review (review_id, order_id, rating) VALUES (900, 49, 7);
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE 'Insert rejected by ck_review_rating (rating must be 1-5) - as intended.';
END $$;

-- Undo everything above so the sample data stays as loaded by 02_seed_data.sql
ROLLBACK;

-- After the rollback the database is back to its original state:
SELECT (SELECT COUNT(*) FROM person)    AS persons,
       (SELECT COUNT(*) FROM orders)    AS orders,
       (SELECT COUNT(*) FROM promo_code) AS promo_codes;
