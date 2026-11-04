// SEEK collector that runs INSIDE a signed-in au.seek.com tab.
// It uses SEEK's own search API and the page's own jobDetails GraphQL query
// (the same request the job page makes), about one request every 2.4 seconds
// with a random gap, at most 1500 in any hour and 6000 in any 24 hours, and POSTs each job to
// scripts/seek_receiver.py (127.0.0.1:8977),
// which saves it in data/seek_jobs.db. Nothing is applied for, saved on SEEK or
// changed in the profile.
//
// Start: paste this whole file into the tab (javascript tool). It returns at
// once and keeps running in the background. Read progress with:
//   window.__seekRun            (status, counts, last error)
// Stop it with: window.__seekRun.stop = true (or the tab's "Stop collector" button)
//
// Going to another page in the tab kills the script. It covers the page with a
// "collector running, use another tab" notice, and it remembers in this
// browser's localStorage (keys "seekCollector.*", only timestamps and keyword
// names) the keywords still to do and its SEEK requests of the last hour. So:
//   window.__seekOpts = {resume: true}   carries on with the saved searches, and
// the hourly limit always counts requests made by earlier runs in this browser.
//
// New jobs come first (owner, 2026-11-04): never run refresh until the owner asks for it.
// Daily top-up of new jobs only, after the full sweep is done:  window.__seekOpts = {newOnly: true}
// Refresh counts of saved jobs instead (for applicants/day; only when the owner asks):
//   window.__seekOpts = {refresh: {minHours: 6, limit: 2000}}
// Options (set BEFORE pasting, or leave the defaults):
//   window.__seekOpts = {target: 500, keywords: [...], pageLimit: 5, delayMs: 2400, maxPerHour: 1500, maxPerDay: 6000}
// With no keywords it runs SWEEP below: every software and ECE job on SEEK, by priority.
// delayMs is the average gap; each gap is random between 0.75x and 1.25x of it.
// It never goes below 500 ms, and it grows by itself when SEEK answers slowly.
// Why these numbers: on 2026-11-02 SEEK answered "Too many requests" when about
// 2750 requests had been sent in the previous 60 minutes. 2400 an hour (the
// owner's choice) left room for the user's own browsing. SEEK was down/blocked
// afterwards and on 2026-11-03 the owner said its limits are now stricter (4 s, 900/hour).
// 2026-11-04: no 429 in ~2,400 requests at that pace; the long outage followed a
// ~8,800-request day, so now 2.4 s, 1500/hour and at most 6000 per 24 hours (owner's OK).
// If SEEK still says "too many requests", the run pauses cooldownMin minutes
// ONCE, doubles the gap and goes on; a second time it stops for good.
// A SEEK server error (5xx, e.g. 504 on 2026-11-03) is retried for about 3 hours.
(() => {
  if (window.__seekRun && window.__seekRun.status === 'running') return 'already running';
  // Default sweep, in priority order (owner, 2026-11-03: "all software jobs and all ECE jobs").
  // Each entry is one SEEK search; `q` is added to the search URL. Whole SEEK
  // subclassifications are swept (newest first), so nothing depends on keywords.
  // Ids come from SEEK's own classification list (page bundle vendor.seekUtils-*.js).
  const SWEEP = [
    ['flutter', 'keywords=flutter'], ['react native', 'keywords=react+native'],
    ['laravel', 'keywords=laravel'], ['drupal', 'keywords=drupal'],
    ['firmware', 'keywords=firmware'], ['embedded', 'keywords=embedded'],
    ['ICT: Developers/Programmers', 'classification=6281&subclassification=6287'],
    ['ICT: Engineering - Software', 'classification=6281&subclassification=6290'],
    ['ICT: Web Development & Production', 'classification=6281&subclassification=6302'],
    ['ICT: Engineering - Hardware', 'classification=6281&subclassification=6288'],
    ['Eng: Electrical/Electronic Engineering', 'classification=1209&subclassification=6028'],
    ['Eng: Systems Engineering', 'classification=1209&subclassification=6040'],
    ['ICT: Testing & Quality Assurance', 'classification=6281&subclassification=6301'],
    ['robotics', 'keywords=robotics'], ['plc', 'keywords=plc'], ['scada', 'keywords=scada'],
    ['cctv', 'keywords=cctv'],
    ['ICT: Engineering - Network', 'classification=6281&subclassification=6289'],
    ['ICT: Security', 'classification=6281&subclassification=6297'],
    ['ICT: Networks & Systems Administration', 'classification=6281&subclassification=6293'],
    ['ICT: Database Development & Administration', 'classification=6281&subclassification=6286'],
    ['ICT: Help Desk & IT Support', 'classification=6281&subclassification=6291'],
    ['Eng: Field Engineering', 'classification=1209&subclassification=6030'],
    ['Eng: Other', 'classification=1209&subclassification=6042'],
    ['Eng: Maintenance', 'classification=1209&subclassification=6032'],
    ['Eng: Project Engineering', 'classification=1209&subclassification=6038'],
    // Everything else in ICT (architects, analysts, consultants, telecoms, management…):
    // already-saved jobs are skipped, so this only fetches what the lines above missed.
    ['ICT: all', 'classification=6281'],
    // Then more new jobs near the owner's fields (owner, 2026-11-04: "we first need as many jobs data
    // as we can"): the rest of Engineering, then electricians and technicians.
    ['Eng: all', 'classification=1209'],
    ['Trades: Technicians', 'classification=1225&subclassification=6243'],
    ['Trades: Electricians', 'classification=1225&subclassification=6230'],
    // Software/ECE jobs filed under OTHER categories (owner, 2026-11-04: "get every job that fits software
    // or ECE, whatever its category ... mining fifo has ece jobs too. train driver crane operator may be too").
    // Whole categories where they cluster:
    ['Mining, Resources & Energy: all', 'classification=6058'],
    ['Science & Technology: all', 'classification=1223'],
    // Research jobs (owner, 2026-11-04: "I want research etc jobs too"): SEEK's Research & Fellowships
    // (under Education & Training) and research titles in any category.
    ['Education: Research & Fellowships', 'classification=6123&subclassification=6129'],
    ...['research engineer', 'research assistant', 'research associate', 'research fellow', 'research scientist',
      'research officer', 'postdoctoral', 'phd scholarship', 'r&d engineer', 'scientist', 'laboratory technician',
    ].map(k => [k, 'keywords=' + encodeURIComponent(k)]),
    // Then job types across every category (plain keyword search, all of Australia):
    ...[
      'software engineer', 'software developer', 'developer', 'programmer', 'embedded', 'firmware',
      'electronics', 'electronic', 'electrical engineer', 'electrical technician', 'instrumentation',
      'instrument technician', 'automation', 'control systems', 'controls', 'mechatronics', 'robotics',
      'bms', 'building management', 'cctv', 'security technician', 'access control', 'fire technician',
      'field service technician', 'service technician', 'test engineer', 'test technician',
      'calibration', 'telecommunications', 'communications technician', 'rf', 'radio technician',
      'network engineer', 'it technician', 'data centre', 'audio visual', 'solar', 'battery',
      'renewable', 'power systems', 'substation', 'high voltage', 'protection engineer', 'metering',
      'avionics', 'aircraft electrical', 'signalling', 'rail electrical', 'drone',
      // technical operating roles (control rooms, rail, cranes, plant):
      'control room operator', 'train driver', 'tram driver', 'network controller', 'crane operator',
      'plant operator', 'process technician', 'fifo technician', 'fifo electrical',
    ].map(k => [k, 'keywords=' + encodeURIComponent(k)]),
  ].map(([label, q]) => ({ label, q }));
  const opts = Object.assign({
    target: Infinity,     // stop after this many NEW jobs with a valid count
    pageLimit: 30,        // search pages per search (100 jobs each); 30 covers any subclassification
    delayMs: 2400,        // average wait between any two SEEK requests (min 500)
    maxPerHour: 1500,     // never more SEEK requests than this in any 60 minutes
    maxPerDay: 6000,      // never more SEEK requests than this in any 24 hours
    cooldownMin: 60,      // pause after one "too many requests", then go on slower
    searches: SWEEP,      // or pass keywords: [...] to search plain keywords instead
    newOnly: false,       // true: stop a search at the first page whose jobs are all saved already
                          // (newest first, so older pages were seen). For daily top-ups after a full sweep.
  }, window.__seekOpts || {});

  // Memory across runs in this browser (timestamps and keyword names only).
  const store = {
    get: k => { try { return JSON.parse(localStorage.getItem('seekCollector.' + k)); } catch { return null; } },
    set: (k, v) => { try { localStorage.setItem('seekCollector.' + k, JSON.stringify(v)); } catch { /* storage off: run without memory */ } },
  };
  if (window.__seekOpts?.keywords) opts.searches = opts.keywords.map(k => ({ label: k, q: 'keywords=' + encodeURIComponent(k) }));
  if (opts.resume) {
    const left = store.get('searchesLeft');
    if (!Array.isArray(left) || !left.length) return 'nothing to resume: start without resume';
    opts.searches = left;
  }

  const run = window.__seekRun = {
    status: 'running', startedAt: new Date().toISOString(), opts,
    keyword: null, page: 0, idsFound: 0, checked: 0, saved: 0, noCount: 0, skippedKnown: 0,
    requests: 0, lastError: null, stop: false, log: [], cooldowns: 0, waitingUntil: null,
  };
  const RECEIVER = 'http://127.0.0.1:8977';
  const sleep = ms => new Promise(r => setTimeout(r, ms));
  const note = m => { run.log.push(new Date().toISOString().slice(11, 19) + ' ' + m); if (run.log.length > 30) run.log.shift(); };
  // Pacing: a random gap around the average (no fixed rhythm), never under
  // 500 ms. If SEEK answers slowly (over 2.5 s) the gap grows 1.5x, up to 4 s,
  // and it stays there for the rest of the run. Any error still stops the run.
  const PAGE = 100;
  run.gapMs = Math.max(500, opts.delayMs);
  // nap: a long wait that still ends early when window.__seekRun.stop is set.
  const nap = async (ms, why) => {
    const end = Date.now() + ms;
    run.waitingUntil = new Date(end).toISOString(); run.waitingFor = why;
    while (!run.stop && Date.now() < end) await sleep(Math.min(5000, end - Date.now()));
    run.waitingUntil = null; run.waitingFor = null;
    if (run.stop) throw new Error('stopped by user');
  };
  let lastReq = 0;
  // Start times of SEEK requests in the last 24 hours, including earlier runs.
  const DAY = 24 * 3600e3;
  const recent = (store.get('recent') || []).concat(opts.priorRequests || [])
    .filter(t => typeof t === 'number' && t > Date.now() - DAY).sort((a, b) => a - b);
  const pace = async () => {
    const gap = run.gapMs * (0.75 + Math.random() * 0.5);
    const wait = lastReq + gap - Date.now(); if (wait > 0) await sleep(wait);
    for (;;) {
      const now = Date.now();
      while (recent.length && recent[0] < now - DAY) recent.shift();
      if (recent.length >= opts.maxPerDay) {
        const ms = recent[0] + DAY - now + 1000;
        note(`daily limit ${opts.maxPerDay} reached: waiting ${Math.ceil(ms / 60000)} min`);
        await nap(ms, 'daily limit'); continue;
      }
      const hour = recent.filter(t => t > now - 3600e3);
      if (hour.length < opts.maxPerHour) break;
      const ms = hour[0] + 3600e3 - now + 1000;
      note(`hourly limit ${opts.maxPerHour} reached: waiting ${Math.ceil(ms / 60000)} min`);
      await nap(ms, 'hourly limit');
    }
    lastReq = Date.now(); recent.push(lastReq); run.requests++;
    if (run.requests % 10 === 0) store.set('recent', recent);
  };
  // SEEK said "too many requests": pause once, then go on at half speed.
  const cooldown = async what => {
    if (run.cooldowns >= 1) throw new Error(`${what}: SEEK said "too many requests" again after a ${opts.cooldownMin} min pause: stopping. Wait at least an hour before starting again.`);
    run.cooldowns++;
    run.gapMs = Math.min(8000, run.gapMs * 2);
    note(`${what}: too many requests: pausing ${opts.cooldownMin} min, then gap ${run.gapMs} ms`);
    await nap(opts.cooldownMin * 60e3, 'too many requests');
  };
  // SEEK's server failed (500/502/503/504): not a block. On 2026-11-03 two 504s came
  // at ~4 am and ~6 am Sydney time (likely SEEK's overnight maintenance) after steady
  // pacing, and the same job loaded fine later. So wait and retry the same request:
  // 2, 5, 10 min, then every 30 min, about 3 hours in all, before stopping.
  const HICCUP_MIN = [2, 5, 10, 30, 30, 30, 30, 30, 30];
  let hiccups = 0;
  const serverHiccup = async what => {
    if (hiccups >= HICCUP_MIN.length) return false;
    const min = HICCUP_MIN[hiccups++];
    note(`${what}: SEEK server error, retrying in ${min} min (${hiccups}/${HICCUP_MIN.length})`);
    await nap(min * 60e3, 'SEEK server error');
    return true;
  };
  const isTooMany = e => e?.networkError?.statusCode === 429 || /too many requests/i.test(String(e?.message || ''));
  const slowCheck = (t0, what) => {
    const ms = Date.now() - t0;
    if (ms > 2500 && run.gapMs < 4000) { run.gapMs = Math.min(4000, Math.round(run.gapMs * 1.5)); note(`slow ${what} (${ms} ms): gap now ${run.gapMs} ms`); }
  };

  // SEEK's own jobDetails query lives in one of its script bundles. Look in the
  // page's <script> tags first: the page clears performance resource entries
  // after many requests, so those alone are not reliable.
  const findJobDoc = async () => {
    if (window.__seekJobDoc) return window.__seekJobDoc;
    const urls = [...new Set([
      ...[...document.querySelectorAll('script[src]')].map(s => s.src),
      ...performance.getEntriesByType('resource').map(e => e.name),
    ].filter(u => /\/static\/.*\.js(\?|$)/.test(u)))]
      .sort((a, b) => /\/main-/.test(b) - /\/main-/.test(a));
    for (const u of urls) {
      const t = await (await fetch(u, { cache: 'force-cache' })).text();
      const i = t.indexOf('kind:"OperationDefinition",operation:"query",name:{kind:"Name",value:"jobDetails"}');
      if (i < 0) continue;
      const s0 = t.lastIndexOf('{kind:"Document"', i);
      let d = 0, j = s0;
      for (; j < t.length; j++) { if (t[j] === '{') d++; else if (t[j] === '}' && --d === 0) break; }
      return (window.__seekJobDoc = new Function('return ' + t.slice(s0, j + 1))());
    }
    throw new Error('jobDetails query not found in page scripts: open any au.seek.com/job/... page first, then start again');
  };

  const text = html => new DOMParser().parseFromString(html || '', 'text/html').body.textContent.trim() || null;

  (async () => {
    try {
      const client = window.__APOLLO_CLIENT__;
      if (!client) throw new Error('No SEEK app on this tab: open an au.seek.com/job/... page first');
      const doc = await findJobDoc();
      const rk = Object.keys(client.extract().ROOT_QUERY || {}).join(' ');
      const visitorId = rk.match(/visitorId\\?":\\?"([0-9a-f-]{36})/)?.[1] || rk.match(/"key\\?":\\?"([0-9a-f-]{36})/)?.[1];
      if (!visitorId) throw new Error('visitor id not found on this page');
      const vars = { zone: 'anz-1', locale: 'en-AU', languageCode: 'en', countryCode: 'AU', timezone: 'Australia/Sydney',
        visitorId, sessionId: visitorId, isAuthenticated: true, enableJdvBadge: true, enableClickToReveal: true,
        enableSalaryTransparencyOptimisation: false };
      const known = new Set(await (await fetch(RECEIVER + '/known')).json());
      note('known jobs: ' + known.size);

      // Fetch one job's details (the job page's own query) and send it to the receiver.
      // Every call adds a count snapshot, so a later call on the same job measures applicants/day.
      const checkJob = async (cardId, meta) => {
        const id = 'seek-' + cardId;
        let r;
        for (;;) {
          await pace();
          const t1 = Date.now();
          try {
            r = await client.query({ query: doc, variables: { ...vars, jobId: String(cardId), jobDetailsViewedCorrelationId: crypto.randomUUID() }, fetchPolicy: 'network-only' });
          } catch (e) {
            if (isTooMany(e)) { await cooldown('job ' + cardId); continue; }
            // Apollo puts the HTTP code in networkError.statusCode or only in the message text.
            const code = e.networkError?.statusCode ?? Number(String(e.message).match(/status code (\d{3})/)?.[1] || 0);
            if (code >= 500 && await serverHiccup(`job ${cardId} HTTP ${code}`)) continue;
            throw new Error(`jobDetails ${cardId} failed${code ? ' HTTP ' + code : ''}: ${String(e.message).slice(0, 120)}: stopping`);
          }
          slowCheck(t1, 'job ' + cardId);
          hiccups = 0;
          break;
        }
        const jd = r.data?.jobDetails, job = jd?.job;
        run.checked++;
        if (!job) { note('no job data ' + cardId); return; }
        const ins = (jd.insights || []).filter(x => x.__typename === 'ApplicantCount');
        const insight = ins.length === 1 ? ins[0] : null;
        const count = insight?.count ?? null;
        const label = insight?.volumeLabel ?? null;
        const rec = {
          schemaVersion: 1, id, seekUrl: 'https://au.seek.com/job/' + cardId, title: job.title,
          employer: job.advertiser?.name ?? null, location: job.location?.label ?? null, salary: job.salary ?? null,
          listedAt: job.listedAt?.dateTimeUtc ?? null, expiresAt: job.expiresAt?.dateTimeUtc ?? null, status: job.status ?? null,
          active: job.isExpired === false && job.status === 'Active' ? true : job.isExpired === true ? false : null,
          workType: job.workTypes?.label ?? null, classifications: (job.classifications || []).map(x => x.label),
          descriptionText: text(job.content2 || job.content), abstract: job.abstract ?? null,
          bootstrapJobId: job.id, bootstrapTitle: job.title, postedAge: job.listedAt?.label ?? null,
          count, volumeLabel: label, visibleVolume: null, checkedAt: new Date().toISOString(), evidence: insight,
          jobDataKeys: Object.keys(jd), isLinkOut: job.isLinkOut ?? null,
          applyType: job.isLinkOut === true ? 'external' : job.isLinkOut === false ? 'seek' : null,
          valid: String(job.id) === String(cardId) && Number.isInteger(count) && count >= 0 && /application volume/i.test(label || ''),
          source: 'SEEK jobDetails GraphQL, queried from the signed-in tab (same query the job page uses) → ApplicantCount insight',
          ...meta,
        };
        if (!rec.valid) {
          rec.error = count !== null ? 'count/label check failed'
            : job.isLinkOut ? "Apply on the employer's site: SEEK shows no applicant count"
            : 'SEEK showed no applicant count yet';
          run.noCount++;
        }
        const pr = await fetch(RECEIVER + '/capture', { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(rec) });
        if (pr.status !== 200) throw new Error('receiver HTTP ' + pr.status + ': is scripts/seek_receiver.py running?');
        if (rec.valid) { run.saved++; note(`${meta.refresh ? 'rechecked' : 'saved'} ${cardId} ${count} ${job.title.slice(0, 40)}`); }
      };

      // Refresh mode: re-check counts of jobs already saved (for applicants/day) instead of
      // searching. The receiver picks active jobs not checked for refresh.minHours, the
      // owner's fields (ICT, Engineering) first, oldest check first.
      if (opts.refresh) {
        const { minHours = 6, limit = 2000 } = opts.refresh === true ? {} : opts.refresh;
        const due = await (await fetch(`${RECEIVER}/due?hours=${minHours}&limit=${limit}`)).json();
        note(`refresh: ${due.length} jobs due`);
        run.keyword = 'refresh';
        for (const jid of due) {
          if (run.stop || run.saved >= opts.target) break;
          run.idsFound++;
          await checkJob(jid.slice(5), { refresh: true });
        }
        opts.searches = [];
      }

      for (let ki = 0; ki < opts.searches.length; ki++) {
        const { label: kw, q } = opts.searches[ki];
        if (run.stop || run.saved >= opts.target) break;
        run.keyword = kw;
        store.set('searchesLeft', opts.searches.slice(ki));
        for (let page = 1; page <= opts.pageLimit; page++) {
          if (run.stop || run.saved >= opts.target) break;
          run.page = page;
          let sr;
          for (;;) {
            await pace();
            const t0 = Date.now();
            sr = await fetch(`/api/jobsearch/v5/search?siteKey=AU-Main&where=All+Australia&${q}&sortmode=ListedDate&page=${page}&pageSize=${PAGE}&locale=en-AU`, { credentials: 'include' });
            if (sr.status === 429) { await cooldown(`search ${kw} p${page}`); continue; }
            if (sr.status >= 500 && await serverHiccup(`search ${kw} p${page} HTTP ${sr.status}`)) continue;
            slowCheck(t0, 'search');
            if (sr.status === 200) hiccups = 0;
            break;
          }
          if (sr.status !== 200) throw new Error(`search HTTP ${sr.status} (${kw} p${page}): stopping`);
          const sj = await sr.json();
          const jobs = sj.data || [];
          if (!jobs.length) break;
          if (opts.newOnly && jobs.every(card => known.has('seek-' + card.id))) {
            note(`${kw}: page ${page} all saved already, next search`);
            break;
          }
          for (const card of jobs) {
            if (run.stop || run.saved >= opts.target) break;
            const id = 'seek-' + card.id;
            run.idsFound++;
            if (known.has(id)) { run.skippedKnown++; continue; }
            known.add(id);
            await checkJob(card.id, { discoveryUrl: `https://au.seek.com/jobs?${q}`, searchKeyword: kw, searchPage: page });
          }
          if (page * PAGE >= (sj.totalCount || 0)) break;
        }
      }
      run.status = run.stop ? 'stopped' : 'done';
      if (run.status === 'done' && !opts.refresh) store.set('searchesLeft', []);  // a refresh leaves a paused sweep's place alone
    } catch (e) {
      run.status = run.stop ? 'stopped' : 'error';
      run.lastError = String(e.message || e);
      note('ERROR ' + run.lastError);
    }
    run.finishedAt = new Date().toISOString();
    store.set('recent', recent);
  })();

  // Cover the page so nobody browses in this tab by mistake.
  try {
    document.getElementById('seek-collector-cover')?.remove();
    const cover = document.createElement('div');
    cover.id = 'seek-collector-cover';
    cover.setAttribute('role', 'status');
    cover.style.cssText = 'position:fixed;inset:0;z-index:2147483647;background:rgba(10,15,21,.9);color:#fff;display:flex;align-items:center;justify-content:center;font:16px/1.5 system-ui,sans-serif;text-align:center;padding:24px';
    cover.innerHTML = '<div style="max-width:560px"><div data-h style="font-size:22px;font-weight:700;margin-bottom:8px">Job collector is running in this tab</div>'
      + '<div>Please use a different tab for SEEK. Going to another page in this tab stops the collector.</div>'
      + '<div data-s style="margin-top:16px;font-size:14px"></div>'
      + '<button data-b style="margin-top:16px;padding:10px 18px;min-height:44px;border-radius:8px;border:0;background:#fff;color:#0f1a2a;font-size:15px;cursor:pointer">Stop collector</button></div>';
    document.body.appendChild(cover);
    const h = cover.querySelector('[data-h]'), st = cover.querySelector('[data-s]'), b = cover.querySelector('[data-b]');
    b.onclick = () => { if (run.status === 'running') run.stop = true; else cover.remove(); };
    const tick = setInterval(() => {
      const wait = run.waitingFor ? ` · paused (${run.waitingFor}) until ${new Date(run.waitingUntil).toLocaleTimeString()}` : '';
      st.textContent = `${run.saved} new jobs with applicant counts · ${run.requests} requests · searching "${run.keyword || '…'}"${wait}`;
      if (run.status !== 'running') {
        h.textContent = run.status === 'done' ? 'Job collector finished' : `Job collector ${run.status}`;
        if (run.lastError) st.textContent += ' · ' + run.lastError;
        b.textContent = 'Close'; clearInterval(tick);
      }
    }, 2000);
  } catch { /* the cover is only a convenience */ }
  return 'started';
})()
