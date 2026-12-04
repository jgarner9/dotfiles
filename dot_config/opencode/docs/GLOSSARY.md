# GLOSSARY.md

Running glossary of project-specific terms. Definitions are grounded in how
the term is actually used in this repo — not generic software vocabulary.
Alphabetical. When a term is missing or fuzzy, propose a sharpened definition
and flag inconsistent usage; docs-keeper doesn't change code.

---

**allowlist** — the set of agents bud can delegate to, enforced via
`action: subagent` permissions in `agents/bud.md`. The hard bound on what
the suite can do. Project overlays extend it through project config
(`opencode.json(c)`), where the allow wins over the global deny.

**blocking edge** — a dependency between tracer-bullet tickets, written as
`depends on: 2, 3` in a plan's work breakdown. bud works tickets in
blocking order; a ticket isn't started until its edges clear.

**bud** — the primary persona and router. Owns the design; fills knowledge
gaps; writes spec'd code on request; delegates to the specialist roster per
ticket kind. See `agents/bud.md`.

**grilling** — workshop's interview discipline: one question at a time,
forcing prediction, explanation, flaw-finding, or application, until every
branch of the design tree resolves. Precedes all plan writing.

**handoff** — (1) the `.opencode/handoffs/<slug>.md` file compacting
working state across sessions — mission, decisions, state, open questions,
next steps. Not repo material. (2) the `handoff` skill that writes them.

**milestone** — a phase header in a plan's work breakdown, used when the
work spans phases. Groups tracer-bullet tickets by what ships when.

**open question** — a question labeled `open` in plan docs, ADRs, handoffs,
or reviewer reports. Never buried; never resolved silently. docs-keeper
keeps the label honest.

**overlay** — a project-scoped agent file at
`<project>/.opencode/agents/<id>.md` that overrides the same-ID global.
Scaffolded by the `new-project-agent` skill; extends bud's allowlist via
project config.

**plan-as-spec** — the output of workshop's grilling, written to
`docs/plans/<slug>.md`. The contract bud works tickets from: problem,
goals/non-goals, current state, options, open questions, decision, work
breakdown.

**Proposed** — status marking a draft ADR or model-tier assignment awaiting
my acceptance. Only accepted decisions lose the label.

**red / green** — TDD states reused as the diagnosing-bugs loop's feedback
discipline. red = failing test or reproducing benchmark on demand; green =
passing after the fix. tester writes red; I write core code until green.

**roster** — the fixed set of specialists bud delegates to: workshop,
reviewer, scout, tester, toolsmith, docs-keeper, shipper. Route by role,
not convenience.

**skill** — a `skills/<id>/SKILL.md` playbook any agent loads when its
trigger matches. Reusable discipline; never launches an agent.

**specialist** — any agent on bud's roster other than bud itself. Each
owns one kind of work; bud routes by kind.

**spike** — a throwaway answering one design question. Time-boxed, clearly
marked `throwaway` in the file header, deleted on request after the answer.
Never merged. Built by toolsmith.

**step budget** — the per-agent step cap set in agent frontmatter
(`steps: N`). Limits how much an agent can do in one session. A budget
blown is a signal to split the work, not raise the cap.

**tier** — always qualified, never bare. Three senses, kept distinct:
(a) *model tier* — the cost/routing band pinned per agent (premium /
workhorse / flash); see ADR 0001. (b) *permission tier* — a pre-shaped
permission set from `references/permission-cookbook.md`, tightened per role.
(c) *provider tier* — the OpenCode provider band (free vs paid). Convention
decided 2026-12-04; existing usage already qualifies everywhere.

**tracer-bullet ticket** — a numbered work item in a plan's work breakdown.
One vertical slice, with blocking edges and optional milestone headers.
Handed to bud in dependency order.

**two-axis review** — reviewer's discipline: (1) *standards* — readability,
cost awareness, stdlib-first, usable by humans; (2) *spec faithfulness* —
does the change do exactly what the spec asks, nothing extra, nothing
missing? Findings severity-ordered with file:line references.

**wizard** — an interactive sh script toolsmith generates when the spec
includes steps only I can perform (provisioning, credentials, one-off
migrations). Numbered steps, confirmation before anything irreversible, my
input echoed back before use.

**workshop** — the planning agent (mode: all). Grills an idea until every
branch resolves, then writes the plan-as-spec with tracer-bullet tickets
under `docs/plans/`. Plans; never implements.
