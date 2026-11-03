# Opportunity Radar

**Start here:** [GOALS.md](GOALS.md) (what this is for) · [DECISIONS.md](DECISIONS.md) (what was decided and why) · [docs/COLLECT_JOBS.md](docs/COLLECT_JOBS.md) (collect jobs step by step, any model can follow it).

**Collection handoff:** [Luna task](docs/LUNA_TASK.md) · [Verified count workflow](docs/seek_applicant_count_exact_workflow.md) · [Fortis technician lead](docs/jobs/fortis-security-technician-melbourne.md) · [Skills/ratio design](docs/skill_market_metric_design.md)


A local Flutter dashboard for exploring an Australia-wide sample of SEEK jobs by job family, region, seniority, skills, applicant-count snapshot, and eligibility requirements. It includes light and dark themes, a visible web scrollbar, an age-aware activity signal, and a local SEEK snapshot import workflow.

The local research dataset contains **273 unique Australian SEEK listings with numeric applicant counts**, last captured on 1 November 2026. The original 200-job sample was supplemented with 50 active, hands-on installation, field-service, testing and equipment-assembly roles, alongside nursing and labour comparisons. It is saved in [`data/seek_collection.json`](data/seek_collection.json), with a human-readable shortlist in [`seek-job-shortlist.md`](seek-job-shortlist.md) and coverage caveats in [`data/seek_collection_progress.md`](data/seek_collection_progress.md). The dashboard loads this JSON at startup, so the checked-in collection is now the source for its cards and filters. SEEK's numbers are counts reported for individual adverts, not counts of unique or qualified applicants and not hiring probabilities.

Rebuild the consolidated files from saved batch observations with `python3 scripts/build_seek_collection.py`. Flutter reads the JSON through `AssetSeekJobDatasetSource`; the existing `JobRepository` boundary allows a database-backed source later without changing the dashboard. When a release build exists, the builder also replaces its bundled JSON asset, so new data appears when you press the dashboard’s reload-data button or reload the tab—no Dart edits or full rebuild for data-only updates. Rebuild Flutter when changing app code or creating the first web build.

See [`docs/job_market_dashboard_research.md`](docs/job_market_dashboard_research.md) for the research, data caveats, taxonomy, architecture, and jobs-per-applicant metric boundary. The captured ad links and counts are in [`seek-job-shortlist.md`](seek-job-shortlist.md).

## Run

```sh
flutter pub get
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 60146
```

Open or reload `http://localhost:60146/` in the browser tab you already use. The server command does not open another browser window.

## Responsive local preview

For normal browsing, use an optimized build rather than the debug server:

```sh
flutter build web --release
python3 scripts/serve_web.py     # http://127.0.0.1:60146, sends no-cache so rebuilds always show
```

Smooth scrolling needs Chrome's GPU: Flutter web draws the page on a canvas, and
without WebGL Chrome paints every frame on the CPU, which makes scrolling choppy.
Check in DevTools console: `!!document.createElement('canvas').getContext('webgl2')`
must be `true`. If it is `false`, turn on Chrome Settings → System → "Use graphics
acceleration when available" and relaunch Chrome. The list is paged (25/50/100 per page)
so long result sets stay light.

Stop the debug server first if it uses that port, then reload the same tab.
Rebuild and reload after code changes. Theme changes are immediate, job text is
selectable, and job cards have an explicit SEEK button. Scrolling uses Flutter’s standard
platform behavior without custom wheel animations. The previous debug
command remains useful while developing with hot reload.

If Chrome reports CPU-only rendering, check Chrome Settings → System → Use
graphics acceleration when available. A browser restart may be needed after
changing that setting. The app cannot enable browser graphics acceleration.

## Refresh SEEK snapshots

Use the sync button in the dashboard. It explains how to copy a one-time browser bookmarklet, run it while signed in on any SEEK Australia page, then paste the returned JSON into the dashboard. The app stores imported snapshots and theme preference in this browser. Refresh again after about two days to compare applicant-count changes; counts the script cannot read remain unreported.

## Accessibility notes

The light and dark palettes were checked against WCAG 2.2 contrast thresholds for the implemented text and key UI colors. Text styles start at 14 logical pixels. This is a contrast-focused implementation check, not a complete WCAG conformance audit.

## Verified count collection

See [the exact collection workflow](docs/seek_applicant_count_exact_workflow.md)
for the loaded-page extraction method, verified API findings, and capture
limitations. Search-page GraphQL traffic did not expose a verified listing or
applicant-count query, so the sample was collected from rendered cards and
normally navigated job pages. The previous same-origin fetch/bookmarklet path
returned 403 in that session.
