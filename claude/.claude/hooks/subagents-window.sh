#!/usr/bin/env bash
# PreToolUse hook on Bash: delegated sessions open only through launch-pane.sh,
# which puts them in the shared `subagents` window (see the orchestrate skill).
# A direct `tmux split-window` or `tmux new-window` is blocked. Only tmux at the
# start of a command is matched, so searching for or mentioning those words is fine.
# Exit 2 = block the tool call and show the message to the model.
input="$(cat)"
cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty')"
if printf '%s' "$cmd" | grep -qE '(^|[;&|(`]|\$\()[[:space:]]*tmux[[:space:]]+([^|;&]*[[:space:]])?(split-window|splitw|new-window|neww)([[:space:]]|$)'; then
  echo "Do not open tmux panes or windows directly. Launch delegated sessions with ~/.agents/skills/orchestrate/launch-pane.sh <title> <repo> '<command>', which puts them in the shared subagents window." >&2
  exit 2
fi
exit 0
