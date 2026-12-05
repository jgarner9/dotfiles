# 0002. Permission policy: edits are reviewed, reversible actions are allowed

Status: Accepted 2026-12-05

## Context

OpenCode v2's default policy allows everything, and my `opencode.jsonc` has
no permission rules. So OpenCode applies file edits without showing anyone
a diff. The TUI is also set to `autoaccept`.

I am connecting Neovim through `NickvanDyke/opencode.nvim`, which can show
an edit as a diff in Neovim before it is accepted. I want a human in the
loop for file edits. Everything easily reversible should run without a
prompt. For me, easily reversible means file edits, and build and test
commands.

## Decision

- Permission rules live in `opencode.jsonc`, as an ordered list. The last
  matching rule wins.
- Editing a file asks, and Neovim shows the edit as a diff.
- Build and test commands are allowed: `go build`, `go test`, `go vet`,
  `npm test`, `npm run test`, `npm run build`, `make`, `just`, `pytest` and
  `rspec`.
- Read-only commands are allowed: `git status`, `git diff` and `git log`.
- Every other shell command asks. A path outside the project asks. Reading
  `.env` files keeps OpenCode's default and asks.
- The TUI's `session.permissions` in `cli.json` becomes `prompt`, so that it
  does not accept an edit before the diff is reviewed.
- Away from Neovim, OpenCode auto-approves: I start it with `opencode --auto`
  or switch on auto-approve in the TUI. Herdr's panes can launch it with the
  flag.

The rule list itself is in the Neovim config's plan,
`docs/plans/nvim-config/opencode.md`.

## Consequences

- Every file edit is reviewed as a diff in Neovim.
- A compound command asks if any part of it asks, so `go test && rm -rf
  build` prompts.
- Neovim needs no code that answers requests on its own. It only shows what
  OpenCode still asks about.
- There is one policy for every client. OpenCode used on its own asks before
  each edit, unless it is started with auto-approve.
- Three things are checked on my machines by the permission-policy ticket in
  the Neovim plan: that my OpenCode version still sends the patch with an
  edit request, what happens when both the TUI and Neovim show one request,
  and how the TUI's auto-approve toggle behaves.
