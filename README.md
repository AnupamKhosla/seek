# Opportunity Radar

**Collection handoff:** [Luna task](docs/LUNA_TASK.md) · [Verified count workflow](docs/seek_applicant_count_exact_workflow.md) · [Fortis technician lead](docs/jobs/fortis-security-technician-melbourne.md) · [Skills/ratio design](docs/skill_market_metric_design.md)


A local Flutter dashboard for exploring an Australia-wide sample of SEEK jobs by job family, region, seniority, skills, applicant-count snapshot, and eligibility requirements. It includes light and dark themes, a visible web scrollbar, an age-aware activity signal, and a local SEEK snapshot import workflow.

The local research dataset contains **223 unique Australian SEEK listings with numeric applicant counts**, collected on 1 November 2026. In addition to the 200-job target, it includes 5 nursing and 10 labour comparisons. It is saved in [`data/seek_collection.json`](data/seek_collection.json), with a human-readable shortlist in [`seek-job-shortlist.md`](seek-job-shortlist.md) and coverage caveats in [`data/seek_collection_progress.md`](data/seek_collection_progress.md). The dashboard still uses its existing seed data; this research dataset has not yet been imported into dashboard state. SEEK's numbers are counts reported for individual adverts, not counts of unique or qualified applicants and not hiring probabilities.

Rebuild the consolidated files from the saved batch observations with `python3 scripts/build_seek_collection.py`.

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
python3 -m http.server 60146 --bind 127.0.0.1 --directory build/web
```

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
