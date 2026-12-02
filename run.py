"""Cross-platform runner (no sqlite3 CLI needed): python run.py"""
import re
import sqlite3

db = sqlite3.connect(":memory:")
db.executescript(open("schema.sql").read())
db.executescript(open("seed.sql").read())

parts = re.split(r"^\.print '(.*)'\n", open("queries.sql").read(), flags=re.M)
for i in range(1, len(parts), 2):
    print("\n" + parts[i])
    body = re.sub(r"^\.(headers|mode).*$", "", parts[i + 1], flags=re.M)
    for stmt in (s.strip() for s in body.split(";") if s.strip()):
        try:
            cur = db.execute(stmt)
            if stmt.upper().startswith(("SELECT", "WITH")):
                print(" | ".join(d[0] for d in cur.description))
                for row in cur:
                    print(" | ".join(str(c) for c in row))
        except sqlite3.Error as e:
            print("Error:", e)
