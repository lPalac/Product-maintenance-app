---
description: Log this session's work to the monthly tracker
---

Log what we did in this session to the monthly tracker.

Steps:

1. Run `scripts/track.sh today` to see what is already logged — do not duplicate
   entries that are already there.
2. Review this session's actual work: files changed, decisions made, questions
   the user asked, anything that blocked us.
3. For each distinct item, run:
   `scripts/track.sh add -t <tag> "<one line, past tense>"`

Tags: `feat` (new capability), `fix` (bug fixed), `chore` (setup/maintenance),
`ask` (a question the user wanted answered), `decision` (a choice worth
remembering, with the reason), `blocker` (something stuck), `learn` (something
discovered about the codebase or tools), `note` (anything else).

Rules:
- One line per item, specific enough to be useful in a month. Write
  "fixed duplicate rows in the maintenance history query", not "fixed a bug".
- 1–5 entries for a normal session. Do not log every file edit.
- If `$ARGUMENTS` is non-empty, log exactly that instead of inferring.
- Never edit `tracker/*.md` by hand — always go through the script so the
  format stays consistent.

Finish by showing the user the output of `scripts/track.sh today`.
