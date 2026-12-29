# 0007. Keep the OpenCode TUI and connect Neovim to it

Status: Superseded by 0008 on 2026-12-22 (Claude Code became the main agent)

## Context

My OpenCode is v2 and already set up the way I want it: the Matrix theme, a
local TUI plugin (`herdr-opencode/tui.js`) and Herdr panes. Several
unrelated plugins are called opencode.nvim. Two models were on the table:

- keep the TUI and have Neovim connect to its server
  (`NickvanDyke/opencode.nvim`), or
- replace the TUI with a chat panel drawn inside Neovim
  (`sudo-tee/opencode.nvim`).

I want both of these: to type prompts from inside the file I am editing,
and to work with OpenCode directly in a sidebar.

## Decision

- Use `NickvanDyke/opencode.nvim`, `main` branch, which targets OpenCode
  v2. The TUI stays.
- Prompts are typed in Neovim and the replies are read in the TUI. The keys
  are `<leader>oa` (ask with the cursor as context), `<leader>oo` (ask with
  the selection as context), `go` with a motion and `goo` to send a range or
  a line, and `<leader>os` for the plugin's menu.
- `<leader>ot` opens and closes the OpenCode TUI in a vertical terminal
  split. The toggle is a short piece of my own config, shared with the
  bottom terminal on `<leader>t`.
- lualine shows the connected server's status, and buffers reload when
  OpenCode edits them.
- Which requests OpenCode asks about is decided by the permission policy,
  recorded in the OpenCode config as ADR 0002.

## Consequences

- The OpenCode setup I have stays in use, and nothing about the TUI changes
  except its permission setting.
- The TUI and Neovim have to share one server. The plugin finds the daemon
  when the TUI is running, and starts `opencode` in a split when it is not.
- There is no chat interface inside Neovim.
- The diff review of edits reads a field that the plugin's author marks as
  specific to an OpenCode version. The permission-policy ticket checks that
  my installed version still sends it.
- The TUI and Neovim can both show the same request. The same ticket records
  what happens when one of them answers.
