# Online Food Delivery Platform

CMPE343 - Database Management Systems and Programming I, term project (Fall 2026-2027)
Cyprus International University

## Who made this

| Name | Student no. | What they did |
|---|---|---|
| Pamphile Kasongo Musonda | 22328426 | ER diagram and relational model |
| Hephzibah Pelumi Adedeji | 22605775 | DDL and Supabase setup |
| Both of us | - | Sample data (DML), SQL queries, documentation and the report |

## About the project

This is our database for an online food delivery platform, like the apps where you choose a restaurant, order a meal and a courier brings it to you. The assignment asked for at least 6 tables, foreign keys, DML statements and at least 15 queries for management. Our database has **12 tables** and **25 queries**.

It stores:

* **people**: customers who order and couriers who deliver (both are a type of person, so they share name, e-mail, birth date and phone numbers)
* **restaurants and menus**: every restaurant has many dishes and every dish has a category (Starter, Main Course, Dessert, ...)
* **orders**: who ordered, from which restaurant, which courier delivered, which promo code was used, and the dishes inside the order
* **payments and reviews**: how an order was paid and what rating the customer gave

The queries answer things a manager would ask, for example which restaurant earns the most, how fast each courier is, which dishes are never ordered, and which customers never ordered at all.

## Design

We drew the ER diagram in Chen notation, like in the lectures:

* rectangles are entities, diamonds are relationships, cardinality is written as 1 and M, and a double line means total participation
* **ISA**: `person` is the general entity and `customer` and `courier` are the specializations
* **weak entity**: `order_line` only exists together with its order, so its key is the order plus a line number
* **multivalued attribute**: a person can have many phone numbers, so they are in their own table, `person_phone`
* **composite attribute**: `address` is split into street, city and postal code
* **derived attributes**: `age`, the order total and the line total are calculated in the queries, not stored

After that we converted the diagram to tables with the rules from the slides (foreign key on the "many" side, a new table for multivalued attributes, and so on). The tables are in third normal form. The keys, constraints and assumptions are written in [docs/relational_model.md](docs/relational_model.md).

![ER diagram](docs/images/erd.png)

### Tables

| Table | What it stores |
|---|---|
| `person`, `customer`, `courier` | basic person data and the two specializations |
| `person_phone` | phone numbers of a person (multivalued attribute) |
| `restaurant`, `category`, `menu_item` | restaurants, dish categories and the dishes |
| `promo_code` | discount codes with an expiry date |
| `orders`, `order_line` | orders and the dishes in them (`order_line` is the weak entity) |
| `payment`, `review` | one payment and at most one review for each order |

Altogether there are 12 primary keys, 13 foreign keys, 6 unique constraints and 19 check constraints, plus default values like order status `Placed`, delivery fee `2.50` and loyalty points `0`.

## Files

```
sql/
  01_schema.sql            DDL: tables, keys, constraints, default values
  02_seed_data.sql         DML: sample data (22 people, 6 restaurants, 36 dishes, 48 orders, ...)
  03_dml_operations.sql    DML: INSERT ... SELECT, UPDATE, DELETE, ALTER TABLE
  04_queries.sql           the 25 queries
docs/
  images/erd.png, erd.svg  ER diagram
  relational_model.md      relational model, constraints, normalization, assumptions
results/                   screenshot of each query result (q01.png - q25.png) and all_results.txt
report/                    the project report (Word)
tools/                     small scripts that generate the data, diagram, screenshots and report
```

## How to run it

The database is for PostgreSQL 14 or newer, so it works on Supabase, Railway, Render or a local server.

**Supabase**

1. Make a project and open the SQL Editor.
2. Run `sql/01_schema.sql` and then `sql/02_seed_data.sql`.
3. Run `sql/03_dml_operations.sql` to see insert, update, delete and alter. It ends with `ROLLBACK`, so the data stays the same. Change it to `COMMIT` if you want to keep the changes.
4. Open `sql/04_queries.sql` and run the queries one at a time.

**Local PostgreSQL**

```bash
createdb food_delivery
psql -d food_delivery -f sql/01_schema.sql
psql -d food_delivery -f sql/02_seed_data.sql
psql -d food_delivery -f sql/03_dml_operations.sql
psql -d food_delivery -f sql/04_queries.sql
```

You can run everything again whenever you want, because `01_schema.sql` drops the old tables first.

One thing about function names: our slides use Oracle/MySQL names that PostgreSQL does not have, so we used the PostgreSQL ones. `INSTR` is `POSITION`, `NVL` is `COALESCE`, `DECODE` is `CASE` and `MINUS` is `EXCEPT`. It is also written at the top of `04_queries.sql`.

## Queries

The queries use joins (inner, left, right, full outer and self join), subqueries (scalar, correlated, `IN`, `EXISTS`, `> ALL`), `GROUP BY`, `HAVING`, `ORDER BY`, aggregate functions, set operators, and character, numeric, date and general functions. The results are in [results/](results/).

| Query | Title | Techniques |
|---|---|---|
| Q1 | Customer directory | INNER JOIN (ISA tables), CONCAT, INITCAP, UPPER, SUBSTR, POSITION (INSTR), LENGTH, LPAD, AGE (date function) |
| Q2 | The ten most recent delivered orders with all participants | 5-table INNER JOIN, table aliases, TO_CHAR, ORDER BY, LIMIT |
| Q3 | Revenue per restaurant | JOIN ... USING, GROUP BY, SUM, COUNT(DISTINCT), AVG, ROUND, ORDER BY |
| Q4 | Best-rated restaurants | JOIN, GROUP BY, HAVING, AVG, COUNT, MIN, MAX, ROUND |
| Q5 | Customers who have never ordered | LEFT OUTER JOIN, IS NULL, COALESCE |
| Q6 | Menu items that were never ordered | RIGHT OUTER JOIN, IS NULL, JOIN with several tables |
| Q7 | Promo-code usage including unused codes and orders without a code | FULL OUTER JOIN, COALESCE, GROUP BY, COUNT |
| Q8 | Premium menu items | Scalar subquery in WHERE and SELECT, ROUND |
| Q9 | Items above their own restaurant's average price | Correlated subquery |
| Q10 | Customers who ordered Turkish food | IN with a subquery, DISTINCT |
| Q11 | Restaurants with at least one poor review | EXISTS (correlated subquery) |
| Q12 | Restaurants with no cancelled orders | NOT EXISTS |
| Q13 | Couriers paid more than every bicycle courier | > ALL with a subquery |
| Q14 | Courier performance | LEFT JOIN with condition in ON, EXTRACT(EPOCH), AVG, MIN, MAX, COUNT, COALESCE, ROUND |
| Q15 | Monthly sales report | TO_CHAR (date), GROUP BY, SUM, COUNT(DISTINCT), AVG, numeric functions TRUNC and CEIL |
| Q16 | Customer loyalty tiers | Subquery in FROM, CASE (DECODE equivalent), LEFT JOIN, COALESCE, GROUP BY, COUNT, SUM, AVG |
| Q17 | Largest orders (derived order total) | JOIN, LEFT JOIN, GROUP BY, SUM, COALESCE, ROUND, CASE |
| Q18 | Peak ordering hours | EXTRACT(HOUR ...), CASE, GROUP BY, COUNT, percentage with a subquery |
| Q19 | Top five best-selling menu items | 3-table JOIN, SUM, GROUP BY, ORDER BY, LIMIT |
| Q20 | Payment-method breakdown | GROUP BY, COUNT, SUM, AVG, scalar subquery for a percentage |
| Q21 | Couriers who share the same vehicle type | SELF JOIN |
| Q22 | Active customers in December OR customers who left a review | UNION (removes duplicates) |
| Q23 | Customers who ordered from BOTH Pizza Napoli and Burger Barn | INTERSECT |
| Q24 | Customers who ordered but never wrote a review | EXCEPT (MINUS in the course slides) |
| Q25 | Customer satisfaction and review rate | LEFT JOINs, COALESCE, NULLIF (avoids division by zero), CAST, ROUND, GROUP BY, HAVING |

## Report

The report is in [report/CMPE343_Project_Report.docx](report/CMPE343_Project_Report.docx). It has the introduction and assumptions, the ER diagram, the DDL, the DML, and every query with a screenshot of its result.

## Use of AI

We used an AI assistant (Claude) to help us understand the course material and to generate parts of the SQL, the diagram and the first draft of the documentation. The scripts were tested on PostgreSQL 16.

## Regenerating the generated files

The sample data, diagram, screenshots and report come from the scripts in `tools/`:

```bash
python3 tools/generate_seed_data.py   # sql/02_seed_data.sql (fixed seed, so the data is always the same)
python3 tools/draw_erd.py             # docs/images/erd.svg
python3 tools/render_results.py       # results/*.png (needs psql and node + playwright)
python3 tools/build_report.py         # report/CMPE343_Project_Report.docx (needs python-docx and Pillow)
```

To use your own database, set `PSQL_ARGS="-h <host> -p <port> -U <user> -d <database>"` before running the last two.
