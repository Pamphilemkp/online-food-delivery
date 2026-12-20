-- =====================================================================
-- CMPE343 Term Project - Online Food Delivery Platform
-- File    : 01_schema.sql   (DDL - Data Definition Language)
-- DBMS    : PostgreSQL 14+  (tested on 16; runs on Supabase / Railway / Render)
-- Purpose : Creates the 12 tables, keys, constraints and default values.
--
-- Naming conventions
--   tables / columns : lower_case_with_underscores
--   pk_<table>       : primary key
--   fk_<table>_<ref> : foreign key
--   uq_<table>_<col> : unique (candidate key)
--   ck_<table>_<col> : check (domain) constraint
-- =====================================================================

-- Re-runnable: drop in reverse dependency order -----------------------
DROP TABLE IF EXISTS review       CASCADE;
DROP TABLE IF EXISTS payment      CASCADE;
DROP TABLE IF EXISTS order_line   CASCADE;
DROP TABLE IF EXISTS orders       CASCADE;
DROP TABLE IF EXISTS promo_code   CASCADE;
DROP TABLE IF EXISTS menu_item    CASCADE;
DROP TABLE IF EXISTS category     CASCADE;
DROP TABLE IF EXISTS restaurant   CASCADE;
DROP TABLE IF EXISTS courier      CASCADE;
DROP TABLE IF EXISTS customer     CASCADE;
DROP TABLE IF EXISTS person_phone CASCADE;
DROP TABLE IF EXISTS person       CASCADE;

-- ---------------------------------------------------------------------
-- 1. PERSON  (supertype of the ISA hierarchy: person ISA customer/courier)
--    "age" is a DERIVED attribute in the ERD, so it is NOT stored here.
-- ---------------------------------------------------------------------
CREATE TABLE person (
    person_id        INTEGER       NOT NULL,
    first_name       VARCHAR(40)   NOT NULL,
    last_name        VARCHAR(40)   NOT NULL,
    email            VARCHAR(100)  NOT NULL,
    date_of_birth    DATE          NOT NULL,
    registered_date  DATE          NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_person        PRIMARY KEY (person_id),
    CONSTRAINT uq_person_email  UNIQUE (email),
    CONSTRAINT ck_person_dob    CHECK (date_of_birth >= DATE '1900-01-01')
);

-- ---------------------------------------------------------------------
-- 2. PERSON_PHONE  (the MULTIVALUED attribute phone_number of person)
-- ---------------------------------------------------------------------
CREATE TABLE person_phone (
    person_id     INTEGER      NOT NULL,
    phone_number  VARCHAR(20)  NOT NULL,
    phone_type    VARCHAR(10)  NOT NULL DEFAULT 'Mobile',
    CONSTRAINT pk_person_phone        PRIMARY KEY (person_id, phone_number),
    CONSTRAINT fk_person_phone_person FOREIGN KEY (person_id)
        REFERENCES person (person_id) ON DELETE CASCADE,
    CONSTRAINT ck_person_phone_type   CHECK (phone_type IN ('Mobile', 'Home', 'Work'))
);

-- ---------------------------------------------------------------------
-- 3. CUSTOMER  (subtype of person)
--    The COMPOSITE attribute address is flattened into 3 columns.
-- ---------------------------------------------------------------------
CREATE TABLE customer (
    person_id            INTEGER      NOT NULL,
    loyalty_points       INTEGER      NOT NULL DEFAULT 0,
    address_street       VARCHAR(80)  NOT NULL,
    address_city         VARCHAR(40)  NOT NULL,
    address_postal_code  VARCHAR(10),
    CONSTRAINT pk_customer         PRIMARY KEY (person_id),
    CONSTRAINT fk_customer_person  FOREIGN KEY (person_id)
        REFERENCES person (person_id) ON DELETE CASCADE,
    CONSTRAINT ck_customer_points  CHECK (loyalty_points >= 0)
);

-- ---------------------------------------------------------------------
-- 4. COURIER  (subtype of person)
-- ---------------------------------------------------------------------
CREATE TABLE courier (
    person_id     INTEGER       NOT NULL,
    vehicle_type  VARCHAR(10)   NOT NULL,
    hire_date     DATE          NOT NULL,
    hourly_rate   NUMERIC(6,2)  NOT NULL,
    is_active     BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_courier          PRIMARY KEY (person_id),
    CONSTRAINT fk_courier_person   FOREIGN KEY (person_id)
        REFERENCES person (person_id) ON DELETE CASCADE,
    CONSTRAINT ck_courier_vehicle  CHECK (vehicle_type IN ('Bicycle', 'Scooter', 'Motorbike', 'Car')),
    CONSTRAINT ck_courier_rate     CHECK (hourly_rate > 0)
);

-- ---------------------------------------------------------------------
-- 5. RESTAURANT  (composite attribute address flattened: street, city)
-- ---------------------------------------------------------------------
CREATE TABLE restaurant (
    restaurant_id    INTEGER       NOT NULL,
    name             VARCHAR(60)   NOT NULL,
    cuisine_type     VARCHAR(30)   NOT NULL,
    phone            VARCHAR(20),
    street           VARCHAR(80)   NOT NULL,
    city             VARCHAR(40)   NOT NULL,
    opening_date     DATE          NOT NULL,
    commission_rate  NUMERIC(4,2)  NOT NULL DEFAULT 15.00,
    CONSTRAINT pk_restaurant          PRIMARY KEY (restaurant_id),
    CONSTRAINT uq_restaurant_name     UNIQUE (name),
    CONSTRAINT ck_restaurant_comm     CHECK (commission_rate BETWEEN 0 AND 50)
);

-- ---------------------------------------------------------------------
-- 6. CATEGORY  (Starter, Main Course, Dessert, ...)
-- ---------------------------------------------------------------------
CREATE TABLE category (
    category_id    INTEGER      NOT NULL,
    category_name  VARCHAR(30)  NOT NULL,
    CONSTRAINT pk_category       PRIMARY KEY (category_id),
    CONSTRAINT uq_category_name  UNIQUE (category_name)
);

-- ---------------------------------------------------------------------
-- 7. MENU_ITEM  (a restaurant offers many items; each item belongs to
--    exactly one restaurant and exactly one category)
-- ---------------------------------------------------------------------
CREATE TABLE menu_item (
    item_id        INTEGER       NOT NULL,
    restaurant_id  INTEGER       NOT NULL,
    category_id    INTEGER       NOT NULL,
    item_name      VARCHAR(60)   NOT NULL,
    description    VARCHAR(150),
    price          NUMERIC(8,2)  NOT NULL,
    is_available   BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT pk_menu_item             PRIMARY KEY (item_id),
    CONSTRAINT fk_menu_item_restaurant  FOREIGN KEY (restaurant_id)
        REFERENCES restaurant (restaurant_id) ON DELETE CASCADE,
    CONSTRAINT fk_menu_item_category    FOREIGN KEY (category_id)
        REFERENCES category (category_id),
    CONSTRAINT uq_menu_item_name        UNIQUE (restaurant_id, item_name),
    CONSTRAINT ck_menu_item_price       CHECK (price > 0)
);

-- ---------------------------------------------------------------------
-- 8. PROMO_CODE
-- ---------------------------------------------------------------------
CREATE TABLE promo_code (
    promo_code        VARCHAR(20)   NOT NULL,
    discount_percent  NUMERIC(5,2)  NOT NULL,
    expiry_date       DATE          NOT NULL,
    min_order_amount  NUMERIC(8,2)  NOT NULL DEFAULT 0,
    CONSTRAINT pk_promo_code       PRIMARY KEY (promo_code),
    CONSTRAINT ck_promo_discount   CHECK (discount_percent > 0 AND discount_percent <= 100),
    CONSTRAINT ck_promo_min_amount CHECK (min_order_amount >= 0)
);

-- ---------------------------------------------------------------------
-- 9. ORDERS  ("order" is a reserved word, so the table is called orders)
--    The order total is a DERIVED attribute (sum of order lines + fee
--    - discount) and is calculated in queries, not stored.
--    courier_id is NULL until a courier is assigned (partial participation).
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id            INTEGER       NOT NULL,
    customer_id         INTEGER       NOT NULL,
    restaurant_id       INTEGER       NOT NULL,
    courier_id          INTEGER,
    promo_code          VARCHAR(20),
    order_datetime      TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    delivered_datetime  TIMESTAMP,
    status              VARCHAR(12)   NOT NULL DEFAULT 'Placed',
    delivery_fee        NUMERIC(6,2)  NOT NULL DEFAULT 2.50,
    CONSTRAINT pk_orders             PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer    FOREIGN KEY (customer_id)
        REFERENCES customer (person_id),
    CONSTRAINT fk_orders_restaurant  FOREIGN KEY (restaurant_id)
        REFERENCES restaurant (restaurant_id),
    CONSTRAINT fk_orders_courier     FOREIGN KEY (courier_id)
        REFERENCES courier (person_id) ON DELETE SET NULL,
    CONSTRAINT fk_orders_promo       FOREIGN KEY (promo_code)
        REFERENCES promo_code (promo_code) ON DELETE SET NULL,
    CONSTRAINT ck_orders_status      CHECK (status IN ('Placed', 'Preparing', 'On the way', 'Delivered', 'Cancelled')),
    CONSTRAINT ck_orders_fee         CHECK (delivery_fee >= 0),
    CONSTRAINT ck_orders_delivered   CHECK (delivered_datetime IS NULL OR delivered_datetime > order_datetime),
    CONSTRAINT ck_orders_status_time CHECK ((status = 'Delivered') = (delivered_datetime IS NOT NULL))
);

-- ---------------------------------------------------------------------
-- 10. ORDER_LINE  (WEAK ENTITY: identified by orders + line_no, the
--     discriminator). Primary key = (order_id, line_no).
--     unit_price keeps the price at the time of ordering.
-- ---------------------------------------------------------------------
CREATE TABLE order_line (
    order_id    INTEGER       NOT NULL,
    line_no     INTEGER       NOT NULL,
    item_id     INTEGER       NOT NULL,
    quantity    INTEGER       NOT NULL DEFAULT 1,
    unit_price  NUMERIC(8,2)  NOT NULL,
    CONSTRAINT pk_order_line           PRIMARY KEY (order_id, line_no),
    CONSTRAINT fk_order_line_orders    FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_line_item      FOREIGN KEY (item_id)
        REFERENCES menu_item (item_id),
    CONSTRAINT ck_order_line_quantity  CHECK (quantity > 0),
    CONSTRAINT ck_order_line_price     CHECK (unit_price > 0)
);

-- ---------------------------------------------------------------------
-- 11. PAYMENT  (one payment per order: UNIQUE order_id gives 1 : 1)
-- ---------------------------------------------------------------------
CREATE TABLE payment (
    payment_id        INTEGER        NOT NULL,
    order_id          INTEGER        NOT NULL,
    amount            NUMERIC(10,2)  NOT NULL,
    payment_method    VARCHAR(15)    NOT NULL DEFAULT 'Cash',
    payment_datetime  TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_status    VARCHAR(10)    NOT NULL DEFAULT 'Pending',
    CONSTRAINT pk_payment           PRIMARY KEY (payment_id),
    CONSTRAINT uq_payment_order     UNIQUE (order_id),
    CONSTRAINT fk_payment_orders    FOREIGN KEY (order_id)
        REFERENCES orders (order_id),
    CONSTRAINT ck_payment_amount    CHECK (amount >= 0),
    CONSTRAINT ck_payment_method    CHECK (payment_method IN ('Cash', 'Credit Card', 'Online Wallet')),
    CONSTRAINT ck_payment_status    CHECK (payment_status IN ('Paid', 'Pending', 'Refunded'))
);

-- ---------------------------------------------------------------------
-- 12. REVIEW  (a customer may review a delivered order once: 1 : 1)
-- ---------------------------------------------------------------------
CREATE TABLE review (
    review_id       INTEGER       NOT NULL,
    order_id        INTEGER       NOT NULL,
    rating          SMALLINT      NOT NULL,
    review_comment  VARCHAR(300),
    review_date     DATE          NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_review          PRIMARY KEY (review_id),
    CONSTRAINT uq_review_order    UNIQUE (order_id),
    CONSTRAINT fk_review_orders   FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT ck_review_rating   CHECK (rating BETWEEN 1 AND 5)
);

-- Helpful indexes on foreign keys that are used heavily in joins -------
CREATE INDEX idx_orders_customer    ON orders (customer_id);
CREATE INDEX idx_orders_restaurant  ON orders (restaurant_id);
CREATE INDEX idx_orders_courier     ON orders (courier_id);
CREATE INDEX idx_order_line_item    ON order_line (item_id);
CREATE INDEX idx_menu_item_rest     ON menu_item (restaurant_id);
