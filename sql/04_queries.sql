-- =====================================================================
-- CMPE343 Term Project - Online Food Delivery Platform
-- File    : 04_queries.sql   (DQL - Data Query Language)
-- Purpose : 25 management queries. Run 01_schema.sql and 02_seed_data.sql first.
--
-- Function equivalents (course slides use Oracle/MySQL names; this project
-- runs on PostgreSQL):
--   INSTR(s, x)            -> POSITION(x IN s)
--   NVL(a, b) / IFNULL     -> COALESCE(a, b)
--   DECODE(...)            -> CASE WHEN ... END
--   DATEDIFF / (d1 - d2)   -> d1 - d2  or  EXTRACT(EPOCH FROM ...)
--   MINUS                  -> EXCEPT
--   TO_CHAR(date, fmt)     -> TO_CHAR(date, fmt)  (same)
-- Order total (derived attribute) = SUM(quantity * unit_price)
--                                   - promo discount + delivery_fee
-- =====================================================================


-- ---------------------------------------------------------------------
-- Q1  Customer directory
-- Business question: Give the marketing team a readable customer list.
-- Techniques: INNER JOIN (ISA tables), CONCAT, INITCAP, UPPER, SUBSTR,
--             POSITION (INSTR), LENGTH, LPAD, AGE (date function)
-- ---------------------------------------------------------------------
SELECT p.person_id,
       CONCAT(INITCAP(p.first_name), ' ', UPPER(p.last_name))        AS full_name,
       SUBSTR(p.email, POSITION('@' IN p.email) + 1)                 AS email_domain,
       LENGTH(p.email)                                               AS email_length,
       c.address_city                                                AS city,
       LPAD(c.loyalty_points::text, 5, '0')                          AS loyalty_points,
       EXTRACT(YEAR FROM AGE(DATE '2026-12-20', p.date_of_birth))    AS age
FROM   person p
INNER JOIN customer c ON c.person_id = p.person_id
ORDER BY p.last_name, p.first_name;


-- ---------------------------------------------------------------------
-- Q2  The ten most recent delivered orders with all participants
-- Business question: Which customer, restaurant and courier handled each order?
-- Techniques: 5-table INNER JOIN, table aliases, TO_CHAR, ORDER BY, LIMIT
-- ---------------------------------------------------------------------
SELECT o.order_id,
       TO_CHAR(o.order_datetime, 'DD-Mon-YYYY HH24:MI')  AS ordered_at,
       cp.first_name || ' ' || cp.last_name              AS customer,
       r.name                                            AS restaurant,
       kp.first_name || ' ' || kp.last_name              AS courier,
       o.status
FROM   orders o
INNER JOIN customer c ON c.person_id    = o.customer_id
INNER JOIN person  cp ON cp.person_id   = c.person_id
INNER JOIN restaurant r ON r.restaurant_id = o.restaurant_id
INNER JOIN courier k  ON k.person_id    = o.courier_id
INNER JOIN person  kp ON kp.person_id   = k.person_id
WHERE  o.status = 'Delivered'
ORDER BY o.order_datetime DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- Q3  Revenue per restaurant
-- Business question: Which restaurants generate the most food sales?
-- Techniques: JOIN ... USING, GROUP BY, SUM, COUNT(DISTINCT), AVG, ROUND, ORDER BY
-- ---------------------------------------------------------------------
SELECT r.name                                              AS restaurant,
       r.cuisine_type,
       COUNT(DISTINCT o.order_id)                          AS orders,
       SUM(ol.quantity * ol.unit_price)                    AS food_sales,
       ROUND(SUM(ol.quantity * ol.unit_price)
             / COUNT(DISTINCT o.order_id), 2)              AS avg_order_value
FROM   orders o
INNER JOIN order_line ol USING (order_id)
INNER JOIN restaurant r  ON r.restaurant_id = o.restaurant_id
WHERE  o.status <> 'Cancelled'
GROUP BY r.restaurant_id, r.name, r.cuisine_type
ORDER BY food_sales DESC;


-- ---------------------------------------------------------------------
-- Q4  Best-rated restaurants
-- Business question: Which restaurants have an average rating of at least 4
--                    based on at least 3 reviews?
-- Techniques: JOIN, GROUP BY, HAVING, AVG, COUNT, MIN, MAX, ROUND
-- ---------------------------------------------------------------------
SELECT r.name                    AS restaurant,
       COUNT(rv.review_id)       AS reviews,
       ROUND(AVG(rv.rating), 2)  AS avg_rating,
       MIN(rv.rating)            AS lowest,
       MAX(rv.rating)            AS highest
FROM   review rv
INNER JOIN orders o     ON o.order_id = rv.order_id
INNER JOIN restaurant r ON r.restaurant_id = o.restaurant_id
GROUP BY r.restaurant_id, r.name
HAVING COUNT(rv.review_id) >= 3
   AND AVG(rv.rating) >= 4
ORDER BY avg_rating DESC, reviews DESC;


-- ---------------------------------------------------------------------
-- Q5  Customers who have never ordered
-- Business question: Whom should we target with a first-order promotion?
-- Techniques: LEFT OUTER JOIN, IS NULL, COALESCE
-- ---------------------------------------------------------------------
SELECT c.person_id,
       p.first_name || ' ' || p.last_name   AS customer,
       c.address_city                       AS city,
       p.registered_date,
       COALESCE(TO_CHAR(MAX(o.order_datetime), 'YYYY-MM-DD'), 'never ordered') AS last_order
FROM   customer c
INNER JOIN person p       ON p.person_id = c.person_id
LEFT  JOIN orders o       ON o.customer_id = c.person_id
GROUP BY c.person_id, p.first_name, p.last_name, c.address_city, p.registered_date
HAVING COUNT(o.order_id) = 0
ORDER BY p.registered_date;


-- ---------------------------------------------------------------------
-- Q6  Menu items that were never ordered
-- Business question: Which dishes should be promoted or removed from menus?
-- Techniques: RIGHT OUTER JOIN, IS NULL, JOIN with several tables
-- ---------------------------------------------------------------------
SELECT mi.item_id,
       mi.item_name,
       r.name        AS restaurant,
       cat.category_name,
       mi.price,
       mi.is_available
FROM   order_line ol
RIGHT JOIN menu_item mi  ON mi.item_id = ol.item_id
INNER JOIN restaurant r  ON r.restaurant_id = mi.restaurant_id
INNER JOIN category cat  ON cat.category_id = mi.category_id
WHERE  ol.order_id IS NULL
ORDER BY r.name, mi.item_name;


-- ---------------------------------------------------------------------
-- Q7  Promo-code usage including unused codes and orders without a code
-- Business question: How effective is each promotion?
-- Techniques: FULL OUTER JOIN, COALESCE, GROUP BY, COUNT
-- ---------------------------------------------------------------------
SELECT COALESCE(pc.promo_code, '(no promo code)')       AS promo,
       pc.discount_percent,
       pc.expiry_date,
       COUNT(o.order_id)                                AS orders
FROM   promo_code pc
FULL OUTER JOIN orders o ON o.promo_code = pc.promo_code
GROUP BY pc.promo_code, pc.discount_percent, pc.expiry_date
ORDER BY orders DESC;


-- ---------------------------------------------------------------------
-- Q8  Premium menu items
-- Business question: Which items cost more than the platform-wide average price?
-- Techniques: Scalar subquery in WHERE and SELECT, ROUND
-- ---------------------------------------------------------------------
SELECT mi.item_name,
       r.name  AS restaurant,
       mi.price,
       (SELECT ROUND(AVG(price), 2) FROM menu_item) AS platform_avg_price
FROM   menu_item mi
INNER JOIN restaurant r ON r.restaurant_id = mi.restaurant_id
WHERE  mi.price > (SELECT AVG(price) FROM menu_item)
ORDER BY mi.price DESC, mi.item_name;


-- ---------------------------------------------------------------------
-- Q9  Items above their own restaurant's average price
-- Business question: Which dishes are the expensive ones within each menu?
-- Techniques: Correlated subquery
-- ---------------------------------------------------------------------
SELECT r.name AS restaurant,
       mi.item_name,
       mi.price,
       (SELECT ROUND(AVG(m2.price), 2)
        FROM   menu_item m2
        WHERE  m2.restaurant_id = mi.restaurant_id) AS restaurant_avg
FROM   menu_item mi
INNER JOIN restaurant r ON r.restaurant_id = mi.restaurant_id
WHERE  mi.price > (SELECT AVG(m2.price)
                   FROM   menu_item m2
                   WHERE  m2.restaurant_id = mi.restaurant_id)
ORDER BY r.name, mi.price DESC;


-- ---------------------------------------------------------------------
-- Q10 Customers who ordered Turkish food
-- Business question: Who are the customers of our Turkish restaurants?
-- Techniques: IN with a subquery, DISTINCT
-- ---------------------------------------------------------------------
SELECT p.person_id,
       p.first_name,
       p.last_name,
       c.address_city
FROM   person p
INNER JOIN customer c ON c.person_id = p.person_id
WHERE  p.person_id IN (SELECT o.customer_id
                       FROM   orders o
                       INNER JOIN restaurant r ON r.restaurant_id = o.restaurant_id
                       WHERE  r.cuisine_type = 'Turkish')
ORDER BY p.last_name;


-- ---------------------------------------------------------------------
-- Q11 Restaurants with at least one poor review
-- Business question: Which restaurants received a rating of 2 or lower?
-- Techniques: EXISTS (correlated subquery)
-- ---------------------------------------------------------------------
SELECT r.restaurant_id, r.name, r.city
FROM   restaurant r
WHERE  EXISTS (SELECT 1
               FROM   orders o
               INNER JOIN review rv ON rv.order_id = o.order_id
               WHERE  o.restaurant_id = r.restaurant_id
                 AND  rv.rating <= 2)
ORDER BY r.name;


-- ---------------------------------------------------------------------
-- Q12 Restaurants with no cancelled orders
-- Business question: Which restaurants have a clean fulfilment record?
-- Techniques: NOT EXISTS
-- ---------------------------------------------------------------------
SELECT r.restaurant_id, r.name, r.cuisine_type
FROM   restaurant r
WHERE  NOT EXISTS (SELECT 1
                   FROM   orders o
                   WHERE  o.restaurant_id = r.restaurant_id
                     AND  o.status = 'Cancelled')
ORDER BY r.name;


-- ---------------------------------------------------------------------
-- Q13 Couriers paid more than every bicycle courier
-- Business question: Which couriers have a higher hourly rate than ALL
--                    bicycle couriers?
-- Techniques: > ALL with a subquery
-- ---------------------------------------------------------------------
SELECT p.first_name || ' ' || p.last_name AS courier,
       k.vehicle_type,
       k.hourly_rate
FROM   courier k
INNER JOIN person p ON p.person_id = k.person_id
WHERE  k.hourly_rate > ALL (SELECT hourly_rate
                            FROM   courier
                            WHERE  vehicle_type = 'Bicycle')
ORDER BY k.hourly_rate DESC;


-- ---------------------------------------------------------------------
-- Q14 Courier performance
-- Business question: How fast is each courier? (includes couriers with no deliveries)
-- Techniques: LEFT JOIN with condition in ON, EXTRACT(EPOCH), AVG, MIN, MAX,
--             COUNT, COALESCE, ROUND
-- ---------------------------------------------------------------------
SELECT p.first_name || ' ' || p.last_name                                   AS courier,
       k.vehicle_type,
       k.is_active,
       COUNT(o.order_id)                                                    AS deliveries,
       COALESCE(ROUND(AVG(EXTRACT(EPOCH FROM (o.delivered_datetime - o.order_datetime)) / 60), 1), 0)
                                                                            AS avg_minutes,
       COALESCE(ROUND(MIN(EXTRACT(EPOCH FROM (o.delivered_datetime - o.order_datetime)) / 60), 0), 0) AS fastest_min,
       COALESCE(ROUND(MAX(EXTRACT(EPOCH FROM (o.delivered_datetime - o.order_datetime)) / 60), 0), 0) AS slowest_min
FROM   courier k
INNER JOIN person p ON p.person_id = k.person_id
LEFT  JOIN orders o ON o.courier_id = k.person_id AND o.status = 'Delivered'
GROUP BY k.person_id, p.first_name, p.last_name, k.vehicle_type, k.is_active
ORDER BY avg_minutes;


-- ---------------------------------------------------------------------
-- Q15 Monthly sales report
-- Business question: How do orders and sales develop month by month?
-- Techniques: TO_CHAR (date), GROUP BY, SUM, COUNT(DISTINCT), AVG,
--             numeric functions TRUNC and CEIL
-- ---------------------------------------------------------------------
SELECT TO_CHAR(o.order_datetime, 'YYYY-MM')           AS month,
       TRIM(TO_CHAR(o.order_datetime, 'Month'))       AS month_name,
       COUNT(DISTINCT o.order_id)                     AS orders,
       SUM(ol.quantity * ol.unit_price)               AS food_sales,
       TRUNC(SUM(ol.quantity * ol.unit_price))        AS sales_truncated,
       CEIL(SUM(ol.quantity * ol.unit_price)
            / COUNT(DISTINCT o.order_id))             AS avg_order_rounded_up
FROM   orders o
INNER JOIN order_line ol ON ol.order_id = o.order_id
WHERE  o.status <> 'Cancelled'
GROUP BY TO_CHAR(o.order_datetime, 'YYYY-MM'), TRIM(TO_CHAR(o.order_datetime, 'Month'))
ORDER BY month;


-- ---------------------------------------------------------------------
-- Q16 Customer loyalty tiers
-- Business question: How many customers fall into each spending tier?
-- Techniques: Subquery in FROM, CASE (DECODE equivalent), LEFT JOIN,
--             COALESCE, GROUP BY, COUNT, SUM, AVG
-- ---------------------------------------------------------------------
SELECT tier,
       COUNT(*)                   AS customers,
       ROUND(AVG(spend), 2)       AS avg_spend,
       SUM(spend)                 AS total_spend
FROM  (SELECT c.person_id,
              COALESCE(SUM(ol.quantity * ol.unit_price), 0) AS spend,
              CASE
                  WHEN COALESCE(SUM(ol.quantity * ol.unit_price), 0) >= 100 THEN '1 - Gold'
                  WHEN COALESCE(SUM(ol.quantity * ol.unit_price), 0) >= 50  THEN '2 - Silver'
                  WHEN COALESCE(SUM(ol.quantity * ol.unit_price), 0) >  0   THEN '3 - Bronze'
                  ELSE '4 - No purchases'
              END AS tier
       FROM   customer c
       LEFT JOIN orders o      ON o.customer_id = c.person_id AND o.status <> 'Cancelled'
       LEFT JOIN order_line ol ON ol.order_id   = o.order_id
       GROUP BY c.person_id) AS customer_spend
GROUP BY tier
ORDER BY tier;


-- ---------------------------------------------------------------------
-- Q17 Largest orders (derived order total)
-- Business question: What are the ten largest orders, and does the stored
--                    payment match the calculated total?
-- Techniques: JOIN, LEFT JOIN, GROUP BY, SUM, COALESCE, ROUND, CASE
-- ---------------------------------------------------------------------
SELECT o.order_id,
       SUM(ol.quantity * ol.unit_price)                          AS subtotal,
       COALESCE(pc.discount_percent, 0)                          AS discount_pct,
       o.delivery_fee,
       ROUND(SUM(ol.quantity * ol.unit_price)
             * (1 - COALESCE(pc.discount_percent, 0) / 100)
             + o.delivery_fee, 2)                                AS order_total,
       pay.amount                                                AS payment_amount,
       CASE WHEN pay.amount = ROUND(SUM(ol.quantity * ol.unit_price)
                    * (1 - COALESCE(pc.discount_percent, 0) / 100) + o.delivery_fee, 2)
            THEN 'match' ELSE 'MISMATCH' END                     AS check_result
FROM   orders o
INNER JOIN order_line ol  ON ol.order_id = o.order_id
LEFT  JOIN promo_code pc  ON pc.promo_code = o.promo_code
LEFT  JOIN payment pay    ON pay.order_id = o.order_id
WHERE  o.status <> 'Cancelled'
GROUP BY o.order_id, pc.discount_percent, o.delivery_fee, pay.amount
ORDER BY order_total DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- Q18 Peak ordering hours
-- Business question: At what time of day do customers order?
-- Techniques: EXTRACT(HOUR ...), CASE, GROUP BY, COUNT, percentage with a subquery
-- ---------------------------------------------------------------------
SELECT CASE
           WHEN EXTRACT(HOUR FROM order_datetime) BETWEEN 11 AND 14 THEN 'Lunch (11:00-14:59)'
           WHEN EXTRACT(HOUR FROM order_datetime) BETWEEN 18 AND 23 THEN 'Dinner (18:00-23:59)'
           ELSE 'Other hours'
       END                                                              AS time_slot,
       COUNT(*)                                                         AS orders,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1)       AS percent_of_orders
FROM   orders
GROUP BY 1
ORDER BY orders DESC;


-- ---------------------------------------------------------------------
-- Q19 Top five best-selling menu items
-- Business question: Which dishes sell the most units?
-- Techniques: 3-table JOIN, SUM, GROUP BY, ORDER BY, LIMIT
-- ---------------------------------------------------------------------
SELECT mi.item_name,
       r.name                        AS restaurant,
       SUM(ol.quantity)              AS units_sold,
       SUM(ol.quantity * ol.unit_price) AS sales
FROM   order_line ol
INNER JOIN orders o      ON o.order_id = ol.order_id
INNER JOIN menu_item mi  ON mi.item_id = ol.item_id
INNER JOIN restaurant r  ON r.restaurant_id = mi.restaurant_id
WHERE  o.status <> 'Cancelled'
GROUP BY mi.item_id, mi.item_name, r.name
ORDER BY units_sold DESC, sales DESC
LIMIT 5;


-- ---------------------------------------------------------------------
-- Q20 Payment-method breakdown
-- Business question: How do customers pay, and how much money does each
--                    method bring in?
-- Techniques: GROUP BY, COUNT, SUM, AVG, scalar subquery for a percentage
-- ---------------------------------------------------------------------
SELECT payment_method,
       COUNT(*)                                                  AS payments,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM payment), 1) AS percent_of_payments,
       SUM(amount)                                               AS total_amount,
       ROUND(AVG(amount), 2)                                     AS avg_amount
FROM   payment
GROUP BY payment_method
ORDER BY total_amount DESC;


-- ---------------------------------------------------------------------
-- Q21 Couriers who share the same vehicle type
-- Business question: Which pairs of couriers could cover for each other?
-- Techniques: SELF JOIN
-- ---------------------------------------------------------------------
SELECT k1.vehicle_type,
       p1.first_name || ' ' || p1.last_name AS courier_1,
       p2.first_name || ' ' || p2.last_name AS courier_2
FROM   courier k1
INNER JOIN courier k2 ON k1.vehicle_type = k2.vehicle_type
                     AND k1.person_id < k2.person_id
INNER JOIN person p1  ON p1.person_id = k1.person_id
INNER JOIN person p2  ON p2.person_id = k2.person_id
ORDER BY k1.vehicle_type, courier_1;


-- ---------------------------------------------------------------------
-- Q22 Active customers in December OR customers who left a review
-- Business question: Build a list of engaged customers for a newsletter.
-- Techniques: UNION (removes duplicates)
-- ---------------------------------------------------------------------
SELECT o.customer_id AS customer_id
FROM   orders o
WHERE  o.order_datetime >= DATE '2026-12-01'
UNION
SELECT o.customer_id
FROM   review rv
INNER JOIN orders o ON o.order_id = rv.order_id
ORDER BY customer_id;


-- ---------------------------------------------------------------------
-- Q23 Customers who ordered from BOTH Pizza Napoli and Burger Barn
-- Business question: Which customers like both Italian and American food?
-- Techniques: INTERSECT
-- ---------------------------------------------------------------------
SELECT o.customer_id, p.first_name, p.last_name
FROM   orders o
INNER JOIN restaurant r ON r.restaurant_id = o.restaurant_id
INNER JOIN person p     ON p.person_id = o.customer_id
WHERE  r.name = 'Pizza Napoli'
INTERSECT
SELECT o.customer_id, p.first_name, p.last_name
FROM   orders o
INNER JOIN restaurant r ON r.restaurant_id = o.restaurant_id
INNER JOIN person p     ON p.person_id = o.customer_id
WHERE  r.name = 'Burger Barn'
ORDER BY customer_id;


-- ---------------------------------------------------------------------
-- Q24 Customers who ordered but never wrote a review
-- Business question: Whom should we remind to rate their orders?
-- Techniques: EXCEPT (MINUS in the course slides)
-- ---------------------------------------------------------------------
SELECT o.customer_id, p.first_name, p.last_name
FROM   orders o
INNER JOIN person p ON p.person_id = o.customer_id
WHERE  o.status = 'Delivered'
EXCEPT
SELECT o.customer_id, p.first_name, p.last_name
FROM   review rv
INNER JOIN orders o ON o.order_id = rv.order_id
INNER JOIN person p ON p.person_id = o.customer_id
ORDER BY customer_id;


-- ---------------------------------------------------------------------
-- Q25 Customer satisfaction and review rate
-- Business question: How satisfied is each customer, and how often do they review?
-- Techniques: LEFT JOINs, COALESCE, NULLIF (avoids division by zero),
--             CAST, ROUND, GROUP BY, HAVING
-- ---------------------------------------------------------------------
SELECT p.first_name || ' ' || p.last_name                                   AS customer,
       COUNT(o.order_id)                                                    AS orders,
       COUNT(rv.review_id)                                                  AS reviews,
       COALESCE(CAST(ROUND(AVG(rv.rating), 2) AS VARCHAR), 'no reviews')    AS avg_rating_given,
       ROUND(100.0 * COUNT(rv.review_id) / NULLIF(COUNT(o.order_id), 0), 1) AS review_rate_pct
FROM   customer c
INNER JOIN person p  ON p.person_id = c.person_id
LEFT  JOIN orders o  ON o.customer_id = c.person_id AND o.status = 'Delivered'
LEFT  JOIN review rv ON rv.order_id = o.order_id
GROUP BY c.person_id, p.first_name, p.last_name
HAVING COUNT(o.order_id) > 0
ORDER BY orders DESC, customer;
