# Architecture

What lives where in this Neovim config, and how the pieces connect. For one
line per file see `reference/modules.md`; for the plugins and how to update
them see `reference/plugins.md`. Why things are this way is in `adr/` and
`plans/nvim-config/`.

## Where it lives

The config is part of the dotfiles repo, a chezmoi source directory. Its
source is `dot_config/nvim/`, and `chezmoi apply` writes it to
`~/.config/nvim` on the Mac, the Arch desktop and the home server. The same
files serve every machine; nothing in it is templated.

```
~/.config/nvim/
  init.lua               the entry point: requires everything below in order
  lua/config/
    options.lua          changes to Neovim's defaults
    filetype.lua         filetypes for chezmoi source names (dot_*, *.tmpl)
    keymaps.lua          plain keymaps (; for :, jk, Space as leader)
    layout.lua           full-window or split terminal and Claude (<leader>wl)
    terminal.lua         the terminal on <leader>t
    defer.lua            helpers that load a plugin on first use
    health.lua           :checkhealth config (missing runtimes and tools)
    lsp.lua              turns on the language servers in lsp/
    plugins/<name>.lua   one file per plugin or group: add, setup, keymaps
  lsp/<server>.lua       one short config per language server
  colors/matrix.lua      the Matrix colorscheme
  bin/                   nvim-check, nvim-startup, nvim-remote-check
  docs/                  this file, ADRs, plans, glossary, reference
  nvim-pack-lock.json    plugin revisions, written by vim.pack
```

## Startup order

`init.lua` stops at once on anything older than Neovim 0.12, since the
plugins come from `vim.pack`, which 0.12 added. Then, in order:

1. Options, filetypes, the leader (Space), keymaps, the terminal layout and
   the terminal.
2. The colorscheme, before any plugin, so plugins that read colors at setup
   see the Matrix ones.
3. The plugin files, Mason first: it puts its `bin` directory at the front of
   `PATH`, so every tool after it (language servers, formatters, linters,
   debug adapters) is found there.
4. `lsp.lua`, which enables the servers in `lsp/`. Each starts when a buffer
   of its filetype opens.

## Three ways a plugin loads

Every plugin is added with `vim.pack.add` in its own file under
`lua/config/plugins/`. When that call runs decides when the plugin loads
(ADR 0002):

| When | How | Plugins |
|---|---|---|
| At startup | `vim.pack.add` at the top of the file | mason, nvim-treesitter, blink.cmp, oil.nvim with mini.icons, lualine, which-key, mini.pairs, mini.surround, indent-blankline, flash |
| On first use of a key or command | `defer.keys` and `defer.command` in `lua/config/defer.lua` | telescope with plenary and ui-select, neogit with diffview, nvim-dap |
| On an event | an autocmd that calls a `defer.once` loader | conform (first save), nvim-lint (first save or leaving insert mode), gitsigns (first file in a Git repository, scheduled), claudecode.nvim (`VimEnter`, scheduled) |

A deferred plugin's keymaps are defined at startup by its file, so
which-key lists them from the first key press; the first press loads the
plugin and then runs the action.

## Outside tools

Neovim runs a set of outside programs, and Mason installs them on the first
launch with a screen (ADR 0003). The list is in
`lua/config/plugins/mason.lua`:

- Language servers: gopls, pyright, typescript-language-server, ruby-lsp,
  clangd, lua-language-server.
- Formatters for conform: ruff, prettier, stylua, rubocop. Go and C are
  formatted by their language server.
- Linters for nvim-lint: ruff. shellcheck is not a Mason tool here: it
  comes from the package lists (the Brewfile on the Mac, `pkglist.txt` on
  every Arch machine). eslint comes from each project's own `node_modules`.
- Debug adapters for nvim-dap: delve, codelldb, debugpy, js-debug-adapter.
- tree-sitter-cli, which nvim-treesitter uses to build parsers.

Mason installs tools, not the runtimes they need (Node, Go, Ruby, Python, a
C compiler). `:checkhealth config` (`lua/config/health.lua`) names what is
missing on a machine.

## Connections to the rest of the dotfiles

- **Claude Code.** claudecode.nvim runs a WebSocket server in Neovim and
  writes a lock file under `~/.claude/ide/`, so a `claude` started in the
  same folder connects to it: in Neovim (`<leader>ot`, the whole window
  or a sidebar, as the terminal layout says) or in any
  terminal. Edits arrive as diffs in Neovim. The permission rules that decide
  what Claude may do without asking are in the dotfiles' Claude settings
  (`reference/claude-code.md`, repo ADR 0007). The `setup-guide` skill
  (`<leader>oh`) reads this config and these docs to answer questions.
- **Theme.** `colors/matrix.lua` uses the same palette as kitty's
  `matrix.conf` and herdr; lualine's colors copy herdr's look.
- **Remote machines.** Over SSH or mosh the clipboard goes through OSC 52,
  so `"+y` reaches the Mac (`reference/remote.md`).

## Checking it

- `bin/nvim-check [topic]` runs `:checkhealth` headless and prints only the
  sections with errors or warnings.
- `bin/nvim-startup` measures startup against the budget
  (`reference/performance.md`).
- `bin/nvim-remote-check` runs both, plus clipboard, color and lag checks, on
  a remote machine (`reference/remote.md`).
