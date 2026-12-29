# 0008. Claude Code in Neovim with claudecode.nvim

Status: Accepted 2026-12-22. Supersedes 0007.

## Context

Claude Code is now my main agent. I still like what OpenCode does in an
editor, and ADR 0007 planned that for OpenCode with `NickvanDyke/opencode.nvim`.
The same model, keeping the agent's own TUI and connecting Neovim to it, is
open to Claude Code: `coder/claudecode.nvim` speaks the protocol Claude Code's
VS Code and JetBrains extensions use. Neovim runs a WebSocket server and
writes a lock file under `~/.claude/ide/`, and a `claude` started in the same
folder connects to it. It is pure Lua with no dependencies.

## Decision

- Use `coder/claudecode.nvim` on the 0.4 line, with its `native` terminal:
  a plain Neovim split. No snacks.nvim.
- It loads just after startup (on `VimEnter`), not on first use, so a Claude
  started outside Neovim, in a herdr pane for example, finds the server. Loading
  it costs about 10 ms, so it waits until the first screen is drawn.
- Keys under `<leader>o`: `ot` toggles the sidebar (right, 35%), `of` focuses
  it, `oc` and `or` continue or resume a session, `om` picks the model, `ob`
  adds the file, `os` sends the selection (or, in oil, adds the file under the
  cursor), `oy` and `on` accept or reject the edit in a diff Claude opened,
  `oh` asks the `setup-guide` skill a question. `<C-Space>` hides the sidebar,
  as in the bottom terminal.
- Claude's edits arrive as Neovim diffs: `:w` or `<leader>oy` accepts, `:q` or
  `<leader>on` rejects. Which edits ask first is Claude Code's own permission
  setting, in `~/.claude/settings.json`.
- Files Claude writes without a diff are reloaded when Neovim checks them: on
  focus, on entering a buffer and on leaving a terminal.
- lualine shows "Claude" while a session is connected.

## Consequences

- OpenCode loses its planned Neovim integration. Its TUI and config stay as
  they are, outside Neovim.
- Plan tickets 16 and 17 were written for OpenCode. The sidebar toggle of
  ticket 17 is the plugin's own `:ClaudeCode`, and ticket 16's checks become
  checks of Claude Code's diffs and permissions.
- The plugin is beta and reverse-engineered from the official extensions, so
  a Claude Code update can break it until the plugin catches up. The lockfile
  pins it, and the 0.4 range keeps updates to patch releases.
- Every Neovim runs a local WebSocket server. It listens on localhost and
  requires the token in its lock file.
