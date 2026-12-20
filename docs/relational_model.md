# Relational Model

Notation follows the CMPE343 lectures: <u>underlined</u> attributes form the primary key (PK), `f.k.` marks a foreign key. The table below each schema lists the keys, constraints and default values that are implemented in [`sql/01_schema.sql`](../sql/01_schema.sql).

## 1. Schemas

```
person        (person_id, first_name, last_name, email, date_of_birth, registered_date)
person_phone  (person_id, phone_number, phone_type)                       f.k. person_id -> person
customer      (person_id, loyalty_points, address_street, address_city, address_postal_code)
                                                                          f.k. person_id -> person
courier       (person_id, vehicle_type, hire_date, hourly_rate, is_active)  f.k. person_id -> person
restaurant    (restaurant_id, name, cuisine_type, phone, street, city, opening_date, commission_rate)
category      (category_id, category_name)
menu_item     (item_id, restaurant_id, category_id, item_name, description, price, is_available)
                                                f.k. restaurant_id -> restaurant, category_id -> category
promo_code    (promo_code, discount_percent, expiry_date, min_order_amount)
orders        (order_id, customer_id, restaurant_id, courier_id, promo_code, order_datetime,
               delivered_datetime, status, delivery_fee)
                    f.k. customer_id -> customer, restaurant_id -> restaurant,
                         courier_id -> courier, promo_code -> promo_code
order_line    (order_id, line_no, item_id, quantity, unit_price)
                    f.k. order_id -> orders, item_id -> menu_item
payment       (payment_id, order_id, amount, payment_method, payment_datetime, payment_status)
                    f.k. order_id -> orders
review        (review_id, order_id, rating, review_comment, review_date)  f.k. order_id -> orders
```

Primary keys: `person.person_id`, `(person_phone.person_id, phone_number)`, `customer.person_id`, `courier.person_id`, `restaurant.restaurant_id`, `category.category_id`, `menu_item.item_id`, `promo_code.promo_code`, `orders.order_id`, `(order_line.order_id, line_no)`, `payment.payment_id`, `review.review_id`.

## 2. Keys, constraints and default values per table

| Table | Primary key | Foreign keys (ON DELETE) | Unique | NOT NULL / CHECK | Defaults |
|---|---|---|---|---|---|
| `person` | person_id | – | email | first_name, last_name, email, date_of_birth, registered_date; `date_of_birth >= 1900-01-01` | registered_date = current date |
| `person_phone` | (person_id, phone_number) | person_id → person (CASCADE) | – | `phone_type IN (Mobile, Home, Work)` | phone_type = 'Mobile' |
| `customer` | person_id | person_id → person (CASCADE) | – | address_street, address_city; `loyalty_points >= 0` | loyalty_points = 0 |
| `courier` | person_id | person_id → person (CASCADE) | – | vehicle_type, hire_date, hourly_rate; `vehicle_type IN (Bicycle, Scooter, Motorbike, Car)`; `hourly_rate > 0` | is_active = TRUE |
| `restaurant` | restaurant_id | – | name | name, cuisine_type, street, city, opening_date; `commission_rate BETWEEN 0 AND 50` | commission_rate = 15.00 |
| `category` | category_id | – | category_name | category_name | – |
| `menu_item` | item_id | restaurant_id → restaurant (CASCADE); category_id → category | (restaurant_id, item_name) | item_name, price; `price > 0` | is_available = TRUE |
| `promo_code` | promo_code | – | – | discount_percent, expiry_date; `0 < discount_percent <= 100`; `min_order_amount >= 0` | min_order_amount = 0 |
| `orders` | order_id | customer_id → customer; restaurant_id → restaurant; courier_id → courier (SET NULL); promo_code → promo_code (SET NULL) | – | customer_id, restaurant_id, order_datetime; status in (Placed, Preparing, On the way, Delivered, Cancelled); `delivery_fee >= 0`; `delivered_datetime > order_datetime`; status is 'Delivered' exactly when delivered_datetime is set | order_datetime = current timestamp; status = 'Placed'; delivery_fee = 2.50 |
| `order_line` | (order_id, line_no) | order_id → orders (CASCADE); item_id → menu_item | – | item_id, quantity, unit_price; `quantity > 0`; `unit_price > 0` | quantity = 1 |
| `payment` | payment_id | order_id → orders | order_id | amount; `amount >= 0`; method in (Cash, Credit Card, Online Wallet); status in (Paid, Pending, Refunded) | method = 'Cash'; status = 'Pending'; payment_datetime = current timestamp |
| `review` | review_id | order_id → orders (CASCADE) | order_id | rating; `rating BETWEEN 1 AND 5` | review_date = current date |

## 3. How the ER diagram was converted (CMPE343 "Reduction to Relation Schemas")

| ER concept in the diagram | Rule applied | Result |
|---|---|---|
| Strong entity | Table with the same attributes | `restaurant`, `category`, `menu_item`, `promo_code`, `orders`, `payment`, `review`, `person` |
| 1 : M relationship | Foreign key on the **many** side | `orders.customer_id`, `orders.restaurant_id`, `orders.courier_id`, `orders.promo_code`, `menu_item.restaurant_id`, `menu_item.category_id` |
| 1 : 1 relationship | Foreign key on the total-participation side, made UNIQUE | `payment.order_id`, `review.order_id` |
| Weak entity `order_line` | Table that includes the primary key of the identifying entity `orders` | PK `(order_id, line_no)` |
| M : N between `orders` and `menu_item` | Resolved through the weak entity: it holds the key of both sides plus the descriptive attributes | `order_line(order_id, line_no, item_id, quantity, unit_price)` |
| Multivalued attribute `phone_number` | Separate table `E_M(owner_pk, value)` | `person_phone` |
| Composite attribute `address` | Flattened: one column per component | `customer.address_street / _city / _postal_code`, `restaurant.street / city` |
| Derived attributes `age`, `total_amount`, `line_total` | Not stored; calculated in queries | e.g. Q1 (age), Q17 (order total) |
| ISA (`person` → `customer`, `courier`) | One table per entity; the subtype's primary key is also a foreign key to the supertype | `customer.person_id`, `courier.person_id` |

## 4. Normalization

* **First normal form** – every column holds one atomic value. The multivalued attribute (phone numbers) lives in its own table and the composite address is split into columns.
* **Second normal form** – in the tables with a composite key (`person_phone`, `order_line`) every non-key column depends on the whole key: `quantity`, `unit_price` and `item_id` describe one particular line of one particular order.
* **Third normal form** – there are no transitive dependencies. Category names live in `category`, restaurant details in `restaurant`, and customer details in `person`/`customer`, so nothing is repeated that could be looked up through a foreign key. The slide's warning about redundant attributes (`dept_name` repeated in `student`) is therefore respected.

Two deliberate, **controlled** copies of information exist for business reasons:

1. `order_line.unit_price` keeps the price **at the time of purchase**, so later menu price changes do not rewrite history.
2. `payment.amount` records the amount actually charged. Query Q17 checks it against the amount calculated from the order lines and the promo discount (all payments match).

## 5. Assumptions

* A person is either a customer or a courier, never both (total, disjoint ISA). The disjointness is a business rule applied by the application; the database enforces the key structure.
* An order contains dishes of one restaurant only; the application is responsible for this rule.
* An order is placed by exactly one customer, for exactly one restaurant, and has at most one courier, one promo code, one payment and one review.
* Orders without a courier (`courier_id IS NULL`) are not yet dispatched or were cancelled.
* Customers and couriers share the person data (name, e-mail, birth date, phone numbers).
