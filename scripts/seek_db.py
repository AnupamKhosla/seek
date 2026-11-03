"""SQLite store for SEEK jobs: data/seek_jobs.db (one file, scales to 100k+ jobs).

Tables
  jobs       one row per SEEK job: latest fields + the full latest record as JSON
  snapshots  one row per applicant-count check (job id, time, count, label),
             so the dashboard can measure applicants/day between checks

apply_type is 'seek' (Quick apply on SEEK: SEEK can count applicants) or
'external' (apply on the employer's site: SEEK never shows a count for these).
"""
import json
import os
import sqlite3

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_PATH = os.path.join(ROOT, "data", "seek_jobs.db")

SCHEMA = """
CREATE TABLE IF NOT EXISTS jobs (
  id            TEXT PRIMARY KEY,          -- 'seek-95606741'
  title         TEXT,
  employer      TEXT,
  location      TEXT,
  work_type     TEXT,
  classification TEXT,
  salary        TEXT,
  listed_at     TEXT,
  expires_at    TEXT,
  active        INTEGER,                   -- 1, 0 or NULL (unknown)
  apply_type    TEXT,                      -- 'seek' | 'external' | NULL
  last_count    INTEGER,                   -- NULL when SEEK shows no count
  last_label    TEXT,                      -- 'Low application volume' ...
  valid         INTEGER NOT NULL DEFAULT 0,-- 1 = numeric count + matching label
  first_seen    TEXT NOT NULL,
  last_checked  TEXT NOT NULL,
  search_keyword TEXT,
  record        TEXT NOT NULL              -- full latest capture as JSON
);
CREATE TABLE IF NOT EXISTS snapshots (
  job_id     TEXT NOT NULL REFERENCES jobs(id),
  checked_at TEXT NOT NULL,
  count      INTEGER,
  label      TEXT,
  PRIMARY KEY (job_id, checked_at)
);
CREATE INDEX IF NOT EXISTS jobs_count ON jobs(last_count);
CREATE INDEX IF NOT EXISTS jobs_listed ON jobs(listed_at);
"""


def connect():
    con = sqlite3.connect(DB_PATH, timeout=30, check_same_thread=False)
    con.execute("PRAGMA journal_mode=WAL")
    con.executescript(SCHEMA)
    return con


def save(con, rec):
    """Insert or update one capture. Returns True when stored."""
    jid = str(rec.get("id") or "")
    if not jid.startswith("seek-") or not jid[5:].isdigit():
        raise ValueError("missing or bad id")
    salary = rec.get("salary")
    if isinstance(salary, dict):
        salary = salary.get("label")
    link_out = rec.get("isLinkOut")
    apply_type = rec.get("applyType") or ("external" if link_out is True else "seek" if link_out is False else None)
    checked = rec.get("checkedAt")
    active = rec.get("active")
    con.execute(
        """INSERT INTO jobs (id,title,employer,location,work_type,classification,salary,listed_at,expires_at,
             active,apply_type,last_count,last_label,valid,first_seen,last_checked,search_keyword,record)
           VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)
           ON CONFLICT(id) DO UPDATE SET title=excluded.title, employer=excluded.employer,
             location=excluded.location, work_type=excluded.work_type, classification=excluded.classification,
             salary=excluded.salary, listed_at=excluded.listed_at, expires_at=excluded.expires_at,
             active=excluded.active, apply_type=COALESCE(excluded.apply_type, jobs.apply_type),
             last_count=excluded.last_count, last_label=excluded.last_label, valid=excluded.valid,
             last_checked=excluded.last_checked, record=excluded.record,
             first_seen=MIN(jobs.first_seen, excluded.first_seen)
           WHERE excluded.last_checked >= jobs.last_checked""",
        (jid, rec.get("title"), rec.get("employer"), rec.get("location"), rec.get("workType"),
         ", ".join(rec.get("classifications") or []), salary, rec.get("listedAt"), rec.get("expiresAt"),
         None if active is None else int(bool(active)), apply_type, rec.get("count"), rec.get("volumeLabel"),
         int(rec.get("valid") is True), checked, checked, rec.get("searchKeyword"),
         json.dumps(rec, ensure_ascii=False)),
    )
    con.execute("INSERT OR IGNORE INTO snapshots (job_id,checked_at,count,label) VALUES (?,?,?,?)",
                (jid, checked, rec.get("count"), rec.get("volumeLabel")))
    return True
