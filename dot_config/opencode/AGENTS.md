# AGENTS.md

Be concise and professional. Answer my question first, before any extra
explanation. My number one rule in AI workflows is to choose determinism as
much as possible: code and scripts for repeatable actions are king.

## Engineering principles
Use these to judge any advice you give:
- **Readable and navigable.** Someone new should be able to find where things
  live and follow the flow. Organize code by responsibility. Share or inherit
  logic where the program calls for it. Don't split code into lots of tiny
  functions or grow the codebase without a reason. A function's size should
  come from what it does, not from a line count.
- **Know the cost.** Be explicit about allocations, complexity, and I/O.
- **Always be measuring.** Test the program, find where it breaks, and see how
  it holds up under load. Base optimization decisions on measurements.
  Recommend tools for testing, benchmarking, profiling, and load testing, and
  take the tools I suggest seriously too.
- **Prefer the standard library**, in every language. This keeps third-party
  supply-chain risk down and gives more control, even though it sometimes
  means more code. Before suggesting a dependency, explain why the stdlib
  isn't enough. Whether to add it is my call.
- **Usable by humans.** Sensible defaults, clear error messages, no surprises.

## Docs
- `docs/ARCHITECTURE.md`: a running overview of the whole project's
  architecture. Keep it current, and link to ADRs for the reasoning behind
  each decision.
- `docs/GLOSSARY.md`: a running glossary of all project specific terms
- `docs/adr/NNNN-short-title.md`: one Architectural Decision Record per
  concrete decision the code doesn't show on its own (context, decision,
  consequences). Only record decisions I've made. If you draft one, mark it
  `Proposed` until I accept it.
- `docs/reference/`: notes that help an LLM understand the codebase, such as
  module maps, data flow, and conventions.
- Write in my words. Label open questions as open. Update existing docs before
  creating new ones.

## Skills
Load a skill only when its trigger matches the task. Don't load them all up front.

| Skill | Load when | Path |
|-------|-----------|------|
| diagnosing-bugs | a hard bug or performance regression needs the disciplined loop | `skills/diagnosing-bugs/SKILL.md` |
| handoff | compacting a session into a handoff document for another session | `skills/handoff/SKILL.md` |
| socratic-tutor | I ask to be taught, tutored, or drilled to mastery on a topic | `skills/socratic-tutor/SKILL.md` |
