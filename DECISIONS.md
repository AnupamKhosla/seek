# Decisions

Dated decisions, newest topics at the end. A later decision updates the old entry ("superseded …") instead
of contradicting it. Goals are in [GOALS.md](GOALS.md).

## Data store: SQLite, fed by a local receiver (2026-11-02)

- All collected jobs go into `data/seek_jobs.db` (tables `jobs`, `snapshots`; schema in `scripts/seek_db.py`).
  `scripts/seek_receiver.py` listens on `127.0.0.1:8977` (`/known`, `/capture`) and writes to it.
- The dashboard still reads `data/seek_collection.json`. Rebuild it from the database with
  `python3 scripts/export_db.py && python3 scripts/build_seek_collection.py`. Never hand-edit that JSON.
- Jobs with no applicant count (mostly "apply on the employer's site", `apply_type = 'external'`) are kept
  with `valid = 0`: SEEK has no count for them anywhere.

## Collector: runs inside the owner's signed-in SEEK tab (2026-11-02)

- `scripts/seek_api_collector.js` is pasted into an `au.seek.com/job/...` tab (Claude in Chrome javascript
  tool). It calls SEEK's search API and the page's own `jobDetails` GraphQL query, and POSTs each job to the
  receiver. Job text never passes through the agent's context, so it costs almost no tokens.
- Ruled out: the older one-page-at-a-time DOM reader (`scripts/read_seek_loaded_job_details.js`) for bulk
  work (too slow, kept for single checks); SEEK's official API (needs recruiter approval); any paid scraping
  service or API key.
- Never apply, save jobs on SEEK, change the profile, or store cookies/tokens/headers in files or chat.

## Rate limits (owner, 2026-11-02; superseded 2026-11-03)

- 2026-11-02: SEEK answered 429 "Too many requests" at about 2750 requests in 60 minutes. The owner chose
  at most 2400/hour, about one request every 1.5 s.
- **2026-11-03 (current):** SEEK's API was unavailable for a while; when it came back the owner said
  "we need to grab data slowly from them now, there seems stricter rate limits". Defaults are now **one
  request every ~4 s (random 3–5 s) and at most 900 per hour**. On the first 429 the run pauses 60 minutes
  and halves its speed; a second 429 stops it. Never restart within an hour of a 429, never run two
  collectors at once, and raise the limits only after long runs with no 429 (record the change here).

## Coverage: every software and ECE job, swept by SEEK category (owner, 2026-11-03)

- Owner: "we essentially need all software jobs and all ece jobs. but you know the priorities".
- So the collector no longer depends on keywords: its default `SWEEP` walks whole SEEK subclassifications,
  newest first (`sortmode=ListedDate`), 100 jobs per search page, skipping jobs already in the database.
  Order: priority keywords (flutter, react native, laravel, drupal, firmware, embedded) → ICT
  Developers/Programmers (6287), Engineering - Software (6290), Web Development (6302), Engineering -
  Hardware (6288) → Engineering: Electrical/Electronic (6028), Systems Engineering (6040) → ICT Testing & QA
  (6301) → robotics, plc, scada, cctv → ICT Network (6289), Security (6297), Networks & Sysadmin (6293),
  Database (6286), Help Desk (6291) → Engineering Field (6030), Other (6042), Maintenance (6032), Project
  Engineering (6038) → all of ICT (classification 6281) to catch the rest.
- Ids come from SEEK's own classification list in the page bundle `vendor.seekUtils-*.js` (6281 = ICT,
  1209 = Engineering). Size on 2026-11-03: ICT about 6,100 live ads, the chosen Engineering subcategories
  about 1,500; the largest subcategory is under 900, so 30 pages per search is enough.
- Not included: civil, mechanical, chemical and other non-ECE engineering; trades (electricians,
  technicians) beyond what earlier keyword runs already saved.
- Refresh mode for applicants/day: built 2026-11-04 (see below).

## SEEK server errors are outages, not blocks (2026-11-04)

- Owner asked whether SEEK has a total-count limit. Evidence: on 2026-11-03 the two runs stopped on HTTP 504
  after 1,264 and 1,091 requests (no fixed count), at steady ~13 requests/min (no burst), at about 4:06 am and
  6:07 am Sydney time, and the job that failed loaded fine the next morning. The only real 429 was at about
  2,750 requests in one hour (2026-11-02). The one longer outage followed a ~8,800-request day (2026-11-02).
- So 5xx errors are treated as SEEK's own overnight outages: the collector retries the same request after
  2, 5, 10 min and then every 30 min, about 3 hours in all, instead of stopping.
- Ruled out: proxies, changing IP, extra accounts, faked headers or anything else that gets around SEEK's
  controls. The evidence does not show a block, and those would put the owner's SEEK account at risk.
- Pace: superseded the same day, see "Rate limits" below.

## Rate limits raised: 1,500/hour, 6,000/day (owner, 2026-11-04)

- Supersedes the 2026-11-03 pace (4 s, 900/hour). The owner asked "how many would you do per hour" and then
  "ok continue work" to the proposal: about one request every 2.4 s, at most 1,500 in any hour (about half the
  ~2,750/hour where SEEK sent a 429) and at most 6,000 in any 24 hours (the long outage came after a
  ~8,800-request day). The collector keeps 24 hours of request times in the browser's localStorage; when it is
  started in a new browser, pass earlier requests as `priorRequests` (times in ms), e.g. from `jobs.first_seen`.

## Refresh mode for applicants/day (2026-11-04)

- GOALS.md item 4. `window.__seekOpts = {refresh: {minHours: 6, limit: 2000}}` makes the collector re-check
  saved jobs instead of searching; the receiver's `GET /due` picks active, unexpired jobs with a count that
  were last checked at least 6 hours ago, ICT and Engineering first, oldest first. Each check adds a snapshot.
- Run it only after a sweep, never alongside one: both count against the same 1,500/hour and 6,000/day.
  About 7,000 jobs have counts, so one full refresh takes more than a day at the daily cap.

## New jobs first; refresh later (owner, 2026-11-04)

- Owner: "only do new jobs. i dont want you to repeat same jobs everyday ... we first need as many jobs data
  as many we can", and the count updates for applicants/day come later.
- So: the collector only fetches jobs not saved yet (it always skipped known jobs). Refresh mode stays off
  until the owner asks for it. After the software/ECE sweep the default list goes on to all of Engineering,
  then Trades technicians and electricians. After the full sweep, daily top-ups use `{newOnly: true}`, which
  stops each search at the first page that is all saved already.

## Software/ECE jobs in every category, then stop (owner, 2026-11-04)

- SEEK had 152,688 live jobs on 2026-11-04; collecting all of them would take 24+ days at 6,000/day while ads
  expire (~30 days) and ~5,000 new ones appear daily. The owner chose instead: "get every job that fits
  software or ECE, whatever its category", including mining/FIFO and technical operating roles (their
  examples: train driver, crane operator).
- Evidence it matters: already-saved software/ECE titles sat under Trades (1,443), Mining (136),
  Manufacturing (81), Government & Defence (48), Construction (41), Healthcare and Science (19 each).
- So the default sweep ends with: all of Mining, Resources & Energy (6058) and Science & Technology (1223),
  then research jobs (owner: "I want research etc jobs too": Education > Research & Fellowships 6129 and 11
  research keyword searches), then ~58 keyword searches across all categories (software, embedded, electronics, electrical,
  instrumentation, automation, BMS, CCTV, telecoms, power, rail signalling, avionics, drones, control room,
  train/tram driver, crane and plant operator, FIFO). Known jobs are skipped, so overlap is cheap.
- When that sweep is done, collection stops. Daily `{newOnly: true}` top-ups and refresh mode run only
  when the owner asks.

## Owner's note: the limit may be about 2,690 requests (owner, 2026-11-04)

- Owner: "looks like 2690ish is limit of rate". Evidence: the 2026-11-02 429 came at about 2,750 requests in an
  hour, and on 2026-11-04 the collector froze at 2,698 requests (08:46 UTC, since its restart that morning, in
  "Mining, Resources & Energy: all" page 3). The tab then showed SEEK's "Technical error" page on every job page,
  and the collector could not restart (it needs a working job page for the jobDetails query).
- Not proven: the earlier 504 stops came at 1,264 and 1,091 requests, and the 2,698 were spread over about
  7 hours, so it is not an hourly count. Treat about 2,700 requests per run/session as a possible ceiling and
  stay well under it: after about 2,000 requests, pause and let SEEK settle (an hour or more) before resuming.
- When the job pages show "Technical error", do not retry quickly: wait 20+ minutes, then open a job page
  (try a different job ID) and resume with `{resume: true}`.
- Update 2026-11-04 09:34 UTC: after SEEK's "Technical error" outage cleared, the resumed collector got a real
  429 on its 2nd request (job-details of a new job), which fits the owner's guess of a limit around 2,700
  requests over a longer window (not the hourly count, which was low). It paused 60 minutes (until 10:34 UTC)
  and then continues at double the gap (4.8 s); a second 429 stops it. Do not restart it by hand before then.

## Burst mode: 2,600 requests an hour, then wait (owner, 2026-11-04)

- Supersedes the 1,500/hour pace. Owner: "we can simply grab 2700 items in 1 hour very quickly ... we just run for
  say 2600 items, leave 100 for me ... we stop and start after next hour window".
- Defaults now `delayMs: 250` (owner: "go upto 0.25 gap"; the script's floor, so 2,600 requests take about 11 minutes plus page time), `maxPerHour: 2600`, `maxPerDay: 6000`. The collector goes in a
  burst, hits 2,600 in any 60 minutes, waits until the oldest requests age out, and goes on by itself.
- Caveat noted: the 09:34 UTC 429 came when the previous hour's count was low, so the limit may not be a plain
  hourly one. A 429 still pauses 60 min once, and a second 429 stops the run. If a 429 comes in a burst, go back to
  1,500/hour and 2,400 ms and record it here.
