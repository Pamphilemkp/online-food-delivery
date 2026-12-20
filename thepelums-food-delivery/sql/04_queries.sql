-- ============================================================
-- Online Food Delivery - CMPE343 term project
-- 04_queries.sql : 22 queries for the management
-- Run 01_schema.sql and 02_data.sql first.
-- ============================================================

USE delivery;

-- Q1: customer list with age (character functions + date function)
-- CONCAT, UPPER, SUBSTRING, LOCATE (INSTR in the slides), LENGTH, TIMESTAMPDIFF
SELECT customer_id,
       UPPER(name)                                       AS customer_name,
       SUBSTRING(name, 1, LOCATE(' ', name) - 1)         AS first_name,
       LENGTH(name)                                      AS name_length,
       IFNULL(NULLIF(phone, 'Unknown'), 'no phone')      AS phone,
       TIMESTAMPDIFF(YEAR, birth_date, '2026-12-20')     AS age
FROM   customers
ORDER BY age;

-- Q2: all orders with customer, restaurant and courier (4-table join)
-- Also shows how many days ago the order was made (DATEDIFF) and the date format (DATE_FORMAT)
SELECT o.order_id,
       DATE_FORMAT(o.order_date, '%d-%b-%Y %H:%i')  AS ordered_at,
       DATEDIFF('2026-12-20', o.order_date)         AS days_ago,
       c.name                                       AS customer,
       r.name                                       AS restaurant,
       IFNULL(cr.name, 'not assigned')              AS courier,
       o.status
FROM   orders o
JOIN   customers   c  ON c.customer_id   = o.customer_id
JOIN   restaurants r  ON r.restaurant_id = o.restaurant_id
LEFT JOIN couriers cr ON cr.courier_id   = o.courier_id
ORDER BY o.order_date DESC
LIMIT 10;

-- Q3: sales of every restaurant (not counting cancelled orders)
-- JOIN, GROUP BY, SUM, COUNT, AVG, ROUND, ORDER BY
SELECT r.name                                  AS restaurant,
       COUNT(DISTINCT o.order_id)              AS orders,
       SUM(d.quantity * d.unit_price)          AS food_sales,
       ROUND(SUM(d.quantity * d.unit_price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM   restaurants r
JOIN   orders o        ON o.restaurant_id = r.restaurant_id
JOIN   order_details d ON d.order_id      = o.order_id
WHERE  o.status <> 'cancelled'
GROUP BY r.restaurant_id, r.name
ORDER BY food_sales DESC;

-- Q4: restaurants with an average review of at least 4 (and at least 2 reviews)
-- GROUP BY, HAVING, AVG, COUNT, MIN, MAX
SELECT r.name,
       COUNT(rv.review_id)       AS reviews,
       ROUND(AVG(rv.rating), 2)  AS avg_rating,
       MIN(rv.rating)            AS lowest,
       MAX(rv.rating)            AS highest
FROM   reviews rv
JOIN   orders o      ON o.order_id = rv.order_id
JOIN   restaurants r ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name
HAVING COUNT(rv.review_id) >= 2 AND AVG(rv.rating) >= 4
ORDER BY avg_rating DESC;

-- Q5: customers who never ordered (LEFT JOIN + IS NULL)
SELECT c.customer_id, c.name, c.address
FROM   customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE  o.order_id IS NULL;

-- Q6: menu items that were never ordered (RIGHT JOIN + IS NULL)
SELECT m.item_id, m.item_name, r.name AS restaurant, m.price, m.is_available
FROM   order_details d
RIGHT JOIN menu_items m ON m.item_id = d.item_id
JOIN   restaurants r    ON r.restaurant_id = m.restaurant_id
WHERE  d.detail_id IS NULL;

-- Q7: couriers and orders together, even if one side has no match
-- MySQL/MariaDB has no FULL OUTER JOIN, so we do LEFT JOIN UNION RIGHT JOIN
SELECT cr.courier_id, cr.name AS courier, o.order_id, o.status
FROM   couriers cr
LEFT JOIN orders o ON o.courier_id = cr.courier_id
WHERE  o.order_id IS NULL OR o.status IN ('on_the_way', 'pending')
UNION
SELECT cr.courier_id, cr.name, o.order_id, o.status
FROM   couriers cr
RIGHT JOIN orders o ON o.courier_id = cr.courier_id
WHERE  cr.courier_id IS NULL OR o.status IN ('on_the_way', 'pending')
ORDER BY courier_id;

-- Q8: menu items more expensive than the average item (subquery)
SELECT item_name, price,
       (SELECT ROUND(AVG(price), 2) FROM menu_items) AS average_price
FROM   menu_items
WHERE  price > (SELECT AVG(price) FROM menu_items)
ORDER BY price DESC;

-- Q9: items more expensive than the average of their own restaurant (correlated subquery)
SELECT r.name AS restaurant, m.item_name, m.price
FROM   menu_items m
JOIN   restaurants r ON r.restaurant_id = m.restaurant_id
WHERE  m.price > (SELECT AVG(m2.price)
                  FROM   menu_items m2
                  WHERE  m2.restaurant_id = m.restaurant_id)
ORDER BY r.name, m.price DESC;

-- Q10: customers who ordered from a Turkish restaurant (IN + subquery)
SELECT customer_id, name
FROM   customers
WHERE  customer_id IN (SELECT o.customer_id
                       FROM   orders o
                       JOIN   restaurants r ON r.restaurant_id = o.restaurant_id
                       WHERE  r.cuisine_type = 'Turkish')
ORDER BY name;

-- Q11: restaurants without any cancelled order (NOT EXISTS)
SELECT restaurant_id, name, city
FROM   restaurants r
WHERE  NOT EXISTS (SELECT 1 FROM orders o
                   WHERE  o.restaurant_id = r.restaurant_id
                     AND  o.status = 'cancelled');

-- Q12: couriers who earn more than ALL the bicycle couriers (> ALL)
SELECT name, vehicle, salary
FROM   couriers
WHERE  salary > ALL (SELECT salary FROM couriers WHERE vehicle = 'bicycle')
ORDER BY salary DESC;

-- Q13: how fast is every courier? (delivered orders only)
-- TIMESTAMPDIFF, AVG, MIN, MAX, COUNT, ROUND
SELECT cr.name                                                   AS courier,
       cr.vehicle,
       COUNT(o.order_id)                                         AS deliveries,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, o.order_date, o.delivered_date)), 1) AS avg_minutes,
       MIN(TIMESTAMPDIFF(MINUTE, o.order_date, o.delivered_date)) AS fastest,
       MAX(TIMESTAMPDIFF(MINUTE, o.order_date, o.delivered_date)) AS slowest
FROM   couriers cr
LEFT JOIN orders o ON o.courier_id = cr.courier_id AND o.status = 'delivered'
GROUP BY cr.courier_id, cr.name, cr.vehicle
ORDER BY avg_minutes;

-- Q14: sales per month (DATE_FORMAT, MONTHNAME, GROUP BY)
SELECT DATE_FORMAT(o.order_date, '%Y-%m')  AS month,
       MONTHNAME(o.order_date)             AS month_name,
       COUNT(DISTINCT o.order_id)          AS orders,
       SUM(d.quantity * d.unit_price)      AS food_sales
FROM   orders o
JOIN   order_details d ON d.order_id = o.order_id
WHERE  o.status <> 'cancelled'
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m'), MONTHNAME(o.order_date)
ORDER BY month;

-- Q15: customer groups by how much they spent (CASE, subquery in FROM)
SELECT level, COUNT(*) AS customers, ROUND(AVG(spent), 2) AS avg_spent
FROM  (SELECT c.customer_id,
              IFNULL(SUM(d.quantity * d.unit_price), 0) AS spent,
              CASE
                  WHEN IFNULL(SUM(d.quantity * d.unit_price), 0) >= 500 THEN 'gold'
                  WHEN IFNULL(SUM(d.quantity * d.unit_price), 0) >= 200 THEN 'silver'
                  WHEN IFNULL(SUM(d.quantity * d.unit_price), 0) >  0   THEN 'bronze'
                  ELSE 'no orders'
              END AS level
       FROM   customers c
       LEFT JOIN orders o        ON o.customer_id = c.customer_id AND o.status <> 'cancelled'
       LEFT JOIN order_details d ON d.order_id = o.order_id
       GROUP BY c.customer_id) t
GROUP BY level
ORDER BY avg_spent DESC;

-- Q16: order total (items + fee) compared with the payment
-- The total is not stored, so we calculate it here
SELECT o.order_id,
       SUM(d.quantity * d.unit_price)                AS items_total,
       o.delivery_fee,
       SUM(d.quantity * d.unit_price) + o.delivery_fee AS order_total,
       p.amount                                      AS paid,
       IF(p.amount = SUM(d.quantity * d.unit_price) + o.delivery_fee, 'ok', 'CHECK') AS result
FROM   orders o
JOIN   order_details d ON d.order_id = o.order_id
JOIN   payments p      ON p.order_id = o.order_id
GROUP BY o.order_id, o.delivery_fee, p.amount
ORDER BY order_total DESC
LIMIT 10;

-- Q17: the 5 best selling dishes
SELECT m.item_name, r.name AS restaurant, SUM(d.quantity) AS units_sold
FROM   order_details d
JOIN   orders o       ON o.order_id = d.order_id
JOIN   menu_items m   ON m.item_id = d.item_id
JOIN   restaurants r  ON r.restaurant_id = m.restaurant_id
WHERE  o.status <> 'cancelled'
GROUP BY m.item_id, m.item_name, r.name
ORDER BY units_sold DESC, m.item_name
LIMIT 5;

-- Q18: pairs of couriers with the same vehicle (self join)
SELECT a.vehicle, a.name AS courier_1, b.name AS courier_2
FROM   couriers a
JOIN   couriers b ON a.vehicle = b.vehicle AND a.courier_id < b.courier_id
ORDER BY a.vehicle;

-- Q19: customers who ordered in December OR gave a review (UNION)
SELECT customer_id FROM orders WHERE order_date >= '2026-12-01'
UNION
SELECT o.customer_id FROM reviews rv JOIN orders o ON o.order_id = rv.order_id
ORDER BY customer_id;

-- Q20: customers who ordered from Kebab House AND from Sweet Tooth (INTERSECT)
SELECT o.customer_id
FROM   orders o JOIN restaurants r ON r.restaurant_id = o.restaurant_id
WHERE  r.name = 'Kebab House'
INTERSECT
SELECT o.customer_id
FROM   orders o JOIN restaurants r ON r.restaurant_id = o.restaurant_id
WHERE  r.name = 'Sweet Tooth';

-- Q21: customers who had a delivered order but never wrote a review (EXCEPT = MINUS in the slides)
SELECT customer_id FROM orders WHERE status = 'delivered'
EXCEPT
SELECT o.customer_id FROM reviews rv JOIN orders o ON o.order_id = rv.order_id
ORDER BY customer_id;

-- Q22: stored restaurant rating compared with the real average of the reviews
-- (the rating column is old data, so we check how far it is from the reviews)
SELECT r.name,
       r.rating                       AS stored_rating,
       ROUND(AVG(rv.rating), 1)       AS review_average,
       COUNT(rv.review_id)            AS reviews,
       ROUND(ABS(r.rating - AVG(rv.rating)), 1) AS difference
FROM   restaurants r
LEFT JOIN orders o   ON o.restaurant_id = r.restaurant_id
LEFT JOIN reviews rv ON rv.order_id = o.order_id
GROUP BY r.restaurant_id, r.name, r.rating
ORDER BY difference DESC;
