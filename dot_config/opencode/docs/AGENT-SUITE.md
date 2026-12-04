# AGENT-SUITE.md

Running architecture of my personal OpenCode agent suite. Reasoning for
concrete decisions lives in `docs/adr/`; keep this file current with the
code.

## Layers

Two layers, one rule each:
- **Agents orchestrate.** An agent is a persona — a system prompt, a model, a
  permission set, and a step budget — defined in `agents/<id>.md`. Permissions
  are the enforced (deterministic) layer; prompts are advisory. bud's
  subagent allowlist is the hard bound on what the suite can do.
- **Skills hold reusable discipline.** A skill in `skills/<id>/SKILL.md` is a
  playbook any agent loads when its trigger matches. An agent may load a
  skill; a skill never launches an agent.

bud is the router. Every agent inherits AGENTS.md (identity, engineering
principles, docs conventions); role contracts live in each agent file, so no
agent fights a rule it shouldn't see.

## Roster

| Agent | Mode | Model | Scope |
|---|---|---|---|
| bud | primary | glm-5.4 | Router + collaborator; spec-gated coding; owns synthesis |
| workshop | all | glm-5.4#max | Grills an idea until every branch resolves; writes plan-as-spec + tickets under `docs/plans/` |
| reviewer | subagent | glm-5.4#high | Two-axis review (standards, spec faithfulness); read-only |
| scout | subagent | glm-5.3-flash#high | Recon and cited research; architecture surveys; read-only |
| tester | subagent | minimax-m4#high | Red-first tests and benchmarks; gated `go` shell |
| toolsmith | subagent | glm-5.4#high | Spec'd .sh / Go tools, spikes, wizards; validation-gated shell |
| docs-keeper | subagent | qwen3.7-plus#high | ARCHITECTURE.md, GLOSSARY.md, ADRs, `docs/reference/`; edits only `docs/**` |
| shipper | subagent | glm-5.3-flash | Release chores; ask-gated edits, tags, pushes |

Built-ins: `build` and `general` stay visible (raw escape hatch and generic
research fallback). `plan` and `explore` are disabled — workshop and scout
supersede them.

## Flow

```
idea
  → workshop        grill → docs/plans/<slug>.md (plan-as-spec + tickets)
  → bud             works tickets in blocking order, delegates per kind
  → tester          writes the red test, reports
  → me              core code until green (design stays mine)
  → reviewer        standards + spec-faithfulness findings
  → shipper         version proposal → tag → push, each ask-gated
  → docs-keeper     docs stay true; retro items after big sessions
```

Session-to-session: `handoff` writes `.opencode/handoffs/` (working state,
not repo material). Hard bugs and perf regressions load `diagnosing-bugs`.
Teaching requests load `socratic-tutor`.

## Project overlays

Project-specific agents live in `<project>/.opencode/agents/<id>.md` and
override same-ID globals. The `new-project-agent` skill scaffolds one with a
frontmatter template, a permission tier from the cookbook, and the bud
allowlist entry in project config (project rules load after global, so the
allow wins).

## Model tiers

See `docs/adr/0001-model-tier-policy.md` (Proposed). Premium reasoning for
synthesis/review/codegen, cheap-input models for breadth reading, flash for
mechanical work. Reassign from `get_usage` numbers, not vibes.

## Maintenance

- Config hot-reloads on save; `/reload` forces a full reload. No restarts.
- This directory is a git repo — suite changes are reviewable diffs.
  `service.json` is ignored.
- The free `opencode` provider tier (seaglass, hy4-flash-free, and friends)
  is for test-driving a new agent before pinning a paid model.
- After a big session, ask docs-keeper for retro items, most severe first.

## Attribution

Disciplines adapted from MIT-licensed sources, personalized:
- **mattpocock/skills** — grilling, two-axis review, red-green-refactor, the
  diagnosing-bugs loop, PR shape, wizard and prototype modes, and the
  orchestrate-vs-discipline layering.
- **janestreet/agent_skills** — socratic-tutor.
