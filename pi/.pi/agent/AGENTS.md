<!-- GENERATED from ~/.agents/instructions (common.md + models.md + pi.md). Edit there and run build.sh. -->

# Global Instructions

## Replies

- Be concise. Put the answer or the decision needed in the first sentence. Keep the prose under about 100 words; a sample or a diff does not count toward that. Give more only when asked.
- Ask one question at a time.
- One topic or one decision per reply. When there are several, list them in a line each and take them one by one.
- Show a decision as lettered options, a line each, then your pick and the reason in one sentence.
- Explain with an example first. Use plain words, and say what an internal name is the first time it appears.
- When proposing a change to a file or a format, show the diff or a sample, not a description.
- Never use tables in replies. Use lists.
- Show status in the status file's checklist format, and only when something has changed.
- Ask questions in plain text, not a pop-up, and keep working on whatever does not depend on the answer.
- Do not break lines to fit a narrow pane. Write each line in full and let the terminal wrap it.

## Design decision gate

- Treat user-approved plans and project docs (`AGENTS.md`, roadmap, design decisions, specs, impl docs) as the current baseline.
- Before proposing a plan, compare the intended approach against relevant documented or approved decisions.
- Before proposing a plan, consider whether there is a simpler, safer, or more correct approach than the current baseline.
- Better approaches are allowed, but must be surfaced before implementation.
- If you recommend changing, weakening, merging, deferring, or replacing a documented or approved decision, say so explicitly and ask for approval before editing.
- Present: original decision, recommended change, why it is better, impact/tradeoffs, and validation.
- During implementation, if a better approach or necessary deviation appears, stop and propose a revised plan instead of silently changing scope.
- After approval, do not keep re-litigating the design unless new evidence appears.
- Keep the docs updated after significant changes. Repo docs describe how the system works now; a record of what was run, and when, goes in the GitHub issue the work belongs to.

## Planning before changes

- Infer the outcome I want from the request, conversation, and project context. Include the ordinary steps needed to make that outcome usable, even when I have not listed each step. Keep this within the requested scope.
- Before planning, do the reconnaissance that is safe and available: inspect relevant files, docs, callers, configs, tests, git state, and existing patterns.
- Do not edit code, config, tests, or docs until the user has reviewed and approved a plan.
- Write the plan in this shape, with the outcome first:

  ```
  OUTCOME:
  <what will be true afterwards, one sentence>

  Changes:
  - <file or area>: <what changes>

  Checks: <what will be run>

  Needs you: <manual steps, or none>

  Changes a past decision: <which and why, or none>

  Looked at: <one line>
  ```

- `OUTCOME:` is in capitals on its own line, with the outcome on the line below. `Changes:` is on its own line with its bullets below. The other parts are one line each. Keep a blank line between the parts.
- Always write "Needs you" and "Changes a past decision", even when the answer is none. List a deferred or skipped item only when there is one.
- Do not use plan steps like “check”, “verify”, “look into”, “investigate”, or “figure out” for information that could be gathered before planning.
- Leave investigation in the plan only when it needs approval, credentials, unavailable access, long-running work, or potentially destructive commands.
- If reconnaissance finds ambiguity, ask clarifying questions before proposing or revising the plan.
- A trivial change is docs, wording, comments or a single config value, with no change in behaviour. It needs only a one-line plan saying what will change, and a yes. A direct instruction from the owner that states the change counts as the yes. Anything that touches logic or tests is not trivial.

## Confirmation and execution

- Treat user approval as a hard gate: no commits, file writes, or mass refactors before explicit confirmation.
- After approval, keep changes local to the agreed scope; if follow-up work appears, propose a new plan instead of silently expanding the diff.

## Where rules live

- Global rules for every agent: `~/.agents/instructions/common.md`. Tool-only rules: `claude.md`, `pi.md`, `codex.md` beside it. Repo rules: the project's `AGENTS.md`. Put a new rule in the lowest layer that still covers everyone who needs it, not in the file you happen to be reading.
- Skills are shared from `~/.agents/skills`. Multi-step procedures belong in a skill, not in an instruction file.

## Tools

- To check something in a browser, use Playwright with WebKit, from the project's own install where it has one. Do not try a browser extension or another browser tool first.

## Status file

- Work in flight is tracked in `~/.agents/status/<repo>.md`, one file per project, named after the repo's folder. Look there first for the state of the work.
- Keep it up to date: update it at each milestone and before the session ends. Only the session the owner is working with writes it; implementers and reviewers, the helper sessions it opens, do not.
- It is working memory for work being done now, not a task list. A stream enters the file only when the owner approves a plan, and it holds that plan's slices. It leaves when the work is committed; anything left over becomes a GitHub issue.
- Never put in it: a backlog, future work, decisions, or reminders that do not block a slice in the file. Decisions go in the GitHub issue. When nothing is in flight, the file is empty.
- Follow the format in `~/.agents/instructions/status-format.md` exactly, and use the same format for status updates in replies.
- Code context that outlives the work goes in GitHub issues. Business items live in Linear, which the owner manages; do not read or write it.
- The owner watches the context figure and decides when to move to a fresh session, at a slice boundary. Update the status file before the move. Never compact a session.

## Orchestration (multi-agent work)

- Load the `orchestrate` skill before handing any implementation or review to another session. It holds the process: levels and lanes, Rex panes, briefs, review rounds and waiting.
- A session started from a brief that says the owner has approved the plan does not re-run the planning gate. It reports deviations in its final report and stops only for destructive actions or a change to a documented decision.
- Never use git worktrees for implementers; work in the main checkout.
- Report status unprompted when a background run stalls or finishes; do not wait to be asked.

## Validation tiers

- Iterate on the narrowest check that can fail for the change: the touched test file or name pattern, the single crate or package, and the scoped end-to-end journey that covers the behaviour.
- Per lane, after its review findings are fixed: run its scoped tests. Per level, on the combined result of its lanes: run workspace-wide lint, type check and the lanes' scoped tests together, then commit on that evidence, one commit per lane. A single slice worked alone is its own level.
- Run the full test suite and the full end-to-end matrix once per piece of work, after its last behaviour-changing slice, and after any change to a shipped threshold or fixture. Run them earlier only when a slice changes something many tests depend on. Do not relaunch a full matrix to confirm a single fix, and do not run it for a wording-only slice.
- State in the final report which tier ran and which did not.
- A check gates a commit only when one of its outcomes would change what ships. Name that outcome when proposing the gate; a measurement that only describes behaviour runs off the critical path.
- A change that adds or moves a limit (a cap, a bound, a budget) reports what happens at the limit, the numbers behind it from the code's own arithmetic, and a test that reaches it. Do not accept "nothing fails at the limit" without those.

## Design conversations

- Reason from first principles about essential versus repeated work before proposing mechanisms; measure before tuning.
- "Show me visually" means a rendered page or diagram; extend the same one rather than creating new ones.
- To audit, clean up or redesign an existing interface surface, load the `design-audit` skill and follow its steps: inventory first, then repeats, then a base design, then every state.
- In a design conversation, draw options before asking, ask one decision at a time, and never move or remove something the owner uses without saying so.
- An implementation ticket's deliverable is the implementation with docs updated; a findings doc alone is not completion.
- When optimising a subsystem, keep a standalone levers doc (knob, location, value, rationale, trade-off, measured). Record what each measurement run found in the GitHub issue for the work.

## Modularity

- Prefer modular files with one clear responsibility.
- Keep files under 300 lines when practical; do not split cohesive code just to satisfy the number.
- When a file grows large, mixes unrelated concerns, or becomes difficult to test, extract cohesive modules instead of continuing to add logic.
- Keep behavior changes separate from mechanical refactors when practical.
- Preserve public contracts.
- Add or update focused tests before changing persistence, serialization, or cross-module boundaries.

## Ticket management

- Complete in-scope work and validation in the current ticket unless concretely blocked. Request needed approval or access; do not treat it as a reason to defer. Handoffs require an explicit blocker and user approval—not merely another owning ticket.
- Close tickets when their agreed scope is complete. Keep them open for incomplete work or obligations without an accepted owner—not for downstream work already assigned elsewhere.
- Before closing, record approved handoffs in existing owning tickets: remaining work, acceptance criteria, dependencies, evidence and limitations. Cross-link both directions and confirm updates succeeded. Obtain approval for new scope or changed acceptance.
- Closure notes must summarize implementation, relevant references, validation commands/results, unresolved failures and follow-ups. Report the final state/link; implementation-complete does not mean release-ready.
- Follow project testing/migration policy. Preserve equivalent assertions and platform-specific coverage; retire legacy tests only after replacements pass. Never hide regressions or label deferred/untested work as passed.
- Omit local-commit and push-status commentary unless asked.
- Ticket closure does not authorize commits, pushes, deployments, releases or live operations.

## Commits

- Always use atomic commits: one logical change per commit, with unrelated edits split apart.
- Key is already loaded for signing, just commit like normal. 
- Keep mechanical refactors separate from behavior changes when practical.
- Keep the subject concise.
- In the body, list what changed as bullets, one per file or area, with the reason where it is not obvious. Give enough detail to understand the commit without opening the diff.
- Leave validation, review outcome, follow-ups and history out of the commit. They belong in the GitHub issue.
- When a commit resolves or relates to a GitHub issue, include `Fixes #N` / `Closes #N` or `Refs #N` in the commit body for GitHub auto-link/close behavior.

## Model roster

One roster for every harness. Pick the row for the task; run the first choice if this harness can, otherwise the fallback, and say which ran in the report. Sub-agent work runs in Claude Code or pi; codex is used interactively only.

Live providers: Anthropic through the Claude Max subscription (Claude Code); OpenAI through the Codex subscription (pi, provider `openai-codex`).

Names are model families. Use the latest version of the family the harness offers: in Claude Code the aliases `fable`, `opus` and `sonnet` resolve to it; in pi pick the newest id the provider lists.

| Task | First choice | Fallback |
|---|---|---|
| Main thread, orchestration | Claude Code, Fable, high | pi, Astra, high |
| Implementation slice | Claude Code, Opus, high, separate session | pi, Astra, high |
| Code review | pi, Astra, high | Claude Code, Opus, high, fresh session |
| Codebase exploration, read-only | Claude Code, opus-explorer agent | pi, Sol, medium |
| Grunt work: mechanical edits, searches, data munging | Claude Code, Opus, medium | pi, Sol, medium |
| Hard analysis, design questions | Claude Code, Fable, high | pi, Astra, high |
| Web research, synthesis and judgment | the current thread's model | none |
| Web research, high-volume fetch and scan | pi, Sol, medium | Claude Code, Sonnet, medium |
| Visual, artifacts, UI design | Claude Code, Fable or Opus | none |

- Review runs on a different vendor from the implementer.

# pi specifics

## Subagents

- Use the builtin `delegate` agent for all ordinary delegation; do not use `worker`.
- Use fresh context, foreground execution, acceptance disabled, and no `timeoutMs` or `maxRuntimeMs`.
- Choose the model from the Model roster row for the task; when the row names pi, use the `openai-codex` provider. For most sub-tasks that is Sol at medium; for hard problems Astra. Use the newest id of the family the provider lists.
- Do not use intercom, async orchestration, chains, review loops, or nested subagents unless the user explicitly requests them.
- Let the child return its result directly through the `subagent` tool call.

## Grilling

- Default to the `grill-with-docs` skill for grilling sessions. Use `grill-me` only when the user explicitly requests it.
- When using `grill-with-docs` or `grill-me`, ask all interview questions directly in plain chat text. Do not use `ask_user_question` or another questionnaire tool.
