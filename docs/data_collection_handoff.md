# SEEK collection handoff for Luna Max

**To collect more jobs, follow [COLLECT_JOBS.md](COLLECT_JOBS.md) step by step** (API collector in the signed-in tab, bursts of one request every ~0.25 s, at most 2600 an hour and 6000 a day since 2026-11-04; goals and decisions in ../GOALS.md and ../DECISIONS.md).

**Collection complete:** 273 unique Australian job records with validated
numeric applicant counts are in `../data/seek_collection.json`, including 50
new hands-on installation, field-service, testing and assembly jobs; coverage
and limitations are in `../data/seek_collection_progress.md`.

**Current next task entry point: [LUNA_TASK.md](LUNA_TASK.md)** (dashboard
integration, skill/eligibility review, and metric design remain).

**Start with [the verified exact applicant-count workflow](seek_applicant_count_exact_workflow.md).**
The original five successful live captures and reusable loaded-page extractor
are saved. The older fetch bookmarklet returned 403 in this session. Collection
used rendered cards and normal detail-page navigation; see the exact workflow
and batch files for evidence.

Collect real Australian SEEK listings for this existing Flutter dashboard.
The user's background is software engineering with an ECE degree. Prioritise
React Native, Flutter, Laravel, Drupal, firmware, embedded systems, robotics,
controls, security cameras and installation. Also sample nursing, trades and
labour for comparison. Cover Australia, including regional areas and all states
and territories. Record the search terms, location, pages inspected, capture
time and total results shown so the sampling limits are visible.

## Where the app keeps data

- `lib/features/opportunities/domain/job_posting.dart`: models and classifications.
- `lib/features/opportunities/data/seek_job_repository.dart`: bundled JSON
  dataset source, repository interface implementation, and persisted refresh
  history.
- `lib/features/opportunities/data/seek_refresh_bookmarklet.dart`: browser
  collector for count snapshots of already tracked jobs.
- `seek-job-shortlist.md`: human-readable sources and findings.

The dashboard now loads `data/seek_collection.json` at startup. Add new batch
records and run `python3 scripts/build_seek_collection.py`; the builder also
updates the served JSON asset when a web build exists. Use the dashboard reload
button to fetch new data without rebuilding Dart code. The snapshot importer
still overlays refreshes for IDs already in the loaded collection.

## Capture rules

1. Deduplicate by SEEK job ID (`seek-12345678`). Keep the canonical job link,
   employer, title, location, skills, pay where stated and capture time with
   timezone. Distinguish separate listings from distinct vacancies.
2. Read the job detail and the actual listing response in the browser. Missing
   counts stay `null`; zero requires an observed numeric zero. Preserve the
   SEEK Low/Medium/High label independently of the count. Record extraction
   failures rather than treating them as zero or as a closed listing.
3. Record posting age relative to capture time. Flag search/detail discrepancies
   with `postedAgeNote`. Do not infer a verified date from search snippets alone.
4. Use the existing family, region and seniority enums. Assign seniority from
   explicit evidence; otherwise use `notStated`. Record licence, citizenship,
   work rights, clearance, registration and experience requirements from the
   advert, including whether required, preferred or eligible to obtain.
5. Preserve previous count snapshots. A subsequent collection after at least
   6 hours permits a measured applicant increase/day. Low counts on fresh ads
   do not establish low competition. Check active/closed status on older ads.
6. Save sources and scope in `seek-job-shortlist.md`. Handpicked results cannot
   establish market-wide demand. Jobs / summed per-ad applicant counts is a
   sample measure; applicants may apply to multiple jobs, and counts do not
   describe qualified or unique candidates.

## Snapshot import shape

The existing app accepts this schema for known IDs (example with an unknown
count, not an observed job):

```json
{
  "schemaVersion": 1,
  "checkedAt": "2026-11-01T10:00:00+11:00",
  "items": [
    {
      "id": "seek-12345678",
      "count": null,
      "volumeLabel": null,
      "postedAge": "3 days ago",
      "active": true
    }
  ]
}
```

Omit `postedAge` or `active` when unverified. Use an `error` property for failed
requests; those records are skipped. Use actual capture times. Keep research
changes focused on data and evidence so they do not disturb the scrolling and
theme improvements.
