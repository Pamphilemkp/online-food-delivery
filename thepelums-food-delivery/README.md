# Online Food Delivery Database

CMPE343 - Database Management Systems and Programming I, term project (Fall 2026-2027)
Cyprus International University

## Team

| Name | Student no. | Part of the project |
|---|---|---|
| Pamphile Kasongo Musonda | 22328426 | ER diagram and relational model |
| Hephzibah Pelumi Adedeji | 22605775 | DDL and database setup |
| Both of us | - | Sample data, SQL queries, report |

## What it is

A database for an online food delivery service. Customers order food from restaurants and a courier delivers it. The database stores the customers, couriers, restaurants and their menus, the orders with the dishes inside them, the payments and the reviews. We wrote queries that a manager could use, for example the sales of each restaurant, the delivery time of each courier, and which dishes nobody orders.

## Tables

| Table | What is in it |
|---|---|
| `customers` | name, birth date, phone (default `Unknown`), address |
| `couriers` | name, vehicle, salary (default 30000), hire date |
| `restaurants` | name, cuisine, rating (default 3.5), city (default `Nicosia`) |
| `menu_items` | the dishes of a restaurant with category, price and availability |
| `orders` | customer, restaurant, courier, order and delivery time, delivery fee (default 15), status |
| `order_details` | the dishes of an order with quantity and the price at that time |
| `payments` | one payment per order: amount, method, time |
| `reviews` | one rating (1-5) and comment per order |

How they are connected:

* a restaurant has many menu items
* a customer, a restaurant and (once assigned) a courier belong to every order
* an order has many order_details, and every order_detail is one menu item
* an order has at most one payment and at most one review

The constraints are in `sql/01_schema.sql`: primary keys, foreign keys with `ON DELETE` rules (we do not delete customers or restaurants that still have orders), `UNIQUE`, `NOT NULL`, `CHECK` (for example status, rating 1-5, price greater than 0) and default values.

## Files

```
sql/
  01_schema.sql         creates the database and the tables (DDL)
  02_data.sql           sample data: 10 customers, 5 couriers, 6 restaurants, 20 dishes, 28 orders, ...
  03_dml_examples.sql   INSERT, INSERT ... SELECT, UPDATE, DELETE and ALTER TABLE examples
  04_queries.sql        22 queries
results/
  all_results.txt       the output of all the queries
archive/
  food-delivery_phpmyadmin_export.sql   our first version (phpMyAdmin export)
```

## How to run it

It works on MariaDB 10.4 or newer and MySQL 8, so you can use phpMyAdmin (XAMPP) or a cloud database like Railway.

**phpMyAdmin**

1. Open the SQL tab and run `sql/01_schema.sql`. It creates the database `delivery`.
2. Run `sql/02_data.sql`.
3. Run `sql/03_dml_examples.sql` to see the insert, update and delete examples. The first part ends with `ROLLBACK`, so the data does not change.
4. Run the queries of `sql/04_queries.sql` one by one.

**Command line**

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_data.sql
mysql -u root -p < sql/03_dml_examples.sql
mysql -u root -p < sql/04_queries.sql
```

If you use a cloud database where you cannot create databases, delete the first lines of `01_schema.sql` (`DROP DATABASE`, `CREATE DATABASE`, `USE`) and select your database before running the scripts.

## Queries

| Query | What it shows | What we used |
|---|---|---|
| Q1 | customer list with age | `UPPER`, `SUBSTRING`, `LOCATE`, `LENGTH`, `TIMESTAMPDIFF`, `IFNULL`, `NULLIF` |
| Q2 | last 10 orders with customer, restaurant, courier | 4-table join, `DATE_FORMAT`, `DATEDIFF` |
| Q3 | sales of each restaurant | `JOIN`, `GROUP BY`, `SUM`, `COUNT`, `AVG`, `ROUND` |
| Q4 | restaurants with a good average review | `GROUP BY`, `HAVING` |
| Q5 | customers who never ordered | `LEFT JOIN`, `IS NULL` |
| Q6 | dishes that were never ordered | `RIGHT JOIN`, `IS NULL` |
| Q7 | couriers and open orders | `LEFT JOIN` `UNION` `RIGHT JOIN` (full outer join) |
| Q8 | dishes more expensive than the average | subquery |
| Q9 | dishes above the average of their restaurant | correlated subquery |
| Q10 | customers who ordered Turkish food | `IN` |
| Q11 | restaurants without cancelled orders | `NOT EXISTS` |
| Q12 | couriers who earn more than all bicycle couriers | `> ALL` |
| Q13 | delivery time of each courier | `TIMESTAMPDIFF`, `AVG`, `MIN`, `MAX` |
| Q14 | sales per month | `DATE_FORMAT`, `MONTHNAME` |
| Q15 | customers grouped by spending | `CASE`, subquery in `FROM` |
| Q16 | order total compared with the payment | `SUM`, `IF` |
| Q17 | 5 best selling dishes | `GROUP BY`, `ORDER BY`, `LIMIT` |
| Q18 | couriers with the same vehicle | self join |
| Q19 | customers who ordered in December or wrote a review | `UNION` |
| Q20 | customers who ordered from two restaurants | `INTERSECT` |
| Q21 | customers who never wrote a review | `EXCEPT` |
| Q22 | stored rating compared with the real review average | `LEFT JOIN`, `ABS`, `ROUND` |

## Use of AI

We used an AI assistant (Claude) to help us understand the course material and to restructure and extend the SQL scripts. We tested the scripts on MariaDB 10.11.
