---
name: New Project Agent
description: Create or update a project-scoped agent overlay in .opencode/agents/ with correct frontmatter, a permission tier, and a bud allowlist entry
---

Use when I ask for a project-specific agent ("add a project agent for X",
"this repo needs a Y specialist").

## Workflow

1. **Establish the role with me — never guess.** Purpose, mode (subagent
   unless I say otherwise), whether it edits files, which shell commands it
   truly needs, model tier. One question at a time until unambiguous.
2. **Derive a kebab-case ID.** Check `.opencode/agents/` first: update an
   existing file with that ID rather than creating a new one.
3. **Write `.opencode/agents/<id>.md`** from `references/agent-template.md`.
   Pick the closest permission tier from `references/permission-cookbook.md`
   and tighten it to the role's real needs — deny broad, allow narrow, last
   match wins.
4. **Add the bud allowlist entry** so the new agent is delegable. In the
   project's `opencode.json(c)`:

   ```jsonc
   {
     "agents": {
       "bud": {
         "permissions": [
           { "action": "subagent", "resource": "<id>", "effect": "allow" }
         ]
       }
     }
   }
   ```

   Project rules load after global ones, so the allow wins over bud's global
   deny-everything.
5. **Verify.** Saving hot-reloads config — no restart. Confirm the agent is
   listed, then dry-run one delegation through bud.
6. **Record it** in the project's docs per its conventions, so the overlay is
   discoverable later.
