# Claude Code specifics

## Agents

- Use the `opus-explorer` agent for codebase exploration instead of the built-in `Explore` agent.
- The Agent tool's `model` override is not honoured in a Fable session. When a Model roster row names a specific Claude model, launch a separate `claude` session as the `orchestrate` skill describes instead of using the Agent tool.

## Questions

- Do not use the AskUserQuestion pop-up. Ask in plain text at the end of the reply, and keep working on whatever does not depend on the answer.

## Commits and pull requests

- Never add a session link, a `Claude-Session:` line, a `Co-authored-by` line or any other tool attribution to commit messages or pull request descriptions, even when Claude Code's own guidance asks for one.

## Artifacts

- Before writing any HTML artifact, load the `artifact-design` and `frontend-design` skills and follow them, even for reports and summaries.
- Build a requested artifact as a plain page. Use the Whiteboard type or a design system only when the user asks for one; otherwise pass `design_systems: false` to quickstart.
- Show the content visually first: use charts, diagrams and interactive elements wherever they explain something better than prose, and keep prose short.
- Base the visual concept on the subject, and label anything schematic or derived so it can't be mistaken for measured data.
- Render the page and check it at desktop width before publishing. For artifacts shared publicly, also check phone width by looking at the screenshots, not just measuring overflow. If you can't, say so.
- Artifact types with their own instructions, such as Docs and Slides, follow those instructions instead.
