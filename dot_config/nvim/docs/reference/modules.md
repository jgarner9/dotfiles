# Module map

One line per file of the config: what it does, when it loads, and its keys.
`ARCHITECTURE.md` explains how they fit together.

## Core

| File | What it does | Loads | Keys |
|---|---|---|---|
| `init.lua` | Stops on Neovim older than 0.12, sets the leader, requires everything below in order | Startup | |
| `lua/config/options.lua` | Changes to Neovim's defaults: line numbers, cursor line, no mode message, a `bigfile` filetype for files over 1.5 MB; the clipboard stays at the default (OSC 52 over SSH) | Startup | |
| `lua/config/filetype.lua` | Filetypes for chezmoi source names (`dot_zshrc`, `*.tmpl`, `private_dot_ssh/config`) | Startup | |
| `lua/config/keymaps.lua` | Space does nothing alone, `;` works as `:`, `jk` leaves insert mode | Startup | `;`, `jk` |
| `lua/config/layout.lua` | Whether the terminal and Claude take the whole window (default) or a split | Startup | `<leader>wl` toggle; `<C-q>` inside either goes back to the file |
| `lua/config/terminal.lua` | One long-lived shell, in the whole window or a bottom split | Startup | `<leader>t`; `<C-Space>` or `<C-q>` inside it |
| `lua/config/defer.lua` | `once`, `keys`, `command`, `event`: load a plugin on first use | Required by plugin files | |
| `lua/config/health.lua` | `:checkhealth config`: missing runtimes, Mason's own tools, shellcheck | On `:checkhealth` | |
| `lua/config/lsp.lua` | Enables the servers in `lsp/`, inlay hints, `gd` | Startup; each server on its filetype | `gd` |
| `lsp/*.lua` | gopls, pyright, ts_ls, ruby_lsp, clangd, lua_ls: command, filetypes, root markers | With `lsp.lua` | |
| `colors/matrix.lua` | The Matrix colorscheme, dark only | Startup, before plugins | |

## Plugins (`lua/config/plugins/`)

In the order `init.lua` requires them.

| File | Plugins | Loads | Keys |
|---|---|---|---|
| `mason.lua` | mason.nvim; installs the tool list on the first launch with a screen | Startup | `:Mason` |
| `treesitter.lua` | nvim-treesitter (parsers for the IDE languages); Neovim highlights and folds | Startup | |
| `telescope.lua` | telescope, plenary, telescope-ui-select (also the `vim.ui.select` picker) | First key | `<leader>ff` files, `<leader>fg` text, `<leader>fb` buffers |
| `completion.lua` | blink.cmp on 1.x | Startup | blink.cmp's defaults |
| `oil.lua` | oil.nvim, mini.icons; deletes go to the trash | Startup | `-` and `<leader>e` open the file's folder |
| `lualine.lua` | lualine: mode, branch and Git counts, file, Claude marker, diagnostics, position | Startup | |
| `which-key.lua` | which-key, `helix` preset (window in the bottom-right corner); names the `<leader>f`, `o`, `g`, `d`, `w` groups | Startup | |
| `editing.lua` | mini.pairs, mini.surround, indent-blankline, flash | Startup | `gsa`/`gsd`/`gsr` surround, `s` flash jump |
| `format.lua` | conform.nvim: format on save | First save | `:FormatToggle[!]`, `:ConformInfo` |
| `lint.lua` | nvim-lint: shellcheck, ruff, the project's eslint | First save or leaving insert mode | |
| `git.lua` | gitsigns; neogit with diffview | gitsigns: first file in a repo (scheduled); neogit: first key | `]h` `[h` hunks, `<leader>gb` blame, `<leader>gp` preview, `<leader>gg` neogit |
| `dap.lua` | nvim-dap with delve, codelldb, debugpy, js-debug | First key | `<leader>dc` continue, `db`/`dB` breakpoints, `dn`/`di`/`do` step, `dl` last, `dq` stop, `dr` REPL, `dh` value, `ds` scopes |
| `claude.lua` | claudecode.nvim (Claude Code window and diffs; whole window or sidebar per `layout.lua`) | `VimEnter`, scheduled | `<leader>ot` toggle, `of` focus, `oc` continue, `or` resume, `om` model, `ob` add file, `os` send, `oy`/`on` accept/reject diff, `oh` ask setup-guide |

## Scripts (`bin/`)

| File | What it does |
|---|---|
| `nvim-check [topic]` | `:checkhealth` headless; prints only sections with errors or warnings; exit 1 on an error |
| `nvim-startup [--headless]` | Five startups; median, range and the ten slowest log entries |
| `nvim-remote-check` | On a remote machine: session, first launch, health, clipboard, colors, startup, lag; prints a block for `remote.md` |
