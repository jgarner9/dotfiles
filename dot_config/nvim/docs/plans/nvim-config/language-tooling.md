# Language tooling: LSP, Mason, treesitter, completion, formatting, linting

Detail document for `plan.md`. The decisions were made in the session.
Each has a record in `docs/adr/`, accepted on 2026-12-05.

## 1. What each language gets

| Language | LSP server | Parser | Formatting | Linting |
|---|---|---|---|---|
| Go | `gopls` | Built on each machine | `gopls`, through LSP | LSP diagnostics |
| Python | `pyright` | Built on each machine | `ruff format`, through conform | `ruff`, through nvim-lint |
| Ruby | `ruby-lsp` | Built on each machine | `rubocop`, through conform | LSP diagnostics |
| TypeScript, JavaScript | `ts_ls` | Built on each machine | `prettier`, through conform | `eslint` from the project, through nvim-lint |
| C | `clangd` | Bundled with Neovim | `clangd`, through LSP | LSP diagnostics |
| Lua (this config) | `lua-language-server` | Bundled with Neovim | `stylua`, through conform | LSP diagnostics |
| Bash, JSON, YAML, TOML, INI, CSS, HTML, Dockerfiles | None | None: regex highlighting | None | `shellcheck` for shell |

Lua is an IDE language so that the config itself gets completion and
formatting.

## 2. Installing language servers and tools

| Approach | Mechanism | Versions | Cost |
|---|---|---|---|
| Mason | A Neovim plugin. One list in the config (`lua/config/plugins/mason.lua`) installs the tools on every machine | Whatever is current when a machine installs | One more plugin. Server versions can drift between machines. It needs network on first use |
| System packages | Homebrew and pacman, in the Brewfile plus a new Arch list | Brew pins until upgraded; pacman rolls | A second list to maintain |

Decision: Mason, so that the list of tools lives in the Neovim config.
Record: `../../adr/0003-tooling-installed-from-inside-neovim.md`.

Mason's list:

- Language servers: `gopls`, `pyright`, `typescript-language-server`,
  `ruby-lsp`, `clangd`, `lua-language-server`.
- The `tree-sitter` command-line tool: `tree-sitter-cli`.
- Search tools for telescope: `ripgrep` and `fd`. Mason's registry does not
  carry either. Homebrew installs both on the Mac; pacman installs both on
  Arch.
- Later tickets add formatters (`ruff`, `prettier`, `stylua`, `rubocop`) and
  debugger adapters.

Three limits follow from using Mason:

- Mason installs tools, not runtimes. `pyright` and
  `typescript-language-server` need Node, `gopls` needs Go and `ruby-lsp`
  needs Ruby on each machine. Ticket 5 checks for them and reports any that
  are missing.
- Mason loads at startup, because it adds its bin directory to `PATH` and
  that has to happen before the first language server starts.
- The tools it installs exist only inside Neovim. A shell outside Neovim
  does not see them, and that is fine: the Brewfile covers the Mac's shell
  tools.

## 3. LSP configuration files

Neovim 0.12 has the mechanism (`vim.lsp.config` and `vim.lsp.enable`) but
its runtime files do not include per-server defaults. This was checked in
the installed 0.12.6.

| Approach | What it is | Tradeoff |
|---|---|---|
| Own files in `lsp/<server>.lua` | One short file per server: command, filetypes, root markers | About 60 lines in total, all in this config. You own the defaults |
| The `nvim-lspconfig` plugin | A collection of a couple of hundred server config files | Well-maintained defaults. A second place that decides how servers start |

Decision: own files, for the same reason as Mason: tooling setup lives in
the config. Record: ADR 0003. A file looks like this:

```lua
-- lsp/gopls.lua
return {
  cmd = { 'gopls' },
  filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
  root_markers = { 'go.work', 'go.mod', '.git' },
}
```

Keymaps: keep the defaults Neovim has had since 0.11 (`grn` for rename,
`gra` for code actions, `grr` for references, `gO` for document symbols, `K`
for hover, `[d` and `]d` for diagnostics). One addition: `gd` goes to
definition.

## 4. Treesitter

Neovim 0.12.6 bundles seven parsers: c, lua, markdown, markdown_inline,
query, vim and vimdoc. It ships regex highlighting for every language on
the list.

| Approach | Coverage | Cost |
|---|---|---|
| nvim-treesitter for the IDE languages, regex for the rest | Parsers for Go, Python, Ruby, JavaScript, TypeScript and TSX | One plugin and its registry dependency, plus a parser build on each machine |
| Treesitter for every filetype, including Bash and config formats | More accurate highlighting there | Six or more extra parsers per machine, for formats where regex highlighting is already correct |
| No treesitter | Regex everywhere | No semantic highlighting, no treesitter folds |

Decision: the first. Regex highlighting is reliable for Bash and config
formats, which are simple grammars Vim has highlighted for decades. Hyprland
config files stay plain. Record: `../../adr/0004-treesitter-for-ide-languages-only.md`.

What the build needs on each machine:

- the `tree-sitter` command-line tool, version 0.26.1 or later, installed by
  Mason. Its README asks for a package manager install rather than npm, and
  Mason downloads the release binary.
- a C compiler. This is the one thing that must already be on the machine.
- `tar`, `curl` and network access.

nvim-treesitter is pinned to a stable release instead of following its
`main` branch, because that branch is being rewritten and its README changed
between two reads a day apart. Ticket 6 checks whether it publishes tagged
releases; if it does not, the pin is a commit. The lockfile then holds the
exact revision either way.

## 5. Completion

| Line | State | Tradeoff |
|---|---|---|
| 1.x stable releases | The documented stable line | Pins to `vim.version.range('1.*')`. Its release is expected to carry the prebuilt fuzzy matcher; ticket 8 confirms it |
| V2 on `main` | Under active development, with breaking changes and a second required plugin (`blink.lib`) | Newer features, at the cost of a moving target |

Decision: the 1.x line. Moving to V2 is a separate decision for later.
Record: `../../adr/0005-blink-cmp-on-the-stable-line.md`.

Sources: LSP, snippets (Neovim's built-in `vim.snippet`), buffer and paths.

## 6. Fuzzy picker

Decision: telescope, deferred until first use.

| Choice | Options | Note |
|---|---|---|
| Sorter | Built-in, or `telescope-fzf-native.nvim` (a small C extension) | Built-in first. Add the extension only if ticket 4 shows the picker is slow |
| Search tools | `fd` and `rg` if present, otherwise `find` and `grep` | Homebrew on the Mac, pacman on Arch; not in Mason's registry (section 2) |

`telescope.ui.select` replaces `vim.ui.select`, which also improves the
OpenCode plugin's menus.

## 7. Formatting

Decision: conform.nvim, loaded on the first save. Formatters come from
Mason: `ruff`, `prettier`, `stylua` and `rubocop`. Languages whose server
formats (Go, C) keep using the LSP.

Ruby changed in the build (ticket 19, 2026-12-22): ruby-lsp formats with
rubocop only when the project's `Gemfile` lists it, so conform runs Mason's
`rubocop` directly in every Ruby file.

## 8. Linting

Decision: nvim-lint, loaded on the first save or on leaving insert mode.

| Language | Linter | Installed by |
|---|---|---|
| Shell | `shellcheck` | The system. It is in the Brewfile |
| Python | `ruff` | Mason |
| TypeScript, JavaScript | `eslint` | The project's own dependencies |

eslint runs only where the project has its own (`node_modules/.bin/eslint`
above the file), from the project's folder. Chezmoi `.tmpl` files are not
linted. Built with ticket 20.

## 9. Debugger

Decision: nvim-dap, in the last milestone.

| Language | Adapter | Status |
|---|---|---|
| Go | `delve` | Built (ticket 21) |
| C | `codelldb` | Built (ticket 21) |
| Python | `debugpy` | Built (ticket 21): one adapter line and one launch entry |
| TypeScript, JavaScript | `js-debug-adapter` | Built (ticket 21): one adapter entry; Node 22.18 and later run `.ts` directly |
| Ruby | None planned | |

Adapters come from Mason. Both optional ones were added: each needed only an
adapter entry and a "debug this file" launch entry, with no extension plugin
(no nvim-dap-go, nvim-dap-python or nvim-dap-vscode-js). The code is in
`lua/config/plugins/dap.lua`.

## 10. Decisions in this document

| Topic | Decision | Record |
|---|---|---|
| Language servers and tools | Installed by Mason, listed in the config | 0003 |
| LSP configs | Own `lsp/<server>.lua` files | 0003 |
| Treesitter | IDE languages only, nvim-treesitter pinned to a stable release | 0004 |
| Completion | blink.cmp on the 1.x line | 0005 |
| Picker | telescope, built-in sorter, deferred | Shown in the code |
| Formatting | conform.nvim with Mason's formatters | Shown in the code |
| Linting | nvim-lint | Shown in the code |
| Debugger | nvim-dap: Go and C, with Python and TypeScript/JavaScript if easy | Shown in the code |
