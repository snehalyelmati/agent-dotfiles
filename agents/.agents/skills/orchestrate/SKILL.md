---
name: orchestrate
description: Run a multi-slice implementation from this thread as orchestrator, with implementers and reviewers in separate agent sessions in Rex panes. Use when the user asks to orchestrate, to use subagents for implementation with review, or names a model for implementers or reviewers.
---

The orchestrator plans with the user, splits the work into levels of parallel lanes, delegates each lane with a pre-approved brief, waits on report files, runs the checks, and commits. It does not implement in its own context, except a trivial change (docs, wording, comments or a single config value, with no change in behaviour), which it makes itself with no implementer and no review loop.

There is no sub-orchestrator. The main thread briefs implementers directly and keeps the project's status file (`~/.agents/status/<repo>.md`, format in `~/.agents/instructions/status-format.md`) current, so a fresh main thread can take over from it when the owner moves to a new session.

## Levels and lanes

- Size the process to the risk before planning levels. Light work (UI, styling, copy, with the design already agreed) is one slice for one implementer, validated and reviewed as a whole. Anything touching data, persistence, security or a public contract gets the full process of levels and lanes. Tell the owner how long the chosen process will take before starting.
- A level is a set of lanes that do not depend on each other. Anything that needs a level's result goes in the next level. Write the levels and their slices into the status file before launching anything.
- At most three lanes in a level. Lanes must not share build output: all lanes share one checkout, so two lanes that build into the same folder or serve on the same port break each other's test runs. Split along build units (Rust, frontend, website, or separate crates), or within one unit give each lane its own output folder and port and name them in its brief.
- At most one Rust lane per level, so there is never more than one Rust build at a time. End-to-end runs stay one at a time.
- Each lane gets its own brief, report and commit, and each brief names the other lanes' paths as off limits.
- Batch small related changes into one slice with one review.

## Layout

- Orchestration runs inside a Rex terminal (`$REX_BLOCK` is set). A pane is a Rex block and a tab is a Rex window; block ids look like `block:01a2…`.
- All delegated sessions run as panes in one tab named `subagents`, shared by every orchestrator in the Rex session. Launch each one with `~/.agents/skills/orchestrate/launch-pane.sh <title> <repo> '<command>'` (the command as one single-quoted string, so `"$(cat …)"` expands in the pane), which finds or creates the tab, adds the pane without taking focus, labels it, and prints the block id. Rex has no tiled layout, so the launcher splits the largest pane along its longer side, which keeps panes within a factor of two of each other. Never call `rex split`, `rex run` or `rex window new` with an agent yourself: a pane in the orchestrator's tab is a bug, and a hook blocks it.
- Every pane is named for its role, level and slice, and the name stays for the pane's life: `impl-<level>-<slice>` (`impl-L1-B2`), `review-<level>-<slice>-rN` (`review-L1-B2-r1`). The launcher sets it as the block's Rex label, which the program in the pane cannot change; a pane you did not launch but now manage gets the same treatment (`rex block rename <block_id> <name>`).
- Keep the printed block id and target the pane by id only. When a level is committed, close every pane of that level with `rex block close <block_id>…`. A fresh main thread may close the panes of its own stream's finished levels even though it did not launch them; any other pane is never killed without asking the user. The tab needs no cleanup, Rex removes it when its last pane closes.
- Every delegated session writes its report to the orchestrator's absolute scratchpad path, `report-<role>-<slice>-rN.tmp` (`role` is `impl` or `review`), and renames it to `.md` as its last action. The orchestrator deletes any stale report before launching and reads the pane only to diagnose a stall.
- One implementer pane per lane. It lives until its lane is committed, unless it is replaced under "Implementer size" below. Each review round is a fresh reviewer; never send a new review into an old session.
- Send every message to a running session with `~/.agents/skills/orchestrate/send-pane.sh <block_id> '<message>'`, never by sending the text and Enter in one call: text and Enter sent together can be taken as pasted text, so the Enter does not submit and the message sits in the input box. The script types the text, presses Enter separately, and prints the pane's last lines; read them and confirm the input box is empty and the session is working. A message is not delivered until you have seen that. Keep the message short and on one line, since a line break submits early, and put the detail in a file it names. A message sent to a session in the middle of a turn is queued until that turn ends: ask for a one-line acknowledgement in its status file and confirm it arrived.
- Findings go back to the implementer as a file: write `<scratchpad>/findings-<slice>-rN.md` with a decision per finding (fix, defer, reject), then `send-pane.sh <impl_block_id> 'Read <path>, apply each decision, then report as before to <scratchpad>/report-impl-<slice>-rN.tmp, mv to .md last'`.

## Waiting

- Wait on each delegated session with one watcher, run as a background command: `~/.agents/skills/orchestrate/watch-pane.sh <block_id> <status_file> <report_file> [quiet_seconds] [repo] [context_reported]`. It is event-only and exits with one digest on the first of: the report is written, the pane is gone, the session's status file says blocked, the pane's screen has not changed for 20 minutes, or the session's context passes 50% or 75%.
- Do not check on a timer and do not write timed progress notes. Progress lives in the project's status file; update it when a slice changes state.
- After a context digest, start the watcher again with `context_reported` set to the mark just reported, so it is not reported twice.
- A prompt the brief covers: answer it in the pane. Anything else, or a quiet pane: tell the user, leave the session running.

## Implementer size

- Over 50% context when findings arrive, and the findings are significant (any major finding, or fixes that span more than one file): launch a fresh implementer to apply them, briefed with the findings file and the diff, and close the old pane.
- Over 50% with small findings: the same implementer fixes them.
- 75% at any time: tell it to finish its current step and write a short hand-over to the scratchpad, then launch a fresh implementer from that hand-over.

## Implementer

```
launch-pane.sh impl-<level>-<slice> <repo> 'claude --model opus --effort high --permission-mode auto "$(cat <scratchpad>/task-<slice>.md)"'
```

The task file is the brief (template below). The model and effort come from the Model roster's implementation row; always pass `--effort`, since a session without it runs at the harness default. The Agent tool's model override is not honoured from a Fable session, hence a separate session.

## Reviewer

```
launch-pane.sh review-<level>-<slice>-rN <repo> 'pi -p --provider openai-codex --model <newest astra id>:high --name review-<slice>-rN "$(cat <scratchpad>/review-<slice>-rN.md)"'
```

Model from the roster's code-review row, on a different vendor from the implementer, using the newest Astra id pi lists (`pi --list-models astra`); the `openai-codex` provider is the Codex subscription, not the OpenAI API. `-p` runs non-interactively, so the pane exits once the report is written. The brief names the fixed point (commit or `HEAD` plus uncommitted tree), the exact `git diff <fixed point>` to review limited to the lane's files, the files in scope, asks for the `code-review` skill, and names the report file. A follow-up review of a fix is a new session with a brief scoped to the findings it checks. If a reviewer pane exits with no report, run its command by hand to see why; on a usage limit, use the roster's fallback in a fresh session (`claude --model opus --effort high --permission-mode auto`) and say so in the report.

## Brief template

```
The plan is already approved by the owner. Do not present a plan or wait; start implementing.
Report deviations in your final report. Stop only for destructive actions or a change to a documented decision.

Goal: <one sentence>
Scope: <files or crates in scope; what is out of scope, including the other lanes' paths>
Fixed point: <commit>; branch <name>; work in the main checkout, no worktrees, no commits.
Read first: AGENTS.md sections <...>, docs <...>
Validation while iterating: <narrow checks>. Do not run the full suite or E2E; the orchestrator does.
Report: write <scratchpad>/report-impl-<slice>-r1.tmp with: what changed (paths), checks run and results, deviations, open questions. Keep it under 80 lines. As your last action, mv it to <scratchpad>/report-impl-<slice>-r1.md.
```

`<scratchpad>` is one absolute directory per run: the orchestrator harness's scratchpad if it has one, else `mktemp -d -t orch-<repo>` created once at the start. Delegated sessions have their own scratchpads, which the orchestrator is not watching, so briefs always carry this path.

## Loop per level

1. Brief one implementer per lane in the `subagents` tab and start a watcher on each.
2. As each lane reports: open a fresh reviewer on that lane's uncommitted files; wait for its report.
3. Send the findings file to the lane's implementer with decisions (fix, defer, reject), or to a fresh implementer under "Implementer size"; fresh reviewer on the fix. After two rounds on the same change, carry residual nits as follow-ups.
4. When every lane in the level is clean, run the level check on the combined tree: workspace-wide lint, type check and the lanes' scoped tests together.
5. Commit one commit per lane, close the level's panes, update the status file, and start the next level.
6. After the last level: run the full suite and the full end-to-end matrix once. For work of three or more slices, follow with one fresh reviewer per area (for example native, frontend) on the whole range, asked for major and cross-slice issues only, with explicit questions. Fix each major as its own slice.
7. Report status to the user unprompted when a run stalls or a level lands.
