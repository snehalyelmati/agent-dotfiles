#!/usr/bin/env bash
# Send a message to a delegated session's pane (a Rex block) and show that it was submitted.
#
# usage: send-pane.sh <block_id> '<message>'
# Types the message literally, presses Enter as a separate keystroke a moment
# later, then prints the pane's last lines. Text and Enter sent together can be
# taken as pasted text by the program in the pane, so the Enter never submits
# and the message sits in the input box.
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: $0 <block_id> '<message>'" >&2
  exit 2
fi
block=$1
message=$2

rex block inspect "$block" --json >/dev/null 2>&1 || { echo "no such pane: $block" >&2; exit 1; }

rex send -b "$block" "$message"
sleep 1.5
rex send-key -b "$block" enter
sleep 4
# The caller reads this: the input box should be empty and the session working.
rex capture -b "$block" --trim | grep -v '^[[:space:]]*$' | tail -8
