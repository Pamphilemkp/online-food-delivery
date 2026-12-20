# Online Food Delivery Platform

Database design and implementation for the **CMPE343 - Database Management Systems and Programming I** term project (Cyprus International University, Fall 2026-2027).

The database stores customers, couriers, restaurants, menus, orders, payments, promo codes and reviews of an online food delivery service, and answers management questions such as sales per restaurant, courier delivery times and customer satisfaction. It is implemented in **PostgreSQL** and runs unchanged on Supabase, Railway and Render.

## Group members

| Name | Student no. | Contribution |
|---|---|---|
| [Member 1] | [no.] | [contribution] |
| [Member 2] | [no.] | [contribution] |
| [Member 3] | [no.] | [contribution] |

## Repository structure

```
sql/
  01_schema.sql            DDL  - 12 tables, keys, constraints, default values
  02_seed_data.sql         DML  - sample data (INSERT statements)
  03_dml_operations.sql    DML  - INSERT ... SELECT, UPDATE, DELETE, ALTER TABLE (rolled back at the end)
  04_queries.sql           DQL  - 25 analytical queries
docs/
  images/erd.png, erd.svg  Entity relationship diagram (Chen notation)
  relational_model.md      Relational model, constraints, normalization, assumptions
results/                   Screenshot (qNN.png) of every query result, plus all_results.txt
report/                    Project report (Word)
tools/                     Scripts that generate the sample data, the diagram, the screenshots and the report
```

## Entity relationship diagram

![ER diagram](docs/images/erd.png)

The diagram uses the notation taught in the course: rectangles (entities), double rectangle (weak entity `order_line`), diamonds (relationships), ISA triangle (`person` -> `customer`, `courier`), double oval (multivalued `phone_number`), dashed ovals (derived `age`, `total_amount`, `line_total`), composite attributes (`address`) and double lines for total participation. The conversion to tables is explained in [docs/relational_model.md](docs/relational_model.md).

### Tables

| Table | Description |
|---|---|
| `person`, `customer`, `courier` | Supertype with customer and courier subtypes (ISA) |
| `person_phone` | Multivalued attribute: phone numbers of a person |
| `restaurant`, `category`, `menu_item` | Restaurants, dish categories and the dishes they offer |
| `promo_code` | Discount codes |
| `orders`, `order_line` | Orders and their lines (`order_line` is a weak entity of `orders`) |
| `payment`, `review` | One payment and at most one review per order |

## How to run

Run the four scripts **in order** on an empty PostgreSQL database.

**Command line**

```bash
createdb food_delivery
psql -d food_delivery -f sql/01_schema.sql
psql -d food_delivery -f sql/02_seed_data.sql
psql -d food_delivery -f sql/03_dml_operations.sql
psql -d food_delivery -f sql/04_queries.sql
```

**Supabase / Railway / Render**: open the SQL editor (Supabase) or connect with any PostgreSQL client, then paste and run `01_schema.sql`, `02_seed_data.sql`, `03_dml_operations.sql` and `04_queries.sql` one after another. In a SQL editor, run the queries of `04_queries.sql` one at a time to see each result.

Notes

* `01_schema.sql` starts by dropping the tables, so the whole sequence can be repeated.
* `03_dml_operations.sql` runs in a transaction that ends with `ROLLBACK`; the data stays as loaded by `02_seed_data.sql`. Replace `ROLLBACK` with `COMMIT` to keep its changes.
* The course slides use Oracle/MySQL function names. PostgreSQL equivalents are used: `INSTR` -> `POSITION`, `NVL` -> `COALESCE`, `DECODE` -> `CASE`, `MINUS` -> `EXCEPT`.

## Queries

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

Every result is shown in [results/](results/); the complete output is in [results/all_results.txt](results/all_results.txt).

## Regenerating the generated files

```bash
python3 tools/generate_seed_data.py   # sql/02_seed_data.sql (fixed random seed)
python3 tools/draw_erd.py             # docs/images/erd.svg
python3 tools/render_results.py       # results/*.png  (needs psql and node + playwright)
python3 tools/build_report.py         # report/CMPE343_Project_Report.docx (needs python-docx, Pillow)
```
Set `PSQL_ARGS="-h <host> -p <port> -U <user> -d <database>"` to point the last two scripts at your database.
