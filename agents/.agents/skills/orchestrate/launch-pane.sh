#!/usr/bin/env bash
# Launch a delegated session as a pane (a Rex block) in the shared `subagents`
# tab of the current Rex session. Creates the tab if missing. Prints the block id.
#
# usage: launch-pane.sh <title> <repo> '<command>'
# The command is one string, run by sh in the pane, so "$(cat brief.md)"
# inside it expands there and reaches the program as a single argument.
set -euo pipefail

if [ $# -ne 3 ]; then
  echo "usage: $0 <title> <repo> '<command>'" >&2
  exit 2
fi
title=$1
repo=$2
cmd=$3

[ -n "${REX_BLOCK:-}" ] || { echo "not inside a Rex terminal" >&2; exit 1; }

win=$(rex window ls --json | jq -r '[.windows[] | select(.label=="subagents")][0].window_id // empty')

if [ -z "$win" ]; then
  block=$(rex window new subagents -c "$repo" --focus=false --json -- sh -c "$cmd" | jq -er '.block_ids[0]')
  # The tab has no other pane yet, so it is safe to name the block afterwards.
  rex block rename "$block" "$title" >/dev/null
  # Mute the new tab so agent notifications don't fire; Rex keeps mute per tab.
  win=$(rex window ls --json | jq -r '[.windows[] | select(.label=="subagents")][0].window_id')
  rex do client.tab.mute muted=true window_id="$win" >/dev/null || true
else
  # Rex has no tiled layout: split the largest pane along its longer side,
  # which keeps the panes as even as halving allows. rect is [x, y, w, h].
  read -r anchor dir < <(rex session inspect --json | jq -r --arg w "$win" '
    [.windows[] | select(.window_id==$w) | .layers[0].layout
     | .. | objects | select(has("block_id") and has("rect"))]
    | min_by(-(.rect[2] * .rect[3]))   # first of the largest on a tie; max_by takes the last
    | "\(.block_id) \(if .rect[2] >= .rect[3] then "right" else "below" end)"')
  block=$(rex split -w "$win" -b "$anchor" --split="$dir" --label "$title" --focus=false -c "$repo" --json -- sh -c "$cmd" \
    | jq -er '.block_ids[0]')
fi

[ -n "$block" ] || { echo "failed to create pane" >&2; exit 1; }
# A Rex label belongs to Rex: the program in the pane (claude, pi) cannot rename it.
echo "$block"
