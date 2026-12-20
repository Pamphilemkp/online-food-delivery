# Notes for the two of us (do not commit this file)

## What was changed compared with the first version

* The database is still **his design: 6 tables and the original data**, so all of his screenshots stay valid.
* `01_schema.sql`: normal CREATE TABLE statements with named constraints, CHECKs (status, vehicle, category, price, quantity, rating), UNIQUE keys, NOT NULL for status. `ON DELETE CASCADE` on orders was replaced by RESTRICT so deleting a customer or a restaurant cannot erase the order history.
* `03_dml_examples.sql` and queries Q16-Q20 are new. The spec asks for date functions, a set operation and character functions; the first 15 queries had no date function.
* New: ER diagram, relational model, README, report.

## Two queries were wrong and are corrected (retake nothing, screenshots are already replaced)

* **Q6 (total spending):** the delivery fee was added once for every dish line, so an order with two dishes counted the fee twice. John Smith showed 425.00, the real total is 410.00 (this agrees with Q13).
* **Q15 (best selling item per restaurant):** it only returned Sweet Tooth, it should return one item for every restaurant. The old version also uses a column of the outer query inside a derived table, which MySQL 8 does not accept. The new version uses `>= ALL`.

If you want to keep the old queries, put them back, but then retake the screenshots and say in the report that they are first versions.

## Check before handing in

1. **Screenshots:** q06, q15 and q16-q20 are generated (they look a bit different from the phpMyAdmin ones). Retake them in phpMyAdmin if you want all of them to look the same.
2. **Database platform:** this design is MySQL/MariaDB. It does not run on Supabase (that is PostgreSQL). Use phpMyAdmin or Railway MySQL and say the same everywhere. Also make sure your project account on the cloud platform has both members as collaborators (the project description asks for it).
3. **Names and contributions:** the table says Pamphile did the ER diagram and relational model, Hephzibah the DDL and database setup. Change it if it is not what happened.
4. **AI-use statement:** it is in the README and at the end of the report. Keep it true and follow the course rule.
5. **Report:** open the Word file once, read it, and make sure you can explain every part (why order_details is a table, what ON DELETE RESTRICT does, how Q15 works).
6. The old report from your friend only had an introduction (copied from the first draft, it talked about weak entities, payments and 25 queries which this design does not have) and the queries. Those parts are replaced.

## Ideas if you have time

* Split `customers.name` into first and last name.
* Add a `reviews` table or remove the stored `rating` column (it should come from reviews).
* Add a `payments` table.
