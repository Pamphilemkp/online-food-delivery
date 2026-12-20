# Online Food Delivery Platform

**CMPE343 - Database Management Systems and Programming I** | Term Project | Fall 2026-2027
Cyprus International University | Instructors: Prof. Dr. Melike Sah Direkoglu and Behnam Shahriari

## Team

| Name | Student no. | Contribution |
|---|---|---|
| Pamphile Kasongo Musonda | 22328426 | ER diagram and relational model |
| Hephzibah Pelumi Adedeji | 22605775 | DDL and Supabase setup |
| Both members | - | Sample data (DML), SQL queries, documentation and project report |

## About the project

For our term project we designed the database of an **online food delivery platform**, similar to the apps people use to order a meal from a local restaurant and have a courier bring it home. The assignment asked for a database with at least 6 tables, foreign keys, DML statements, and at least 15 queries that give management useful statistics. Our design has **12 tables** and **25 queries**.

The system keeps track of:

* **People**: customers who order food and couriers who deliver it (both are a kind of person, so they share name, e-mail, birth date and phone numbers)
* **Restaurants and menus**: each restaurant offers many dishes, and each dish belongs to a category such as Starter, Main Course or Dessert
* **Orders**: who ordered, from which restaurant, which courier delivered it, which promo code was used, and the order lines (dish, quantity, price)
* **Payments and reviews**: how each order was paid, and the rating the customer gave afterwards

The queries answer questions a manager would ask, for example: which restaurants earn the most, how fast is each courier, which dishes are never ordered, when do customers order, and which customers should receive a first-order promotion.

## Design

We followed the ER modelling method from our lectures (Chen notation):

* **Entities** are rectangles and **relationships** are diamonds, with cardinality written as 1 and M and **total participation** drawn as a double line.
* **Generalization (ISA)**: `person` is the general entity, and `customer` and `courier` are its specializations.
* **Weak entity**: `order_line` cannot exist without its order, so it is identified by the order plus a line number (the discriminator).
* **Multivalued attribute**: a person can have several phone numbers, so they are stored in their own table `person_phone`.
* **Composite attribute**: `address` is split into street, city and postal code.
* **Derived attributes**: `age`, the order total and the line total are calculated in queries instead of being stored.

Then we converted the diagram to tables with the reduction rules from the course (foreign key on the "many" side, a separate table for multivalued attributes, a table with both keys for many-to-many relationships). All tables are in third normal form; the details, the list of constraints and our assumptions are in [docs/relational_model.md](docs/relational_model.md).

![ER diagram](docs/images/erd.png)

### Tables

| Table | Description |
|---|---|
| `person`, `customer`, `courier` | General person data with the customer and courier specializations |
| `person_phone` | Phone numbers of a person (multivalued attribute) |
| `restaurant`, `category`, `menu_item` | Restaurants, dish categories and the dishes they offer |
| `promo_code` | Discount codes with an expiry date |
| `orders`, `order_line` | Orders and the dishes inside them (`order_line` is the weak entity) |
| `payment`, `review` | One payment and at most one review per order |

In total the schema has 12 primary keys, 13 foreign keys, 6 unique constraints and 19 check constraints, plus default values such as order status `Placed`, delivery fee `2.50` and loyalty points `0`.

## Project files

```
sql/
  01_schema.sql            DDL: creates the 12 tables, keys, constraints and default values
  02_seed_data.sql         DML: sample data (22 people, 6 restaurants, 36 dishes, 48 orders, ...)
  03_dml_operations.sql    DML: INSERT ... SELECT, UPDATE, DELETE and ALTER TABLE examples
  04_queries.sql           25 SQL queries
docs/
  images/erd.png, erd.svg  ER diagram
  relational_model.md      relational model, constraints, normalization, assumptions
results/                   screenshot of every query result (q01.png - q25.png) and all_results.txt
report/                    final project report (Word)
tools/                     helper scripts used to generate the data, diagram, screenshots and report
```

## How to run it

We implemented the database on **Supabase** (PostgreSQL), but the scripts also work on any PostgreSQL 14+ server, for example Railway, Render or a local installation.

**On Supabase**

1. Create a project and open the **SQL Editor**.
2. Run `sql/01_schema.sql`, then `sql/02_seed_data.sql`, to create and fill the tables.
3. Run `sql/03_dml_operations.sql` to see the insert, update, delete and alter examples. It runs inside a transaction that ends with `ROLLBACK`, so the data is unchanged afterwards. Replace `ROLLBACK` with `COMMIT` if you want to keep the changes.
4. Open `sql/04_queries.sql` and run the queries one by one.

**On a local PostgreSQL server**

```bash
createdb food_delivery
psql -d food_delivery -f sql/01_schema.sql
psql -d food_delivery -f sql/02_seed_data.sql
psql -d food_delivery -f sql/03_dml_operations.sql
psql -d food_delivery -f sql/04_queries.sql
```

The scripts can be run again at any time because `01_schema.sql` drops the old tables first.

**Note on function names.** Our slides use Oracle/MySQL function names, which PostgreSQL does not have, so we used the equivalent ones: `INSTR` -> `POSITION`, `NVL` -> `COALESCE`, `DECODE` -> `CASE` and `MINUS` -> `EXCEPT`. This is also noted at the top of `04_queries.sql`.

## SQL queries

The queries cover everything the assignment asks for: joins (inner, left, right, full outer, self), subqueries (scalar, correlated, `IN`, `EXISTS`, `> ALL`), `GROUP BY` / `HAVING` / `ORDER BY`, aggregate functions, set operators, and character, numeric, date and general functions. Screenshots of all results are in [results/](results/).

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

## Course concepts used

* ER modelling: weak entity, generalization, total participation, cardinality, multivalued, composite and derived attributes
* ER-to-relational conversion, primary keys, foreign keys, candidate keys, referential integrity, normalization
* DDL: `CREATE TABLE` with named constraints, `NOT NULL`, `UNIQUE`, `CHECK`, `DEFAULT`, `ALTER TABLE`
* DML: `INSERT`, `INSERT ... SELECT`, `UPDATE`, `DELETE`, transactions
* SQL queries: joins, subqueries, grouping, set operations and single-row, general and group functions

## Report

The full report (introduction and assumptions, ER diagram, DDL, DML, and every query with its result) is in [report/CMPE343_Project_Report.docx](report/CMPE343_Project_Report.docx).

## Regenerating the generated files

The sample data, diagram, screenshots and report are produced by the scripts in `tools/`:

```bash
python3 tools/generate_seed_data.py   # sql/02_seed_data.sql (fixed random seed, so the data is always the same)
python3 tools/draw_erd.py             # docs/images/erd.svg
python3 tools/render_results.py       # results/*.png  (needs psql and node + playwright)
python3 tools/build_report.py         # report/CMPE343_Project_Report.docx (needs python-docx and Pillow)
```

Set `PSQL_ARGS="-h <host> -p <port> -U <user> -d <database>"` to point the last two scripts at your own database.
