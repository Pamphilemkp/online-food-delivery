# Review of the original repository (not for the GitHub repo)

What the repo had: one file, `food-delivery.sql` (a phpMyAdmin export, MariaDB, 6 tables, 4 orders). No queries, no report, no ER diagram, no README.

## Problems in the original export

1. **Only the bare minimum of tables (6).** The project needs at least 6, so there is no margin. Added `payments` and `reviews` (8 tables).
2. **Almost no constraints.** There were no CHECKs. `status` was free text and could even be NULL, `vehicle`/`category` could be anything, price/quantity/rating could be negative. Added CHECKs, NOT NULL for status, UNIQUE keys.
3. **`ON DELETE CASCADE` on orders.** Deleting a customer or a restaurant silently deleted their whole order history (and deleting a menu item deleted its sales). Changed to RESTRICT, so the database refuses to do it. Kept CASCADE for order_details of a deleted order and SET NULL for the courier.
4. **Too little data.** 4 orders, 7 order lines. Most queries (averages, HAVING, set operations, outer joins) would show nothing useful. Now 28 orders, 25 payments, 13 reviews. His original rows are still the first rows of each table.
5. **Auto-generated phpMyAdmin layout.** Keys are added at the bottom with `ALTER TABLE`, constraint names are `orders_ibfk_1`. Rewritten as normal `CREATE TABLE` statements with named constraints (this is the style from Slide 4).
6. **`restaurants.rating` is a stored value that should come from the reviews.** We kept the column (it was his), but Q22 compares it with the real average. In the report explain it as redundancy that we noticed.
7. **Everything depends on a local phpMyAdmin/XAMPP.** The project description asks for a cloud database (Railway, Render, Supabase). MySQL/MariaDB works on **Railway** (MySQL). **Supabase is PostgreSQL**, so these scripts will NOT run there without changes. Decide which platform you use and say the same thing in the README and in the report.

## What is still missing (please do these yourselves)

1. **ER diagram** (the project requires it). Use the notation from the lectures. For this schema: customer, courier, restaurant, menu_item, order, payment, review as entities; `order_details` as the relationship between order and menu_item with quantity and unit_price (or as a weak entity); mark 1/M and total participation. Weak entity / ISA are optional here, they are not forced by this domain.
2. **Relational model** (tables with PK underlined and f.k.), copy it from `sql/01_schema.sql`.
3. **Screenshots of every query result** (the report needs readable screenshots). `results/all_results.txt` has the text, but take screenshots from phpMyAdmin or MySQL Workbench.
4. **The report**: members and contributions, introduction and assumptions, ER diagram, DDL, DML, and the queries with screenshots.
5. **Deploy to the cloud database and invite your lecturer/teammate as collaborator** (the project asks for one account with all members invited), then take screenshots from there.
6. **Check the names in the README table** match what each of you really did, and keep the AI-use statement truthful.

## Ideas to improve further

* Split `customers.name` into `first_name` and `last_name` (the lectures put atomic values in columns) and the address into street and city.
* Add a `categories` table instead of the text column in `menu_items`.
* Add a `promo_codes` table and a column `promo_code` in `orders`.
* Add `INDEX`es on the foreign keys (MySQL creates them automatically for FKs, so this is optional).
* Add a view, for example `order_totals`, that calculates the total of every order (some courses ask for views).
