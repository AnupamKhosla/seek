# Opportunity Radar

**Collection handoff:** [Luna task](docs/LUNA_TASK.md) · [Verified count workflow](docs/seek_applicant_count_exact_workflow.md) · [Fortis technician lead](docs/jobs/fortis-security-technician-melbourne.md) · [Skills/ratio design](docs/skill_market_metric_design.md)


A local Flutter dashboard for exploring an Australia-wide sample of SEEK jobs by job family, region, seniority, skills, applicant-count snapshot, and eligibility requirements. It includes light and dark themes, a visible web scrollbar, an age-aware activity signal, and a local SEEK snapshot import workflow.

The current data is a dated local sample. Fifteen Melbourne listings have captured applicant-count snapshots; the added Australia-wide sample leaves counts blank until refreshed. Applicant numbers are labelled as counts SEEK reported on individual listings; they are not qualified-applicant counts or a measure of hiring probability. The app does not call SEEK directly because its private page endpoint is not a supported public API and cross-origin browser requests are blocked.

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

See [the exact Luna workflow](docs/seek_applicant_count_exact_workflow.md) for the
loaded-page extraction method and five successful captures on 1 November 2026.
The previous fetch bookmarklet returned 403 in that session.
