"""Runs every query in sql/04_queries.sql and renders its result as a PNG
(results/qNN.png) plus a plain-text dump (results/all_results.txt).

Connection: set PSQL_ARGS, e.g.  PSQL_ARGS="-h localhost -p 5432 -U postgres -d food_delivery"
Requires: psql, node + playwright (for the PNG screenshots).
Run from the repository root:  python3 tools/render_results.py
"""
import csv, html, io, os, re, shlex, subprocess, sys, tempfile

PSQL = ["psql"] + shlex.split(os.environ.get("PSQL_ARGS", "-h /tmp -p 5433 -U postgres -d food_delivery"))
sql = open("sql/04_queries.sql").read()
blocks = re.split(r"\n-- -{60,}\n-- (Q\d+) ", sql)
queries = []
for i in range(1, len(blocks), 2):
    body = blocks[i + 1]
    title = body.split("\n", 1)[0].strip()
    question = re.search(r"Business question: (.*?)\n-- Techniques", body, re.S).group(1)
    question = " ".join(l.strip("- ").strip() for l in question.splitlines())
    techniques = re.search(r"Techniques: (.*?)\n-- -{60,}", body, re.S).group(1)
    techniques = " ".join(l.strip("- ").strip() for l in techniques.splitlines())
    stmt = re.search(r"\n-- -{60,}\n(.*)", body, re.S).group(1).strip()
    queries.append((blocks[i], title, question, techniques, stmt))

os.makedirs("results", exist_ok=True)
tmp = tempfile.mkdtemp()
dump = []
CSS = """body{font-family:Segoe UI,Helvetica,Arial,sans-serif;margin:0;background:#fff;display:inline-block}
.wrap{padding:16px 18px;min-width:720px}h1{font-size:19px;margin:0 0 4px;color:#1a237e}
p{margin:0 0 3px;font-size:13px;color:#333}.t{color:#666;font-style:italic}
table{border-collapse:collapse;margin-top:10px;font-size:13px}th{background:#1a237e;color:#fff;text-align:left;padding:6px 10px;
border:1px solid #1a237e}td{padding:5px 10px;border:1px solid #c5cae9}tr:nth-child(even) td{background:#f3f5ff}
td.n{text-align:right;font-variant-numeric:tabular-nums}td.z{color:#999;font-style:italic}.f{margin-top:6px;font-size:12px;color:#555}"""
jobs = []
for code, title, question, techniques, stmt in queries:
    r = subprocess.run(PSQL + ["--csv", "-c", stmt], capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"{code} failed: {r.stderr}")
    rows = list(csv.reader(io.StringIO(r.stdout)))
    head, data = rows[0], rows[1:]
    num = re.compile(r"^-?\d+(\.\d+)?$")
    th = "".join(f"<th>{html.escape(h)}</th>" for h in head)
    trs = ""
    for row in data:
        tds = ""
        for v in row:
            if v == "":
                tds += "<td class='z'>NULL</td>"
            else:
                tds += f"<td class='{'n' if num.match(v) else ''}'>{html.escape(v)}</td>"
        trs += f"<tr>{tds}</tr>"
    page = (f"<html><head><meta charset='utf-8'><style>{CSS}</style></head><body><div class='wrap' id='c'>"
            f"<h1>{code} - {html.escape(title)}</h1><p>{html.escape(question)}</p><p class='t'>{html.escape(techniques)}</p>"
            f"<table><tr>{th}</tr>{trs}</table><div class='f'>{len(data)} row(s)</div></div></body></html>")
    path = os.path.join(tmp, f"{code.lower()}.html")
    open(path, "w").write(page)
    out = f"results/q{int(code[1:]):02d}.png"
    jobs.append((path, out))
    dump.append(f"==== {code} - {title}\n{question}\n\n" + subprocess.run(PSQL + ["-c", stmt], capture_output=True, text=True).stdout)

js = os.path.join(tmp, "shot.js")
open(js, "w").write("""const { chromium } = require('playwright');
(async () => { const jobs = JSON.parse(process.argv[2]); const b = await chromium.launch();
const p = await b.newPage({ deviceScaleFactor: 2 });
for (const [src, out] of jobs) { await p.goto('file://' + src); const el = await p.$('#c'); await el.screenshot({ path: out }); }
await b.close(); })();""")
subprocess.run(["node", js, __import__("json").dumps(jobs)], check=True)
open("results/all_results.txt", "w").write("\n\n".join(dump))
print(f"rendered {len(jobs)} result images")
