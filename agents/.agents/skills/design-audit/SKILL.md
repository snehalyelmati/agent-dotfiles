---
name: design-audit
description: Audit and redesign an existing interface surface with the owner, step by step, on one living page. Use when the user asks to audit a panel or screen, clean up or redesign a surface, map its states, or find repeated information.
---

# Design audit

An audit turns a surface that grew by accretion into one where **every fact has one home**. The owner decides at every step; you draw, they choose.

Run the steps in order. Each ends on a decision from the owner; ask for it as **one question**, with your recommendation first, and wait.

## 1. Inventory

Read the surface from the code, read-only, before forming any opinion. Delegate the reading to an explorer agent when it spans several files.

Record, with user-visible strings quoted verbatim:
- every element, top to bottom and left to right;
- every state the surface can be in, and what triggers it;
- every string, tooltip and accessible name;
- sizes and breakpoints that shape the layout.

Done when a designer could redraw the surface in every state from the inventory alone.

## 2. Repeats and faults

From the inventory, list two things separately:
- **Repeats**: a fact shown in more than one place at once, a control available in two places, a control that cannot act in its current state.
- **Faults**: behaviour that is broken, not a design choice. Mark each as confirmed in the running product or read from code only.

Show the repeats on the living page, each state drawn as it is today with the repeated text highlighted.

Done when the owner has seen every state and agrees which repeats to remove.

## 3. One job per surface

When two surfaces overlap, write one sentence for each that says what it is for, and one rule that splits them (for example: one starts work, the other follows it). Assign every function from the inventory to exactly one surface; name the single place where both may lead to the same screen.

Done when the owner can say, for any task, which surface they would open.

## 4. Design reference

The default reference is Linear, unless the owner names another product. At the start of every audit, read the reference's latest published design principles and design writing from the web; do not work from memory or from an earlier audit's notes. Study how the reference handles this kind of surface, and write down the three to five principles you are borrowing for it, each with the source it came from and the date you read it. Put them on the page beside the options. Borrow principles; the product keeps its own type, colour and icons.

Anchor, only when the web read fails: dense, quiet, one accent, detail one click away. Say on the page that the reference could not be read and the anchor is standing in.

## 5. Base design

Offer three or four genuinely different base layouts, each drawn in one typical state and one problem state, collapsed and expanded where the surface has both. Recommend one and say what each costs.

Expect several rounds. When the owner rejects a set, draw a new set with different ideas; when they like part of one, keep that part fixed and vary the rest.

Done when the owner has chosen a base layout for every format the surface has.

## 6. State map

Draw the chosen design in every state from the inventory. Then stress it:
- **Scale**: thousands of items, long names, many groups. Counts and meters may grow; lists stay a fixed height and scroll inside themselves.
- **Consistency**: the same order, shape and wording everywhere; one tree, one way to open a group.
- **Gaps**: any element whose states were never drawn. List them and draw them before calling the design complete.

Done when no state in the inventory is undrawn and the owner has approved the map.

## 7. Hand off to the build

A build brief carries: the state table (state, what shows, what it does), the order of elements, what was removed and where it went, a motion section, the files each builder owns, and the decisions this design replaces, to be recorded in the project's docs.

## The living page

All of the above lives on **one page** that you keep extending.

- What is being decided sits at the top; approved designs move below an "Approved" divider; superseded options are removed.
- Mock-ups are drawn at product fidelity: the product's own typeface, colours, spacing and real widths, read from its token file. Label them as mock-ups and say what is example data.
- Today beside proposed, with the repeat highlighted.
- A caption of one line per mock-up; the owner reads pictures, not paragraphs.
- Load `frontend-design` and `artifact-design` before drawing. Render the page at desktop and phone widths and look at it before publishing; say so when you could not.
- When a design moves or removes something the owner uses, say it on the page and ask. A silent move is a defect.

## Defaults the owner has chosen before

- A management panel carries words and actions; pictures of progress belong where progress is watched.
- Minimal first: one line per thing, a count where detail would go, the detail one click away.
- Icons carry a tooltip and an accessible name with the full words.
- Colour marks only what is happening now or what needs the user; a healthy state is neutral.
- A control that cannot act right now is dimmed in place, so the layout holds still.
- Motion is fast, interruptible and under about 300ms, and holds still under reduced motion.
