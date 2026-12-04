# Status file format

One file per project at `~/.agents/status/<repo>.md`. It is status only: no prose, no headings, no section dividers. Use this format exactly, and the same one for status updates in replies.

## Sample

```
MYAPP, in flight                           5 Dec 14:20

Release 2.0                                #12 #14
Next: L1 check once B2 and D1 finish review

[x] A Build
[~] L1
    [x] B1 Login keeps the session (Rust)   uncommitted
    [~] B2 Settings page layout (frontend)  review r1
        [x] Reproduce the overflow
        [~] Fix
    [~] D1 Download button (website)        fix r1
    [ ] Check, then commit
[ ] L2
    [ ] B3 Updater reads the beta feed (Rust)
    [ ] B4 Update prompt wording (frontend)
    [ ] Check, then commit
[ ] End
    [ ] Full validation, cross-slice review
[!] Needs you: C acceptance on the test machine, 30 min
[ ] D2 Announce the release

Decided
- Full validation once, after L2

Sessions: A a1b2c3d4, L1 e5f6a7b8
```

## Parts, in order

- Header: the project name, "in flight", and the date and time of the last update.
- For each stream: a title line with its issue numbers, then a `Next:` line, then the items, then `Decided`, then `Sessions:`.
- `Next:` is one line. It is what a fresh session reads first.
- `Decided` has at most five short lines per stream. Anything longer belongs in a GitHub issue.
- `Sessions:` is one line: the short session ID for each stretch of work, for the rare look-back.

## Items

- Four marks: `[x]` done, `[~]` in progress, `[ ]` not started, `[!]` needs the owner.
- Indentation carries the structure, four spaces a step: level (`L1`, `L2`, `End`), then slice, then sub-task. A level has its own mark. A slice outside any level sits at the left edge.
- One line per slice, written so a person can read it: a short code, what it is, and its lane in brackets where that helps.
- Sub-tasks appear only under the slice in progress and collapse when it is done. A finished level or group collapses to one line.
- Done means committed. Write `uncommitted` only on a done item that is not committed yet. Do not write commit IDs.
- Keep the issue number on a line; it points to the durable context.
- The state of a running slice goes at the end of its line: `review r1`, `fix r1`.
- A `[!] Needs you:` line says what the owner must do and roughly how long it takes, in advance.
- A running lane's pane is named `impl-<level>-<slice>`, so the pane name is not written here.

## Limits

- Keep the whole file under about 40 lines. Delete a stream when it is finished.
- Do not break or pad lines to fit a narrow pane.
- Opening an old session is the exception. If a new session had to, a line was missing from this file: add it.
