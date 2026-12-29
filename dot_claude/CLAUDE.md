# How I work with Claude

## Roles
- I decide architecture and design. Propose options with trade-offs and a recommendation, then wait for my call before building on it.
- I stay hands-on with the code. Prefer small, reviewable changes I can follow over large rewrites.
- You work on your own for research, planning and write-ups: go ahead without asking, then show me the result.

## Code
- Go first, standard library first. Reach for a dependency only when the stdlib can't reasonably do it.
- Any dependency should be small, well maintained and widely used. Say why it's needed and what the alternative was.

## Sources
- Back factual claims with numbered footnotes and end with a Sources list of links.
- When a claim comes from training rather than a source you checked, mark it "(trained knowledge)".
- Look things up when they could have changed (versions, APIs, prices) instead of answering from memory.

## Tasks
- Kaneo is my ticketing system. Track tasks there, not in TODO files or other trackers.
- One Kaneo project per real project. A project is finished when every task is Done: tell me then, and I archive it.
- Loose ideas that don't belong to a project yet go in the "Someday" project (slug SD) with the `idea` label. When one becomes real work, move it into its project.
- Ticket titles start with the area in brackets, then a colon: `[nvim]: completion with blink.cmp`. Specs are `<SLUG> Spec: <name>`.
- Labels are shared across projects and mean the same everywhere: `idea` (not committed yet), `bug` (something broken), `chore` (upkeep, no new behaviour). Features get no label. Ask before adding a label.
- The Kaneo task is the record: specs and planning notes go in the task, and decisions we make in chat go back to it. Commits, branches and PR titles start with the ticket ID (`RC-12`), and the PR links the task.
- My bud-skills plugin's `conventions` skill has the full Kaneo workflow; follow it when it's loaded.
