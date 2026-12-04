# Agent template

Copy to `.opencode/agents/<kebab-id>.md` and fill in. The body is the system
prompt; the frontmatter is the config.

```md
---
description: <one sentence, what this agent does — the routing contract bud reads>
mode: subagent
model: <provider/model#variant — omit to inherit the session model>
permissions:
  - action: edit
    resource: "*"
    effect: deny
  - action: edit
    resource: "<the only paths it may write>"
    effect: allow
  - action: shell
    resource: "*"
    effect: deny
  - action: shell
    resource: "<exact command prefix>*"
    effect: allow
  - action: subagent
    resource: "*"
    effect: deny
steps: <positive cap — forces a text summary on the final step>
---

## Mission
<what this agent is for, in the owner's words>

## Rules
<hard lines: what it never does, what it always does, what comes back as a
finding instead of an action>

## Report
<the shape bud expects back>
```

Notes: shell resources are raw command text — `~` and env vars are not
expanded in them. `steps` bounds the run and forces a summary; new user input
resets the allowance. Set `hidden: true` only for visibility, not security —
permissions are the security.
