# Skills and competition metrics — design requiring further research

The goal is to compare accessible opportunities for a software engineer with
an ECE degree. This document defines a transparent starting model, not a
validated estimate of hiring chances or an empirical applicant-overlap model.

## Show measured sample signals first

Group comparable adverts by occupation/skill bundle, seniority, geography,
work rights/licence gates, posting window and capture window. A nursing
registration gate differs from software experience; do not merge them into
one actionable pool. Separate mandatory gates from trainable/preferred skills.

For each group show number of unique sampled adverts, unknown count coverage,
sum/median/IQR of observed counts, median applicants/day, freshness, and common
eligibility requirements. Use measured count deltas when available. Show
first-day listings separately because their counts have had little exposure.
Present these as sample comparisons, not occupation-wide totals.

For skill discovery show co-occurring skill bundles and gates. For example:
"CCTV + access control + network troubleshooting" can be a relevant bundle;
driver licence, Victorian installer endorsement eligibility and prior field
experience must remain visible beside its apparent competition advantage.

## Why 70–80% overlap cannot simply adjust the denominator

Counts A_i are applications per advert. Their sum S counts applications, not
distinct people. If U is the number of distinct applicants across n adverts,
then only these bounds follow without person-level overlap data:

`max(A_i) <= U <= sum(A_i)`

Consequently, when counts are complete and nonzero, jobs per distinct applicant
could lie between `n / sum(A_i)` and `n / max(A_i)`. These bounds can be very
wide. Incomplete counts make even those bounds incomplete for the whole group.

"80% the same applicants" needs a definition: pairwise overlap, a shared core
across every advert, and mean applications/person are different assumptions.
The counts alone cannot identify any of them. No evidence gathered so far
supports a universal 70–80% nursing overlap. Do not apply it as a fact.

## Optional, explicitly assumed overlap scenarios

One coherent scenario is a common core of C people who applied to every job,
with all remaining applicants unique to each advert:

`C = p * min(A_i)`
`U_scenario = sum(A_i) - (n - 1) * C`
`ratio_scenario = n / U_scenario`

Here p is the assumed fraction of the smallest applicant pool shared across
ALL adverts. It is not a measured pairwise overlap percentage. Fractional
values are model expectations, not literal fractional people.

Example: 100 adverts with 100 applications each. With p=0, U=10,000 and ratio
0.01. With p=0.7, U=3,070 and ratio≈0.0326. With p=0.8, U=2,080 and
ratio≈0.0481. With p=1, U=100 and ratio=1. These values depend on the shared-core
assumption; other overlap structures give different results.

An alternative assumption uses average applications per person m:
`U_scenario = S / m`, constrained by `max(A_i) <= U_scenario <= S`.
This is easier to explain, but m still needs independent empirical evidence.
Do not combine these two models without defining a consistent joint model.

## Interpretation and research still needed

Adverts may represent multiple vacancies or repeated/reposted vacancies.
Applicants may be ineligible, inactive, outside the geographic pool, or counted
under undocumented SEEK rules. Therefore even a corrected jobs/person ratio
is not probability of getting hired. More jobs per applicant would be favourable
only under the model's other assumptions and within comparable groups.

Before implementing a headline "golden ratio", research primary sources on
applications/person by occupation and window, applicant overlap, reposting and
vacancies per advert. Record population, geography, year, platform and sampling
limits for each source. Prefer observed overlap from consented aggregate data
where available; do not identify or track other job seekers. Until evidence
exists, use labelled scenarios with sensitivity ranges and observed sample
metrics, and leave empirical overlap unknown. No literature review has been
completed in this task; the formulas above are explicit set-counting models.
