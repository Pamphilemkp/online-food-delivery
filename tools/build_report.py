"""Builds report/CMPE343_Project_Report.docx from the repository files.

Run from the repository root after tools/render_results.py:
    python3 tools/build_report.py
Connection for the table previews: PSQL_ARGS (same as render_results.py).
"""
import csv, io, os, re, shlex, subprocess
from docx import Document
from docx.enum.section import WD_ORIENT
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Inches, Pt, RGBColor
from PIL import Image

PSQL = ["psql"] + shlex.split(os.environ.get("PSQL_ARGS", "-h /tmp -p 5433 -U postgres -d food_delivery"))
NAVY = RGBColor(0x1A, 0x23, 0x7E)

doc = Document()
sec = doc.sections[0]
sec.page_width, sec.page_height = Cm(21.0), Cm(29.7)
for side in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
    setattr(sec, side, Cm(2.0))

st = doc.styles["Normal"]
st.font.name = "Calibri"
st.font.size = Pt(11)
for name, size in (("Heading 1", 18), ("Heading 2", 14), ("Heading 3", 12)):
    h = doc.styles[name]
    h.font.name = "Calibri"
    h.font.size = Pt(size)
    h.font.color.rgb = NAVY


def shade(cell, color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), color)
    tcPr.append(shd)


def para(text="", bold=False, italic=False, size=None, align=None, space_after=6, color=None):
    p = doc.add_paragraph()
    r = p.add_run(text)
    r.bold, r.italic = bold, italic
    if size:
        r.font.size = Pt(size)
    if color:
        r.font.color.rgb = color
    if align:
        p.alignment = align
    p.paragraph_format.space_after = Pt(space_after)
    return p


def bullet(text):
    p = doc.add_paragraph(style="List Bullet")
    p.add_run(text)
    p.paragraph_format.space_after = Pt(2)
    return p


def code(text, size=7.5):
    for chunk_line in text.rstrip("\n").split("\n"):
        p = doc.add_paragraph()
        p.paragraph_format.space_after = Pt(0)
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.line_spacing = 1.0
        r = p.add_run(chunk_line if chunk_line else " ")
        r.font.name = "Consolas"
        r._element.rPr.rFonts.set(qn("w:eastAsia"), "Consolas")
        r.font.size = Pt(size)


def table(rows, header=True, widths=None, font=9):
    t = doc.add_table(rows=len(rows), cols=len(rows[0]))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, row in enumerate(rows):
        for j, val in enumerate(row):
            c = t.cell(i, j)
            c.text = ""
            run = c.paragraphs[0].add_run(str(val))
            run.font.size = Pt(font)
            c.paragraphs[0].paragraph_format.space_after = Pt(0)
            if header and i == 0:
                run.bold = True
                run.font.color.rgb = RGBColor(255, 255, 255)
                shade(c, "1A237E")
            elif i % 2 == 0:
                shade(c, "F3F5FF")
    if widths:
        for row in t.rows:
            for j, w in enumerate(widths):
                row.cells[j].width = Cm(w)
    doc.add_paragraph().paragraph_format.space_after = Pt(4)
    return t


def new_section(landscape):
    s = doc.add_section()
    if landscape:
        s.orientation = WD_ORIENT.LANDSCAPE
        s.page_width, s.page_height = Cm(29.7), Cm(21.0)
    else:
        s.orientation = WD_ORIENT.PORTRAIT
        s.page_width, s.page_height = Cm(21.0), Cm(29.7)
    for side in ("left_margin", "right_margin"):
        setattr(s, side, Cm(1.5 if landscape else 2.0))
    s.top_margin = s.bottom_margin = Cm(1.5 if landscape else 2.0)
    return s


def psql_csv(sql):
    r = subprocess.run(PSQL + ["--csv", "-c", sql], capture_output=True, text=True, check=True)
    return list(csv.reader(io.StringIO(r.stdout)))


# ------------------------------------------------------------------ title page
para("CYPRUS INTERNATIONAL UNIVERSITY", True, size=20, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2, color=NAVY)
para("CMPE343 - Database Management Systems and Programming I", True, size=14, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
para("Fall 2026-2027", size=12, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=2)
para("Instructors: Prof Dr Melike Sah Direkoglu and Behnam Shahriari", size=11, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=60)
para("Term Project Report", True, size=26, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=6, color=NAVY)
para("Online Food Delivery Platform", True, size=22, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=6)
para("Database design, implementation and analytical queries (PostgreSQL)", italic=True, size=12,
     align=WD_ALIGN_PARAGRAPH.CENTER, space_after=60)
para("Report due date: 20 December 2026", size=11, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=4)
para("Pamphile Kasongo Musonda (22328426)  -  Hephzibah Pelumi Adedeji (22605775)", True, size=12, align=WD_ALIGN_PARAGRAPH.CENTER, space_after=6)
para("GitHub repository: https://github.com/Pamphilemkp/online-food-delivery", size=11, align=WD_ALIGN_PARAGRAPH.CENTER)
doc.add_page_break()

# ------------------------------------------------------- members & contributions
doc.add_heading("Project members and their contributions", 1)
table([["Member name", "Student no.", "Contribution"],
       ["Pamphile Kasongo Musonda", "22328426", "ER diagram and relational model"],
       ["Hephzibah Pelumi Adedeji", "22605775", "DDL and Supabase setup"],
       ["Both members", "-", "Sample data (DML), SQL queries, documentation and project report"]],
      widths=[5.5, 3, 8.5])

# ------------------------------------------------------------------ introduction
doc.add_heading("1. Introduction", 1)
para("We designed the database for an online food delivery platform, like the apps where you pick a restaurant, order a meal and a courier brings it to your door. The database keeps the people (customers and couriers), the restaurants and their menus, the orders and what is inside them, the payments, the promo codes and the customer reviews. The idea is that a manager can ask questions such as which restaurant sells the most, how fast each courier is, and which dishes nobody orders.")
para("We used the methods from our CMPE343 lectures. First we drew an ER diagram in Chen notation (with ISA, a weak entity, and multivalued, composite and derived attributes). Then we converted it into tables with primary and foreign keys, wrote the DDL with constraints and default values, and added sample data with INSERT, UPDATE and DELETE. At the end we wrote 25 queries that use joins, subqueries, grouping, set operators and different functions. We used PostgreSQL because it works on Supabase, Railway and Render.")
doc.add_heading("Assumptions", 2)
for a in [
    "A person is either a customer or a courier, never both. They share the same basic data (name, e-mail, birth date, phone numbers).",
    "A person can have several phone numbers, but only one address (street, city, postal code).",
    "An order is made by one customer at one restaurant, has at least one order line, and every line is one menu item. We assume all dishes in an order come from that restaurant.",
    "An order has at most one courier (empty until someone is assigned), one promo code, one payment and one review.",
    "The order total is not stored. We calculate it as the sum of quantity x unit price, minus the promo discount, plus the delivery fee. The payment table keeps the amount that was actually charged.",
    "The unit price is copied into the order line, so changing a menu price later does not change old orders.",
    "All data is made up and covers September to December 2026.",
]:
    bullet(a)

# ------------------------------------------------------------------ database: ERD
doc.add_heading("2. Database", 1)
doc.add_heading("2.1 Entity relationship diagram", 2)
para("The ER diagram follows the notation from our lectures (Slide 2). Rectangles are entities, the double rectangle is the weak entity, diamonds are relationships (double diamond for the identifying one), and ovals are attributes (underlined = primary key, double oval = multivalued, dashed oval = derived). A double line means total participation and the triangle is ISA. The cardinalities are written as 1 and M next to the entities. The whole diagram is on the next page, followed by two bigger halves so it is easier to read. The image is also in the repository as docs/images/erd.png.")

erd = "docs/images/erd.png"
w, h = Image.open(erd).size
new_section(True)
doc.add_picture(erd, height=Cm(16.0))
doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
para("Figure 1 - Complete ER diagram (Chen notation)", italic=True, align=WD_ALIGN_PARAGRAPH.CENTER)
tmpdir = "/tmp/erd_parts"
os.makedirs(tmpdir, exist_ok=True)
img = Image.open(erd)
parts = [("erd_top.png", (0, 0, w, 1750), "Figure 2 - ER diagram, upper half (people, promotions, reviews, orders)"),
         ("erd_bottom.png", (0, 1250, w, h), "Figure 3 - ER diagram, lower half (orders, payments, order lines, menu, legend)")]
for fn, box, cap in parts:
    path = os.path.join(tmpdir, fn)
    img.crop(box).save(path)
    doc.add_page_break()
    doc.add_picture(path, width=Cm(26.5))
    doc.paragraphs[-1].alignment = WD_ALIGN_PARAGRAPH.CENTER
    para(cap, italic=True, align=WD_ALIGN_PARAGRAPH.CENTER)

new_section(False)
doc.add_heading("Entities and relationships", 3)
table([["Relationship", "Entities", "Cardinality", "Participation"],
       ["ISA", "person -> customer, courier", "generalization", "total, disjoint"],
       ["places", "customer 1 - M orders", "one to many", "orders: total"],
       ["delivers", "courier 1 - M orders", "one to many", "both partial (courier empty until dispatch)"],
       ["receives", "restaurant 1 - M orders", "one to many", "orders: total"],
       ["applied_to", "promo_code 1 - M orders", "one to many", "both partial"],
       ["has (identifying)", "orders 1 - M order_line", "one to many", "order_line: total (weak entity)"],
       ["refers_to", "menu_item 1 - M order_line", "one to many", "order_line: total"],
       ["offers", "restaurant 1 - M menu_item", "one to many", "menu_item: total"],
       ["classifies", "category 1 - M menu_item", "one to many", "menu_item: total"],
       ["paid_by", "orders 1 - 1 payment", "one to one", "payment: total"],
       ["reviewed_in", "orders 1 - 1 review", "one to one", "review: total"]],
      widths=[3.2, 5.6, 3.2, 5.0], font=8.5)
para("Some special attributes: phone_number is multivalued, so it has its own table (person_phone). The address is composite, so we split it into columns. The age, total_amount and line_total are derived, so we do not store them. line_no is the discriminator of the weak entity order_line.")

# ------------------------------------------------------------- relational model
doc.add_heading("2.2 Relational model", 2)
para("We converted the ER diagram with the reduction rules from the course. Underlined attributes are primary keys and f.k. means foreign key. The constraints and default values for every table are in docs/relational_model.md and in the DDL below.")
schemas = [
    ("person", "person_id, first_name, last_name, email, date_of_birth, registered_date", ""),
    ("person_phone", "person_id, phone_number, phone_type", "f.k. person_id -> person"),
    ("customer", "person_id, loyalty_points, address_street, address_city, address_postal_code", "f.k. person_id -> person"),
    ("courier", "person_id, vehicle_type, hire_date, hourly_rate, is_active", "f.k. person_id -> person"),
    ("restaurant", "restaurant_id, name, cuisine_type, phone, street, city, opening_date, commission_rate", ""),
    ("category", "category_id, category_name", ""),
    ("menu_item", "item_id, restaurant_id, category_id, item_name, description, price, is_available",
     "f.k. restaurant_id -> restaurant; category_id -> category"),
    ("promo_code", "promo_code, discount_percent, expiry_date, min_order_amount", ""),
    ("orders", "order_id, customer_id, restaurant_id, courier_id, promo_code, order_datetime, delivered_datetime, status, delivery_fee",
     "f.k. customer_id -> customer; restaurant_id -> restaurant; courier_id -> courier; promo_code -> promo_code"),
    ("order_line", "order_id, line_no, item_id, quantity, unit_price", "f.k. order_id -> orders; item_id -> menu_item"),
    ("payment", "payment_id, order_id, amount, payment_method, payment_datetime, payment_status", "f.k. order_id -> orders"),
    ("review", "review_id, order_id, rating, review_comment, review_date", "f.k. order_id -> orders"),
]
pk_of = {"person": ["person_id"], "person_phone": ["person_id", "phone_number"], "customer": ["person_id"],
         "courier": ["person_id"], "restaurant": ["restaurant_id"], "category": ["category_id"], "menu_item": ["item_id"],
         "promo_code": ["promo_code"], "orders": ["order_id"], "order_line": ["order_id", "line_no"],
         "payment": ["payment_id"], "review": ["review_id"]}
for name, cols, fk in schemas:
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(1)
    r = p.add_run(name + " ( ")
    r.bold = True
    for i, c in enumerate(cols.split(", ")):
        rr = p.add_run(c)
        rr.underline = c in pk_of[name]
        if i < len(cols.split(", ")) - 1:
            p.add_run(", ")
    p.add_run(" )")
    if fk:
        q = doc.add_paragraph()
        q.paragraph_format.left_indent = Cm(1)
        q.paragraph_format.space_after = Pt(5)
        rr = q.add_run(fk)
        rr.italic = True
        rr.font.size = Pt(9.5)

doc.add_heading("Normalization", 3)
para("All tables are in third normal form. Every column holds one value (we moved the phone numbers to their own table and split the address), every non-key column depends on the whole key (for example quantity and unit_price describe one line of one order), and nothing depends on another non-key column (category and restaurant details are reached through foreign keys). We kept two copies on purpose: unit_price in order_line (the price when the customer ordered) and amount in payment (what was really charged). Query Q17 checks that every payment is equal to the calculated order total.")

# ---------------------------------------------------------------- DDL
doc.add_heading("2.3 Data Definition Language (DDL)", 2)
para("The script is sql/01_schema.sql. It creates the 12 tables with primary keys, foreign keys (with ON DELETE rules), unique constraints, NOT NULL, CHECK constraints and default values. The full script is below.")
code(open("sql/01_schema.sql").read(), 7)

# ---------------------------------------------------------------- DML
doc.add_heading("2.4 Data Manipulation Language (DML)", 2)
para("sql/02_seed_data.sql fills the tables with sample data using INSERT statements. Here are the first statements, the full script is in the repository.")
seed = open("sql/02_seed_data.sql").read()
sample = re.search(r"-- PERSON \(supertype\).*?;\n", seed, re.S).group(0).split("\n")
code("\n".join(sample[:5]) + "\n    ...", 7.5)
sample2 = re.search(r"-- ORDER_LINE.*?;\n", seed, re.S).group(0).split("\n")
code("\n".join(sample2[:5]) + "\n    ...", 7.5)

doc.add_heading("Inserted records", 3)
para("Row counts after loading the sample data, followed by the first rows of every table.")
counts = [["Table", "Rows"]]
tables = ["person", "person_phone", "customer", "courier", "restaurant", "category", "menu_item", "promo_code", "orders",
          "order_line", "payment", "review"]
for t in tables:
    counts.append([t, psql_csv(f"SELECT COUNT(*) FROM {t}")[1][0]])
table(counts, widths=[5, 3])
order_by = {"person_phone": "person_id, phone_number", "order_line": "order_id, line_no"}
for t in tables:
    rows = psql_csv(f"SELECT * FROM {t} ORDER BY {order_by.get(t, '1')} LIMIT 5")
    doc.add_heading(f"{t} (first 5 rows)", 3)
    table([[("NULL" if v == "" else v[:38]) for v in r] for r in rows], font=7 if len(rows[0]) > 7 else 8)

doc.add_heading("Update, delete and alter statements", 3)
para("sql/03_dml_operations.sql shows INSERT (also INSERT ... SELECT), UPDATE, DELETE (with ON DELETE CASCADE and SET NULL), two statements that the database rejects (foreign key and CHECK) and ALTER TABLE. It runs inside one transaction that ends with ROLLBACK, so the sample data is the same afterwards and the queries still work. The script and its output are below.")
code(open("sql/03_dml_operations.sql").read(), 7)
out = subprocess.run(PSQL + ["-f", "sql/03_dml_operations.sql"], capture_output=True, text=True).stdout
para("Output of the script", bold=True)
code(out, 7)

# ---------------------------------------------------------------- queries
doc.add_heading("3. Queries", 1)
para("The 25 queries are in sql/04_queries.sql. For each query we show the question, the techniques it uses, the SQL and a screenshot of the result. Some functions from the slides have a different name in PostgreSQL: INSTR is POSITION, NVL is COALESCE, DECODE is CASE and MINUS is EXCEPT.")
blocks = re.split(r"\n-- -{60,}\n-- (Q\d+) ", open("sql/04_queries.sql").read())
for i in range(1, len(blocks), 2):
    code_id, body = blocks[i], blocks[i + 1]
    title = body.split("\n", 1)[0].strip()
    qtext = re.search(r"Business question: (.*?)\n-- Techniques", body, re.S).group(1)
    qtext = " ".join(l.strip("- ").strip() for l in qtext.splitlines())
    tech = re.search(r"Techniques: (.*?)\n-- -{60,}", body, re.S).group(1)
    tech = " ".join(l.strip("- ").strip() for l in tech.splitlines())
    stmt = re.search(r"\n-- -{60,}\n(.*)", body, re.S).group(1).strip()
    doc.add_heading(f"{code_id} - {title}", 2)
    p = para("", space_after=2)
    p.add_run("Question: ").bold = True
    p.add_run(qtext)
    p = para("", space_after=4)
    p.add_run("Techniques: ").bold = True
    p.add_run(tech)
    code(stmt, 7.5)
    para("Result:", bold=True, space_after=2)
    png = f"results/q{int(code_id[1:]):02d}.png"
    pw, ph = Image.open(png).size
    doc.add_picture(png, width=Cm(min(17.0, pw / 2 / 96 * 2.54)))
    doc.add_paragraph().paragraph_format.space_after = Pt(6)

# ---------------------------------------------------------------- conclusion
doc.add_heading("4. Conclusion", 1)
para("The database has 12 related tables (the project asked for at least 6) with primary keys, foreign keys, constraints and default values. The ER diagram uses the notation from the lectures, including ISA, a weak entity, and multivalued, composite and derived attributes. We wrote the DDL, the DML and 25 queries that use joins, subqueries, grouping, set operators and character, numeric, date and general functions. The four scripts (01 schema, 02 data, 03 DML, 04 queries) run in this order on PostgreSQL without errors.")
doc.add_heading("Repository structure", 3)
code("""sql/01_schema.sql           DDL: 12 tables and constraints
sql/02_seed_data.sql        DML: sample data (INSERT)
sql/03_dml_operations.sql   DML: INSERT ... SELECT, UPDATE, DELETE, ALTER (rolled back)
sql/04_queries.sql          25 SQL queries
docs/images/erd.png|svg     ER diagram
docs/relational_model.md    relational model, constraints, normalization
results/                    screenshots of every query result
tools/                      scripts that generate the data, diagram, screenshots and this report""", 8.5)

doc.add_heading("Declaration of tools used", 3)
para("We used an AI assistant (Claude, by Anthropic) to help us understand the course material and to generate parts of the SQL scripts, the diagram and the first draft of this report. The scripts were tested on a PostgreSQL 16 database.", italic=True)

os.makedirs("report", exist_ok=True)
doc.save("report/CMPE343_Project_Report.docx")
print("saved report/CMPE343_Project_Report.docx")
