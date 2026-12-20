-- ============================================================
-- Online Food Delivery - CMPE343 term project
-- 02_data.sql : sample data (DML - INSERT)
-- Run 01_schema.sql first. These are the rows from our first export.
-- ============================================================

USE delivery;

-- customers
INSERT INTO customers (customer_id, name, birth_date, phone, address) VALUES
(1, 'John Smith', '1990-05-14', '05338521456', '12 Ledra Street'),
(2, 'Mary Jones', '1995-11-02', '05338521457', '5 Dereboyu Avenue'),
(3, 'Ahmet Yilmaz', '1988-02-20', '05338521458', '33 Ataturk Street'),
(4, 'Elif Demir', '2000-07-30', '05338521459', '7 Kyrenia Road');

-- couriers
INSERT INTO couriers (courier_id, name, vehicle, salary, hire_date) VALUES
(1, 'Musa Cetin', 'motorcycle', '36000.00', '2022-04-01'),
(2, 'Lena Braun', 'bicycle', '28000.00', '2023-06-15'),
(3, 'Karl Rossi', 'car', '42000.00', '2021-01-10');

-- restaurants
INSERT INTO restaurants (restaurant_id, name, cuisine_type, rating, city) VALUES
(1, 'Pizza Palace', 'Italian', '4.6', 'Nicosia'),
(2, 'Kebab House', 'Turkish', '4.8', 'Nicosia'),
(3, 'Sushi World', 'Asian', '4.2', 'Famagusta'),
(4, 'Sweet Tooth', 'Dessert', '4.0', 'Nicosia');

-- menu_items
INSERT INTO menu_items (item_id, restaurant_id, item_name, category, price, is_available) VALUES
(1, 1, 'Margherita Pizza', 'Main', '95.00', 1),
(2, 1, 'Pepperoni Pizza', 'Main', '120.00', 1),
(3, 1, 'Garlic Bread', 'Starter', '40.00', 1),
(4, 2, 'Chicken Kebab', 'Main', '110.00', 1),
(5, 2, 'Adana Kebab', 'Main', '135.00', 1),
(6, 2, 'Ayran', 'Drink', '20.00', 1),
(7, 3, 'Salmon Sushi Roll', 'Main', '180.00', 1),
(8, 3, 'Green Tea', 'Drink', '30.00', 1),
(9, 4, 'Chocolate Cake', 'Dessert', '75.00', 1),
(10, 4, 'Cheesecake', 'Dessert', '80.00', 1);

-- orders
INSERT INTO orders (order_id, customer_id, restaurant_id, courier_id, order_date, delivered_date, delivery_fee, status) VALUES
(1, 1, 1, 1, '2026-12-05 19:15:00', '2026-12-05 19:55:00', '15.00', 'delivered'),
(2, 2, 2, 2, '2026-12-10 12:30:00', '2026-12-10 13:10:00', '15.00', 'delivered'),
(3, 3, 3, 1, '2026-12-15 20:00:00', NULL, '20.00', 'on_the_way'),
(4, 1, 4, NULL, '2026-12-18 21:45:00', NULL, '15.00', 'pending');

-- order_details
INSERT INTO order_details (detail_id, order_id, item_id, quantity, unit_price) VALUES
(1, 1, 1, 2, '95.00'),
(2, 1, 3, 1, '40.00'),
(3, 2, 5, 1, '135.00'),
(4, 2, 6, 2, '20.00'),
(5, 3, 7, 1, '180.00'),
(6, 3, 8, 1, '30.00'),
(7, 4, 9, 2, '75.00');
