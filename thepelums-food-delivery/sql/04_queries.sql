-- ============================================================
-- Online Food Delivery - CMPE343 term project
-- 04_queries.sql : 20 queries
-- Q1-Q15 are our first set of queries, Q16-Q20 were added later.
-- Run 01_schema.sql and 02_data.sql first.
-- ============================================================

USE delivery;

-- Q1: Lists all customers alphabetically by name
SELECT customer_id, name, phone, address
FROM customers
ORDER BY name;

-- Q2: Lists menu items from the highest price to the lowest
SELECT item_id, item_name, category, price
FROM menu_items
ORDER BY price DESC;

-- Q3: Shows each menu item with its restaurant name
SELECT m.item_id,
       m.item_name,
       m.category,
       m.price,
       r.name AS restaurant_name
FROM menu_items AS m
JOIN restaurants AS r ON m.restaurant_id = r.restaurant_id
ORDER BY r.name, m.item_name;

-- Q4: Shows each order with the customer, restaurant, and courier details
SELECT o.order_id,
       c.name AS customer_name,
       r.name AS restaurant_name,
       cr.name AS courier_name,
       o.order_date,
       o.status
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
JOIN restaurants AS r ON o.restaurant_id = r.restaurant_id
LEFT JOIN couriers AS cr ON o.courier_id = cr.courier_id
ORDER BY o.order_date;

-- Q5: Shows each ordered item with the order, customer, and restaurant
SELECT od.detail_id,
       o.order_id,
       c.name AS customer_name,
       r.name AS restaurant_name,
       m.item_name,
       od.quantity,
       od.unit_price
FROM order_details AS od
JOIN orders AS o ON od.order_id = o.order_id
JOIN customers AS c ON o.customer_id = c.customer_id
JOIN restaurants AS r ON o.restaurant_id = r.restaurant_id
JOIN menu_items AS m ON od.item_id = m.item_id
ORDER BY o.order_id;

-- Q6: Calculates the total spending of each customer (corrected: the delivery fee is now counted once per order)
SELECT c.customer_id,
       c.name AS customer_name,
       COALESCE(SUM(t.order_total), 0) AS total_spent
FROM customers AS c
LEFT JOIN (SELECT o.order_id,
                  o.customer_id,
                  SUM(od.quantity * od.unit_price) + o.delivery_fee AS order_total
           FROM orders AS o
           JOIN order_details AS od ON o.order_id = od.order_id
           GROUP BY o.order_id, o.customer_id, o.delivery_fee) AS t
       ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_spent DESC;


-- Q7: Counts the menu items in each restaurant
SELECT r.restaurant_id,
       r.name AS restaurant_name,
       COUNT(m.item_id) AS item_count
FROM restaurants AS r
LEFT JOIN menu_items AS m ON r.restaurant_id = m.restaurant_id
GROUP BY r.restaurant_id, r.name
ORDER BY item_count DESC, restaurant_name;

-- Q8: Shows restaurants with more than two menu items
SELECT r.name AS restaurant_name,
       COUNT(m.item_id) AS item_count
FROM restaurants AS r
JOIN menu_items AS m ON r.restaurant_id = m.restaurant_id
GROUP BY r.restaurant_id, r.name
HAVING COUNT(m.item_id) > 2
ORDER BY item_count DESC;

-- Q9: Calculates the average item price for each category
SELECT category,
       ROUND(AVG(price), 2) AS average_price,
       COUNT(*) AS number_of_items
FROM menu_items
GROUP BY category
ORDER BY average_price DESC;

-- Q10: Finds items ordered more often than the average order quantity
SELECT m.item_name,
       SUM(od.quantity) AS total_ordered
FROM order_details AS od
JOIN menu_items AS m ON od.item_id = m.item_id
GROUP BY m.item_name
HAVING SUM(od.quantity) > (SELECT AVG(quantity) FROM order_details)
ORDER BY total_ordered DESC;

-- Q11: Finds customers who have never placed an order
SELECT c.customer_id,
       c.name,
       c.address
FROM customers AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
)
ORDER BY c.name;

-- Q12: Finds couriers who delivered an order from a "turkish" restaurant
SELECT DISTINCT cr.courier_id,
       cr.name AS courier_name,
       cr.vehicle
FROM couriers AS cr
JOIN orders AS o ON cr.courier_id = o.courier_id
JOIN restaurants AS r ON o.restaurant_id = r.restaurant_id
WHERE LOWER(r.cuisine_type) = 'turkish'
ORDER BY cr.name;

-- Q13: Calculates each order's total bill (items plus delivery fee)
SELECT o.order_id,
       c.name AS customer_name,
       COALESCE(SUM(od.quantity * od.unit_price), 0) AS items_total,
       o.delivery_fee,
       COALESCE(SUM(od.quantity * od.unit_price), 0) + o.delivery_fee AS order_total
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
LEFT JOIN order_details AS od ON o.order_id = od.order_id
GROUP BY o.order_id, c.name, o.delivery_fee
ORDER BY order_total DESC;

-- Q14: Compares each courier's salary with the average courier salary
SELECT courier_id,
       name AS courier_name,
       salary,
       ROUND((SELECT AVG(salary) FROM couriers), 2) AS average_salary,
       CASE
           WHEN salary > (SELECT AVG(salary) FROM couriers) THEN 'Above average'
           WHEN salary < (SELECT AVG(salary) FROM couriers) THEN 'Below average'
           ELSE 'Equal to average'
       END AS salary_comparison
FROM couriers
ORDER BY salary DESC;

-- Q15: Shows the best-selling item in each restaurant based on total quantity sold (corrected: now works for every restaurant)
SELECT r.name AS restaurant_name,
       m.item_name,
       SUM(od.quantity) AS total_quantity_sold,
       CONCAT(m.item_name, ' sells for ', m.price, ' TL') AS item_summary
FROM order_details AS od
JOIN menu_items AS m ON od.item_id = m.item_id
JOIN restaurants AS r ON m.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_id, r.name, m.item_id, m.item_name, m.price
HAVING SUM(od.quantity) >= ALL (SELECT SUM(od2.quantity)
                                FROM order_details AS od2
                                JOIN menu_items AS m2 ON od2.item_id = m2.item_id
                                WHERE m2.restaurant_id = r.restaurant_id
                                GROUP BY m2.item_id)
ORDER BY r.name;


-- Q16: delivery time of the delivered orders (date functions)
-- TIMESTAMPDIFF, DATE_FORMAT, DAYNAME
SELECT o.order_id,
       c.name                                                        AS customer_name,
       DAYNAME(o.order_date)                                         AS weekday,
       DATE_FORMAT(o.order_date, '%d-%b-%Y %H:%i')                   AS ordered_at,
       TIMESTAMPDIFF(MINUTE, o.order_date, o.delivered_date)         AS delivery_minutes
FROM   orders AS o
JOIN   customers AS c ON o.customer_id = c.customer_id
WHERE  o.status = 'delivered'
ORDER BY o.order_date;

-- Q17: customers who ordered from a restaurant with a rating above 4.5 (IN with a subquery)
SELECT customer_id, name, address
FROM   customers
WHERE  customer_id IN (SELECT o.customer_id
                       FROM   orders AS o
                       JOIN   restaurants AS r ON o.restaurant_id = r.restaurant_id
                       WHERE  r.rating > 4.5)
ORDER BY name;

-- Q18: one list with all the people of the system (UNION)
SELECT name, 'customer' AS role FROM customers
UNION
SELECT name, 'courier' AS role FROM couriers
ORDER BY name;

-- Q19: customer phone numbers with character functions
-- UPPER, LEFT, RIGHT, LENGTH, CONCAT (the phone is hidden in the middle)
SELECT customer_id,
       UPPER(name)                                              AS customer_name,
       LENGTH(address)                                          AS address_length,
       CONCAT(LEFT(phone, 4), '*****', RIGHT(phone, 2))         AS hidden_phone
FROM   customers
ORDER BY customer_id;

-- Q20: customers who made more than one order (self join)
SELECT c.name AS customer_name,
       o1.order_id AS first_order,
       o2.order_id AS second_order
FROM   orders AS o1
JOIN   orders AS o2 ON o1.customer_id = o2.customer_id AND o1.order_id < o2.order_id
JOIN   customers AS c ON c.customer_id = o1.customer_id;
