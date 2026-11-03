#!/usr/bin/env python3
"""Export data/seek_jobs.db to data/seek_db_export.json for the dataset builder.

Run:  python3 scripts/export_db.py && python3 scripts/build_seek_collection.py

One file, rewritten every time (never a new file per run). Jobs with a valid
count go in `items`; jobs SEEK shows no count for go in `failures` with the
reason (external apply, or none shown yet).
"""
import datetime
import json
import os

import seek_db

OUT = os.path.join(seek_db.ROOT, "data", "seek_db_export.json")


def main():
    con = seek_db.connect()
    items, failures = [], []
    for valid, apply_type, record in con.execute("SELECT valid, apply_type, record FROM jobs ORDER BY id"):
        rec = json.loads(record)
        rec["applyType"] = apply_type
        if valid:
            items.append(rec)
        else:
            reason = ("Apply on the employer's site: SEEK shows no applicant count"
                      if apply_type == "external" else rec.get("error") or "SEEK showed no applicant count")
            failures.append({"id": rec.get("id"), "error": reason, "title": rec.get("title"), "applyType": apply_type})
    doc = {
        "schemaVersion": 1,
        "searchUrl": "https://au.seek.com/api/jobsearch/v5/search (All Australia)",
        "location": "All Australia",
        "capturedAt": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "method": "scripts/seek_api_collector.js in the signed-in SEEK tab, at most 2400 requests an hour, stored in data/seek_jobs.db",
        "items": items,
        "failures": failures,
    }
    with open(OUT, "w") as f:
        json.dump(doc, f, ensure_ascii=False, indent=1)
    snaps = con.execute("SELECT COUNT(*) FROM snapshots").fetchone()[0]
    print(f"exported {len(items)} jobs with counts, {len(failures)} without, {snaps} count snapshots -> data/seek_db_export.json")


if __name__ == "__main__":
    main()
