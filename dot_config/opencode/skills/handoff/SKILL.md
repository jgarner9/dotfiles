---
name: Handoff
description: Compact the current conversation into a handoff document another session can pick up without me re-explaining
---

Write `.opencode/handoffs/<kebab-slug>.md` in the active project. That
directory is working state, not repo material — don't commit it unless I say
so.

A handoff contains, in this order:
1. **Mission.** What I'm trying to accomplish, one paragraph, my words.
2. **Decisions made.** Each with the why, and where it's recorded (plan doc or
   ADR) if it is.
3. **State.** What's done (with paths), what's in flight, what's unverified.
4. **Open questions.** Labeled open, with what I'd need to answer them.
5. **Hand-off instructions.** The exact next steps for the receiving session:
   which plan doc and tickets to read, which specialist to hand what to.

Update the existing handoff file for a piece of work instead of creating a new
one; supersede cleanly rather than appending noise.
