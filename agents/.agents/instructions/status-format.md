# Status file format

One file per project at `~/.agents/status/<repo>.md`. It is working memory for work being done now: status only, with no prose, headings or section dividers. Use this format exactly, and the same one for status updates in replies.

## What goes in

- A stream enters the file when the owner approves a plan. Its items are that plan's slices.
- A stream leaves when its work is committed. Anything left over becomes a GitHub issue.
- Never in the file: a backlog, future work, decisions, or reminders that do not block a slice in the file.
- When nothing is in flight, the file is empty.
- When the file is empty, a status reply is one playful line, worded fresh each time: the project name, that nothing is in flight, and an invitation to start something.

## Sample

```
MYAPP, in flight                           5 Dec 14:20

Release 2.0                                #12 #14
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
[!] Needs you: acceptance on the test machine before L2, 30 min

Sessions: L1 e5f6a7b8
```

## Parts, in order

- Header: the project name, "in flight", and the date and time of the last update.
- For each stream: a title line with its issue numbers, then the items, then `Sessions:`.
- `Sessions:` is one line: the short session ID for each stretch of work, for the rare look-back.
- There is no "next" line and no list of decisions. Every task is an item, and the order and the marks show what comes next.

## Items

- Four marks: `[x]` done, `[~]` in progress, `[ ]` not started, `[!]` needs the owner.
- Indentation carries the structure, four spaces a step: level (`L1`, `L2`, `End`), then slice, then sub-task. A level has its own mark. A slice outside any level sits at the left edge.
- One line per slice, written so a person can read it: a short code, what it is, and its lane in brackets where that helps.
- Sub-tasks appear only under the slice in progress and collapse when it is done.
- A done slice stays only while its level is still open. Once the level is committed, remove the level.
- Done means committed. Write `uncommitted` only on a done item that is not committed yet. Do not write commit IDs.
- Keep the issue number on a line; it points to the durable context.
- The state of a running slice goes at the end of its line: `review r1`, `fix r1`.
- A `[!] Needs you:` line is only for something that blocks a slice in the file. It says what the owner must do and roughly how long it takes, in advance.
- A running lane's pane is named `impl-<level>-<slice>`, so the pane name is not written here.

## Limits

- Keep the whole file under about 40 lines.
- Do not break or pad lines to fit a narrow pane.
- Opening an old session is the exception. If a new session had to, a line was missing from this file: add it.
