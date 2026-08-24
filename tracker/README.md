# Tracker

One markdown file per month: `tracker/YYYY-MM.md`.

## Why it lives in the repo

Claude sessions run in a fresh container that clones this repo. Anything in the
repo is therefore visible to Claude every session, with no connector, no auth,
and no setup. The tracker is also versioned, diffable, greppable, and works
offline.

Notion was the other candidate. It needs the Notion connector installed and
enabled per chat, and its contents are invisible to Claude when it isn't. See
"Mirroring to Notion" below if you still want it there.

## Usage

```bash
scripts/track.sh add -t feat "added QR scanning to the intake form"
scripts/track.sh add "asked Claude to explain the sync failure"   # tag: note
scripts/track.sh today
scripts/track.sh show 2026-08
scripts/track.sh summary 2026-08
scripts/track.sh new 2026-09        # start next month early (optional)
```

You never need to create a month file by hand — `add` creates it from
`TEMPLATE.md` on the first entry of the month.

In a Claude session, `/track` summarizes the session and logs it for you.

## Tags

| Tag | Use for |
| --- | --- |
| `feat` | new capability |
| `fix` | bug fixed |
| `chore` | setup, deps, maintenance |
| `ask` | a question you wanted answered |
| `decision` | a choice worth remembering — include the reason |
| `blocker` | something stuck |
| `learn` | something discovered about the code or tools |
| `note` | anything else (default) |

Tags are free-form; the table is the convention, not a constraint. `summary`
counts whatever tags it finds.

## Timezone

Containers run in UTC. Set `TRACKER_TZ` to your zone so entries land on the
correct local day:

```bash
export TRACKER_TZ=Europe/Zagreb
```

It is set to `Europe/Zagreb` in `.claude/settings.json`, which covers Claude
sessions. The `export` above is still needed for your own terminal — settings.json
does not reach a plain shell.

## Format contract

`scripts/track.sh` appends to the end of the file, so:

- **The `## Daily log` section must stay last** in every month file.
- Entry lines are `- HH:MM · tag — text`; day headings are `### YYYY-MM-DD (Day)`.
- `today` and `summary` parse those two shapes. Edit entries by hand if you
  must, but keep the shape or those commands go quiet.

Prose above the daily log — focus, goals, month summary — is yours to edit
freely.

## Monthly routine

On the last working day of the month, fill in `## Month summary` (shipped /
slipped / carry forward). `scripts/track.sh summary` gives you the raw counts to
write it from. Next month's file is created automatically on your first entry.

## Mirroring to Notion

Not wired up, and nothing here depends on it. If you want it:

1. Connect the Notion connector at claude.ai → Settings → Connectors, and
   enable it for the chat you're using.
2. Ask Claude to push the month file to a Notion page — the markdown maps
   cleanly onto Notion blocks.

Keep the repo file as the source of truth and treat Notion as a read-only
mirror. Two writable copies will drift.
