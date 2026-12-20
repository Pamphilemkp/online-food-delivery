-- ============================================================
-- Online Food Delivery - CMPE343 term project
-- 01_schema.sql : creates the database and all tables (DDL)
-- Tested on MariaDB 10.4+ / MySQL 8 (phpMyAdmin, Railway)
-- ============================================================

DROP DATABASE IF EXISTS delivery;
CREATE DATABASE delivery CHARACTER SET utf8mb4;
USE delivery;

-- ------------------------------------------------------------
-- customers
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id  INT           NOT NULL AUTO_INCREMENT,
    name         VARCHAR(60)   NOT NULL,
    birth_date   DATE          NOT NULL,
    phone        VARCHAR(15)   DEFAULT 'Unknown',
    address      VARCHAR(100)  NOT NULL,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id),
    CONSTRAINT ck_customers_birth CHECK (birth_date >= '1900-01-01')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- couriers
-- ------------------------------------------------------------
CREATE TABLE couriers (
    courier_id  INT            NOT NULL AUTO_INCREMENT,
    name        VARCHAR(60)    NOT NULL,
    vehicle     VARCHAR(20)    DEFAULT NULL,
    salary      DECIMAL(10,2)  DEFAULT 30000.00,
    hire_date   DATE           NOT NULL,
    CONSTRAINT pk_couriers PRIMARY KEY (courier_id),
    CONSTRAINT ck_couriers_vehicle CHECK (vehicle IN ('motorcycle', 'bicycle', 'car')),
    CONSTRAINT ck_couriers_salary  CHECK (salary > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- restaurants
-- ------------------------------------------------------------
CREATE TABLE restaurants (
    restaurant_id  INT           NOT NULL AUTO_INCREMENT,
    name           VARCHAR(60)   NOT NULL,
    cuisine_type   VARCHAR(30)   DEFAULT NULL,
    rating         DECIMAL(2,1)  DEFAULT 3.5,
    city           VARCHAR(40)   NOT NULL DEFAULT 'Nicosia',
    CONSTRAINT pk_restaurants PRIMARY KEY (restaurant_id),
    CONSTRAINT uq_restaurants_name UNIQUE (name),
    CONSTRAINT ck_restaurants_rating CHECK (rating BETWEEN 0 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- menu_items
-- ------------------------------------------------------------
CREATE TABLE menu_items (
    item_id        INT            NOT NULL AUTO_INCREMENT,
    restaurant_id  INT            NOT NULL,
    item_name      VARCHAR(60)    NOT NULL,
    category       VARCHAR(30)    DEFAULT NULL,
    price          DECIMAL(8,2)   NOT NULL,
    is_available   TINYINT(1)     DEFAULT 1,
    CONSTRAINT pk_menu_items PRIMARY KEY (item_id),
    CONSTRAINT fk_menu_items_restaurant FOREIGN KEY (restaurant_id)
        REFERENCES restaurants (restaurant_id) ON DELETE CASCADE,
    CONSTRAINT uq_menu_items_name UNIQUE (restaurant_id, item_name),
    CONSTRAINT ck_menu_items_category CHECK (category IN ('Starter', 'Main', 'Drink', 'Dessert')),
    CONSTRAINT ck_menu_items_price CHECK (price > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- orders
-- Customers and restaurants cannot be deleted while they still have
-- orders (RESTRICT), so the order history is not lost.
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id        INT            NOT NULL AUTO_INCREMENT,
    customer_id     INT            NOT NULL,
    restaurant_id   INT            NOT NULL,
    courier_id      INT            DEFAULT NULL,
    order_date      DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    delivered_date  DATETIME       DEFAULT NULL,
    delivery_fee    DECIMAL(6,2)   NOT NULL DEFAULT 15.00,
    status          VARCHAR(15)    NOT NULL DEFAULT 'pending',
    CONSTRAINT pk_orders PRIMARY KEY (order_id),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id) ON DELETE RESTRICT,
    CONSTRAINT fk_orders_restaurant FOREIGN KEY (restaurant_id)
        REFERENCES restaurants (restaurant_id) ON DELETE RESTRICT,
    CONSTRAINT fk_orders_courier FOREIGN KEY (courier_id)
        REFERENCES couriers (courier_id) ON DELETE SET NULL,
    CONSTRAINT ck_orders_status CHECK (status IN ('pending', 'on_the_way', 'delivered', 'cancelled')),
    CONSTRAINT ck_orders_fee CHECK (delivery_fee >= 0),
    CONSTRAINT ck_orders_dates CHECK (delivered_date IS NULL OR delivered_date > order_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- order_details  (one row for every dish inside an order)
-- ------------------------------------------------------------
CREATE TABLE order_details (
    detail_id   INT           NOT NULL AUTO_INCREMENT,
    order_id    INT           NOT NULL,
    item_id     INT           NOT NULL,
    quantity    INT           NOT NULL DEFAULT 1,
    unit_price  DECIMAL(8,2)  NOT NULL,
    CONSTRAINT pk_order_details PRIMARY KEY (detail_id),
    CONSTRAINT fk_order_details_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_details_item FOREIGN KEY (item_id)
        REFERENCES menu_items (item_id) ON DELETE RESTRICT,
    CONSTRAINT uq_order_details UNIQUE (order_id, item_id),
    CONSTRAINT ck_order_details_qty CHECK (quantity > 0),
    CONSTRAINT ck_order_details_price CHECK (unit_price > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- payments  (new: one payment for every paid order)
-- ------------------------------------------------------------
CREATE TABLE payments (
    payment_id  INT            NOT NULL AUTO_INCREMENT,
    order_id    INT            NOT NULL,
    amount      DECIMAL(10,2)  NOT NULL,
    method      VARCHAR(10)    NOT NULL DEFAULT 'cash',
    paid_at     DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_payments PRIMARY KEY (payment_id),
    CONSTRAINT uq_payments_order UNIQUE (order_id),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT ck_payments_amount CHECK (amount >= 0),
    CONSTRAINT ck_payments_method CHECK (method IN ('cash', 'card', 'online'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- reviews  (new: a customer can rate a delivered order once)
-- ------------------------------------------------------------
CREATE TABLE reviews (
    review_id    INT           NOT NULL AUTO_INCREMENT,
    order_id     INT           NOT NULL,
    rating       TINYINT       NOT NULL,
    comment      VARCHAR(200)  DEFAULT NULL,
    review_date  DATE          NOT NULL DEFAULT (CURRENT_DATE),
    CONSTRAINT pk_reviews PRIMARY KEY (review_id),
    CONSTRAINT uq_reviews_order UNIQUE (order_id),
    CONSTRAINT fk_reviews_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id) ON DELETE CASCADE,
    CONSTRAINT ck_reviews_rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
