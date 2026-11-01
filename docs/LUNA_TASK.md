# SEEK 200-job collection: completed handoff

**Collection status: complete.** `data/seek_collection.json` contains 223
unique SEEK job IDs with validated numeric applicant counts. The original
200-job target was exceeded, then 15 comparative listings were added (5 nursing
and 10 labour). Do not restart collection. The auditable source batches and
search-page leads remain alongside the canonical file. See
`data/seek_collection_progress.md` for coverage and limitations.

## Start here

The user has authorised research in their existing Chrome session and wants
continued work without repeated confirmation. Read this file, then
`seek_applicant_count_exact_workflow.md`. The private GitHub repository is
`AnupamKhosla/seek`. Keep checkpoints locally and commit research progress.

The original five checks are in `data/seek_five_verified_2026-11-01.json`.
All accepted records are consolidated in `data/seek_collection.json`; missing
or invalid counts are listed separately in `data/seek_collection_failures.json`.
Do not count search cards or repeat captures as completed jobs.

## Verified faster workflow — no API query discovery needed

1. List Chrome pages. Reuse a SEEK tab and retain the dashboard tab if present.
2. Open a search with the site's visible controls (all Australia). Apply desired
   filters through those controls and save the resulting URL, total shown,
   search term, location, filters and capture time in a search log.
3. Read `scripts/read_seek_search_results.js` from the local filesystem. Pass
   its source text to Chrome DevTools `evaluate_script.function`. It returns
   all rendered `article[data-job-id]` cards, canonical detail links and the
   observed Next link in one tool call. It does not send network requests.
4. Merge new IDs into `data/seek_collection_queue.json`, deduplicating against
   existing successes and pending entries. Preserve search URL on each entry.
5. Open each queued canonical detail link normally, one at a time. Check the
   job heading has appeared; a loading page must not be treated as job data.
6. Read `scripts/read_seek_loaded_job_details.js` and pass its source text to
   `evaluate_script.function`. This obtains count AND job details in one read.
7. Accept only `valid: true`. Verify matching URL/bootstrap ID, sensible title,
   nonnegative integer count, exact visible/data volume agreement. Retain the
   evidence object and UTC timestamp. Do not infer unknown data as zero.
8. Append the returned object to `data/seek_collection.json` in an `items` array
   with `schemaVersion: 1`. Preserve older observations separately when refreshing.
   Add discovery URL and classifications derived from the advert with evidence.
9. Save after every job; update `data/seek_collection_progress.md` after each
   batch of 10: unique successes, family/state totals, failures, next queue item.
10. This collection is complete at 223 unique accepted jobs. If the user later
    requests a refresh or a larger sample, start a new dated observation and
    preserve these original snapshots.

Current additional samples:

- `data/seek_enriched_sample_2026-11-01.json`: validated Halcyon job, count 132,
  employer, Melbourne location, active status, exact posting/expiry timestamps,
  full public job description (2,117 characters). This is a refresh of one of
  the five, not job number six.
- `data/seek_fortis_discovery_2026-11-01.json`: 32 search cards plus Next link;
  these are leads, **not 32 verified numeric-count records**. Some employers
  are unrelated to Fortis. Do not interpret the search total as Fortis vacancies.

## Data fields and classification

The enriched extractor captures: ID, canonical URL, job title, employer,
location, salary as returned (possibly null), posted age, exact listedAt,
expiresAt, status/active flag, work type, SEEK classifications, description text,
count, volume band, visible band, count evidence, checkedAt and validation flag.
It supports normal `/job/ID` pages and selected-search `?jobId=ID` URLs. Prefer
normal detail URLs so the visible volume belongs unambiguously to that job.

From the description additionally annotate:

- Family: softwareIt / engineeringEce / healthNursing / tradesFieldService /
  productionLabour. Skill tags should be normalised (e.g. C++, React Native,
  CCTV, access control) while preserving original wording/evidence.
- Seniority: explicit title/description evidence, otherwise notStated.
- Required / preferred / eligibleToObtain / verify for licence, registration,
  work rights, citizenship, clearance, driver licence, qualifications,
  experience and travel. Store a short evidence excerpt, not a guessed gate.
- Separate occupation and skill clusters: security installation differs from
  guards/monitoring; experienced technicians differ from trainees.
- Duplicate advert groups: same employer/title/location/requisition should be
  flagged for review; separate SEEK IDs are separate adverts, not automatically
  separate vacancies. Keep originals and a deduplication reason.

Use a software/ECE-heavy sample with broader comparison groups. Suggested final
targets are 80 software, 70 ECE, and 50 across electronic security/trades,
nursing and labour. Treat these as adjustable sampling targets, not an estimate
of national proportions. Cover multiple states and regional areas. Prioritise
React Native, Flutter, Laravel, Drupal, embedded/firmware, robotics, controls,
electronics, CCTV and access control. Avoid filling the sample with irrelevant
keyword matches simply to hit 200.

## Authentication, limits and endpoint findings

SEEK uses `/graphql`, but we have not verified a standalone count/search API
request that works without the page. A same-origin fetch of a job page returned
403 while ordinary top-level navigation worked. `GetMatchedQualities` is about
personal skills matching. It is unrelated to the desired count request.

The inspected Australia-wide search page made GraphQL calls for `GetSalaryNudge`
and `GetBanner`; neither returned search listings or applicant counts. No
standalone job-search/count GraphQL operation was verified. Search IDs came
from rendered result cards, and counts/details from normally navigated job
pages. A same-origin fetch of a job page returned 403. This does not establish
that no private endpoint exists; it means an API-only collection path was not
verified in this browser session.

Use the proven page-data method. Do not export cookies, bearer tokens or
Cloudflare clearance tokens into files, shell commands, or the repository.
Their expiry is not established here; do not assume a 30-minute lifetime.
This workflow does not need those credentials. The user requested a one-second
pause between sequential page visits. Respect any 403/429 or persistent
challenge; do not automate challenges, rotate identities, or issue bulk API
calls.

## Dashboard integration still outstanding

The current `SampleJobRepository` has 35 static seed jobs. The existing refresh
dialog/importer updates known IDs only; it does not add new jobs. Implement a
validated new-listing JSON import (or load a checked-in JSON asset) so newly
collected records actually appear. Preserve compatibility with snapshot imports
and preserve history. Prefer exact listedAt over rounded age when available.
Do not overwrite an existing precise posting time using a rounded label.

The current `JobPosting` model already has family, region, skills, seniority and
requirements with evidence/status, plus snapshots. Missing fields that should
be retained in a collection record include exact listedAt/expiresAt, work type,
description, discovery scope, duplicate grouping and extraction validity.

Add a skills overview based on the design in `skill_market_metric_design.md`.
Show sample size, count coverage, freshness, applicant pace and eligibility
barriers. A low count alone must not be described as a hiring probability.
Fortis is documented in `jobs/fortis-security-technician-melbourne.md`.

## Completion report

Report actual accepted unique count and the paths to saved data, state/family
coverage, missing/failed counts and the dashboard integration status. Do not
claim all records are live or that application totals equal unique people.
Do not start paid services, contact employers, submit applications or publish
the research publicly as part of this collection task.
