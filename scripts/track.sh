#!/usr/bin/env bash
# Monthly tracker CLI. Appends dated entries to tracker/YYYY-MM.md.
#
# Dates use $TRACKER_TZ (default UTC) so entries match your local day,
# not the container's. Set it in .claude/settings.json or your shell.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TRACKER_DIR="$REPO_ROOT/tracker"
TEMPLATE="$TRACKER_DIR/TEMPLATE.md"
export TZ="${TRACKER_TZ:-UTC}"

usage() {
  cat <<'USAGE'
Usage: scripts/track.sh <command> [args]

  add [-t TAG] "text"     Append an entry under today's date (default tag: note)
  new [YYYY-MM]           Create a month file from the template (default: this month)
  show [YYYY-MM]          Print a month file (default: this month)
  today                   Print today's entries only
  summary [YYYY-MM]       Count entries by tag for a month
  path [YYYY-MM]          Print the month file's path

Tags: feat fix chore ask decision blocker learn note
Examples:
  scripts/track.sh add -t feat "added QR scan to the intake form"
  scripts/track.sh add "asked Claude to explain the sync bug"
  scripts/track.sh summary 2026-08
USAGE
}

month_file() {
  local month="${1:-$(date +%Y-%m)}"
  if [[ ! "$month" =~ ^[0-9]{4}-(0[1-9]|1[0-2])$ ]]; then
    echo "error: month must be YYYY-MM with a real month, got '$month'" >&2
    exit 2
  fi
  echo "$TRACKER_DIR/$month.md"
}

ensure_month() {
  local file="$1" month
  month="$(basename "$file" .md)"
  [[ -f "$file" ]] && return 0
  if [[ ! -f "$TEMPLATE" ]]; then
    echo "error: template missing at $TEMPLATE" >&2
    exit 1
  fi
  mkdir -p "$TRACKER_DIR"
  # Pretty month name, e.g. "August 2026"; falls back to the raw value.
  local pretty
  pretty="$(date -d "${month}-01" "+%B %Y" 2>/dev/null || echo "$month")"
  sed -e "s/{{MONTH}}/$month/g" -e "s/{{MONTH_NAME}}/$pretty/g" "$TEMPLATE" > "$file"
  echo "created $file" >&2
}

cmd_add() {
  local tag="note"
  while getopts ":t:" opt; do
    case "$opt" in
      t) tag="$OPTARG" ;;
      \?) echo "error: unknown flag -$OPTARG" >&2; exit 2 ;;
      :)  echo "error: -$OPTARG needs a value" >&2; exit 2 ;;
    esac
  done
  shift $((OPTIND - 1))

  local text="$*"
  if [[ -z "${text// /}" ]]; then
    echo "error: entry text is required" >&2
    usage >&2
    exit 2
  fi

  local file today heading
  file="$(month_file)"
  ensure_month "$file"
  today="$(date +%Y-%m-%d)"
  heading="### $today ($(date +%a))"

  # Day headings are appended in order; the daily log is the last section,
  # so a plain append always lands in the right place.
  if ! grep -qxF "$heading" "$file"; then
    printf '\n%s\n' "$heading" >> "$file"
  fi
  printf -- '- %s · %s — %s\n' "$(date +%H:%M)" "$tag" "$text" >> "$file"
  echo "logged to $(basename "$file"): [$tag] $text"
}

cmd_today() {
  local file today
  file="$(month_file)"
  today="$(date +%Y-%m-%d)"
  if [[ ! -f "$file" ]]; then
    echo "no tracker file for this month yet"
    return 0
  fi
  # Print from today's heading up to the next heading (exclusive).
  awk -v d="$today" '
    $0 ~ "^### " d { inday = 1; print; next }
    inday && /^### / { exit }
    inday { print }
    END { if (!inday) print "no entries logged today" }
  ' "$file"
}

cmd_summary() {
  local file month
  file="$(month_file "${1:-}")"
  month="$(basename "$file" .md)"
  if [[ ! -f "$file" ]]; then
    echo "no tracker file for $month"
    return 0
  fi
  echo "$month — entries by tag"
  # Entry lines look like: "- HH:MM · tag — text"
  local counts total
  counts="$(awk -F' · ' '/^- [0-9][0-9]:[0-9][0-9] · / {
      split($2, parts, " — "); c[parts[1]]++
    }
    END { for (t in c) printf "%d\t%s\n", c[t], t }' "$file" | sort -rn -k1,1 -k2,2)"

  if [[ -z "$counts" ]]; then
    echo "  (no entries yet)"
  else
    while IFS=$'\t' read -r n tag; do
      printf '  %-9s %d\n' "$tag" "$n"
    done <<< "$counts"
    total="$(awk -F'\t' '{ s += $1 } END { print s+0 }' <<< "$counts")"
    printf '  %-9s %d\n' "TOTAL" "$total"
  fi
  echo "days logged: $(grep -c '^### [0-9]' "$file" || true)"
}

main() {
  local cmd="${1:-}"
  [[ $# -gt 0 ]] && shift || true
  case "$cmd" in
    add)     cmd_add "$@" ;;
    # month_file exits from its subshell, so check the status before using $f.
    new)     local f; f="$(month_file "${1:-}")" || exit $?; ensure_month "$f"; echo "$f" ;;
    show)    local f; f="$(month_file "${1:-}")" || exit $?; cat "$f" ;;
    today)   cmd_today ;;
    summary) cmd_summary "${1:-}" ;;
    path)    month_file "${1:-}" ;;
    ""|-h|--help|help) usage ;;
    *) echo "error: unknown command '$cmd'" >&2; usage >&2; exit 2 ;;
  esac
}

main "$@"
