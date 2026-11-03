#!/usr/bin/env python3
"""One-off: load older captures into data/seek_jobs.db.

Reads data/inbox/**/*.json (receiver files from before the database) and the
records in data/seek_collection.json, then removes data/inbox.
"""
import glob
import json
import os
import shutil

import seek_db

con = seek_db.connect()
n = 0
for p in sorted(glob.glob(os.path.join(seek_db.ROOT, "data", "inbox", "**", "*.json"), recursive=True)):
    seek_db.save(con, json.load(open(p))); n += 1
coll = json.load(open(os.path.join(seek_db.ROOT, "data", "seek_collection.json")))
for rec in coll["items"]:
    if rec.get("checkedAt"):
        seek_db.save(con, rec); n += 1
con.commit()
shutil.rmtree(os.path.join(seek_db.ROOT, "data", "inbox"), ignore_errors=True)
print("imported", n, "records; jobs in db:", con.execute("SELECT COUNT(*), SUM(valid) FROM jobs").fetchone())
