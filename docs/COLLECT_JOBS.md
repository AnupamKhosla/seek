# Collect more SEEK jobs: step by step

Written so any model (including small ones) can follow it exactly. Do the steps in order.
Do not invent other methods. If a step fails twice, stop and report the exact error.
Read [../GOALS.md](../GOALS.md) and [../DECISIONS.md](../DECISIONS.md) first: they say what to collect and why.

## What this does

A script runs inside the user's signed-in SEEK tab in Chrome. It uses SEEK's own search
API and the job-details query the job page itself makes, **about one request every 2.4 seconds,
never more than 2600 in any hour (a burst at ~0.25 s, then it waits for the next hour) and 6000 in any 24 hours** (a random gap). SEEK's limits got stricter after 2026-11-02
(see DECISIONS.md "Rate limits"). With no options it sweeps **every software (ICT) and ECE job on
SEEK by priority** (the `SWEEP` list in the script), skipping jobs already saved. It
sends each job to a small receiver on this Mac, which saves it in the SQLite database
`data/seek_jobs.db` (tables `jobs` and `snapshots`; see `scripts/seek_db.py`).
The job text never passes through your context, so you can collect hundreds of jobs cheaply.

## Never

- Never apply for a job, save a job on SEEK, or change the user's SEEK profile.
- Never raise `maxPerHour` above 2600, `maxPerDay` above 6000 or set `delayMs` under 250 unless DECISIONS.md says the owner allowed it; never run two collectors at once
  (that doubles the rate), retry in a burst, or try to get around a block.
- On "too many requests" (429) the script pauses 60 minutes ONCE, doubles its gap and goes on;
  a second one stops it. On 403, a security check or a login page it stops at once. When it has
  stopped, report it and wait for the user; never restart it within an hour of a 429. The gap
  also grows by itself when SEEK answers slowly; never reset it during a run.
- Owner's note (2026-11-04): "looks like 2690ish is limit of rate". The collector froze at 2,698 requests and SEEK
  then showed "Technical error" on every job page. Not proven, but treat about 2,700 requests in one run as a
  possible ceiling: after about 2,000, pause an hour or more. On "Technical error" pages wait 20+ minutes, open a
  different job page, then resume with `{resume: true}` (see DECISIONS.md).
- Never put cookies, tokens or request headers in files or in chat.
- Never edit `data/seek_collection.json` by hand. The builder writes it.

## Steps

1. **Start the receiver** (from the `seek_flutter` folder). Check first that it is not running:
   `curl -s 127.0.0.1:8977/known | head -c 50`. If that prints nothing, start it in the background:
   `nohup python3 scripts/seek_receiver.py > /tmp/seek_receiver.log 2>&1 &`
2. **Open a SEEK job page** in Chrome, e.g. `https://au.seek.com/job/95606741`.
   The user must be signed in (a letter avatar at the top right). Wait 3 seconds.
3. **Allow local access once.** The first time, Chrome may ask whether au.seek.com may
   access apps on this device. The user must click Allow. If a fetch to 127.0.0.1 hangs,
   that prompt is waiting: ask the user.
4. **Choose options** (optional; normally use none, so it runs the full priority sweep):
   `window.__seekOpts = {target: 200, keywords: ['flutter', 'firmware'], pageLimit: 5}`
   `target` = how many NEW jobs with an applicant count to save. Defaults are in the script.
5. **Start it** with this one line in the tab (javascript tool); the receiver serves the current
   `scripts/seek_api_collector.js`, so you never paste the file:
   `(0, eval)(await (await fetch('http://127.0.0.1:8977/collector.js')).text())`
   It returns `started` at once and keeps running. A SEEK server error (500–504) is retried by
   itself (2, 5, 10 min, then every 30 min, about 3 hours). SEEK's servers seem to have
   overnight outages around 4–6 am Sydney time; that is not a block. If it still stops,
   `{resume: true}` (below) carries on safely.
6. **Check progress** every few minutes (never more than once a minute) with:
   `const {opts, log, ...s} = window.__seekRun; ({...s, last: log.slice(-3)})`
   `status` is `running`, `done`, `stopped` or `error` (see `lastError`). While it pauses,
   `waitingFor` says why (`hourly limit` or `too many requests`) and `waitingUntil` says when
   it goes on by itself: that is normal, leave it alone.
   Stop early with `window.__seekRun.stop = true`.
   Do not navigate that tab while it runs: navigation kills the script. The script covers the
   page with a "Job collector is running in this tab" notice so people use another tab.
   **If the tab was navigated or closed:** open any `au.seek.com/job/...` page in a new tab and
   run `window.__seekOpts = {resume: true}` followed by the script. It carries on with the
   searches it had left (saved in that browser's localStorage) and its hourly limit still counts
   the requests the stopped run made in the last hour.
7. **When it is done**, from the `seek_flutter` folder:
   `python3 scripts/export_db.py && python3 scripts/build_seek_collection.py`
   The first rewrites the single file `data/seek_db_export.json` from the database; the
   second rebuilds `data/seek_collection.json`, the shortlist and the progress report.
   Quick look at the data: `sqlite3 data/seek_jobs.db "select apply_type, valid, count(*) from jobs group by 1,2"`
8. **Report**: jobs saved, jobs with no count, the batch file name, and any error.

## Good to know

- Many jobs (often half) have **no applicant count on SEEK at all**. Almost always these are
  "apply on the employer's website" ads (`apply_type = 'external'`, the button says "Apply"
  with an arrow, not "Quick apply"): SEEK never sees those applications, so there is no count
  on the page or in any API. They are kept in the database with `valid = 0`. Normal, not a bug.
- The receiver's `/known` list makes the script skip jobs already in the database or in
  the older `data/seek_*.json` batch files.
- **New jobs first (owner, 2026-11-04).** The collector only fetches jobs that are not saved yet. Do not
  run refresh mode until the owner asks for it: the goal now is as many different jobs as possible.
- **Daily top-up of new jobs (only when the owner asks; after the full sweep, collection stops):** run `window.__seekOpts = {newOnly: true}`
  and the start line. Each search stops at the first page whose jobs are all saved already (results are
  newest first), so a top-up costs only a few hundred requests a day.
- **Refresh mode (applicants/day), only when the owner asks:** after a sweep has finished (never alongside one: they share the
  hourly and daily limits), run `window.__seekOpts = {refresh: {minHours: 6, limit: 2000}}` and then the
  start line from step 5. It re-checks saved jobs that are still active and were last checked at least
  6 hours ago, ICT and Engineering first (receiver `GET /due`). Each check adds a row to `snapshots`, so
  two checks of a job give its measured applicants per day. A refresh does not touch a paused sweep's
  saved place. The receiver must be the 2026-11-04 version or newer (it has `/due`): if `/due` returns
  404, stop the old receiver and start it again (step 1), but only while no collector is running.
- If the script says `jobDetails query not found`, the tab is not on a SEEK page: do step 2 again.
- The older one-page-at-a-time reader is `scripts/read_seek_loaded_job_details.js`
  (fixed 2026-11-02: SEEK now names the cached entry `jobDetails:{"id":"…"}`).
  Use it only to double-check a single job by hand.
