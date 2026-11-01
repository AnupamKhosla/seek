# Job competition dashboard: research and architecture

**Research snapshot:** 31 October 2026  
**Market sample:** Australia-wide, with the original Melbourne shortlist retained
**Candidate profile in scope:** software engineer with an Electronics and Communications Engineering (ECE) degree

The Flutter app is a local shortlist explorer. Its seed ads and counts are dated snapshots, not a live feed. It now contains 35 listings: 16 originally captured around Melbourne and 19 additional examples across ACT, NSW, Queensland, South Australia, Tasmania, Victoria and Western Australia. The broader sample spans software, ECE/engineering, nursing, security and field service, apprenticeships, and labour. See [`seek-job-shortlist.md`](../seek-job-shortlist.md) for the individual ads and links.

Applicant counts remain blank for the 19 added regional examples because I did not capture a reliable count for those listings. Blank means unknown, not zero. Several posting ages came from SEEK search results; the Gallagher Mobile Developer listing showed a different age on search and detail views, so its age is flagged for a detail-page refresh. These examples widen discovery but are not a representative labour-market survey.

## What the numbers can and cannot tell us

SEEK's job page response exposed a numeric applicant count alongside the public-facing volume label for the ads checked. For example, the Senior Mobile Engineer – React Native ad showed **11 (Low)**. Other checked ads ranged from **2** for an experienced electronic security technician to **281** for a graduate registered nurse role and **985–990** for two older trainee/junior ads. These are useful signals for deciding what to inspect first, but the per-ad field's exact counting rules are not publicly documented. The app therefore says **“SEEK reports N”**, keeps the volume band and checked date, and does not label the number as qualified applicants, unique people, or probability of getting hired.

An 11-applicant result is not automatically suspicious. It can be a real snapshot for one ad, but a single count cannot be checked against another role without aligning occupation, location, seniority, posting age, application route and the time each count was observed. The two nurse examples in the shortlist also differ: one is seasonal immunisation work; the other is a graduate aged-care position. A small reported count is a prompt to check fit and requirements, not proof the role is easy to win.

SEEK's public developer API is aimed at approved recruitment integrations, with access requiring SEEK approval. The endpoint observed in the job page's own network traffic (`https://au.seek.com/graphql`) is a private front-end implementation detail, not a documented job-seeker API contract. The app does not call it directly or rely on it. If automated collection is considered later, first use a permitted, stable source and check its terms; otherwise keep manually captured, dated snapshots.

For a broader labour-market view, Jobs and Skills Australia's Employer Activity Insights publishes total, qualified and suitable applicants per vacancy, vacancy fill rates and vacancy duration from an employer survey. Those measures help explain why raw applicant totals can mislead, but they are aggregate measures and are not substitutes for a particular SEEK listing's count. JSA's 2026 Occupation Shortage List found 279 occupations (27% assessed) in national shortage; its analysis names suitability as the main shortage driver for Registered Nurses, with training also contributing. This is a useful reminder that the size of the applicant pool and the size of the suitable pool can differ substantially.

## Initial shortlist observations

The research sample is intentionally cross-category and Australia-wide. It is not a census of vacancies and search terms overlap.

| Area | Examples in the snapshot | What to check |
|---|---|---|
| Software and IT | React Native (11), Drupal/PHP (7), Laravel/PHP (91) | Seniority, stack fit, citizenship and clearance constraints |
| ECE, embedded and engineering | Hardware engineer (13), embedded medical devices (60), clean-energy embedded (112), power electronics (44) | C/C++, RTOS, PCB, test, field and production experience; some ads do not state seniority |
| Robotics and controls | Senior robotics/automation lead (48), graduate/junior controls (990) | These differ sharply in level and posting age; compare like with like |
| Nursing | Seasonal immuniser (80), graduate aged care (281) | Current registration and the role's specific clinical suitability |
| Electronic security and field service | Security technician (2), trainee security technician (985), medical equipment field service (count not shown) | Victorian installer licence eligibility, experience, driver licence, travel and application route |
| Labour | Construction labour/trade assistant (1) | Full Australian work rights; White Card is described as preferred/highly regarded |

No clearly Flutter/Dart-specific ad was found among the nine Melbourne keyword results checked. That means “no clear match in this small search”, not “there are no Flutter jobs”. Job links and the complete snapshot are in the shortlist file. The wider sample adds more job families and states but does not establish that any occupation has lower market-wide competition.

For this candidate profile, embedded software, hardware test/integration, controls, and selected field-service roles create a plausible bridge between software experience and ECE study. They are leads to assess against the actual ad, not a promise of eligibility. Low-count construction or licensed trade ads must not jump to the top solely because their number is small.

## Taxonomy and filtering model

Each concern is an independent field so the same skill or background can appear in multiple parts of the market.

1. **Job family:** Software & IT; Engineering & ECE; Health & Nursing; Trades & Field Service; Production & Labour. Families are broad navigation groups, not official occupational codes.
2. **Specialisation and skills:** Examples include mobile/React Native, Drupal/PHP, embedded firmware, PCB design, nursing/immunisation, CCTV and PLC/robotics. Keep searchable skill names as tags; a later source adapter can map synonyms to canonical skill IDs.
3. **Candidate background tags:** ECE, software engineering, IT support, embedded software, automation and field service. These indicate potentially relevant experience and are not job requirements. The dashboard keeps them separate from the job family.
4. **Seniority:** Entry/apprentice, junior, mid, senior, lead and not stated. Store the evidence basis (title, description or unstated) because title-based inference is weaker than explicit experience requirements.
5. **Eligibility requirements:** Work rights, citizenship, licence, registration, clearance, qualification, experience, driver licence and travel. Each requirement records a status (required, eligible to obtain, preferred, or verify), its wording/evidence, and its type. This avoids treating a licence as equivalent to a preferred certificate.
6. **Occupation classification:** Add an optional OSCA/ANZSCO code and classification version when records can be mapped reliably. Do not force software skill tags into one occupation code; the ABS OSCA hierarchy is an occupational classification, not a skill taxonomy.

## Architecture in the starter app

```text
lib/
  app/                         app shell and theme
  features/opportunities/
    domain/job_posting.dart    job, requirement, and snapshot models
    data/seek_job_repository.dart
                               JSON dataset source plus persisted snapshots
    presentation/
      dashboard_page.dart      search, filters, sort, summary, link opening
      widgets/                 listing cards and count badges
docs/
  job_market_dashboard_research.md
```

`JobRepository` separates the dashboard from its storage. `JobDatasetSource` loads the canonical JSON; a database source can implement the same interface later. `CompetitionSnapshot` represents one advert's reported count and source timestamp. `SkillMarketSnapshot` represents a separate aggregate for a skill, location and period. Keeping those models separate prevents a page-level count from silently becoming a labour-market statistic.

Current dashboard functions are: cross-family search; family, Australian region, seniority and eligibility filters; a count-present filter; applicant count and estimated pace sorting; requirement and background tags; per-listing count/band/date; light/dark theme selection; a visible interactive web scrollbar; and opening the source listing in the browser. Missing counts stay null and sort after numeric values. Imported refreshes and theme preference persist locally in the browser.

The refresh action gives the user a bookmarklet to run from a signed-in SEEK Australia page. It fetches tracked detail pages from that same origin, waits briefly between requests, and exports the count, visible volume band, posting age and open/closed signal as JSON. The user imports the JSON into the local dashboard; each listing retains up to 12 snapshots, and the browser stores up to 30 refresh imports. A listing with no successful detail-page response is skipped. This is a local browser workflow, not a direct request from the Flutter app and not an official SEEK integration. Use the refresh action again after roughly two days to check whether a count changed.

The activity clue handles posting age and repeated snapshots separately:

- Under one day old: label it fresh because its count can rise quickly; do not present a quiet pace as settled.
- With two count snapshots at least six hours apart: calculate the change per elapsed day; show a decrease as a possible source reset, not negative applicants.
- If the count stays unchanged for at least 18 hours: show that interval and suggest verifying that the advert is still active.
- At least two weeks old with at most 20 reported applicants: call out the low observed total and ask the user to check that the ad remains open.
- Before a second snapshot, divide the count by posting age only when the age source is not flagged as uncertain. Label it as reported applicants per day and a sorting clue, never a forecast.

The default order is lowest average applicants per day, with unknown estimates after known ones. The cards keep posting age, count, eligibility and status visible so a low count alone does not imply a good match or an open job.

## Readability and contrast

The dashboard provides light and dark palettes, body text at 16 logical pixels, supporting text at 14, an interactive persistent scrollbar, and a wider content column capped for readability. Color choices for text and key controls were calculated against WCAG 2.2 Success Criterion 1.4.3 (4.5:1 for normal text, 3:1 for large text) and 1.4.11 (3:1 for non-text UI components). Selected text/background pairs exceed the applicable minimums, including muted text, volume badges, required/preferred requirement tags, and control outlines. This is a targeted contrast calculation, not a complete WCAG audit of keyboard access, screen-reader semantics, zoom, focus order, or every rendered state.

The palette follows [Bootstrap 5.3 semantic colors](https://getbootstrap.com/docs/5.3/customize/color/),
adapted to Flutter's Material theme system. Blue marks actions and selection;
green, amber and red identify low/medium/high volume. Standard neutral surfaces,
near-black/near-white body text and simpler corners give the dashboard a familiar
application appearance. Light-mode primary blue uses Bootstrap's darker #0B5ED7
shade to give links extra contrast. The app remains a Flutter application.

Selected calculated contrast ratios from the current palette:

| Theme | Pair | Ratio |
| --- | --- | --- |
| Light | Body text / card surface | 19.83:1 |
| Dark | Body text / card surface | 14.63:1 |
| Light | Secondary text / darkest neutral surface | 6.28:1 |
| Dark | Secondary text / lightest neutral surface | 6.69:1 |
| Light | Input outline / input surface | 4.69:1 |
| Dark | Input outline / input surface | 4.81:1 |
| Light | Lowest volume-badge text contrast | 7.21:1 |
| Dark | Lowest volume-badge text contrast | 13.24:1 |

## Jobs-per-applicant ratio: planned definition

The requested measure is:

```text
jobs per applicant = comparable job count / comparable applicant count
```

This is a **jobs-per-applicant ratio**, not the mathematical golden ratio. A larger value means more jobs per reported applicant in the selected dataset. For example, 60 comparable postings and 300 applicant-events gives `60 / 300 = 0.20 postings per applicant-event` (or 5 applicant-events per posting when expressed as the inverse).

Only calculate and compare the ratio when all of these match:

- canonical skill or an explicitly defined skill bundle;
- location and geographic radius;
- start/end dates or a consistent observation window;
- job unit (unique active ads or actual vacancies), with duplicate ads removed;
- applicant unit and source definition;
- source and last-updated date.

If applicants are summed across job ads, the result is applicants **per ad** or applicant-events; the same person may have applied to multiple roles. Do not call that a count of unique job seekers unless the source can deduplicate people. If either denominator or source scope is unknown, display “not available”, not zero. Keep the inputs and scope note next to the derived value so a user can tell what it means.

The current shortlist cannot supply a valid skill ratio. It is hand-selected, has uneven posting ages, contains overlapping search results, and has per-ad counts rather than one market-wide applicant denominator. The app includes the typed `SkillMarketSnapshot` model, but does not display a computed ratio until coherent aggregate data is available.

## Data quality and user-facing rules

- Record `source`, `checkedAt`, `scopeNote`, raw count and displayed band independently.
- `null` means the source did not show a count. It must never be converted to 0.
- Do not compare counts as if they share a time window: older ads have had more time to accumulate applications.
- Do not infer applicant quality, selection likelihood or employer intent from the count.
- Keep ad freshness, candidate fit, eligibility and applicant count as separate signals. A useful ranking can later combine them, but should show the ingredients and let the user change the weighting.
- Verify regulated requirements against the advert and current regulator guidance. Victorian private security work has state licensing rules; nursing practice requires the relevant Australian registration.
- Version occupation codes and mappings. Keep the original job title and source wording for audit and correction.

## Sources

- [SEEK Developer API](https://developer.seek.com/) and [SEEK integration introduction](https://developer.seek.com/introduction): partner/recruitment integration documentation; API access requires approval.
- [SEEK Employment Index methodology](https://www.seek.com.au/content/media/EmploymentIndex/SEEK_NZ_EI_Background.pdf): an example of an aggregate index methodology that excludes duplicates and linked-out ads. It does **not** document the exact meaning of the per-listing applicant field used in this app.
- [Jobs and Skills Australia: 2026 occupation shortage findings](https://www.jobsandskills.gov.au/news/occupation-shortages-continue-ease-while-new-analysis-reveals-whats-driving-persistent-gaps): 279 occupations (27%) assessed in shortage and shortage-driver analysis.
- [Jobs and Skills Australia: Employer Activity Insights](https://www.jobsandskills.gov.au/research/employer-activity-insights) and [June 2026 release](https://www.jobsandskills.gov.au/news/occupation-shortage-report-now-available-new-look-employer-activity-insights-interactive-table): survey-based total, qualified and suitable applicants per vacancy, fill rates and vacancy duration.
- [ABS OSCA 2024](https://www.abs.gov.au/about/key-priorities/about-osca/osca-2024) and [OSCA structure](https://www.abs.gov.au/statistics/classifications/osca-occupation-standard-classification-australia/2024-version-1-0/osca-structure): current Australian occupational classification context and hierarchy.
- [Victoria Police private security eligibility and training](https://www.police.vic.gov.au/private-security-eligibility-requirements-and-training): state security licensing requirements.
- [Nursing and Midwifery Board of Australia registration standards](https://www.nursingmidwiferyboard.gov.au/Registration-Standards.aspx): nursing registration guidance.
- [WCAG 2.2 Success Criterion 1.4.3: Contrast (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum): 4.5:1 for normal text and 3:1 for large text.
- [WCAG 2.2 Success Criterion 1.4.11: Non-text Contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast): 3:1 for visual information needed to identify UI components and states.
