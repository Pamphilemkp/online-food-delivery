# Relational model

Underlined attributes are primary keys (PK) and `f.k.` marks a foreign key, as in the lectures.

```
customers     (customer_id, name, birth_date, phone, address)
couriers      (courier_id, name, vehicle, salary, hire_date)
restaurants   (restaurant_id, name, cuisine_type, rating, city)
menu_items    (item_id, restaurant_id, item_name, category, price, is_available)
                  f.k. restaurant_id -> restaurants
orders        (order_id, customer_id, restaurant_id, courier_id, order_date, delivered_date,
               delivery_fee, status)
                  f.k. customer_id -> customers, restaurant_id -> restaurants, courier_id -> couriers
order_details (detail_id, order_id, item_id, quantity, unit_price)
                  f.k. order_id -> orders, item_id -> menu_items
```

Primary keys: `customer_id`, `courier_id`, `restaurant_id`, `item_id`, `order_id`, `detail_id`.

## Keys, constraints and default values

| Table | Foreign keys (ON DELETE) | Unique | NOT NULL / CHECK | Default values |
|---|---|---|---|---|
| `customers` | - | - | name, birth_date, address; `birth_date >= 1900-01-01` | phone = `Unknown` |
| `couriers` | - | - | name, hire_date; `vehicle IN (motorcycle, bicycle, car)`; `salary > 0` | salary = 30000.00 |
| `restaurants` | - | name | name, city; `rating BETWEEN 0 AND 5` | rating = 3.5, city = `Nicosia` |
| `menu_items` | restaurant_id -> restaurants (CASCADE) | (restaurant_id, item_name) | restaurant_id, item_name, price; `category IN (Starter, Main, Drink, Dessert)`; `price > 0` | is_available = 1 |
| `orders` | customer_id -> customers (RESTRICT); restaurant_id -> restaurants (RESTRICT); courier_id -> couriers (SET NULL) | - | customer_id, restaurant_id, order_date, delivery_fee, status; `status IN (pending, on_the_way, delivered, cancelled)`; `delivery_fee >= 0`; `delivered_date > order_date` | order_date = now, delivery_fee = 15.00, status = `pending` |
| `order_details` | order_id -> orders (CASCADE); item_id -> menu_items (RESTRICT) | (order_id, item_id) | order_id, item_id, quantity, unit_price; `quantity > 0`; `unit_price > 0` | quantity = 1 |

What the `ON DELETE` rules do:

* **RESTRICT**: a customer or restaurant with orders cannot be deleted, so the order history stays.
* **CASCADE**: deleting an order deletes its `order_details`; deleting a restaurant deletes its menu.
* **SET NULL**: deleting a courier keeps his orders, but `courier_id` becomes empty.

## From the ER diagram to the tables

| In the ER diagram | In the tables |
|---|---|
| Entities customers, couriers, restaurants, menu_items, orders | one table each |
| 1 : M relationships places, delivers, receives, offers | foreign key on the "many" side (`orders.customer_id`, `orders.courier_id`, `orders.restaurant_id`, `menu_items.restaurant_id`) |
| M : N relationship `contains` (orders - menu_items) with attributes quantity and unit_price | table `order_details` with both foreign keys and the two attributes. It also has its own key `detail_id`; `UNIQUE (order_id, item_id)` keeps a dish from appearing twice in one order. |
| Derived attributes `age` and `total_amount` | not stored; calculated in queries (Q1, Q13) |

## Normalization

* **1NF**: every column has one value.
* **2NF**: `order_details` has a single-column key (`detail_id`), so no column depends on part of a key; quantity and unit_price depend on the whole row.
* **3NF**: restaurant data is only in `restaurants` and customer data only in `customers`; the other tables use foreign keys.
* `order_details.unit_price` copies the dish price at the time of the order on purpose, so later price changes do not change old orders.
* `restaurants.rating` is a stored value. It could also be calculated from customer reviews, but this database has no review table, so the value is stored.

## Assumptions

* An order belongs to one customer and one restaurant. The courier is empty until someone is assigned.
* All dishes in an order come from the order's restaurant. The database does not check this, it is a rule for the application.
* Prices are in Turkish lira (TL).
