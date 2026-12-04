# 0001. Model tier policy for the agent suite

Status: Proposed

## Context

My OpenCode provider (opencode-go) spans roughly forty active models across
three cost bands: premium reasoning (glm-5.4 at $1.4/$4.4 per M tokens, with
kimi-k3.1-pro, qwen4-max, gemini-4-argon, and grok-4.7 above it), workhorse
(minimax-m4, deepseek-v4-pro, step-5, longcat-2.5, qwen3.7-plus), and flash
(hy4-flash, glm-5.3-flash, mimo, haiku, gpt-6-luna). The suite's jobs are
heterogeneous: synthesis-heavy planning and review, codegen, breadth reading,
and mechanical release work. The session default moved from the superseded
glm-5.3 to glm-5.4.

## Decision

Pin a model per agent instead of inheriting the session default everywhere:

- **glm-5.4** (plain / `#high` / `#max`): bud, workshop, reviewer, toolsmith —
  reasoning-heavy roles; the cheapest model in the premium band that stays in
  the default family.
- **qwen3.7-plus#high** and **glm-5.3-flash#high**: docs-keeper, scout —
  input-heavy breadth reading; cheap per token.
- **minimax-m4#high**: tester — competent codegen below the premium band.
- **glm-5.3-flash**: shipper — mechanical, deterministic steps.

## Consequences

- Model changes are suite edits, versioned in this repo — deterministic and
  reviewable, at the cost of manual upkeep when the catalog moves.
- kimi-k3.1-pro#max and claude-agent/opus are the pre-agreed escalations for
  workshop when a plan needs deeper reasoning than glm-5.4#max.
- The free `opencode` provider tier (seaglass, hy4-flash-free, and friends) is
  for test-driving a new agent before pinning a paid model.
- Reassign after real usage, based on `get_usage` numbers, not vibes.
- The policy itself (pin per agent) is decided. This assignment set stays
  Proposed until I accept it.
