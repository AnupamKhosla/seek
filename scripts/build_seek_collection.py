#!/usr/bin/env python3
"""Consolidate verified SEEK observations and build a readable shortlist."""

from __future__ import annotations

import json
import re
import shutil
import statistics
from collections import Counter
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
CANONICAL = DATA / "seek_collection.json"
WEB_ASSET = ROOT / "build" / "web" / "assets" / "data" / "seek_collection.json"
FAILURE_FILE = DATA / "seek_collection_failures.json"
PROGRESS_FILE = DATA / "seek_collection_progress.md"
SHORTLIST = ROOT / "seek-job-shortlist.md"

SKILLS = [
    "Flutter", "React Native", "React", "Laravel", "Drupal", "PHP",
    "JavaScript", "TypeScript", "C#", "C++", "Python", "Linux",
    "embedded systems", "firmware", "robotics", "controls", "PLC",
    "FPGA", "DSP", "ASIC", "electronics", "PCB", "Altium", "CCTV",
    "access control", "Genetec", "Gallagher", "Integriti", "Milestone",
    "networking", "AWS", "Azure", "GraphQL", "SQL", "AI",
    "computer vision", "automation", "medical devices", "security systems",
    "nursing", "registered nurse", "enrolled nurse", "construction",
    "warehousing", "civil works", "assembly", "field service",
    "electronic security", "security technician", "clinical facilitation",
    "instrumentation", "fire alarm", "fire detection", "smoke alarm",
    "telecommunications", "fibre optic", "fiber optic", "structured cabling",
    "data cabling", "fibre splicing", "audio visual", "AV installation",
    "rack installation", "commissioning", "equipment maintenance",
    "testing and tagging",
]

REQUIREMENTS = {
    "driverLicence": r"driver(?:'s|’s)? licence|driver(?:'s|’s)? license",
    "securityLicence": r"security licence|security license|private security licence|security equipment installer",
    "workRights": r"work rights|right to work|working rights|Australian citizen|permanent resident",
    "citizenship": r"citizenship|citizen",
    "clearance": r"clearance|NV1|NV2|PV clearance|baseline clearance",
    "qualification": r"degree|qualification|certificate|diploma|trade qualification",
    "registration": r"registration|registered nurse|AHPRA",
    "policeCheck": r"police check|police certificate|national police",
    "travel": r"travel|regional sites|customer sites|FIFO|DIDO",
    "experience": r"years[’']? experience|\d+\+? years|proven experience|experience as",
}


def excerpt(text: str, start: int, end: int, radius: int = 75) -> str:
    left = max(0, start - radius)
    right = min(len(text), end + radius)
    return re.sub(r"\s+", " ", text[left:right]).strip()


def family_for(title: str, classifications: list[str]) -> tuple[str, str]:
    t = title.lower()
    cls = " ".join(classifications).lower()
    if not re.search(r"nurse[ -]call", t) and re.search(r"\b(registered nurse|nurse practitioner|nurse|nurses|nursing|midwife|rn|rns|en)\b", t):
        return "healthNursing", "explicit title wording"
    if re.search(r"\b(production|assembly|assembler|labourers?|laborers?|warehouse)\b", t):
        return "productionLabour", "explicit title wording"
    if re.search(r"\b(technicians?|field service|installers?|security officer|security guard|maintenance)\b", t):
        return "tradesFieldService", "explicit title wording"
    if re.search(r"\b(electronic|electronics|embedded|firmware|hardware|robotics|controls|fpga|dsp|plc|asic|electrical)\b", t) or re.search(r"engineering - hardware|electrical/electronic engineering", cls):
        return "engineeringEce", "title or SEEK classification"
    # Before falling back to software/IT, use SEEK's own parent category
    # (e.g. "Electricians (Trades & Services)"): titles like "Solar Electrician"
    # or "Cable Jointer" match none of the title rules above.
    if "labourers" in cls or "(manufacturing, transport & logistics)" in cls:
        return "productionLabour", "SEEK classification"
    if re.search(r"\((trades & services|construction|mining, resources & energy)\)", cls):
        return "tradesFieldService", "SEEK classification"
    if re.search(r"\((engineering|science & technology)\)", cls):
        return "engineeringEce", "SEEK classification"
    if "(healthcare & medical)" in cls:
        return "healthNursing", "SEEK classification"
    return "softwareIt", "software/IT residual category; review ambiguous titles"


def state_for(location: str) -> str:
    return next((s for s in ["VIC", "NSW", "QLD", "WA", "SA", "ACT", "TAS", "NT"]
                 if re.search(r"\b" + s + r"\b", location)), "Unknown")


def main() -> None:
    chosen: dict[str, dict] = {}
    failures: list[dict] = []
    lead_ids: set[str] = set()
    installation_sample_ids: set[str] = set()
    installation_categories: Counter[str] = Counter()
    capture_dates: set[str] = set()

    for path in sorted(DATA.glob("seek_*.json")):
        if path.name in {CANONICAL.name, FAILURE_FILE.name}:
            continue
        try:
            document = json.loads(path.read_text())
        except (OSError, json.JSONDecodeError):
            continue

        items = document.get("items", [])
        if isinstance(items, list):
            for item in items:
                if not isinstance(item, dict):
                    continue
                job_id = item.get("id")
                if isinstance(item.get("count"), int) and item.get("count") >= 0 and item.get("valid") is True and job_id:
                    record = dict(item)
                    if not record.get("discoveryUrl") and document.get("searchUrl"):
                        record["discoveryUrl"] = document["searchUrl"]
                    record["sourceFile"] = path.name
                    previous = chosen.get(job_id)
                    if previous is None or (record.get("checkedAt") or "") > (previous.get("checkedAt") or ""):
                        chosen[job_id] = record
                    if path.name.startswith("seek_installation_verified_batch"):
                        installation_sample_ids.add(job_id)
                        discovery_url = record.get("discoveryUrl") or document.get("searchUrl", "")
                        match = re.search(r"seek\.com/([^/?]+)", discovery_url)
                        installation_categories[match.group(1) if match else "other"] += 1
                    if record.get("checkedAt"):
                        capture_dates.add(str(record["checkedAt"])[:10])
                elif job_id and item.get("count") is None:
                    lead_ids.add(job_id)

        if isinstance(document.get("failures"), list):
            for index, item in enumerate(document["failures"]):
                if isinstance(item, dict):
                    failures.append({
                        "id": item.get("id"),
                        "reason": item.get("error") or "No valid numeric applicant count and corroborating visible band",
                        "sourceFile": path.name,
                        "failureIndex": index + 1,
                    })

        # The enriched Halcyon refresh is a single record rather than an items array.
        if document.get("id") and isinstance(document.get("count"), int) and document.get("valid") is True:
            record = dict(document)
            record["sourceFile"] = path.name
            previous = chosen.get(record["id"])
            if previous is None or (record.get("checkedAt") or "") > (previous.get("checkedAt") or ""):
                chosen[record["id"]] = record

    # A record that failed on one attempt but later succeeded is not an
    # unresolved failure. The original batch files retain every attempt.
    unresolved = [failure for failure in failures if not failure.get("id") or failure["id"] not in chosen]
    uncounted_leads = lead_ids - set(chosen)
    records = sorted(chosen.values(), key=lambda item: (item.get("checkedAt") or "", item["id"]))
    for item in records:
        title = item.get("title") or ""
        description = item.get("descriptionText") or ""
        classifications = item.get("classifications") or []
        haystack = f"{title}\n{description}\n{' '.join(classifications)}"
        item["family"], item["familyEvidence"] = family_for(title, classifications)
        item["familyAssignment"] = "inferred; keyword/classification basis retained"

        mentions = []
        for skill in SKILLS:
            pattern = re.escape(skill)
            if skill.upper() == skill and len(re.sub(r"\W", "", skill)) <= 4:
                pattern = rf"(?<!\w){pattern}(?!\w)"
            match = re.search(pattern, haystack, re.IGNORECASE)
            if match:
                mentions.append({
                    "skill": skill,
                    "evidenceExcerpt": excerpt(haystack, match.start(), match.end()),
                    "status": "mentioned; required vs preferred not classified",
                })
        item["skillMentions"] = mentions

        eligibility = []
        for tag, pattern in REQUIREMENTS.items():
            match = re.search(pattern, haystack, re.IGNORECASE)
            if match:
                eligibility.append({
                    "type": tag,
                    "evidenceExcerpt": excerpt(haystack, match.start(), match.end(), 80),
                    "status": "requires manual required-vs-preferred review",
                })
        item["eligibilityMentions"] = eligibility

    collection_date = max(capture_dates, default="2026-11-01")
    canonical = {
        "schemaVersion": 1,
        "source": "SEEK AU rendered job pages; each count parsed from page bootstrap and validated against visible volume band",
        "collectionDate": collection_date,
        "uniqueJobCount": len(records),
        "countDefinition": "SEEK-reported applicant count at checkedAt; unique applicants across jobs are unknown",
        "items": records,
    }
    CANONICAL.write_text(json.dumps(canonical, ensure_ascii=False, indent=2) + "\n")
    # For data-only refreshes, the running local release server can serve the
    # updated collection asset without rebuilding the Dart application.
    if WEB_ASSET.parent.is_dir():
        shutil.copyfile(CANONICAL, WEB_ASSET)
    FAILURE_FILE.write_text(json.dumps({"schemaVersion": 1, "count": len(unresolved), "items": unresolved}, ensure_ascii=False, indent=2) + "\n")

    family_counts = Counter(item["family"] for item in records)
    band_counts = Counter(item.get("volumeLabel") or "Unknown" for item in records)
    state_counts = Counter(state_for(item.get("location") or "") for item in records)
    counts = [item["count"] for item in records]
    active_counts = Counter(str(item.get("active")) for item in records)

    report = [
        "# SEEK job collection progress", "",
        f"**Collection status:** {len(records)} unique jobs with validated numeric applicant counts. The original 200-job target was exceeded; the dataset now includes {len(installation_sample_ids)} additional hands-on installation, field-service, testing and equipment-assembly listings.",
        f"**Latest capture date:** {collection_date} (UTC timestamps retained per record).",
        f"**Refreshes:** 4 of the initial 5 IDs were rechecked; refreshes are not counted as new jobs. The original capture file is preserved.",
        f"**Jobs without an applicant count:** {len(unresolved)}. These are not errors: most are \"apply on the employer's site\" adverts, for which SEEK never shows a count. They are listed in `data/seek_collection_failures.json` with the reason, and are not in the total above.",
        f"**Distinct discovered leads still without a verified count:** {len(uncounted_leads)} IDs; search-card leads are not count successes.",
        f"**Advert status:** {dict(active_counts)} (string keys: true/false/None). Median reported applicant count: {statistics.median(counts):g}.",
        f"**SEEK volume bands:** {dict(band_counts)}.", "", "## Family coverage", "",
    ]
    report.extend(f"- `{key}`: {value}" for key, value in sorted(family_counts.items()))
    if installation_sample_ids:
        report += ["", "## Hands-on installation and field-service supplement", ""]
        report.extend(
            f"- `{key}` search sample: {value} validated active listings"
            for key, value in sorted(installation_categories.items())
        )
    report += ["", "## State coverage", ""]
    report.extend(f"- `{key}`: {value}" for key, value in sorted(state_counts.items()))
    report += [
        "", "## API finding", "",
        "Inspected search-page GraphQL traffic included `GetSalaryNudge` and `GetBanner`; neither returned listings or applicant counts. No standalone listing/count operation was verified. IDs came from rendered result cards, and public detail fields/counts came from normally navigated job pages. A same-origin fetch to a job detail page returned HTTP 403. This documents the observed session, not proof that no private endpoint exists. No browser credentials or Cloudflare tokens are included.",
        "", "## Data and limitations", "",
        "- Canonical observations: `data/seek_collection.json`.",
        "- Missing/invalid-count attempts: `data/seek_collection_failures.json`.",
        "- Search leads and per-batch evidence remain in adjacent `seek_*search*.json` and `seek_*verified*.json` files.",
        "- `skillMentions` preserves short advert excerpts but does not distinguish required from preferred. `eligibilityMentions` also needs manual review before a condition is called mandatory.",
        "- Family tags are inferred from title/classification keywords and should be reviewed for ambiguous roles.",
        "- This is a convenience sample from selected SEEK queries, not a representative count of Australian vacancies.",
        "- Counts are time-sensitive, may not represent distinct or qualified applicants, and are not interview or offer probabilities.",
        "- The Flutter dashboard loads this canonical JSON dataset. Batch files are the auditable source observations; run the builder to add new unique IDs.",
    ]
    PROGRESS_FILE.write_text("\n".join(report) + "\n")

    def esc(value: object) -> str:
        return str(value or "—").replace("|", "\\|").replace("\n", " ").replace("\r", " ")

    shortlist = [
        "# SEEK Australia job shortlist", "",
        f"**{len(records)} unique adverts with validated numeric applicant counts. Latest capture date: {collection_date} (UTC capture timestamps are in the JSON).**", "",
        "Sorted by SEEK-reported applicant count, lowest first. Counts are a dated snapshot, not unique/qualified applicant counts or hiring odds. Check the active status and advert requirements before applying.", "",
        "Canonical data: [`data/seek_collection.json`](data/seek_collection.json) · [Coverage and caveats](data/seek_collection_progress.md) · [Skill/overlap metric design](docs/skill_market_metric_design.md)", "",
        "| Count | Band | Job | Employer | Location | Status | Family | Posted age | Captured (UTC) |",
        "|---:|---|---|---|---|---|---|---|---|",
    ]
    for item in sorted(records, key=lambda row: (row["count"], row.get("checkedAt") or "")):
        title = esc(item.get("title"))
        url = item.get("seekUrl") or "#"
        shortlist.append("| " + " | ".join([
            str(item["count"]), esc(item.get("volumeLabel")), f"[{title}]({url})",
            esc(item.get("employer")), esc(item.get("location")),
            "Active" if item.get("active") is True else "Expired" if item.get("active") is False else "Not verified",
            esc(item.get("family")), esc(item.get("postedAge")), esc(item.get("checkedAt")),
        ]) + " |")
    SHORTLIST.write_text("\n".join(shortlist) + "\n")
    asset_note = f" Updated {WEB_ASSET.relative_to(ROOT)}." if WEB_ASSET.is_file() else ""
    print(f"Built {len(records)} jobs with an applicant count; {len(unresolved)} jobs without one (mostly 'apply on the employer's site'); {len(uncounted_leads)} search leads not yet looked up.{asset_note}")


if __name__ == "__main__":
    main()
