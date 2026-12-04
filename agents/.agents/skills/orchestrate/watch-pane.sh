#!/usr/bin/env bash
# Wait on a delegated session and print one digest when something needs the orchestrator.
# Event-only: it never reports on a timer.
#
# usage: watch-pane.sh <block_id> <status_file> <report_file> [quiet_seconds] [repo] [context_reported]
# Run it as a background command. It exits with a digest on the first of:
#   REPORT WRITTEN   the report file exists
#   PANE GONE        the pane (Rex block) no longer exists
#   STATUS ALERT     the session's status file says it is blocked
#   QUIET            the pane's screen has not changed for <quiet_seconds> (default 1200)
#   CONTEXT 50 / 75  the session's context gauge passed 50% or 75%
# Alert words are looked for in the status file only: the pane shows the brief's
# own text, which names them too.
# After a CONTEXT digest, start the watcher again with <context_reported> set to
# the mark already reported (50 or 75), so the same mark is not reported twice.
set -uo pipefail

if [ $# -lt 3 ]; then
  echo "usage: $0 <block_id> <status_file> <report_file> [quiet_seconds] [repo] [context_reported]" >&2
  exit 2
fi
block=$1
status=$2
report=$3
quiet=${4:-1200}
repo=${5:-$PWD}
ctx_reported=${6:-0}

# Context percentage from the Claude Code status line in the pane, which shows
# a gauge followed by the figure ("━━╸─────── 27%"). Prints nothing when the
# pane has no such line (a pi reviewer, for example).
context_pct() {
  rex capture -b "$block" --trim 2>/dev/null | tail -8 \
    | grep -oE '(━|╸|─) [0-9]+%' | tail -1 | grep -oE '[0-9]+' || true
}

digest() {
  echo "== $1 $(date +%H:%M) =="
  echo "-- status:"
  tail -12 "$status" 2>/dev/null || echo "(no status file yet)"
  echo "-- context: $(context_pct)%"
  echo "-- panes:"
  rex block ls --json 2>/dev/null | jq -r '.blocks[] | "\(.block_id) \(.label)"' | grep -E 'impl-|review-' || true
  echo "-- watched pane, last lines:"
  rex capture -b "$block" --trim 2>/dev/null | grep -v '^[[:space:]]*$' | tail -8 || true
  echo "-- changed files: $(git -C "$repo" status --short 2>/dev/null | grep -vc '^??')"
  echo "-- last commits:"
  git -C "$repo" log --oneline -2 2>/dev/null || true
}

last_screen=""
last_change=$(date +%s)
while true; do
  if [ -f "$report" ]; then digest "REPORT WRITTEN"; exit 0; fi
  if ! rex block inspect "$block" --json >/dev/null 2>&1; then digest "PANE GONE"; exit 0; fi
  if grep -qiE 'blocked|keychain|sign-in|signing|usage limit' "$status" 2>/dev/null; then digest "STATUS ALERT"; exit 0; fi

  pct=$(context_pct)
  if [ -n "$pct" ]; then
    if [ "$pct" -ge 75 ] && [ "$ctx_reported" -lt 75 ]; then digest "CONTEXT 75"; exit 0; fi
    if [ "$pct" -ge 50 ] && [ "$ctx_reported" -lt 50 ]; then digest "CONTEXT 50"; exit 0; fi
  fi

  screen=$(rex capture -b "$block" --trim 2>/dev/null | tail -60 | cksum)
  now=$(date +%s)
  if [ "$screen" != "$last_screen" ]; then
    last_screen=$screen
    last_change=$now
  elif [ $((now - last_change)) -ge "$quiet" ]; then
    digest "QUIET"; exit 0
  fi
  sleep 30
done
