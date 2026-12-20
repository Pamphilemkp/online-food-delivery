"""Generates sql/02_seed_data.sql (deterministic: fixed random seed).

The generated file is plain INSERT statements. Payment amounts are computed
from the order lines so that the data is internally consistent.
Run from the repository root:  python3 tools/generate_seed_data.py
"""
import random
from datetime import datetime, timedelta
from decimal import Decimal, ROUND_HALF_UP

random.seed(343)


def q(v):
    """SQL literal."""
    if v is None:
        return "NULL"
    if isinstance(v, bool):
        return "TRUE" if v else "FALSE"
    if isinstance(v, (int, Decimal)):
        return str(v)
    return "'" + str(v).replace("'", "''") + "'"


def money(x):
    return Decimal(x).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


out = []


def insert(table, cols, rows, title):
    out.append(f"\n-- {title} ({len(rows)} rows)")
    out.append(f"INSERT INTO {table} ({', '.join(cols)}) VALUES")
    out.append(",\n".join("    (" + ", ".join(q(v) for v in r) + ")" for r in rows) + ";")


# ------------------------------------------------------------------ people
customers = [  # id, first, last, email, dob, registered, street, city, postal, points
    (1, "Ayse", "Yilmaz", "ayse.yilmaz@example.com", "1998-03-14", "2025-09-12", "12 Ataturk Avenue", "Nicosia", "99010", 420),
    (2, "Mehmet", "Demir", "mehmet.demir@example.com", "1995-07-02", "2025-10-03", "45 Girne Street", "Kyrenia", "99300", 150),
    (3, "Elif", "Kaya", "elif.kaya@example.com", "2000-11-23", "2025-11-18", "7 Lale Street", "Nicosia", "99010", 780),
    (4, "Can", "Ozturk", "can.ozturk@example.com", "1992-01-30", "2025-12-01", "89 Harbour Road", "Kyrenia", "99300", 60),
    (5, "Zeynep", "Arslan", "zeynep.arslan@example.com", "1999-05-19", "2026-01-15", "3 Salamis Road", "Famagusta", "99450", 310),
    (6, "Burak", "Celik", "burak.celik@example.com", "1990-09-08", "2026-01-28", "21 Kemal Street", "Famagusta", "99450", 0),
    (7, "Selin", "Aydin", "selin.aydin@example.com", "2001-12-25", "2026-02-10", "56 Gonyeli Boulevard", "Nicosia", "99010", 95),
    (8, "Emre", "Sahin", "emre.sahin@example.com", "1997-04-11", "2026-03-05", "14 Lapta Road", "Kyrenia", "99300", 540),
    (9, "Deniz", "Polat", "deniz.polat@example.com", "1994-08-27", "2026-03-22", "78 Hamitkoy Street", "Nicosia", "99010", 210),
    (10, "Gamze", "Erdogan", "gamze.erdogan@example.com", "2002-02-16", "2026-04-09", "9 Catalkoy Lane", "Kyrenia", "99300", 35),
    (11, "Oguz", "Kurt", "oguz.kurt@example.com", "1988-10-05", "2026-05-14", "33 Dumlupinar Street", "Famagusta", "99450", 120),
    (12, "Merve", "Aksoy", "merve.aksoy@example.com", "1996-06-21", "2026-06-02", "61 Yenikent Avenue", "Nicosia", "99010", 275),
    (13, "Kaan", "Tas", "kaan.tas@example.com", "2003-03-09", "2026-07-19", "5 Bellapais Road", "Kyrenia", "99300", 20),
    (14, "Irem", "Bulut", "irem.bulut@example.com", "1993-12-12", "2026-08-30", "27 Guzelyurt Street", "Guzelyurt", "99650", 180),
    (15, "Tolga", "Eren", "tolga.eren@example.com", "1991-07-17", "2026-10-11", "40 Kyrenia Gate", "Nicosia", "99010", 0),
    (16, "Pelin", "Gunes", "pelin.gunes@example.com", "2000-09-29", "2026-11-02", "18 Boghaz Road", "Famagusta", "99450", 0),
]
couriers = [  # id, first, last, email, dob, registered, vehicle, hired, rate, active
    (17, "Hasan", "Koc", "hasan.koc@example.com", "1996-02-04", "2025-08-01", "Motorbike", "2025-08-01", 9.50, True),
    (18, "Murat", "Yildiz", "murat.yildiz@example.com", "1994-11-13", "2025-08-15", "Scooter", "2025-08-15", 8.75, True),
    (19, "Ali", "Cetin", "ali.cetin@example.com", "1999-05-30", "2025-09-20", "Bicycle", "2025-09-20", 7.50, True),
    (20, "Fatma", "Ozdemir", "fatma.ozdemir@example.com", "1997-08-08", "2026-01-10", "Car", "2026-01-10", 10.25, True),
    (21, "Sinan", "Karaca", "sinan.karaca@example.com", "2001-01-22", "2026-04-04", "Bicycle", "2026-04-04", 7.50, True),
    (22, "Berk", "Tuna", "berk.tuna@example.com", "1995-10-10", "2026-06-15", "Motorbike", "2026-06-15", 9.00, False),
]

persons = [(c[0], c[1], c[2], c[3], c[4], c[5]) for c in customers] + \
          [(c[0], c[1], c[2], c[3], c[4], c[5]) for c in couriers]
insert("person", ["person_id", "first_name", "last_name", "email", "date_of_birth", "registered_date"], persons,
       "PERSON (supertype)")

phones = []
for p in persons:
    pid = p[0]
    phones.append((pid, f"+90 533 {100 + pid:03d} {2000 + pid * 37 % 8000:04d}", "Mobile"))
    if pid % 3 == 0:
        phones.append((pid, f"+90 392 {200 + pid:03d} {1000 + pid * 53 % 9000:04d}", random.choice(["Home", "Work"])))
insert("person_phone", ["person_id", "phone_number", "phone_type"], phones, "PERSON_PHONE (multivalued attribute)")

insert("customer", ["person_id", "loyalty_points", "address_street", "address_city", "address_postal_code"],
       [(c[0], c[9], c[6], c[7], c[8]) for c in customers], "CUSTOMER (subtype)")
insert("courier", ["person_id", "vehicle_type", "hire_date", "hourly_rate", "is_active"],
       [(c[0], c[6], c[7], money(c[8]), c[9]) for c in couriers], "COURIER (subtype)")

# ------------------------------------------------------------- restaurants
restaurants = [
    (1, "Anatolian Grill", "Turkish", "+90 392 111 0001", "10 Inonu Street", "Nicosia", "2023-04-10", 15.00),
    (2, "Pizza Napoli", "Italian", "+90 392 111 0002", "22 Harbour Road", "Kyrenia", "2022-06-01", 18.00),
    (3, "Burger Barn", "American", "+90 392 111 0003", "5 Gazi Boulevard", "Nicosia", "2024-01-20", 20.00),
    (4, "Sakura Sushi", "Japanese", "+90 392 111 0004", "14 Salamis Road", "Famagusta", "2024-09-05", 17.50),
    (5, "Green Bowl", "Healthy", "+90 392 111 0005", "3 Lapta Avenue", "Kyrenia", "2025-03-15", 12.00),
    (6, "Sweet Corner", "Dessert", "+90 392 111 0006", "31 Girne Street", "Nicosia", "2021-11-30", 10.00),
]
insert("restaurant", ["restaurant_id", "name", "cuisine_type", "phone", "street", "city", "opening_date", "commission_rate"],
       [r[:7] + (money(r[7]),) for r in restaurants], "RESTAURANT")

categories = [(1, "Starter"), (2, "Main Course"), (3, "Pizza"), (4, "Dessert"), (5, "Beverage"), (6, "Side Dish")]
insert("category", ["category_id", "category_name"], categories, "CATEGORY")

STARTER, MAIN, PIZZA, DESSERT, DRINK, SIDE = 1, 2, 3, 4, 5, 6
items = [  # restaurant, category, name, description, price
    (1, STARTER, "Lentil Soup", "Red lentil soup with lemon", 3.50),
    (1, STARTER, "Hummus Plate", "Chickpea dip with olive oil", 4.00),
    (1, MAIN, "Chicken Shish", "Grilled chicken skewers with rice", 9.50),
    (1, MAIN, "Adana Kebab", "Spicy minced lamb kebab", 11.00),
    (1, SIDE, "Bulgur Pilaf", "Bulgur with tomato and pepper", 3.00),
    (1, DRINK, "Ayran", "Salted yoghurt drink", 1.50),
    (2, STARTER, "Garlic Bread", "Oven-baked with garlic butter", 3.80),
    (2, PIZZA, "Margherita", "Tomato, mozzarella, basil", 8.50),
    (2, PIZZA, "Pepperoni", "Mozzarella and pepperoni", 10.50),
    (2, MAIN, "Lasagna", "Beef lasagna with bechamel", 10.00),
    (2, DESSERT, "Tiramisu", "Classic coffee dessert", 4.80),
    (2, DRINK, "Sparkling Water", "500 ml bottle", 1.20),
    (3, MAIN, "Classic Burger", "Beef patty, cheddar, lettuce", 8.00),
    (3, MAIN, "Double Cheese Burger", "Two patties, double cheese", 10.50),
    (3, MAIN, "Chicken Wrap", "Crispy chicken in a tortilla", 7.50),
    (3, SIDE, "French Fries", "Large portion", 3.00),
    (3, SIDE, "Onion Rings", "Beer-battered", 3.50),
    (3, DRINK, "Cola", "330 ml can", 1.50),
    (4, STARTER, "Miso Soup", "Tofu and seaweed", 3.20),
    (4, STARTER, "Edamame", "Steamed, sea salt", 3.50),
    (4, MAIN, "Salmon Nigiri Set", "8 pieces", 12.50),
    (4, MAIN, "California Roll", "8 pieces with avocado", 9.00),
    (4, MAIN, "Chicken Teriyaki", "Rice bowl with teriyaki glaze", 10.00),
    (4, DRINK, "Green Tea", "Hot or iced", 2.00),
    (5, STARTER, "Greek Salad", "Feta, olives, cucumber", 5.50),
    (5, MAIN, "Quinoa Bowl", "Quinoa, avocado, chickpeas", 9.00),
    (5, MAIN, "Grilled Halloumi Wrap", "Halloumi and roasted veg", 7.50),
    (5, DRINK, "Fresh Orange Juice", "Squeezed to order", 3.20),
    (5, DESSERT, "Fruit Cup", "Seasonal fruit", 3.80),
    (5, SIDE, "Sweet Potato Fries", "Baked", 3.60),
    (6, DESSERT, "Baklava", "Pistachio, 4 pieces", 5.50),
    (6, DESSERT, "Chocolate Brownie", "Warm with ice cream", 4.50),
    (6, DESSERT, "Cheesecake Slice", "New York style", 4.90),
    (6, DESSERT, "Kunefe", "Hot cheese dessert with syrup", 6.00),
    (6, DRINK, "Turkish Coffee", "Served with lokum", 2.50),
    (6, DRINK, "Hot Chocolate", "Dark chocolate", 3.00),
]
menu_items = []
price = {}
rest_items = {}
for i, (r, c, n, d, p) in enumerate(items, start=1):
    menu_items.append((i, r, c, n, d, money(p), i not in (14, 29)))  # two items temporarily unavailable
    price[i] = money(p)
    rest_items.setdefault(r, []).append(i)
insert("menu_item", ["item_id", "restaurant_id", "category_id", "item_name", "description", "price", "is_available"],
       menu_items, "MENU_ITEM")

promos = [("WELCOME10", 10, "2027-06-30", 8), ("WINTER15", 15, "2026-12-31", 15),
          ("WEEKEND5", 5, "2027-03-31", 0), ("SUMMER20", 20, "2026-09-30", 12)]
insert("promo_code", ["promo_code", "discount_percent", "expiry_date", "min_order_amount"],
       [(a, money(b), c, money(d)) for a, b, c, d in promos], "PROMO_CODE")
promo_info = {a: (b, datetime.fromisoformat(c)) for a, b, c, d in promos}

# ------------------------------------------------------------------ orders
NOW = datetime(2026, 12, 19, 21, 0)
start = datetime(2026, 9, 1, 11, 0)
span_min = int((NOW - start).total_seconds() // 60)
order_customers = list(range(1, 15))           # customers 15 and 16 never order
order_couriers = [17, 18, 19, 20, 21]          # courier 22 (inactive) never delivers
weights = [5, 4, 4, 3, 3, 2, 3, 4, 3, 2, 2, 3, 1, 2]
rest_weights = [4, 5, 5, 3, 3, 2]

orders, lines, payments, reviews = [], [], [], []
stamps = sorted(start + timedelta(minutes=random.randrange(span_min)) for _ in range(48))
comments = ["Great food, arrived hot!", "Very tasty and generous portions.", "Delivery was a bit slow.",
            "Perfect, will order again.", "Order was missing one item.", "Good value for the price.",
            "Excellent packaging and fast courier.", "Food was cold when it arrived.", None, None, "Loved it!",
            "Average, nothing special."]
pay_id = rev_id = 0
for oid, ts in enumerate(stamps, start=1):
    # round order time to the minute, realistic hours (11:00-23:00)
    ts = ts.replace(hour=random.choice([11, 12, 12, 13, 13, 14, 18, 19, 19, 20, 20, 21, 22]),
                    minute=random.randrange(60), second=0, microsecond=0)
    if oid >= 46:  # the three most recent orders are still in progress
        ts = NOW - timedelta(minutes={46: 140, 47: 80, 48: 25}[oid])
    cust = random.choices(order_customers, weights)[0]
    rest = random.choices([r[0] for r in restaurants], rest_weights)[0]
    n_lines = random.choice([1, 2, 2, 3, 3, 4])
    chosen = random.sample(rest_items[rest], min(n_lines, len(rest_items[rest])))
    subtotal = Decimal(0)
    for ln, item in enumerate(chosen, start=1):
        qty = random.choice([1, 1, 1, 2, 2, 3])
        lines.append((oid, ln, item, qty, price[item]))
        subtotal += price[item] * qty
    fee = random.choice([Decimal("2.50"), Decimal("2.50"), Decimal("3.00"), Decimal("1.50")])
    promo = None
    if random.random() < 0.3:
        cand = random.choice(list(promo_info))
        pct, exp = promo_info[cand]
        min_amt = {p[0]: p[3] for p in promos}[cand]
        if ts <= exp + timedelta(days=1) and subtotal >= min_amt:
            promo = cand
    # status
    age_h = (NOW - ts).total_seconds() / 3600
    if oid in (7, 23, 38):
        status = "Cancelled"
    elif age_h < 1.0:
        status = "On the way"
    elif age_h < 2.0:
        status = "Preparing"
    elif age_h < 2.5:
        status = "Placed"
    else:
        status = "Delivered"
    courier = None if status in ("Placed", "Cancelled") else random.choice(order_couriers)
    if status == "Preparing" and random.random() < 0.5:
        courier = None
    delivered = None
    if status == "Delivered":
        delivered = ts + timedelta(minutes=random.randrange(22, 75))
    orders.append((oid, cust, rest, courier, promo, ts.strftime("%Y-%m-%d %H:%M:%S"),
                   delivered.strftime("%Y-%m-%d %H:%M:%S") if delivered else None, status, money(fee)))
    discount = subtotal * promo_info[promo][0] / 100 if promo else Decimal(0)
    total = money(subtotal - discount + fee)
    # payments
    if status == "Cancelled":
        if oid == 7:  # paid online, refunded
            pay_id += 1
            payments.append((pay_id, oid, total, "Online Wallet", ts.strftime("%Y-%m-%d %H:%M:%S"), "Refunded"))
        # orders 23 and 38 were cancelled before payment -> no payment row
    else:
        pay_id += 1
        method = random.choice(["Cash", "Credit Card", "Credit Card", "Online Wallet"])
        pstatus = "Paid" if status == "Delivered" else "Pending"
        if method == "Cash" and status != "Delivered":
            pstatus = "Pending"
        pts = (delivered if delivered else ts + timedelta(minutes=2))
        payments.append((pay_id, oid, total, method, pts.strftime("%Y-%m-%d %H:%M:%S"), pstatus))
    # reviews for ~65 % of delivered orders
    if status == "Delivered" and random.random() < 0.65:
        rev_id += 1
        rating = random.choices([5, 4, 3, 2, 1], [40, 30, 15, 10, 5])[0]
        comment_idx = {5: random.choice([0, 1, 3, 6, 10]), 4: 5, 3: 11, 2: 2, 1: 7}[rating]
        cm = comments[comment_idx]
        reviews.append((rev_id, oid, rating, cm, (delivered + timedelta(hours=random.randrange(1, 40))).strftime("%Y-%m-%d")))

insert("orders", ["order_id", "customer_id", "restaurant_id", "courier_id", "promo_code", "order_datetime",
                  "delivered_datetime", "status", "delivery_fee"], orders, "ORDERS")
insert("order_line", ["order_id", "line_no", "item_id", "quantity", "unit_price"], lines, "ORDER_LINE (weak entity)")
insert("payment", ["payment_id", "order_id", "amount", "payment_method", "payment_datetime", "payment_status"],
       payments, "PAYMENT")
insert("review", ["review_id", "order_id", "rating", "review_comment", "review_date"], reviews, "REVIEW")

header = """-- =====================================================================
-- CMPE343 Term Project - Online Food Delivery Platform
-- File    : 02_seed_data.sql   (DML - INSERT statements)
-- Purpose : Populates every table with sample data. Run 01_schema.sql first.
-- Notes   : * Order dates run from September to December 2026.
--           * Customers 15 and 16 and courier 22 have no orders (used by the
--             outer-join queries).
--           * Orders 7, 23 and 38 are cancelled; order 7 was refunded.
--           * Payment amounts equal: sum(quantity * unit_price)
--             - promo discount + delivery_fee.
--           * Generated with tools/generate_seed_data.py (fixed random seed).
-- =====================================================================
"""
with open("sql/02_seed_data.sql", "w") as f:
    f.write(header + "\n".join(out) + "\n")
print("orders", len(orders), "lines", len(lines), "payments", len(payments), "reviews", len(reviews))
