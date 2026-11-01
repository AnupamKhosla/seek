# Verified applicant-count workflow and completed sample

Verified on 1 November 2026 using the user's existing Chrome session.
`data/seek_collection.json` contains 273 unique Australian SEEK job IDs with
numeric counts: the original 223 plus 50 active hands-on installation,
field-service, testing and equipment-assembly roles. This includes 15 earlier
nursing/labour comparisons and the five initial observations. Do not count
refreshes as new listings.

For all public job fields plus counts, use `scripts/read_seek_loaded_job_details.js`.
For job IDs and pagination from rendered search cards, use
`scripts/read_seek_search_results.js`. Full collection instructions are in
`LUNA_TASK.md`. Both extractors were exercised successfully on loaded pages.

## What actually worked

The observed search-page GraphQL traffic included `GetSalaryNudge` and
`GetBanner`, not job search/count operations. No standalone API call for
enumerating listings or counts was verified. Search IDs came from rendered
cards; public detail data and counts came from normally navigated job pages.
An authenticated same-origin fetch to a detail page had returned HTTP 403.
This documents what was verified here, not proof that no internal API exists.

Normal navigation to a SEEK job detail page delivers a bootstrap JSON assignment
inside an inline script:

`window.SEEK_REDUX_DATA = { ... }`

Parse that JSON, then read:

`jobdetails.result.insights.find(x => x.__typename === 'ApplicantCount')`

Example observed value:

```json
{"__typename":"ApplicantCount","volumeLabel":"Low application volume","count":4}
```

The job identity is at `jobdetails.result.job.id`; its title is at
`jobdetails.result.job.title`. Inspect only public job fields, not profile data.
The `window.SEEK_REDUX_DATA` global itself was undefined after loading, although
the original JSON remained in the inline script. Read the script assignment.

SEEK also uses `https://au.seek.com/graphql`, but a captured `GetMatchedQualities`
operation was about skill matching, not counts. We did NOT validate a reusable
GraphQL count query in this run. No GraphQL call is needed for the working
loaded-page method. Do not spend another turn investigating unrelated queries.

A separate same-origin `fetch('/job/95279553')` returned HTTP 403. The existing
bookmarklet fetch workflow therefore is not verified to work in this session.
Normal browser navigation delivered the job page successfully. A transient
"Just a moment" on one navigation cleared without interaction; wait for the
real job heading. If a challenge persists, stop collecting that page and report
the obstacle; do not automate challenges or circumvent access controls.

## Exact steps

1. Read this document and `scripts/read_seek_loaded_job.js`.
2. Discover Chrome tools through `ALL_TOOLS`. Use the connected Chrome DevTools
   tools, as required by the user's AGENTS instructions. List pages first; IDs
   can change. The research tab was page 36 when verified. Reuse a SEEK tab.
3. Open an Australia-wide search in that tab. The observed search was
   `https://au.seek.com/embedded-software-engineer-jobs` (328 results at capture).
   Use visible search controls for other terms: React Native, Flutter, Laravel,
   Drupal, firmware, robotics, electronics, CCTV installation, nursing, labour.
4. Read job links from the results, deduplicate by numeric job ID, and open each
   detail page sequentially. Do not apply, save jobs, or change profile data.
5. Wait for the actual job heading and volume label. Use `take_snapshot` or
   `wait_for`; navigation can initially show a loading/security page.
6. Run the extractor below on the LOADED detail page. It makes no network calls.
7. Accept a numeric count only if `valid` is true. This checks the URL job ID
   against the bootstrap job ID, the non-negative integer count, and the exact
   volume label against visible page text. Check the title too. The label is
   independent corroboration of the band, not independent verification of the
   exact number or its counting definition.
8. Save every accepted record immediately, including ID, canonical link, title,
   count, band, posted age, timestamp and the small `evidence` object. Keep raw
   counts alongside labels. Missing data stays null and does not count toward
   200 successful numeric captures. Log failed IDs and their reasons separately.
9. Browse sequentially, inspect each result, and checkpoint every 10 accepted
   jobs. Respect 403/429 and persistent challenges; do not retry in a burst,
   rotate identities or use stealth. No fixed interval guarantees access.
10. For each job also collect employer, location, seniority, skills and explicit
    licence/citizenship/work-rights requirements from the detail page. Keep
    evidence for classifications. Do not infer junior status from a low count.

### Chrome tool calls

The extractor file contains a function declaration, suitable for the
`evaluate_script.function` argument. Read it with the local file tool and pass
its CONTENT as a string; Chrome's `sourcePath` is unnecessary and the Chrome
tool's file-saving paths were denied in this environment.

```js
await tools.mcp__chrome_devtools__navigate_page({
  pageId: seekPageId, type: 'url', url: 'https://au.seek.com/job/95509820'
});
// Wait/check page loading before the next call.
await tools.mcp__chrome_devtools__evaluate_script({
  pageId: seekPageId,
  function: extractorSource
});
```

Use `tools.exec_command` or `tools.apply_patch` to save the returned JOB DATA
in the local workspace. Never dump full bootstrap scripts, request headers,
cookies, bearer tokens, or entire network requests to files or the conversation.
The bootstrap contains unrelated personal data; only extract job fields.

## Five successful checks

Full evidence and per-record UTC capture times are in
`data/seek_five_verified_2026-11-01.json` (approximately 14:34 UTC).

| SEEK ID | Role / employer | Reported count | Visible and data band |
| --- | --- | ---: | --- |
| 95509820 | Embedded Software Engineer / On Q Recruitment | 61 | Medium |
| 95608600 | Hardware Engineer / MTData | 26 | Medium |
| 95603529 | Security Technician / Fortis Security | 4 | Low |
| 95598420 | Senior Mobile Engineer React Native / CBUS Super | 18 | Low |
| 95279553 | Embedded Software Engineer / Halcyon Knights | 132 | Medium |

All five had integer counts and exact matching visible bands. This verifies
extraction from SEEK's own data; it does not establish unique or qualified
applicants. Counts may change after these timestamps. Old seed values are dated
31 October and must not be substituted for freshly observed counts.

## Dashboard integration boundary

`data/seek_collection.json` holds the 273-record collection and
`seek-job-shortlist.md` is its human-readable view. The Flutter dashboard now
loads the collection from that JSON asset at startup. To include new records,
add valid batch JSON files and run `python3 scripts/build_seek_collection.py`.
The builder also updates the served web asset if a build exists, so use the
dashboard reload button or reload the browser tab; no Dart rebuild is needed
for data-only updates. The refresh importer overlays saved count snapshots for
IDs in the loaded collection; it does not add new IDs. Keep previous snapshots.
The initial five and later refreshes are preserved separately for provenance.

The dataset builder is `scripts/build_seek_collection.py`. It rebuilds the
canonical JSON, failure ledger, progress report and shortlist from the saved
search/detail batch files. Report accepted count, missing count, failures, and
deduplicated total separately after future refreshes.
