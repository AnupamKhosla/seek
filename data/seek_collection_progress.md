# SEEK job collection progress

**Collection status:** 6154 unique jobs with validated numeric applicant counts. The original 200-job target was exceeded; the dataset now includes 50 additional hands-on installation, field-service, testing and equipment-assembly listings.
**Latest capture date:** 2026-11-03 (UTC timestamps retained per record).
**Refreshes:** 4 of the initial 5 IDs were rechecked; refreshes are not counted as new jobs. The original capture file is preserved.
**Jobs without an applicant count:** 3016. These are not errors: most are "apply on the employer's site" adverts, for which SEEK never shows a count. They are listed in `data/seek_collection_failures.json` with the reason, and are not in the total above.
**Distinct discovered leads still without a verified count:** 114 IDs; search-card leads are not count successes.
**Advert status:** {'True': 6153, 'False': 1} (string keys: true/false/None). Median reported applicant count: 37.5.
**SEEK volume bands:** {'Medium application volume': 3165, 'Low application volume': 1958, 'High application volume': 1031}.

## Family coverage

- `engineeringEce`: 716
- `healthNursing`: 702
- `productionLabour`: 1600
- `softwareIt`: 1145
- `tradesFieldService`: 1991

## Hands-on installation and field-service supplement

- `audio-visual-technician-jobs` search sample: 7 validated active listings
- `cctv-technician-jobs` search sample: 6 validated active listings
- `data-cabling-technician-jobs` search sample: 7 validated active listings
- `fire-alarm-technician-jobs` search sample: 20 validated active listings
- `instrumentation-technician-jobs` search sample: 10 validated active listings

## State coverage

- `ACT`: 222
- `NSW`: 1877
- `NT`: 63
- `QLD`: 1473
- `SA`: 424
- `TAS`: 66
- `VIC`: 1231
- `WA`: 798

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
- The Flutter dashboard loads this canonical JSON dataset. Batch files are the auditable source observations; run the builder to add new unique IDs.
