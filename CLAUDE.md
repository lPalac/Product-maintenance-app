# Product-maintenance-app

Recycling / product-maintenance app. Early stage — the stack is not fixed yet.

## Project facts

<!-- Keep this section accurate. It is the first thing Claude reads each session,
     and a stale fact here costs more than a missing one. -->

- **Stack:** _not chosen yet — fill in once decided_
- **Run locally:** _TBD_
- **Tests:** _TBD_
- **Lint / format:** _TBD_

## Monthly tracker

This repo tracks day-to-day work in `tracker/YYYY-MM.md`. The tracker lives in
the repo on purpose: every Claude session clones this repo, so the tracker is
always visible without any connector or integration.

**At the start of a session,** read the current month's file to see recent
context:

```bash
scripts/track.sh show          # whole month
scripts/track.sh today         # just today
scripts/track.sh summary       # entries by tag
```

**At the end of any session that produced real work,** log it:

```bash
scripts/track.sh add -t feat "added QR scanning to the intake form"
```

Or run `/track` and Claude will summarize the session and log it.

Rules:
- Always write entries through `scripts/track.sh`, never by editing
  `tracker/*.md` directly — the script keeps the format consistent so
  `summary` and `today` keep working.
- The daily log must stay the **last** section of a month file. The script
  appends to the end of the file.
- Set `TRACKER_TZ` (e.g. `Europe/Zagreb`) so entries land on your local day.
  Sessions run in UTC containers.

## Working agreements

- Prefer small, verifiable changes. Run whatever checks exist before saying
  something works.
- When a decision is made that would be expensive to rediscover (a library
  choice, a schema shape, a tradeoff), log it with `-t decision` and include
  the reason, not just the choice.
- Don't add dependencies without saying why in the same change.
