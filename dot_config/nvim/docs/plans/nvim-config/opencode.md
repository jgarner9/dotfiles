# OpenCode integration and permission policy

> Superseded 2026-12-22: Neovim connects to Claude Code instead (ADR 0008).
> This document stays as the record of the OpenCode design.

Detail document for `plan.md`. The decisions were made in the session. The
integration decision has a record in this config's `docs/adr/` (ADR 0007),
and the permission policy has one in the OpenCode config's `docs/adr/`
(ADR 0002). Both were accepted on 2026-12-05.

## 1. Integration model

"opencode.nvim" is the name of several unrelated plugins. Two models were
on the table.

| | A. Keep the TUI, connect Neovim to it | B. An OpenCode panel inside Neovim |
|---|---|---|
| Plugin | `NickvanDyke/opencode.nvim` (`main` branch, for OpenCode v2) | `sudo-tee/opencode.nvim` |
| How it works | OpenCode runs where it runs today, with its server exposed. Neovim sends that server context and commands, and reacts to its events | Neovim draws a chat panel and reviews changes as diffs |
| Your existing OpenCode setup | In play: the Matrix theme, `herdr-opencode/tui.js`, Herdr panes | Bypassed: the panel uses Neovim's colors and its own permission flow |

Decision: A. It keeps the OpenCode configuration you already have.
Record: `../../adr/0007-opencode-keep-the-tui-and-connect.md`.

How the plugin behaves, from its README and source:

- `ask` opens a prompt line inside Neovim and completes `@` placeholders:
  `@this`, `@buffer`, `@buffers`, `@diagnostics`, `@marks`, `@quickfix`,
  `@visible`.
- A prompt goes to the most recently updated OpenCode session for Neovim's
  working directory, so the reply appears in the TUI.
- `operator` sends a line or a range without typing a prompt.
- `select` lists the plugin's actions and prompt library through
  `vim.ui.select`, which telescope takes over.
- The plugin finds OpenCode's daemon when the TUI is running. If none is
  running, it starts `opencode` in a vertical split.
- When OpenCode edits a file, the plugin reloads that buffer in Neovim.

## 2. Keymaps

The `<leader>o` group, shown by which-key:

| Key | Action |
|---|---|
| `<leader>oa` | Ask, with the cursor position as context |
| `<leader>oo` | Ask, with the selection or range as context (`@this`) |
| `<leader>os` | Select from the plugin's actions and prompts |
| `<leader>ot` | Open or close the sidebar TUI |
| `go{motion}` | Send the range to OpenCode |
| `goo` | Send the line to OpenCode |

The plugin's README suggests `<C-a>` and `<C-x>` for ask and select. Those
replace Neovim's increment and decrement keys, so they are not used.

## 3. Sidebar TUI

| Approach | How it works | Tradeoff |
|---|---|---|
| Own toggle, about 15 lines in the config | `<leader>ot` opens or closes a vertical terminal split running `opencode` | One more small piece of config to maintain |
| `snacks.nvim` terminal | The plugin documents this integration | A large extra plugin for one feature |
| The plugin's default start only | A sidebar appears only when no server is running | No way to open it on demand |

Decision: the own toggle, sharing its terminal code with the bottom terminal
on `<leader>t`. The plugin's `main` branch has no toggle function of its
own. Record: ADR 0007.

## 4. Permission policy

Decisions from the session:

- An edit to a file is shown as a diff in Neovim for review.
- Anything easily reversible runs without a prompt.
- "Easily reversible" covers builds, tests and file edits.
- Away from Neovim, OpenCode auto-approves.

How OpenCode v2 decides to ask, from its documentation:

- `opencode.jsonc` holds an ordered list of rules, each with an action, a
  resource and an effect (allow, ask or deny). The last matching rule wins.
- With no rules, the default policy allows everything: edits, shell
  commands and paths outside the project.
- A request reaches a client (Neovim, the TUI) only when a rule says ask.
- A compound command is checked as several commands. If any part would
  ask, the whole command asks.

Your `opencode.jsonc` has no permission rules today, so OpenCode currently
applies edits without showing anyone a diff.

| Request | Effect | Reason |
|---|---|---|
| Edit a file | ask | Reviewed as a diff in Neovim |
| Build and test commands | allow | Easily reversible |
| Read-only commands (`git status`, `git diff`, `git log`) | allow | Change nothing |
| Every other shell command | ask | Where irreversible damage lives |
| Path outside the project | ask | Allowed by default in v2, and the hardest to undo |
| Reading `.env` files | ask | OpenCode's own default |

Starting point for the rules. The list of commands is yours to extend:

```jsonc
"permissions": [
  { "action": "shell", "resource": "*", "effect": "ask" },
  { "action": "shell", "resource": "go build *", "effect": "allow" },
  { "action": "shell", "resource": "go test *", "effect": "allow" },
  { "action": "shell", "resource": "go vet *", "effect": "allow" },
  { "action": "shell", "resource": "npm test *", "effect": "allow" },
  { "action": "shell", "resource": "npm run test *", "effect": "allow" },
  { "action": "shell", "resource": "npm run build *", "effect": "allow" },
  { "action": "shell", "resource": "make *", "effect": "allow" },
  { "action": "shell", "resource": "just *", "effect": "allow" },
  { "action": "shell", "resource": "pytest *", "effect": "allow" },
  { "action": "shell", "resource": "rspec *", "effect": "allow" },
  { "action": "shell", "resource": "git status *", "effect": "allow" },
  { "action": "shell", "resource": "git diff *", "effect": "allow" },
  { "action": "shell", "resource": "git log *", "effect": "allow" },
  { "action": "edit", "resource": "*", "effect": "ask" },
  { "action": "external_directory", "resource": "*", "effect": "ask" },
]
```

Because "reversible" is expressed as allow rules in OpenCode, Neovim needs
no code that answers requests on its own. Neovim's prompt appears only for
what is left.

The review keys in the diff tab: `da` accepts the edit, `dr` rejects it,
`]c` and `[c` move between changes, `dp` and `do` accept or reject the hunk
under the cursor, `q` closes.

## 5. Consequences for the existing OpenCode setup

- **The TUI prompts by default.** `session.permissions` in `cli.json`
  changes from `autoaccept` to `prompt`. With both connected and auto-accept
  on, the TUI would accept each edit before the diff could be reviewed.
- **Away from Neovim, OpenCode auto-approves.** Start the TUI with
  `opencode --auto`, or switch on auto-approve in the TUI for that session.
  Herdr's panes can launch OpenCode with `--auto` so that standalone use
  keeps today's behavior. You confirmed that approach on 2026-12-05. Nothing
  in this plan changes Herdr; its launch command is yours to set. Ticket 16
  checks what your installed version supports and whether the TUI's toggle
  is saved to `cli.json`. If it is saved, the Herdr panes should use the
  flag, so that the default stays `prompt`.
- **The policy applies to every client.** It lives in OpenCode, so it is
  one set of rules for Neovim, the TUI and anything else that connects.
- **Both files are chezmoi-managed.** The edits go to the chezmoi source
  (`dot_config/opencode/`), not to the applied files.

## 6. What has to be verified on your machines

- The plugin's edit handler reads the patch from a field that its author
  marks as specific to OpenCode v2.0.10, with a note that newer builds may
  stop sending it. Ticket 16 checks whether your installed version still
  sends it. If it does not, the diff review cannot work as described. This
  is open question 1 in `plan.md`.
- The plugin's author notes that answering a request in the TUI can leave
  Neovim's prompt open. Ticket 16 records what happens. This is open
  question 2 in `plan.md`.
- A multi-file edit shows a plain approve or reject prompt instead of a
  diff.
- Auto-approve away from Neovim: the flag or toggle, and whether it lasts
  for a session or is saved. This is open question 3 in `plan.md`.

## 7. Decisions in this document

| Topic | Decision | Record |
|---|---|---|
| Integration model | Keep the TUI and connect Neovim to it | This config, ADR 0007 |
| Prompts | Typed in Neovim, replies read in the TUI | ADR 0007 |
| Sidebar | Own toggle on `<leader>ot` | ADR 0007 |
| Edits | Ask, and review them as a diff in Neovim | OpenCode config, ADR 0002 |
| Everything reversible | Allowed by OpenCode's rules | OpenCode config, ADR 0002 |
| TUI setting | `prompt` by default; auto-approve away from Neovim | OpenCode config, ADR 0002 |
