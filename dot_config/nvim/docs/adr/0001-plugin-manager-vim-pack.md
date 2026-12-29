# 0001. Plugin manager: vim.pack

Status: Accepted 2026-12-05

## Context

My Neovim config is new: `~/.config/nvim` was empty and nothing managed
plugins. I asked for the manager with the best speed, control and
customizability. My standing rule is to prefer the standard library and to
explain why it is not enough before adding a dependency.

The Mac runs Neovim 0.12.6, and 0.12 ships a plugin manager, `vim.pack`. The
alternatives were `lazy.nvim` (the de facto standard, with declarative
lazy-loading), `rocks.nvim` (LuaRocks-based), `mini.deps` (the prototype of
`vim.pack`) and vim-plug. Three machines share the config through chezmoi,
so the manager's state has to travel with the config.

## Decision

Use `vim.pack`, with two rules around it:

- Neovim 0.12 is a hard minimum. `init.lua` checks for it first. On an older
  Neovim it prints one message naming the version found and what to do, then
  loads nothing else.
- The lockfile (`nvim-pack-lock.json`) is part of the config and travels
  with it in chezmoi.

## Consequences

- There is no bootstrap code and no spec DSL. Adding a plugin is one
  `vim.pack.add` line and one `setup` call.
- Deferred loading is mine to write. It is a small helper in the config, not
  a manager feature (see ADR 0002).
- Post-install steps hang on the `PackChanged` autocmd instead of a `build`
  field.
- Plugins come from Git only. Anything distributed only as a luarock is out,
  which is one reason blink.cmp stays on its 1.x releases (see ADR 0005).
- `vim.pack` is still labeled experimental in the 0.12 docs. The lockfile
  pins exact revisions, so an update cannot change behavior silently. An API
  change would arrive with a Neovim upgrade, and `bin/nvim-check` is what
  catches it.
- Moving to `lazy.nvim` later stays cheap, because the plugin list is
  already plain data.
