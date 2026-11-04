# Goals

Set by the owner. Add or change a goal only when the owner states it. Dated decisions are in
[DECISIONS.md](DECISIONS.md); how to collect jobs is in [docs/COLLECT_JOBS.md](docs/COLLECT_JOBS.md).

1. **Find where the owner can get hired.** The owner is a software engineer with an ECE (Electronics and
   Communications Engineering) degree in Australia. The app compares real SEEK adverts by how much
   competition they get (SEEK's applicant count, applicants per day) and what they require (licences,
   citizenship, clearance, experience), so the owner can see which jobs and skills are worth chasing.
2. **Have the whole market for the owner's fields, not a sample** (owner, 2026-11-03: "we essentially need
   all software jobs and all ece jobs"). Every live software/IT job and every ECE job on SEEK Australia,
   **whatever category SEEK files it under** (owner, 2026-11-04: "get every job that fits software or ECE,
   whatever its category ... mining fifo has ece jobs too. train driver crane operator may be too"): mining
   and FIFO, defence, manufacturing, medical devices, and technical operating roles (control rooms, rail,
   cranes, plant). Not all 152,000 SEEK jobs: "after we have all data from seek we stop".
3. **Priority order inside that**, from the project's first brief: React Native, Flutter, Laravel, Drupal,
   firmware, embedded systems, robotics, controls/PLC/SCADA, security cameras (CCTV) and installation; then the
   rest of software and ECE. Nursing, trades and labour are kept only as comparisons.
4. **Track competition over time.** Re-check counts of known jobs later (at least 6 hours apart) to measure
   applicants per day, not just a single snapshot.
5. **Be honest about the numbers.** A SEEK count is applications to one advert, not unique or qualified
   people and not a hiring chance. Missing counts stay unknown, never zero.
6. **Cost nothing and stay polite to SEEK.** Collect in the owner's own signed-in browser, slowly, inside
   SEEK's rate limits; never apply, save jobs or change the profile.
