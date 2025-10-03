import sqlite3, csv, os
from datetime import datetime

db_path = "History"
db_path_copy = "History_copy"
out_csv = "History.csv"

if not os.path.exists(db_path) and not os.path.exists(db_path_copy):
    print("History file not found!")
    exit()

q = """
SELECT url, title, visit_count, last_visit_time
FROM urls
ORDER BY last_visit_time DESC;
"""

def chrome_time_to_iso(microsecs):
    try:
        ts = int(microsecs) / 1_000_000.0 - 11644473600
        if ts <= 0:
            return ""
        return datetime.utcfromtimestamp(ts).strftime("%Y-%m-%d %H:%M:%S")
    except:
        return ""

if os.path.exists(db_path):
    conn = sqlite3.connect(db_path)
else:
    conn = sqlite3.connect(db_path_copy)
cur = conn.cursor()
rows = cur.execute(q).fetchall()

with open(out_csv, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["url", "title", "visit_count", "last_visit"])
    for url, title, visit_count, last_visit_time in rows:
        w.writerow([url, title, visit_count, chrome_time_to_iso(last_visit_time)])

conn.close()
print("Export complete →", out_csv)
