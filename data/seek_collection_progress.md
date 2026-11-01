# SEEK 200-job collection progress

**Target status:** reached — 223 unique jobs with validated numeric applicant counts (target 200).
**Capture date:** 1 November 2026 (UTC timestamps retained per record).
**Refreshes:** 4 of the initial 5 IDs were rechecked; refreshes are not counted as new jobs. The original capture file is preserved.
**Unresolved attempted pages without a valid count/band:** 72 failure records. The original batches preserve retry history; these are not included in the accepted total.
**Distinct discovered leads still without a verified count:** 164 IDs; search-card leads are not count successes.
**Advert status:** {'True': 223} (string keys: true/false/None). Median reported applicant count: 84.
**SEEK volume bands:** {'Medium application volume': 118, 'High application volume': 76, 'Low application volume': 29}.

## Family coverage

- `engineeringEce`: 35
- `healthNursing`: 5
- `productionLabour`: 18
- `softwareIt`: 130
- `tradesFieldService`: 35

## State coverage

- `ACT`: 11
- `NSW`: 46
- `QLD`: 35
- `SA`: 9
- `TAS`: 1
- `VIC`: 99
- `WA`: 22

## API finding

Inspected search-page GraphQL traffic included `GetSalaryNudge` and `GetBanner`; neither returned listings or applicant counts. No standalone listing/count operation was verified. IDs came from rendered result cards, and public detail fields/counts came from normally navigated job pages. A same-origin fetch to a job detail page returned HTTP 403. This documents the observed session, not proof that no private endpoint exists. No browser credentials or Cloudflare tokens are included.

## Data and limitations

- Canonical observations: `data/seek_collection.json`.
- Missing/invalid-count attempts: `data/seek_collection_failures.json`.
- Search leads and per-batch evidence remain in adjacent `seek_*search*.json` and `seek_*verified*.json` files.
- `skillMentions` preserves short advert excerpts but does not distinguish required from preferred. `eligibilityMentions` also needs manual review before a condition is called mandatory.
- Family tags are inferred from title/classification keywords and should be reviewed for ambiguous roles.
- This is a convenience sample from selected SEEK queries, not a representative count of Australian vacancies.
- Counts are time-sensitive, may not represent distinct or qualified applicants, and are not interview or offer probabilities.
- Existing dashboard import updates known IDs only. This dataset is separate and is not yet integrated into dashboard state.
