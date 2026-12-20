-- ============================================================
-- Online Food Delivery - CMPE343 term project
-- 02_data.sql : sample data (DML - INSERT)
-- Run 01_schema.sql first.
-- The first rows of customers, couriers, restaurants, menu_items,
-- orders and order_details are the ones from our first export.
-- ============================================================

USE delivery;

-- customers (the first 4 are from the original export)
INSERT INTO customers (customer_id, name, birth_date, phone, address) VALUES
(1, 'John Smith', '1990-05-14', '05338521456', '12 Ledra Street'),
(2, 'Mary Jones', '1995-11-02', '05338521457', '5 Dereboyu Avenue'),
(3, 'Ahmet Yilmaz', '1988-02-20', '05338521458', '33 Ataturk Street'),
(4, 'Elif Demir', '2000-07-30', '05338521459', '7 Kyrenia Road'),
(5, 'Sara Kaya', '1997-03-09', '05338521460', '21 Gonyeli Boulevard'),
(6, 'David Brown', '1992-09-25', '05338521461', '9 Catalkoy Lane'),
(7, 'Ayse Celik', '2001-01-17', '05338521462', '48 Hamitkoy Street'),
(8, 'Omar Hassan', '1985-12-03', 'Unknown', '15 Salamis Road'),
(9, 'Lucy Evans', '1999-06-28', '05338521464', '2 Harbour Street'),
(10, 'Murat Arslan', '1994-04-11', '05338521465', '60 Dumlupinar Street');

-- couriers
INSERT INTO couriers (courier_id, name, vehicle, salary, hire_date) VALUES
(1, 'Musa Cetin', 'motorcycle', 36000.00, '2022-04-01'),
(2, 'Lena Braun', 'bicycle', 28000.00, '2023-06-15'),
(3, 'Karl Rossi', 'car', 42000.00, '2021-01-10'),
(4, 'Tariq Aziz', 'motorcycle', 34000.00, '2024-02-20'),
(5, 'Nina Petrova', 'bicycle', 27000.00, '2025-05-05');

-- restaurants
INSERT INTO restaurants (restaurant_id, name, cuisine_type, rating, city) VALUES
(1, 'Pizza Palace', 'Italian', 4.6, 'Nicosia'),
(2, 'Kebab House', 'Turkish', 4.8, 'Nicosia'),
(3, 'Sushi World', 'Asian', 4.2, 'Famagusta'),
(4, 'Sweet Tooth', 'Dessert', 4.0, 'Nicosia'),
(5, 'Burger Spot', 'American', 4.1, 'Kyrenia'),
(6, 'Green Garden', 'Healthy', 4.4, 'Kyrenia');

-- menu_items (item 17 is switched off on purpose)
INSERT INTO menu_items (item_id, restaurant_id, item_name, category, price, is_available) VALUES
(1, 1, 'Margherita Pizza', 'Main', 95.00, 1),
(2, 1, 'Pepperoni Pizza', 'Main', 120.00, 1),
(3, 1, 'Garlic Bread', 'Starter', 40.00, 1),
(4, 2, 'Chicken Kebab', 'Main', 110.00, 1),
(5, 2, 'Adana Kebab', 'Main', 135.00, 1),
(6, 2, 'Ayran', 'Drink', 20.00, 1),
(7, 3, 'Salmon Sushi Roll', 'Main', 180.00, 1),
(8, 3, 'Green Tea', 'Drink', 30.00, 1),
(9, 4, 'Chocolate Cake', 'Dessert', 75.00, 1),
(10, 4, 'Cheesecake', 'Dessert', 80.00, 1),
(11, 1, 'Tiramisu', 'Dessert', 65.00, 1),
(12, 2, 'Lentil Soup', 'Starter', 35.00, 1),
(13, 3, 'Miso Soup', 'Starter', 45.00, 1),
(14, 3, 'California Roll', 'Main', 150.00, 1),
(15, 4, 'Baklava', 'Dessert', 70.00, 1),
(16, 5, 'Classic Burger', 'Main', 105.00, 1),
(17, 5, 'French Fries', 'Starter', 40.00, 0),
(18, 5, 'Cola', 'Drink', 25.00, 1),
(19, 6, 'Quinoa Bowl', 'Main', 115.00, 1),
(20, 6, 'Fresh Orange Juice', 'Drink', 45.00, 1);

-- orders (the first 4 are from the original export; 6 and 20 were cancelled)
INSERT INTO orders (order_id, customer_id, restaurant_id, courier_id, order_date, delivered_date, delivery_fee, status) VALUES
(1, 1, 1, 1, '2026-12-05 19:15:00', '2026-12-05 19:55:00', 15.00, 'delivered'),
(2, 2, 2, 2, '2026-12-10 12:30:00', '2026-12-10 13:10:00', 15.00, 'delivered'),
(3, 3, 3, 1, '2026-12-15 20:00:00', NULL, 20.00, 'on_the_way'),
(4, 1, 4, NULL, '2026-12-18 21:45:00', NULL, 15.00, 'pending'),
(5, 1, 1, 5, '2026-10-02 12:25:00', '2026-10-02 12:56:00', 20.00, 'delivered'),
(6, 2, 2, 5, '2026-10-05 11:52:00', '2026-10-05 12:20:00', 10.00, 'delivered'),
(7, 3, 1, 5, '2026-10-08 19:52:00', '2026-10-08 20:53:00', 15.00, 'delivered'),
(8, 8, 3, 3, '2026-10-11 19:59:00', '2026-10-11 20:39:00', 15.00, 'delivered'),
(9, 2, 5, 4, '2026-10-14 19:04:00', '2026-10-14 19:39:00', 20.00, 'delivered'),
(10, 6, 3, NULL, '2026-10-19 21:56:00', NULL, 20.00, 'cancelled'),
(11, 5, 6, 5, '2026-10-20 20:44:00', '2026-10-20 21:52:00', 10.00, 'delivered'),
(12, 4, 4, 4, '2026-10-24 12:47:00', '2026-10-24 13:43:00', 15.00, 'delivered'),
(13, 6, 6, 4, '2026-10-27 20:26:00', '2026-10-27 21:05:00', 15.00, 'delivered'),
(14, 3, 3, 3, '2026-10-29 18:53:00', '2026-10-29 19:18:00', 15.00, 'delivered'),
(15, 2, 2, 4, '2026-11-03 11:12:00', '2026-11-03 11:47:00', 15.00, 'delivered'),
(16, 4, 5, 4, '2026-11-07 11:04:00', '2026-11-07 11:38:00', 20.00, 'delivered'),
(17, 2, 2, 1, '2026-11-09 18:19:00', '2026-11-09 19:05:00', 20.00, 'delivered'),
(18, 2, 6, 3, '2026-11-12 20:55:00', '2026-11-12 21:53:00', 20.00, 'delivered'),
(19, 4, 2, NULL, '2026-11-15 20:51:00', NULL, 10.00, 'cancelled'),
(20, 6, 4, 3, '2026-11-19 12:44:00', '2026-11-19 13:32:00', 15.00, 'delivered'),
(21, 6, 6, 1, '2026-11-21 18:58:00', '2026-11-21 20:05:00', 15.00, 'delivered'),
(22, 2, 6, 2, '2026-11-25 18:47:00', '2026-11-25 19:22:00', 15.00, 'delivered'),
(23, 6, 2, 5, '2026-11-29 18:42:00', '2026-11-29 19:42:00', 15.00, 'delivered'),
(24, 4, 3, 5, '2026-11-30 11:16:00', '2026-11-30 11:56:00', 20.00, 'delivered'),
(25, 3, 5, 2, '2026-12-06 18:52:00', '2026-12-06 19:50:00', 15.00, 'delivered'),
(26, 6, 6, 5, '2026-12-07 19:03:00', '2026-12-07 20:01:00', 10.00, 'delivered'),
(27, 2, 4, 3, '2026-12-12 11:48:00', '2026-12-12 12:52:00', 15.00, 'delivered'),
(28, 7, 4, 3, '2026-12-13 18:07:00', '2026-12-13 18:36:00', 15.00, 'delivered');

-- order_details
INSERT INTO order_details (detail_id, order_id, item_id, quantity, unit_price) VALUES
(1, 1, 1, 2, 95.00),
(2, 1, 3, 1, 40.00),
(3, 2, 5, 1, 135.00),
(4, 2, 6, 2, 20.00),
(5, 3, 7, 1, 180.00),
(6, 3, 8, 1, 30.00),
(7, 4, 9, 2, 75.00),
(8, 5, 2, 1, 120.00),
(9, 6, 5, 1, 135.00),
(10, 7, 1, 1, 95.00),
(11, 7, 3, 1, 40.00),
(12, 8, 7, 2, 180.00),
(13, 8, 13, 3, 45.00),
(14, 9, 18, 1, 25.00),
(15, 10, 14, 2, 150.00),
(16, 10, 7, 3, 180.00),
(17, 10, 13, 1, 45.00),
(18, 11, 20, 1, 45.00),
(19, 11, 19, 3, 115.00),
(20, 12, 10, 2, 80.00),
(21, 12, 15, 1, 70.00),
(22, 13, 19, 1, 115.00),
(23, 14, 13, 1, 45.00),
(24, 14, 14, 1, 150.00),
(25, 14, 8, 3, 30.00),
(26, 15, 4, 1, 110.00),
(27, 15, 12, 1, 35.00),
(28, 16, 18, 3, 25.00),
(29, 17, 5, 1, 135.00),
(30, 17, 6, 2, 20.00),
(31, 17, 4, 1, 110.00),
(32, 18, 20, 2, 45.00),
(33, 18, 19, 1, 115.00),
(34, 19, 4, 2, 110.00),
(35, 19, 12, 3, 35.00),
(36, 20, 9, 3, 75.00),
(37, 20, 15, 1, 70.00),
(38, 21, 19, 1, 115.00),
(39, 21, 20, 3, 45.00),
(40, 22, 19, 3, 115.00),
(41, 23, 4, 1, 110.00),
(42, 24, 14, 1, 150.00),
(43, 24, 7, 2, 180.00),
(44, 25, 16, 1, 105.00),
(45, 25, 18, 1, 25.00),
(46, 26, 19, 1, 115.00),
(47, 27, 10, 1, 80.00),
(48, 27, 15, 2, 70.00),
(49, 28, 9, 1, 75.00),
(50, 28, 15, 1, 70.00),
(51, 28, 10, 2, 80.00);

-- payments (paid when the order was delivered or is on the way)
INSERT INTO payments (payment_id, order_id, amount, method, paid_at) VALUES
(1, 1, 245.00, 'card', '2026-12-05 19:55:00'),
(2, 2, 190.00, 'cash', '2026-12-10 13:10:00'),
(3, 3, 230.00, 'online', '2026-12-15 20:00:00'),
(4, 5, 140.00, 'cash', '2026-10-02 12:56:00'),
(5, 6, 145.00, 'card', '2026-10-05 12:20:00'),
(6, 7, 150.00, 'card', '2026-10-08 20:53:00'),
(7, 8, 510.00, 'card', '2026-10-11 20:39:00'),
(8, 9, 45.00, 'cash', '2026-10-14 19:39:00'),
(9, 11, 400.00, 'card', '2026-10-20 21:52:00'),
(10, 12, 245.00, 'online', '2026-10-24 13:43:00'),
(11, 13, 130.00, 'card', '2026-10-27 21:05:00'),
(12, 14, 300.00, 'online', '2026-10-29 19:18:00'),
(13, 15, 160.00, 'cash', '2026-11-03 11:47:00'),
(14, 16, 95.00, 'cash', '2026-11-07 11:38:00'),
(15, 17, 305.00, 'cash', '2026-11-09 19:05:00'),
(16, 18, 225.00, 'card', '2026-11-12 21:53:00'),
(17, 20, 310.00, 'card', '2026-11-19 13:32:00'),
(18, 21, 265.00, 'card', '2026-11-21 20:05:00'),
(19, 22, 360.00, 'card', '2026-11-25 19:22:00'),
(20, 23, 125.00, 'card', '2026-11-29 19:42:00'),
(21, 24, 530.00, 'online', '2026-11-30 11:56:00'),
(22, 25, 145.00, 'online', '2026-12-06 19:50:00'),
(23, 26, 125.00, 'card', '2026-12-07 20:01:00'),
(24, 27, 235.00, 'card', '2026-12-12 12:52:00'),
(25, 28, 320.00, 'card', '2026-12-13 18:36:00');

-- reviews
INSERT INTO reviews (review_id, order_id, rating, comment, review_date) VALUES
(1, 1, 5, 'Very good pizza, still hot.', '2026-12-06'),
(2, 2, 4, 'Tasty kebab but a bit late.', '2026-12-11'),
(3, 5, 5, NULL, '2026-10-03'),
(4, 6, 5, NULL, '2026-10-06'),
(5, 7, 4, 'Good food, fair price.', '2026-10-09'),
(6, 11, 5, NULL, '2026-10-21'),
(7, 14, 5, 'Great, will order again.', '2026-10-30'),
(8, 16, 4, 'Good food, fair price.', '2026-11-08'),
(9, 20, 4, 'Good food, fair price.', '2026-11-20'),
(10, 21, 2, 'Delivery took too long.', '2026-11-22'),
(11, 23, 2, 'Delivery took too long.', '2026-11-30'),
(12, 26, 3, 'It was okay.', '2026-12-08'),
(13, 28, 5, 'Great, will order again.', '2026-12-14');
