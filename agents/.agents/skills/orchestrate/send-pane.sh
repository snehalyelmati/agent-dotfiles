#!/usr/bin/env bash
# Send a message to a delegated session's pane and show that it was submitted.
#
# usage: send-pane.sh <pane_id> '<message>'
# Types the message literally, presses Enter as a separate keystroke a moment
# later, then prints the pane's last lines. Text and Enter sent in one
# `tmux send-keys` call can be taken as pasted text by the program in the pane,
# so the Enter never submits and the message sits in the input box.
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: $0 <pane_id> '<message>'" >&2
  exit 2
fi
pane=$1
message=$2

tmux list-panes -a -F '#{pane_id}' | grep -qx "$pane" || { echo "no such pane: $pane" >&2; exit 1; }

tmux send-keys -t "$pane" -l "$message"
sleep 1.5
tmux send-keys -t "$pane" Enter
sleep 4
# The caller reads this: the input box should be empty and the session working.
tmux capture-pane -p -t "$pane" | grep -v '^[[:space:]]*$' | tail -8
