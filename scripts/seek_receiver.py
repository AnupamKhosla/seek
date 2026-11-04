#!/usr/bin/env python3
"""Local receiver for SEEK job captures.

The extractor runs inside the SEEK tab and POSTs each job here, so the full
job text goes straight to disk and never has to pass through an AI's context.

Run:  python3 scripts/seek_receiver.py        (listens on 127.0.0.1:8977 only)
Each POST /capture is stored in the SQLite database data/seek_jobs.db
(scripts/seek_db.py). GET /due?hours=6&limit=2000 lists saved jobs due for a count
re-check (collector refresh mode). GET /known returns every job ID already in the database
or in the older data/seek_*.json batch files, so the collector skips them.
"""
import glob
import json
import os
import threading
from datetime import datetime, timedelta, timezone
from urllib.parse import parse_qs, urlparse

import seek_db
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "data")
ALLOWED_ORIGIN = "https://au.seek.com"


LOCK = threading.Lock()
CON = None


def known_ids():
    with LOCK:
        ids = {r[0] for r in CON.execute("SELECT id FROM jobs")}
    for p in glob.glob(os.path.join(DATA, "seek_*.json")):
        try:
            d = json.load(open(p))
        except Exception:
            continue
        items = d.get("items", [d]) if isinstance(d, dict) else d
        for x in items if isinstance(items, list) else []:
            if isinstance(x, dict) and x.get("id") and (x.get("valid") or x.get("count") is not None):
                ids.add(x["id"])
    return ids


class H(BaseHTTPRequestHandler):
    def _cors(self):
        self.send_header("Access-Control-Allow-Origin", ALLOWED_ORIGIN)
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "content-type")
        self.send_header("Access-Control-Allow-Private-Network", "true")

    def _reply(self, code, obj):
        body = json.dumps(obj).encode()
        self.send_response(code)
        self._cors()
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self.send_response(204)
        self._cors()
        self.end_headers()

    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/due":
            # Jobs to re-check for applicants/day: had a count, still active and not expired,
            # last checked at least `hours` ago. The owner's fields first (ICT, Engineering),
            # then oldest check first.
            q = parse_qs(url.query)
            hours = float(q.get("hours", ["6"])[0])
            limit = int(q.get("limit", ["2000"])[0])
            since = (datetime.now(timezone.utc) - timedelta(hours=hours)).strftime("%Y-%m-%dT%H:%M:%S")
            now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S")
            with LOCK:
                rows = CON.execute(
                    """SELECT id FROM jobs
                       WHERE valid = 1 AND active = 1 AND last_checked < ?
                         AND (expires_at IS NULL OR expires_at > ?)
                       ORDER BY (classification LIKE '%Information & Communication Technology%'
                                 OR classification LIKE '%Engineering%') DESC, last_checked ASC
                       LIMIT ?""", (since, now, limit)).fetchall()
            return self._reply(200, [r[0] for r in rows])
        if self.path == "/known":
            return self._reply(200, sorted(known_ids()))
        if self.path == "/collector.js":
            body = open(os.path.join(ROOT, "scripts", "seek_api_collector.js"), "rb").read()
            self.send_response(200)
            self._cors()
            self.send_header("Content-Type", "text/javascript; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            return self.wfile.write(body)
        self._reply(404, {"error": "not found"})

    def do_POST(self):
        if self.path != "/capture":
            return self._reply(404, {"error": "not found"})
        try:
            cap = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))))
        except Exception as e:
            return self._reply(400, {"error": f"bad json: {e}"})
        jid = str(cap.get("id") or "")
        if not jid.startswith("seek-") or not jid[5:].isdigit():
            return self._reply(400, {"error": "missing or bad id"})
        try:
            with LOCK:
                seek_db.save(CON, cap)
                CON.commit()
                total = CON.execute("SELECT COUNT(*), SUM(valid) FROM jobs").fetchone()
        except Exception as e:
            return self._reply(500, {"error": f"save failed: {e}"})
        self._reply(200, {"saved": jid, "valid": bool(cap.get("valid")), "count": cap.get("count"),
                          "dbJobs": total[0], "dbWithCount": total[1]})

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    CON = seek_db.connect()
    print("SEEK receiver on http://127.0.0.1:8977", flush=True)
    ThreadingHTTPServer(("127.0.0.1", 8977), H).serve_forever()
