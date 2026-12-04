#!/usr/bin/env bash
# PreToolUse hook on Bash: delegated sessions open only through launch-pane.sh,
# which puts them in the shared `subagents` tab (see the orchestrate skill).
# A direct `rex split`, `rex run` or `rex window new` that starts claude or pi is
# blocked. Only rex at the start of a command is matched, and other rex panes
# (a shell, a dev server, a diff) are fine.
# Exit 2 = block the tool call and show the message to the model.
input="$(cat)"
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty')"
if printf '%s' "$cmd" | grep -qE '(^|[;&|(`]|\$\()[[:space:]]*rex[[:space:]]+([^|;&]*[[:space:]])?(split|run|window[[:space:]]+new)[[:space:]][^|;&]*(^|[[:space:]"'"'"'])(claude|pi)([[:space:]"'"'"']|$)'; then
  echo "Do not open agent panes or tabs directly. Launch delegated sessions with ~/.agents/skills/orchestrate/launch-pane.sh <title> <repo> '<command>', which puts them in the shared subagents tab." >&2
  exit 2
fi
exit 0
