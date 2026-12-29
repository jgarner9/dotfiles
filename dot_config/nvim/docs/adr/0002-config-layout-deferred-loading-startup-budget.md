# 0002. Config layout, deferred loading and the startup budget

Status: Accepted 2026-12-05

## Context

The version check from ADR 0001 only works if it can stop the whole config.
Neovim sources the config's `plugin/` directory file by file after
`init.lua`, so a config split across auto-sourced files cannot be stopped
from one place.

I also want startup to feel instant, on the Mac and over SSH, including
`nvim .` in a directory. No budget had been set. The plugin set is about 21
plugins counting dependencies, and `vim.pack` defers nothing on its own.

## Decision

- `init.lua` holds the version check, options, the Space leader and the
  plain keymaps. It then requires one module per area from `lua/config/`.
  There is no auto-sourced `plugin/` directory.
- A helper of about 30 lines (`lua/config/defer.lua`) loads a plugin on
  first use, through a stub command, a keymap or a one-shot autocmd. It
  covers telescope, neogit with its dependencies and nvim-dap (first use),
  and gitsigns, conform and nvim-lint (first event). Everything else loads
  at startup.
- The startup budget is 100 ms to the first frame for `nvim` with no file
  on the Mac, and 150 ms over SSH on the Arch desktop. `bin/nvim-startup`
  measures it with `nvim --startuptime`.
- Plugins are kept identical across machines by committing the lockfile
  through chezmoi and running a documented align command on the other
  machines. There is no chezmoi hook for it.
- The config is adopted into chezmoi as soon as the skeleton works.

## Consequences

- Load order is readable in one place. A new plugin is one module and one
  line in the require list.
- Deferral is measured, not assumed. If loading a plugin eagerly turns out
  to be free, it stays eager.
- Keeping the lockfile aligned across machines is a manual step. A chezmoi
  hook can be added later if it proves annoying.
- Every later ticket records its effect on startup time. A ticket that
  pushes startup past the budget defers more or removes something; the
  budget does not move.
