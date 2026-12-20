# Online Food Delivery Database

CMPE343 - Database Management Systems and Programming I, term project (Fall 2026-2027)
Cyprus International University

## Team

| Name | Student no. | Part of the project |
|---|---|---|
| Pamphile Kasongo Musonda | 22328426 | ER diagram and relational model |
| Hephzibah Pelumi Adedeji | 22605775 | DDL and database setup |
| Both of us | - | Sample data, SQL queries, report |

## About the project

This is the database of an online food delivery service. Customers order food from restaurants and a courier brings it to their door. We store the customers, the couriers, the restaurants with their menus, the orders and the dishes inside each order. The queries give a manager information such as the sales of each restaurant, the total spending of each customer, the best selling dishes and the delivery time of the orders.

## ER diagram

![ER diagram](docs/er_diagram.png)

The diagram is drawn in Chen notation like in our lectures. A customer places many orders, a restaurant receives many orders, a courier delivers many orders (an order has no courier until one is assigned), and a restaurant offers many menu items. Orders and menu items have a many-to-many relationship (`contains`) with the attributes quantity and unit price, which became the table `order_details`. The relational model with all keys and constraints is in [docs/relational_model.md](docs/relational_model.md).

## Tables

| Table | What is in it |
|---|---|
| `customers` | name, birth date, phone (default `Unknown`), address |
| `couriers` | name, vehicle, salary (default 30000), hire date |
| `restaurants` | name, cuisine type, rating (default 3.5), city (default `Nicosia`) |
| `menu_items` | the dishes of a restaurant: category, price, availability |
| `orders` | customer, restaurant, courier, order and delivery time, delivery fee (default 15), status |
| `order_details` | the dishes of an order with quantity and the price at that time |

We used primary keys, foreign keys with `ON DELETE` rules (a customer or restaurant with orders cannot be deleted), `UNIQUE`, `NOT NULL`, `CHECK` constraints (for example status, price greater than 0, rating from 0 to 5) and default values. Everything is in `sql/01_schema.sql`.

## Project structure

```
food-delivery/
├── README.md
├── sql/
│   ├── 01_schema.sql          creates the database and the tables (DDL)
│   ├── 02_data.sql            sample data (INSERT)
│   ├── 03_dml_examples.sql    INSERT ... SELECT, UPDATE, DELETE and ALTER TABLE examples
│   └── 04_queries.sql         the 20 queries
├── docs/
│   ├── er_diagram.png         ER diagram (er_diagram.svg is the same in vector format)
│   ├── relational_model.md    relational model, constraints, normalization
│   └── screenshots/           q01.png ... q20.png, the result of every query
├── presentation/
│   └── food_delivery_presentation.pptx   the slides
├── report/
│   └── food_delivery_report.docx   the project report
└── archive/
    └── food-delivery_phpmyadmin_export.sql   our first version (phpMyAdmin export)
```

## How to run it

The scripts work on MariaDB 10.4 or newer and on MySQL 8, and we ran them in phpMyAdmin (XAMPP).

**phpMyAdmin**

1. Open the SQL tab and run `sql/01_schema.sql`. It creates the database `delivery`.
2. Run `sql/02_data.sql`.
3. Run `sql/03_dml_examples.sql` for the insert, update, delete and alter examples. The first part ends with `ROLLBACK`, so the data does not change.
4. Run the queries of `sql/04_queries.sql` one by one.

**Command line**

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_data.sql
mysql -u root -p < sql/03_dml_examples.sql
mysql -u root -p < sql/04_queries.sql
```

The first lines of `01_schema.sql` drop and create the database `delivery`. If you already have a database you want to use, delete those lines and select it before running the scripts.

## Queries

The queries use joins (inner, left, self), subqueries (scalar, correlated, `IN`, `NOT EXISTS`, `>= ALL`), `GROUP BY`, `HAVING`, `ORDER BY`, aggregate functions, `UNION`, and character, numeric, date and general functions (`CONCAT`, `UPPER`, `LEFT`, `RIGHT`, `ROUND`, `COALESCE`, `CASE`, `TIMESTAMPDIFF`, `DATE_FORMAT`, `DAYNAME`).

| Query | What it shows | Result |
|---|---|---|
| Q1 | Lists all customers alphabetically by name | [q01.png](docs/screenshots/q01.png) |
| Q2 | Lists menu items from the highest price to the lowest | [q02.png](docs/screenshots/q02.png) |
| Q3 | Shows each menu item with its restaurant name | [q03.png](docs/screenshots/q03.png) |
| Q4 | Shows each order with the customer, restaurant, and courier details | [q04.png](docs/screenshots/q04.png) |
| Q5 | Shows each ordered item with the order, customer, and restaurant | [q05.png](docs/screenshots/q05.png) |
| Q6 | Calculates the total spending of each customer | [q06.png](docs/screenshots/q06.png) |
| Q7 | Counts the menu items in each restaurant | [q07.png](docs/screenshots/q07.png) |
| Q8 | Shows restaurants with more than two menu items | [q08.png](docs/screenshots/q08.png) |
| Q9 | Calculates the average item price for each category | [q09.png](docs/screenshots/q09.png) |
| Q10 | Finds items ordered more often than the average order quantity | [q10.png](docs/screenshots/q10.png) |
| Q11 | Finds customers who have never placed an order | [q11.png](docs/screenshots/q11.png) |
| Q12 | Finds couriers who delivered an order from a "turkish" restaurant | [q12.png](docs/screenshots/q12.png) |
| Q13 | Calculates each order's total bill (items plus delivery fee) | [q13.png](docs/screenshots/q13.png) |
| Q14 | Compares each courier's salary with the average courier salary | [q14.png](docs/screenshots/q14.png) |
| Q15 | Shows the best-selling item in each restaurant based on total quantity sold | [q15.png](docs/screenshots/q15.png) |
| Q16 | Delivery time of the delivered orders | [q16.png](docs/screenshots/q16.png) |
| Q17 | Customers who ordered from a restaurant with a rating above 4.5 | [q17.png](docs/screenshots/q17.png) |
| Q18 | One list with all the people of the system | [q18.png](docs/screenshots/q18.png) |
| Q19 | Customer phone numbers with character functions | [q19.png](docs/screenshots/q19.png) |
| Q20 | Customers who made more than one order | [q20.png](docs/screenshots/q20.png) |

Queries 6 and 15 are corrected versions of our first queries (see the comments in `04_queries.sql`). Queries 16 to 20 were added later.

## Report

The report is in [report/food_delivery_report.docx](report/food_delivery_report.docx).

## Use of AI

We used an AI assistant (Claude) to help us understand the course material and to restructure and extend the SQL scripts, the ER diagram and the documentation. We tested the scripts on MariaDB 10.11.
