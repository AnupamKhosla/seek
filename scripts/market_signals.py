#!/usr/bin/env python3
"""Measured competition signals per occupation and per skill (the "golden ratio" view).

Reads data/seek_collection.json (run build_seek_collection.py first) and writes
data/market_signals.md. It follows docs/skill_market_metric_design.md: only
measured sample numbers, no assumed applicant overlap.

Per group:
  jobs          adverts in our sample with a SEEK applicant count
  median        median applicants per advert (the typical advert)
  average       total applicants / jobs: how many apply to one job on average. A few
                mass-applied adverts (trainee roles with 1000+) pull it up.
  per day       median applicants per day since posting (count / days live, min 1 day)
  low %         share of adverts SEEK labels "Low application volume"
  jobs/100 apps 100 * jobs / sum(applicants): jobs per 100 applications. Applications,
                not people (one person can apply to many), so this is the worst case.

Lower "per day" and higher "jobs/100 apps" = less competition. Only groups with at
least MIN_JOBS adverts are listed. The sample comes from our own keyword searches,
so "jobs" says how many we collected, not how many exist on SEEK.

Run:  python3 scripts/market_signals.py
"""
import ast
import json
import os
import statistics
from collections import defaultdict
from datetime import datetime

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "data", "seek_collection.json")
OUT = os.path.join(ROOT, "data", "market_signals.md")
MIN_JOBS = 15
TOP = 25


def when(s):
    return datetime.fromisoformat(s.replace("Z", "+00:00")) if s else None


def skills_of(item):
    raw = item.get("skillMentions") or []
    if isinstance(raw, str):
        try:
            raw = ast.literal_eval(raw)
        except (ValueError, SyntaxError):
            return set()
    return {m.get("skill") for m in raw if isinstance(m, dict) and m.get("skill")}


def occupation_of(item):
    c = (item.get("classifications") or [None])[0]
    return c or "Unclassified"


def stats(rows):
    counts = [r["count"] for r in rows]
    per_day = [r["perDay"] for r in rows]
    total = sum(counts)
    return {
        "jobs": len(rows),
        "median": statistics.median(counts),
        "avg": total / len(rows),
        "perDay": statistics.median(per_day),
        "low": 100 * sum(r["low"] for r in rows) / len(rows),
        "per100": (100 * len(rows) / total) if total else float("inf"),
    }


def table(title, groups):
    rows = [(name, stats(rs)) for name, rs in groups.items() if len(rs) >= MIN_JOBS]
    rows.sort(key=lambda x: (x[1]["perDay"], x[1]["median"]))
    out = [f"## {title}", "",
           f"Lowest competition first (median applicants per day). Groups with at least {MIN_JOBS} adverts; top {TOP} of {len(rows)}.", "",
           "| # | Group | Jobs | Median applicants | Average applicants | Median per day | Low volume | Jobs per 100 applications |",
           "|---:|---|---:|---:|---:|---:|---:|---:|"]
    for i, (name, s) in enumerate(rows[:TOP], 1):
        out.append(f"| {i} | {name} | {s['jobs']} | {s['median']:.0f} | {s['avg']:.0f} | {s['perDay']:.1f} | {s['low']:.0f}% | {s['per100']:.2f} |")
    if len(rows) > TOP:
        out += ["", "Most competitive (highest median per day):", "",
                "| Group | Jobs | Median applicants | Average applicants | Median per day | Low volume | Jobs per 100 applications |",
                "|---|---:|---:|---:|---:|---:|---:|"]
        for name, s in rows[-8:][::-1]:
            out.append(f"| {name} | {s['jobs']} | {s['median']:.0f} | {s['avg']:.0f} | {s['perDay']:.1f} | {s['low']:.0f}% | {s['per100']:.2f} |")
    return out


def main():
    items = json.load(open(SRC))["items"]
    rows = []
    for it in items:
        if not isinstance(it.get("count"), int) or it.get("active") is False:
            continue
        listed, checked = when(it.get("listedAt")), when(it.get("checkedAt"))
        days = max((checked - listed).total_seconds() / 86400, 1) if listed and checked else 1
        rows.append({
            "count": it["count"], "perDay": it["count"] / days,
            "low": (it.get("volumeLabel") or "").lower().startswith("low"),
            "occupation": occupation_of(it), "family": it.get("family") or "unknown",
            "skills": skills_of(it),
        })

    by_occ, by_skill, by_family = defaultdict(list), defaultdict(list), defaultdict(list)
    for r in rows:
        by_occ[r["occupation"]].append(r)
        by_family[r["family"]].append(r)
        for s in r["skills"]:
            by_skill[s].append(r)

    lines = ["# Competition by occupation and skill", "",
             f"{len(rows)} active SEEK adverts with an applicant count, from data/seek_collection.json "
             f"(collected {json.load(open(SRC)).get('collectionDate', '')}). Measured sample numbers only; "
             "see docs/skill_market_metric_design.md for why applicant overlap is not assumed. "
             "Jobs per 100 applications counts applications, not people, so it is the worst case.", ""]
    lines += table("By job family", by_family) + [""]
    lines += table("By SEEK occupation (classification)", by_occ) + [""]
    lines += table("By skill mentioned in the advert", by_skill) + [""]
    open(OUT, "w").write("\n".join(lines))
    print("\n".join(lines))


if __name__ == "__main__":
    main()
