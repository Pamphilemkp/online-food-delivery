"""Draws the Chen-notation ER diagram (docs/images/erd.svg).

Notation follows CMPE343 Slide 2: rectangles = entities, double rectangle =
weak entity, diamonds = relationships, double diamond = identifying
relationship, ovals = attributes (underlined = primary key, dashed underline
= discriminator, double oval = multivalued, dashed oval = derived), double
line = total participation, triangle = ISA, 1 / M = cardinality.
Run from the repository root:  python3 tools/draw_erd.py
"""
import math

W, H = 3300, 2800
TX, TY = 220, 110          # global translation
els_lines, els_shapes, els_text = [], [], []
pos = {}                    # name -> (x, y, kind, w, h)
FONT = "font-family='Helvetica, Arial, sans-serif'"


def esc(s):
    return s.replace("&", "&amp;")


def text(x, y, s, size=15, weight="normal", underline=None, anchor="middle", fill="#111", halo=False):
    els_shapes.append(f"<text x='{x:.0f}' y='{y + size * 0.35:.0f}' {FONT} font-size='{size}' "
                      f"font-weight='{weight}' text-anchor='{anchor}' fill='{fill}'"
                      f"{' stroke=\"white\" stroke-width=\"7\" paint-order=\"stroke\"' if halo else ''}"
                      f"{' text-decoration=\"underline\"' if underline == 'solid' else ''}>{esc(s)}</text>")
    if underline == "dashed":
        w = len(s) * size * 0.52
        els_shapes.append(f"<line x1='{x - w / 2:.0f}' y1='{y + size * 0.35 + 4:.0f}' x2='{x + w / 2:.0f}' "
                          f"y2='{y + size * 0.35 + 4:.0f}' stroke='#111' stroke-width='1.4' stroke-dasharray='4 3'/>")


def entity(name, x, y, weak=False, w=160, h=60):
    pos[name] = (x, y, "entity", w, h)
    fill = "#e8f0fe"
    if weak:
        els_shapes.append(f"<rect x='{x - w / 2 - 6:.0f}' y='{y - h / 2 - 6:.0f}' width='{w + 12}' height='{h + 12}' "
                          f"fill='{fill}' stroke='#111' stroke-width='2'/>")
    els_shapes.append(f"<rect x='{x - w / 2:.0f}' y='{y - h / 2:.0f}' width='{w}' height='{h}' fill='{fill}' "
                      f"stroke='#111' stroke-width='2'/>")
    text(x, y, name.upper(), 17, "bold")


def rel(name, x, y, identifying=False, w=176, h=100):
    pos[name] = (x, y, "rel", w, h)
    pts = lambda dw, dh: f"{x},{y - dh / 2} {x + dw / 2},{y} {x},{y + dh / 2} {x - dw / 2},{y}"
    els_shapes.append(f"<polygon points='{pts(w, h)}' fill='#fff4d6' stroke='#111' stroke-width='2'/>")
    if identifying:
        els_shapes.append(f"<polygon points='{pts(w - 22, h - 16)}' fill='none' stroke='#111' stroke-width='2'/>")
    text(x, y, name, 14, "bold")


def attr(owner, label, ang, r=235, kind="simple", dx=0, dy=0, name=None):
    ox, oy = pos[owner][0], pos[owner][1]
    x = ox + r * math.cos(math.radians(ang)) + dx
    y = oy + r * math.sin(math.radians(ang)) + dy
    return attr_at(owner, label, x, y, kind, name)


def attr_at(owner, label, x, y, kind="simple", name=None, parent=None):
    rx = max(58, len(label) * 7.0 / 2 + 22)
    ry = 27
    nm = name or f"{owner}.{label}"
    pos[nm] = (x, y, "attr", rx * 2, ry * 2)
    src = parent or owner
    els_lines.append(line(pos[src][0], pos[src][1], x, y))
    fill = "#eaf7ea"
    dash = " stroke-dasharray='7 4'" if kind == "derived" else ""
    els_shapes.append(f"<ellipse cx='{x:.0f}' cy='{y:.0f}' rx='{rx:.0f}' ry='{ry}' fill='{fill}' stroke='#111' "
                      f"stroke-width='1.8'{dash}/>")
    if kind == "multi":
        els_shapes.append(f"<ellipse cx='{x:.0f}' cy='{y:.0f}' rx='{rx - 7:.0f}' ry='{ry - 7}' fill='none' stroke='#111' "
                          f"stroke-width='1.8'/>")
    ul = "solid" if kind == "pk" else ("dashed" if kind == "disc" else None)
    text(x, y, label, 14, underline=ul)
    return nm


def line(x1, y1, x2, y2, double=False):
    if not double:
        return f"<line x1='{x1:.0f}' y1='{y1:.0f}' x2='{x2:.0f}' y2='{y2:.0f}' stroke='#111' stroke-width='1.8'/>"
    dx, dy = x2 - x1, y2 - y1
    d = math.hypot(dx, dy) or 1
    nx, ny = -dy / d * 3.2, dx / d * 3.2
    return (f"<line x1='{x1 + nx:.0f}' y1='{y1 + ny:.0f}' x2='{x2 + nx:.0f}' y2='{y2 + ny:.0f}' stroke='#111' stroke-width='1.8'/>"
            f"<line x1='{x1 - nx:.0f}' y1='{y1 - ny:.0f}' x2='{x2 - nx:.0f}' y2='{y2 - ny:.0f}' stroke='#111' stroke-width='1.8'/>")


def boundary_dist(name, ux, uy):
    _, _, kind, w, h = pos[name]
    hw, hh = w / 2 + (6 if kind == "entity" else 0), h / 2 + (6 if kind == "entity" else 0)
    if kind == "rel":
        return 1 / (abs(ux) / hw + abs(uy) / hh + 1e-9)
    tx = hw / abs(ux) if abs(ux) > 1e-9 else 1e9
    ty = hh / abs(uy) if abs(uy) > 1e-9 else 1e9
    return min(tx, ty)


def connect(ent, relname, card, total=False):
    ex, ey = pos[ent][0], pos[ent][1]
    rx, ry = pos[relname][0], pos[relname][1]
    els_lines.append(line(ex, ey, rx, ry, double=total))
    d = math.hypot(rx - ex, ry - ey)
    ux, uy = (rx - ex) / d, (ry - ey) / d
    dist = boundary_dist(ent, ux, uy) + 26
    px, py = ex + ux * dist, ey + uy * dist
    text(px, py, card, 22, "bold", fill="#b00020", halo=True)


# ----------------------------------------------------------------- layout
entity("person", 690, 300)
entity("customer", 430, 880)
entity("courier", 1010, 880)
entity("orders", 1500, 1420, w=190)
entity("promo_code", 1680, 640, w=170)
entity("restaurant", 2450, 1420, w=170)
entity("review", 2720, 800)
entity("payment", 720, 2000)
entity("order_line", 1500, 2060, weak=True, w=170)
entity("menu_item", 2450, 2000, w=170)
entity("category", 2450, 2500, w=170)

isa = (690, 590)
pos["ISA"] = (isa[0], isa[1], "isa", 90, 70)
rel("places", 620, 1260)
rel("delivers", 1230, 1130)
rel("applied_to", 1680, 1030)
rel("receives", 1980, 1420)
rel("reviewed_in", 2120, 1090)
rel("paid_by", 1080, 1730)
rel("has", 1500, 1760, identifying=True)
rel("refers_to", 1990, 2000)
rel("offers", 2450, 1710)
rel("classifies", 2450, 2260)

els_lines.append(line(690, 300, isa[0], isa[1] - 35))
els_lines.append(line(isa[0] - 45, isa[1] + 35, 430, 880))
els_lines.append(line(isa[0] + 45, isa[1] + 35, 1010, 880))

connect("customer", "places", "1")
connect("orders", "places", "M", total=True)
connect("courier", "delivers", "1")
connect("orders", "delivers", "M")
connect("promo_code", "applied_to", "1")
connect("orders", "applied_to", "M")
connect("restaurant", "receives", "1")
connect("orders", "receives", "M", total=True)
connect("orders", "reviewed_in", "1")
connect("review", "reviewed_in", "1", total=True)
connect("orders", "paid_by", "1")
connect("payment", "paid_by", "1", total=True)
connect("orders", "has", "1")
connect("order_line", "has", "M", total=True)
connect("order_line", "refers_to", "M", total=True)
connect("menu_item", "refers_to", "1")
connect("restaurant", "offers", "1")
connect("menu_item", "offers", "M", total=True)
connect("category", "classifies", "1")
connect("menu_item", "classifies", "M", total=True)

# attributes -----------------------------------------------------------
attr("person", "person_id", 140, 270, "pk")
attr("person", "first_name", 185, 280)
attr("person", "last_name", 225, 270)
attr("person", "email", 262, 255)
attr("person", "date_of_birth", 300, 280)
attr("person", "registered_date", 338, 290)
attr("person", "age", 18, 270, "derived")
attr("person", "phone_number", 55, 270, "multi")

attr("customer", "loyalty_points", 150, 250)
addr = attr("customer", "address", 238, 240)
for lbl, a in [("street", 185), ("city", 235), ("postal_code", 290)]:
    ax, ay = pos[addr][0], pos[addr][1]
    attr_at("customer", lbl, ax + 175 * math.cos(math.radians(a)), ay + 175 * math.sin(math.radians(a)),
            name=f"addr.{lbl}", parent=addr)

attr("courier", "vehicle_type", 335, 235)
attr("courier", "hire_date", 20, 250)
attr("courier", "hourly_rate", 105, 235)
attr("courier", "is_active", 150, 235)

attr("promo_code", "promo_code", 185, 250, "pk")
attr("promo_code", "discount_percent", 230, 255)
attr("promo_code", "expiry_date", 275, 235)
attr("promo_code", "min_order_amount", 320, 255)

attr("orders", "order_id", 247, 270, "pk")
attr("orders", "order_datetime", 277, 275)
attr("orders", "delivered_datetime", 22, 340)
attr("orders", "status", 45, 255)
attr("orders", "delivery_fee", 68, 250)
attr("orders", "total_amount", 122, 310, "derived")

attr("restaurant", "restaurant_id", 205, 270, "pk")
attr("restaurant", "name", 240, 250)
attr("restaurant", "cuisine_type", 272, 255)
attr("restaurant", "phone", 305, 245)
attr("restaurant", "opening_date", 338, 270)
attr("restaurant", "commission_rate", 5, 300)
raddr = attr("restaurant", "address", 45, 270)
for lbl, a in [("street", 15), ("city", 80)]:
    ax, ay = pos[raddr][0], pos[raddr][1]
    attr_at("restaurant", lbl, ax + 150 * math.cos(math.radians(a)), ay + 150 * math.sin(math.radians(a)),
            name=f"raddr.{lbl}", parent=raddr)

attr("review", "review_id", 235, 215, "pk")
attr("review", "rating", 275, 205)
attr("review", "review_comment", 315, 240)
attr("review", "review_date", 355, 230)

attr("payment", "payment_id", 150, 235, "pk")
attr("payment", "amount", 195, 220)
attr("payment", "payment_method", 235, 255)
attr("payment", "payment_datetime", 20, 280)
attr("payment", "payment_status", 70, 250)

attr("order_line", "line_no", 190, 220, "disc")
attr("order_line", "quantity", 235, 235)
attr("order_line", "unit_price", 100, 240)
attr("order_line", "line_total", 145, 245, "derived")

attr("menu_item", "item_id", 215, 255, "pk")
attr("menu_item", "item_name", 322, 270)
attr("menu_item", "description", 352, 285)
attr("menu_item", "price", 22, 270)
attr("menu_item", "is_available", 52, 265)

attr("category", "category_id", 205, 235, "pk")
attr("category", "category_name", 330, 245)

# ISA label
els_shapes.append(f"<polygon points='{isa[0]},{isa[1] - 35} {isa[0] + 45},{isa[1] + 35} {isa[0] - 45},{isa[1] + 35}' "
                  f"fill='#fff4d6' stroke='#111' stroke-width='2'/>")
text(isa[0], isa[1] + 14, "ISA", 15, "bold")
text(isa[0] + 62, isa[1] + 10, "total, disjoint", 14, "normal", anchor="start", fill="#444")

# title + legend --------------------------------------------------------
title = [
    f"<text x='{W / 2 - TX:.0f}' y='{-40}' {FONT} font-size='34' font-weight='bold' text-anchor='middle'>Online Food Delivery Platform - Entity Relationship Diagram (Chen notation)</text>",
    f"<text x='{W / 2 - TX:.0f}' y='{-6}' {FONT} font-size='18' text-anchor='middle' fill='#444'>CMPE343 Term Project - cardinalities are written next to each entity (1 / M); a double line means total participation</text>",
]
lx, ly = -130, 2300
legend = [f"<rect x='{lx - 40}' y='{ly - 60}' width='520' height='400' fill='#fafafa' stroke='#888' rx='8'/>",
          f"<text x='{lx}' y='{ly - 25}' {FONT} font-size='20' font-weight='bold'>Legend</text>"]
rows = [
    ("<rect x='{x}' y='{y}' width='54' height='24' fill='#e8f0fe' stroke='#111' stroke-width='2'/>", "Entity (strong)"),
    ("<rect x='{x}' y='{y}' width='54' height='24' fill='#e8f0fe' stroke='#111' stroke-width='2'/><rect x='{x1}' y='{y1}' width='46' height='16' fill='none' stroke='#111' stroke-width='1.5'/>", "Weak entity (double rectangle)"),
    ("<polygon points='{cx},{y} {x2},{cy} {cx},{y3} {x},{cy}' fill='#fff4d6' stroke='#111' stroke-width='2'/>", "Relationship (double diamond = identifying)"),
    ("<ellipse cx='{cx}' cy='{cy}' rx='27' ry='12' fill='#eaf7ea' stroke='#111' stroke-width='1.8'/>", "Attribute (underline = primary key)"),
    ("<ellipse cx='{cx}' cy='{cy}' rx='27' ry='12' fill='#eaf7ea' stroke='#111' stroke-width='1.8'/><ellipse cx='{cx}' cy='{cy}' rx='21' ry='7' fill='none' stroke='#111' stroke-width='1.5'/>", "Multivalued attribute (double oval)"),
    ("<ellipse cx='{cx}' cy='{cy}' rx='27' ry='12' fill='#eaf7ea' stroke='#111' stroke-width='1.8' stroke-dasharray='6 3'/>", "Derived attribute (dashed oval) - not stored"),
    ("<line x1='{x}' y1='{cy1}' x2='{x2}' y2='{cy1}' stroke='#111' stroke-width='1.8'/><line x1='{x}' y1='{cy2}' x2='{x2}' y2='{cy2}' stroke='#111' stroke-width='1.8'/>", "Total participation (double line)"),
]
y0 = ly
for i, (shape, label) in enumerate(rows):
    y = y0 + i * 44
    x = lx
    cx, cy = x + 27, y + 12
    legend.append(shape.format(x=x, y=y, x1=x + 4, y1=y + 4, x2=x + 54, cx=cx, cy=cy, y3=y + 24, cy1=cy - 3, cy2=cy + 3))
    legend.append(f"<text x='{lx + 80}' y='{y + 17}' {FONT} font-size='16'>{esc(label)}</text>")
legend.append(f"<text x='{lx}' y='{y0 + 7 * 44 + 18}' {FONT} font-size='16'><tspan font-weight='bold' fill='#b00020'>1 / M</tspan>  cardinality (one / many)   |   triangle = ISA (generalization)</text>")

svg = (f"<svg xmlns='http://www.w3.org/2000/svg' width='{W}' height='{H}' viewBox='0 0 {W} {H}'>"
       f"<rect width='100%' height='100%' fill='white'/>"
       f"<g transform='translate({TX},{TY})'>" + "".join(title) + "".join(els_lines) + "".join(els_shapes) +
       "".join(legend) + "</g></svg>")
open("docs/images/erd.svg", "w").write(svg)
print("wrote docs/images/erd.svg")
