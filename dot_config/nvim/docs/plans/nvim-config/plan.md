# Plan: Neovim config

Drafted 2026-12-04 to 2026-12-05 in a workshop session, and revised on
2026-12-05 with your answers. The decisions in section 6 are made, and you
accepted their records on 2026-12-05. Seven records are in `docs/adr/`. The
permission policy's record is in the OpenCode config, as its ADR 0002.

Detail documents:

| Area | Document |
|---|---|
| Plugin manager, layout, chezmoi, remote behavior, startup, terminal | `foundation.md` |
| Matrix colorscheme | `theme.md` |
| LSP, Mason, treesitter, completion, formatting, linting | `language-tooling.md` |
| OpenCode integration and permission policy | `opencode.md` |

Terms such as base design, deferred loading and easily reversible are
defined in `../../GLOSSARY.md`.

## 1. Problem

I want one Neovim configuration, synced by chezmoi across my Mac, my Arch
desktop and my home server. It should stay close to base Neovim and still
work as a full IDE. It has to integrate with the OpenCode I already have
configured and use my Matrix theme. It has to start fast and stay usable
over SSH, with mosh when SSH lags. It should be a focused set of plugins
that I can read end to end.

## 2. Goals / Non-goals

Goals:

- **Close to base.** Neovim's defaults stay, except for a named list of
  changes.
- **IDE for six languages.** Go, Python, Ruby, TypeScript/JavaScript, C and
  Lua get an LSP server, completion, treesitter and formatting.
- **Highlighting elsewhere.** Bash and config file types get Neovim's
  built-in regex highlighting.
- **OpenCode.** Prompts typed from inside the file, a sidebar TUI, and a
  diff to review before an edit lands.
- **Matrix theme.** The same colors as kitty, Herdr and OpenCode.
- **Fast, and measured.** Startup time has a budget and a script.
- **Works remotely.** The same config over SSH and mosh, with the clipboard
  and colors intact.
- **Reproducible.** The same plugins on every machine (a lockfile), the
  same servers (installed from inside Neovim), the same policy (chezmoi).

Non-goals:

- A distribution such as LazyVim, AstroNvim or kickstart as a base.
- A chat panel drawn by Neovim in place of the OpenCode TUI.
- More languages, until asked for.
- Neovim 0.13's built-in `:connect ssh://` remote UI.
- Special handling for files of a few thousand lines. The size guard covers
  accidental multi-megabyte opens only.
- Highlighting for Hyprland config files.
- A light theme, a dashboard, session persistence or a notification plugin.

## 3. Current state

Checked on 2026-12-04 and 2026-12-05.

**Neovim and the config directory**

- `~/.config/nvim` and `~/.local/share/nvim` were both empty before this
  plan. Nothing of the config exists yet, and it is not in the chezmoi
  source.
- The Mac runs Neovim 0.12.6 from Homebrew. The Brewfile does not pin the
  version. You reported the desktop and the home server as being on 0.12 or
  later; nothing pins those versions either.
- Neovim 0.12.6 bundles seven treesitter parsers: c, lua, markdown,
  markdown_inline, query, vim and vimdoc. It ships regex syntax for every
  language on the list, including Bash, JSON, YAML, TOML, INI, CSS, HTML
  and Dockerfiles.
- Its runtime has no per-server LSP config files. `vim.lsp.config` and
  `vim.lsp.enable` are built in; the server definitions are not.

**Machines and dotfiles**

- Three machines: this Mac, an Arch desktop and a home server. All are Arch
  or macOS, and all are under your control.
- chezmoi manages the dotfiles, with a per-OS split between Arch and macOS.
  The Brewfile lists the Mac's packages, and chezmoi applies it when it
  changes. Nothing manages Arch packages.
- Tools already in the Brewfile: `fd`, `ripgrep`, `fzf`, `shellcheck`,
  `ast-grep`, `luarocks`, Node, Python, `uv`, Ruby, Go and `mosh`.

**Theme**

- `kitty/matrix.conf` holds the Matrix terminal palette, ported from
  OpenCode's theme. Herdr uses the terminal palette with three overrides in
  `herdr/config.toml`.
- OpenCode's two Matrix theme files also define syntax and surface colors.

**OpenCode**

- OpenCode v2, configured in `~/.config/opencode`. The TUI uses the Matrix
  theme and a local TUI plugin (`herdr-opencode/tui.js`).
- `cli.json` sets `session.permissions` to `autoaccept` today.
- `opencode.jsonc` has no permission rules, so OpenCode's default policy
  applies: everything is allowed without asking, including file edits.
- `service.json` was not read, because it is git-ignored.

## 4. Options

Each area's options and tradeoffs are in its detail document.

| Area | Options considered | Chosen | Detail |
|---|---|---|---|
| Plugin manager | `vim.pack`, `lazy.nvim`, `rocks.nvim`, `mini.deps`, vim-plug | `vim.pack` | `foundation.md` section 1 |
| Older Neovim | Warn and continue; warn once and stop | Warn once and stop | `foundation.md` section 2 |
| Config layout | Modules required from `init.lua`; auto-sourced `plugin/` files; one file | Modules required from `init.lua` | `foundation.md` section 3 |
| Deferred loading | Own helper; everything at startup; move to `lazy.nvim` | Own helper, then measure | `foundation.md` section 4 |
| Lockfile sync | Lockfile in chezmoi with an align command; a chezmoi hook; no alignment | Lockfile in chezmoi with an align command | `foundation.md` section 5 |
| Language servers | Mason; system packages | Mason | `language-tooling.md` section 2 |
| LSP config files | Own files; the `nvim-lspconfig` plugin | Own files | `language-tooling.md` section 3 |
| Treesitter scope | IDE languages; everything; none | IDE languages | `language-tooling.md` section 4 |
| Completion | blink.cmp 1.x; blink.cmp V2 on `main` | blink.cmp 1.x | `language-tooling.md` section 5 |
| Colorscheme | Own file; generated with `mini.hues`; a plugin with overrides | Own file, dark only | `theme.md` section 2 |
| Bottom terminal | Own toggle; toggleterm.nvim; `:terminal` by hand each time | Own toggle | `foundation.md` section 10 |
| OpenCode integration | Keep the TUI and connect to it; a panel inside Neovim | Keep the TUI and connect to it | `opencode.md` section 1 |
| Sidebar TUI | Own toggle; `snacks.nvim`; the plugin's default start | Own toggle | `opencode.md` section 3 |
| OpenCode permission requests | Ask for everything; ask for nothing; ask only for what is not easily reversible | Ask only for what is not easily reversible | `opencode.md` section 4 |

## 5. Open questions

None of these needs a decision. Each is an unknown that a ticket verifies
and records.

1. **Edit diffs from OpenCode.** The plugin reads the patch from a field
   that its author marks as specific to OpenCode v2.0.10. Does your
   installed version still send it? If it does not, the diff review needs
   another design. Ticket 16 checks.
2. **Two clients, one request.** When the TUI and Neovim are both connected,
   does answering in one leave the other's prompt open? Ticket 16 records
   what happens.
3. **Auto-approve away from Neovim.** Does your installed OpenCode accept
   `--auto`, or offer an auto-approve toggle in the TUI? And is the toggle
   saved to `cli.json`, or does it last only for the session? Ticket 16
   checks.

   Answered 2026-12-22 for Claude Code, which replaced OpenCode (ADR 0008):
   claudecode.nvim opens the diff itself (1); answering in the diff or in
   the sidebar closes both (2); accept edits (`shift+tab`) is the
   auto-approve mode and lasts for the session (3). Details in
   `docs/reference/claude-code.md`.
4. **Home server readiness.** It needs Node, Go and Ruby for Mason's
   servers, a C compiler for parsers, and `opencode` for the integration.
   Tickets 5 and 14 check and report anything missing.
5. **Search tools through Mason.** Does Mason's registry carry both
   `ripgrep` and `fd`? Ticket 5 checks. Anything missing is installed with
   pacman and noted.
   **Answered 2026-12-05: no, neither.** Mason's registry (608 packages)
   and its registry of system packages carry neither tool, and the older
   `mason-org/registry` no longer exists. Homebrew installs both on the
   Mac (Brewfile); pacman installs both on Arch.
6. **A stable nvim-treesitter.** Does it publish tagged releases to pin, or
   does the pin have to be a commit? Ticket 6 checks.
   **Answered 2026-12-09: a commit.** Its tags (latest `v0.10.0`,
   2025-05) are all on the frozen `master` branch, which does not support
   Neovim 0.12. `main`, the rewrite, has no tags. The pin is commit
   `a7250f67` on `main` (2026-12-08).
7. **Easy debugger additions.** Python and TypeScript/JavaScript adapters
   are added if their setup stays simple. Ticket 21 decides and records.
   Answered 2026-12-22: both added (ticket 21).
8. **Relative line numbers over SSH.** They repaint on every cursor line
   change. Keep them if ticket 14 shows no lag, and drop them if it does.
   Answered 2026-12-22: no lag over ssh to archie, but the owner dropped
   them anyway; plain line numbers stay. `bin/nvim-remote-check` still
   measures them, so the check can be repeated.

## 6. Decision

All of these were decided in the session, and their records were accepted
on 2026-12-05.

| Topic | Decision | Record |
|---|---|---|
| Plugin manager | `vim.pack` | 0001 |
| Older Neovim | One clear message, then nothing else loads | 0001 |
| Config layout | Modules required from `init.lua`, so the version check can stop everything | 0002 |
| Deferred loading | Own helper for plugins used through a command, a key or an event | 0002 |
| Lockfile sync | Lockfile in chezmoi, plus a documented align command | 0002 |
| Startup budget | 100 ms to the first frame on the Mac, 150 ms over SSH | 0002 |
| Language servers | Installed by Mason, with the list in the config | 0003 |
| Search tools | `fd` and `ripgrep` through Mason, where its registry has them | 0003 |
| LSP config files | One short file per server in this config, with no `nvim-lspconfig` | 0003 |
| Treesitter | IDE languages only, with nvim-treesitter pinned to a stable release | 0004 |
| Completion | blink.cmp on the 1.x line. V2 is a later decision | 0005 |
| Colorscheme | One file in this config, dark only | 0006 |
| Agent integration | Claude Code, connected with `coder/claudecode.nvim` (2026-12-22; replaces OpenCode with `NickvanDyke/opencode.nvim`, ADR 0007) | 0008 |
| OpenCode permission policy (no longer used by Neovim, see 0008) | Rules in `opencode.jsonc`. Edits ask and are reviewed as a diff in Neovim. Build, test and read-only commands are allowed. The TUI prompts by default and auto-approves away from Neovim | OpenCode config, ADR 0002 |
| IDE languages | Go, Python, Ruby, TypeScript/JavaScript, C and Lua | `language-tooling.md` section 1 |
| Other files | Regex highlighting for Bash and config file types. Hyprland config files stay plain | `language-tooling.md` section 4 |
| Remote editing | Neovim runs on the far-end machine. SSH first, mosh when SSH lags. chezmoi carries the config and the lockfile | `foundation.md` section 9 |
| Plugins | telescope, blink.cmp, oil.nvim, conform.nvim, nvim-lint, gitsigns, neogit, lualine, which-key, nvim-dap, mini.pairs, mini.surround, indent-blankline.nvim, flash.nvim. Commenting is Neovim's built-in `gc` (mini.comment dropped 2026-12-22) | Section 7 |
| Order of work | Debugger, git and linting come last | Section 7 |
| Leader key | Space | Section 7 |
| Key groups | `<leader>f` for finding, `<leader>o` for Claude Code, `<leader>g` for git, `<leader>d` for the debugger | Section 7 |
| Keymaps | `;` works as `:`, `jk` leaves insert mode, `<leader>t` toggles a terminal at the bottom | Section 7 |
| Debugger | Go and C first. Python and TypeScript/JavaScript if they are easy | Section 7 |

The rest are choices the code will show on its own, so they have no record
of their own:

- `gd` goes to definition. The other LSP keymaps stay at Neovim's defaults.
- `nvim .` opens oil.nvim instead of netrw.
- mini.surround uses the `gs` prefix, because flash.nvim uses `s`.
- The size guard sits at 1.5 MB.
- Over SSH, the clipboard keeps Neovim's default behavior.
- Claude Code keys are the `<leader>o` list in ADR 0008.
- The Claude sidebar toggles on `<leader>ot`.

## 7. Work breakdown

Each ticket is one vertical slice. Hand them to bud in dependency order.
A ticket is not started until the tickets in its `depends on` line are done.

Three rules apply to every ticket:

- Re-add the lockfile to chezmoi after any plugin change
  (`chezmoi add ~/.config/nvim/nvim-pack-lock.json`).
- Run `bin/nvim-check` (from ticket 1) before calling a ticket done.
- Record any startup time change with `bin/nvim-startup` (from ticket 4)
  against the budget of 100 ms.

### Milestone 0: Foundation

A colored, measured, chezmoi-managed Neovim.

**1. Skeleton, version check, options, chezmoi adoption**
`depends on: none`

- `init.lua` with the 0.12 check, then options, the Space leader and the
  plain keymaps (`;` as `:`, `jk`).
- `lua/config/options.lua` with the settings, the 1.5 MB size guard and the
  default clipboard behavior.
- `bin/nvim-check`, a headless script that reports failing health checks.
- Bring `~/.config/nvim` into chezmoi and add a line to the dotfiles README.
  Exclude `.config/nvim/.opencode` and everything under it through
  `.chezmoiignore`: handoffs are working state, not dotfiles.
- Done when `nvim` opens with no errors, the 0.12 check has been exercised
  once with the condition forced, and `chezmoi apply` changes nothing.
- **Done 2026-12-05.** On the Mac, run headless: `nvim` opens with an empty
  `:messages`, the forced check prints one message and nothing else, and
  `chezmoi apply` changes nothing.
  - The size guard switches the filetype inside the `FileType` event, not
    from a scheduled callback. `vim.lsp.enable` checks the buffer's
    filetype at that moment, so a later switch lets a language server
    start. Checked with a real `vim.lsp.enable`: no client on a 3 MB
    Python file, one client on a small file.
  - A file piped in on standard input has no name, so the guard skips it.
  - `nvim-check` also exits 1 when Neovim hits an error while loading the
    config, which `:checkhealth` alone does not report. Warnings are
    printed and never fail it.
  - Decided in the build: Space is also mapped to `<Nop>` in normal and
    visual mode, and `;` is `:` in normal and visual mode.

**2. Matrix colorscheme**
`depends on: 1`

- `colors/matrix.lua` from the palette in `theme.md`, with the terminal
  color fallback.
- Done when `:colorscheme matrix` works, `:Inspect` shows the intended
  groups on a Lua file, and a side-by-side look with the OpenCode TUI finds
  nothing to adjust.
- **Done 2026-12-05.** On the Mac: `:colorscheme matrix` loads with no
  error, `:Inspect` shows the intended groups on a Lua file, and the
  side-by-side look with the OpenCode TUI found nothing to adjust.
  - `init.lua` calls `vim.cmd.colorscheme('matrix')` before any plugin.
  - Loading `colors/matrix.lua` takes about 0.6 ms.
  - The colors of the mapping table in `theme.md` stay where the TUI
    differs from them: properties teal, function calls blue, todo yellow.
  - Decided in the build, to match the TUI's highlighter
    (`packages/theme/src/tui/syntax.ts`):
    - Builtins and tags are red. Escape sequences, regular expressions,
      `import`, `export` and tag attributes are purple and upright.
      Constructors are blue.
    - Comments and keywords are italic and not bold. The keyword that
      introduces a function is blue and upright. The name of a defined
      type is bold.
    - Markdown headings are bold, and level 1 is underlined. Block quotes
      are italic. TODO and NOTE comments are bold and italic.
    - A changed line is gray on the panel background.
  - Decided in the build, where OpenCode has no color:
    - A hint is teal.
    - A deprecated symbol is struck through in salmon, `#ff7171`.
    - The shadow of a floating window uses the border color.
    - The current quickfix entry looks like the cursor line.
  - Only Neovim's own groups keep a color outside the palette: its
    internal error display and the redraw-debug groups.
  - Without true color, the selection, borders and panels fall back to the
    background color and cannot be seen.

**3. Deferred loading, with telescope as the slice**
`depends on: 1`

- `lua/config/defer.lua`: load a plugin on first use, from a stub command,
  a keymap or a one-shot autocmd.
- `lua/config/plugins/telescope.lua`: `<leader>ff` finds files, `<leader>fg`
  live-greps and `<leader>fb` picks a buffer, each loading telescope on
  first use. `telescope.ui.select` replaces `vim.ui.select`.
- Done when telescope is absent from the startup log until its first use,
  and all three keymaps work.
- **Done 2026-12-05.** On the Mac: no file of telescope's is in the startup
  log until its first use. Checked in a second Neovim with a screen
  attached, driven by keystrokes: `<leader>ff` lists the files of a folder
  and Enter opens the chosen file, `<leader>fg` finds a line and Enter
  opens the file on that line, and `<leader>fb` lists the open buffers.
  - `init.lua` requires `config.plugins.telescope` after the colorscheme.
    That module and `config.defer` take about 0.5 ms at startup. Telescope
    itself loads on the first key press, in about 25 ms once it is
    installed.
  - The helper has three entry points: `defer.keys`, `defer.command` and
    `defer.event`. Each takes the plugin's load function. A load shared by
    several of them runs once. A failed load shows its error and the next
    use tries again. A call from inside the load does not start it again.
  - Decided in the build: the picker for `vim.ui.select` is the separate
    plugin `telescope-ui-select.nvim`, because the current telescope does
    not contain it. It loads together with telescope. The lockfile lists
    three plugins now.
  - Decided in the build: if telescope cannot load, `vim.ui.select` shows
    the error once and uses Neovim's own picker for the rest of the
    session. The keys keep trying.
  - `vim.pack`, for the later plugin tickets:
    - `src` is the Git URL, so it has to be a full address.
    - The first `vim.pack` call in a session installs every plugin that
      the lockfile lists and that is not on disk, after one question.
      Until a plugin loads at startup, that happens at the first key
      press. After "Yes", every plugin is installed at the revision the
      lockfile names.
    - After "No", nothing is installed and `vim.pack` empties the
      lockfile. `chezmoi apply` puts the file back.
  - Telescope's window border is drawn in the text color, because its
    border group links to `Normal`. The owner has not looked at it yet.
  - With telescope's defaults, the best match is the bottom line of the
    list, and the arrow keys move the highlight up and down the screen.
    That is left as it is.

**4. Startup measurement and budget**
`depends on: 1, 3`

- `bin/nvim-startup`: runs `nvim --startuptime` and prints the total and
  the ten slowest entries.
- Record the baseline in `docs/reference/performance.md` against the budget
  of 100 ms.
- Done when the numbers are recorded and the startup is inside the budget,
  or a follow-up ticket names what has to be deferred to get there.
- **Done 2026-12-05.** The numbers are in `docs/reference/performance.md`.
  On the Mac, Neovim starts in 12.1 ms with a terminal screen and in
  10.9 ms without one, against the budget of 100 ms. Both are medians of
  five runs.
  - `bin/nvim-startup` starts Neovim five times with no file and prints
    the median, the smallest and the largest time, and the ten slowest
    entries of the median run by their own time.
  - Decided in the build: run in a terminal, it measures with a screen,
    and that median is held against the budget. With `--headless` it
    measures without a screen, anywhere. That number leaves out the
    terminal screen, and it is used to check a change during the build.
  - The owner ran the tool in kitty for the number with a screen.
  - With a screen, Neovim runs as two processes, and one startup log has
    a section for each. The tool measures the section of the process
    named "Embedded", which loads the config and draws the first screen.
    The first version of the tool read the other section and reported
    about 3 ms. The owner's first report showed it: its total was smaller
    than the entries of the same run. If the Embedded section is missing,
    the tool now exits 1 and keeps the log.
  - The config's own work is about 1.4 ms of a run. The rest is Neovim
    starting itself.
  - The cases with a screen were checked in a pseudo-terminal. The tool
    has not run on Arch yet.

### Milestone 1: Editor core

**5. Mason, language servers and search tools**
`depends on: 1`

- Mason loads at startup. Its list installs `gopls`, `pyright`,
  `typescript-language-server`, `ruby-lsp`, `clangd`,
  `lua-language-server`, `tree-sitter-cli`, and `ripgrep` and `fd` where
  Mason's registry has them.
- A health check reports any missing runtime (Node, Go, Ruby) by name.
- Done when each server's command and both search tools resolve inside
  Neovim, and `:checkhealth mason` is clean.
- Built 2026-12-05 on the Mac, Mason 2.3.1. `lua/config/plugins/mason.lua`
  and `lua/config/health.lua` (`:checkhealth config`).
  - Decided in the build: Mason 2 has no `ensure_installed`, so the list
    of seven tools lives in `mason.lua`. Checking what is installed reads
    only the disk; the registry is refreshed only when a tool is missing,
    and installs run in the background with a message per tool.
  - Decided in the build: a missing runtime is an ERROR, so
    `bin/nvim-check` fails on a machine whose servers cannot run. The
    check also names a C compiler, as ADR 0003 says.
  - `ripgrep` and `fd` are not in Mason's registry (open question 5). On
    the Mac they come from Homebrew. On Arch they still have to be
    installed with pacman.
  - First launch installed the seven tools in about 20 s. Quitting during
    an install aborts it and leaves nothing behind; the next start
    installs only what is missing.
  - All nine commands resolve inside Neovim; `tree-sitter` is 0.27.2.
  - `:checkhealth mason`: 0 errors, 6 warnings, all for runtimes no tool
    on the list uses (wget, Composer, PHP, javac, java, julia).
  - Startup without a screen: 15.9 ms, up from 10.9 ms. Mason's own file
    is 0.8 ms and `vim.pack` 0.7 ms of that. With a screen, in kitty:
    16.2 ms (15.8 to 37.8), up from 12.1 ms.
  - Decided with the owner: "clean" means no errors. The six warnings are
    expected and stay.
  - Decided with the owner after review: a headless run installs nothing,
    because it quits at once and would abort the installs; only a session
    with a screen installs. `:checkhealth config` also reports `rg` and
    `fd`, as warnings, since telescope falls back to `find` and `grep`.
- **Done 2026-12-05.**

**6. Treesitter for the IDE languages**
`depends on: 5`

- nvim-treesitter, pinned to a stable release, and its registry dependency.
  A `PackChanged` autocmd runs the parser install after install and update.
- A `FileType` autocmd starts treesitter highlighting and folds for Go,
  Python, Ruby, JavaScript, TypeScript, TSX, C and Lua.
- Done when the six parsers are built on first launch and `:Inspect` shows
  treesitter groups in each of the eight languages.
- Build note from ticket 1: the `FileType` handler must read the buffer's
  current filetype, not `args.match`. The size guard in `options.lua`
  changes the filetype inside the same event, and `args.match` still
  carries the original name.
- Build note from ticket 2: Neovim 0.12.6 already highlights Lua and
  Markdown with treesitter. C still uses regular syntax, so the handler
  starts treesitter for C and the six installed parsers. Lua needs
  nothing.
- Built 2026-12-09 on the Mac. `lua/config/plugins/treesitter.lua`,
  required after Mason and before telescope.
  - nvim-treesitter's `main` needs no other plugin; the "registry
    dependency" above does not exist.
  - Decided in the build: like Mason, a headless run builds nothing; only
    a session with a screen builds. On a new machine the build waits for
    Mason to finish installing `tree-sitter-cli`.
  - Decided in the build: a language counts as built only when its parser
    and its queries are both in place, and a missing one is rebuilt with
    `force`. A build cut short by quitting leaves the parser without
    queries, and nvim-treesitter's own check counts that as installed; it
    happened to Ruby in testing, and the next start repaired it. The
    JavaScript family also needs the shared `ecma` and `jsx` queries, so
    those count too.
  - Found in review: a file opened before its parser was built stayed on
    regex highlighting for the session. After a build, treesitter now
    restarts in every window showing one of the eight filetypes, and
    `runtimepath` is set to itself so Neovim drops its cached (missing)
    queries. Checked both ways with a screen: no parser at all, and a
    parser without queries.
  - Decided in the build: files open with all folds open (`foldlevel` 99,
    set per window in the same handler); Neovim's default closes them.
  - Fixed 2026-12-18: a buffer loaded with no window showing it (an LSP
    rename across files) got treesitter highlighting but no folds, because
    `FileType` ran in a temporary window. Folds are now set for every
    window showing the buffer, and on `BufWinEnter` for one shown later.
    A window that already has them keeps its fold level.
  - The six parsers built in about 5 s each run. nvim-treesitter prints
    about four lines per parser, which can raise Neovim's `-- More --`
    prompt on the first launch in a small window.
  - All eight languages show treesitter captures and folds; Bash stays on
    regex; a file the size guard marks `bigfile` gets no treesitter.
  - `:checkhealth nvim-treesitter` shows the installed languages as OK.
  - Startup without a screen: 17.9 ms, up from 15.9 ms. With a screen, in
    kitty: 19.3 ms (18.8 to 22.0), up from 16.2 ms.
- **Done 2026-12-09.**

**7. LSP wiring**
`depends on: 5`

- `lsp/` files for `gopls`, `pyright`, `ts_ls`, `clangd`, `ruby_lsp` and
  `lua_ls`, enabled with `vim.lsp.enable`. Inlay hints on.
- `gd` goes to definition. The other keymaps stay at Neovim's defaults.
- Built 2026-12-09 on the Mac. Six files in `lsp/` (command, filetypes,
  root markers), and `lua/config/lsp.lua`, required last in `init.lua`.
  - Decided in the build: `gd` is set per buffer on `LspAttach`, so it
    keeps Neovim's meaning where no server is attached.
  - Decided in the build: `clangd` takes only `c`, and `ruby_lsp` only
    `ruby`, the languages on the list.
  - In a Go module: diagnostics, definition, references, hover, rename
    (two files), code actions (seven) and `gd` all work. Each of the other
    five servers starts and initialises on its own filetype.
  - `:checkhealth vim.lsp` warns that `gotmpl` is not a known filetype; it
    is kept from the `lsp/gopls.lua` example in `language-tooling.md`.
  - Startup without a screen: 22.5 ms, up from 17.9 ms. `vim.lsp` now
    loads at startup (`vim.lsp.util` 0.9 ms, `vim.lsp.protocol` 0.8 ms).
- Done when definition, rename, references, code actions, diagnostics and
  hover all work in a Go file.
- **Done 2026-12-09.** Marked on 2026-12-18 from the build notes above,
  which meet the criterion.

**8. Completion with blink.cmp**
`depends on: 7`

- blink.cmp on the 1.x line, with LSP, snippet, buffer and path sources.
- Done when the menu appears with fuzzy matching in the IDE languages,
  snippets jump between placeholders, and the startup cost is recorded.
- Built 2026-12-18 in a Linux sandbox with Neovim 0.12.7, not yet on the
  Mac. `lua/config/plugins/completion.lua`, required after telescope.
  `vim.pack` resolved `1.*` to v1.10.2; the lockfile lists six plugins.
  - The 1.x release carries the prebuilt fuzzy matcher (open question in
    ADR 0005). On first load blink.cmp downloads it with `curl` for the
    checked-out tag, so cargo is not needed and `:checkhealth config` does
    not check for it. `:checkhealth blink.cmp` checks curl, git and the
    matcher itself. Without the download it falls back to its Lua matcher
    with a warning (the default `prefer_rust_with_warning`).
  - Decided in the build: blink.cmp loads at startup, not on the first
    `InsertEnter`. Its `plugin/` file adds its completion capabilities to
    every server through `vim.lsp.config('*')`, and that has to happen
    before the first server starts, which is when the first file opens.
  - Decided in the build: the `default` keymap preset, the closest to
    Neovim's own completion (`<C-y>` accepts, `<Tab>`/`<S-Tab>` jump in a
    snippet), and the `normal` Nerd Font variant, because kitty uses
    JetBrainsMono Nerd Font, not its Mono variant. Everything else is
    blink.cmp's default.
  - The snippets source finds no snippets yet: there is no
    friendly-snippets and no `snippets/` folder in this config. Snippets
    come from the language servers. gopls sends placeholders only with
    `usePlaceholders`, which was off; it is now on in `lsp/gopls.lua`
    (decided 2026-12-19).
  - Checked with a screen, driven by keystrokes: in Go, `grev` finds
    `greetEveryone` from gopls; in Python, `usdn` finds `user_display_name`
    from pyright; in TypeScript, `Math.flr` finds `floor`. `./` in a string
    lists the folder's files, and words from the buffer show in a comment.
    With `usePlaceholders` turned on for the test, accepting
    `greetEveryone` gave `greetEveryone(name string, count int)`, and
    `<Tab>` moved from the first placeholder to the second. C, Ruby and
    Lua were not checked: their servers come from Mason, and Mason's
    registry was out of reach in the sandbox.
  - blink.cmp also completes the `:` command line by default. Kept
    (decided 2026-12-19): no menu until `<Tab>`, as in Neovim's own.
  - `rust` stays in `pkglist.txt` and the `Brewfile` as a general toolchain;
    its notes no longer say it is there for blink.cmp (decided 2026-12-19).
  - Startup in the sandbox: about 7 ms more without a screen (25.6 ms
    against 18.2 ms) and about 8 ms more with one (33.4 ms against
    25.7 ms). `require('config.plugins.completion')` is the slowest entry,
    about 4.9 ms. The Mac numbers are still to be measured.
- **Done 2026-12-21.** The owner accepted the build. The check on the Mac
  (C, Ruby and Lua, and the startup number with a screen) is tabled for
  later; ticket 14's remote check is a natural place for it.

**9. oil.nvim as the file browser**
`depends on: 3`

- oil.nvim replaces netrw, so `nvim .` opens its listing. `-` opens the
  parent directory.
- Done when `nvim .` shows the listing and renaming, creating and deleting
  work from it.
- Built 2026-12-21 in a Linux sandbox with Neovim 0.12.7, not yet on the
  Mac. `lua/config/plugins/oil.lua`, required after blink.cmp. The
  lockfile lists seven plugins.
  - oil.nvim loads at startup, as section 4 of `foundation.md` says: it has
    to be in place before the first folder opens, and its README advises
    against deferring it.
  - Like telescope and Mason, it follows its default branch, held by the
    lockfile; it is not pinned to a release.
  - `default_file_explorer` sets `loaded_netrw`, so netrw's plugin file now
    stops at once: about 0.01 ms, down from about 0.5 ms.
  - Decided in the build: `-` is mapped globally to `:Oil`, which opens the
    folder of the current file. It replaces Neovim's `-` motion (up a line,
    to the first non-blank); `k^` does the same. Inside oil, its own `-`
    goes up a level.
  - Added 2026-12-22 at the owner's request: `<leader>e` opens oil too.
  - Decided in the build: everything else is oil's default.
  - Decided with the owner 2026-12-22: `-` replacing Neovim's `-` motion is
    fine. Deletes go to the trash (`delete_to_trash`): the freedesktop
    trash on Arch, `~/.Trash` on the Mac, where oil can show the trash only
    as one folder. `g\` in oil shows it.
  - Decided with the owner 2026-12-22: icons from mini.icons
    (`nvim-mini/mini.icons`), set up before oil, which picks it up. Each
    `MiniIcons*` group takes the Matrix color of its hue in
    `colors/matrix.lua` (first all the comment gray; changed the same day
    to follow the kitty and Herdr palette, at the owner's word). Its Nerd Font
    glyphs need the terminal's Nerd Font, which kitty has. The lockfile
    lists eight plugins.
  - Checked in the sandbox: a delete shows as TRASH in the confirmation
    window, and the file lands in the freedesktop trash with its
    `.trashinfo`. `require('mini.icons')` is
    about 2 ms at startup. The Mac's trash is not checked yet.
- **Done 2026-12-22.** The owner merged the follow-up (PR #8). The Mac
  check (its trash and the startup number) is tabled with ticket 8's.
  - Checked with a screen, driven by keystrokes: `nvim .` shows the
    listing in place of netrw. Changing `alpha.txt` to `renamed.txt`,
    deleting the `beta.txt` line and adding a `new.txt` line, then `:w`,
    showed one window with MOVE, DELETE and CREATE; after `y` the folder on
    disk held `new.txt`, `renamed.txt` (with the old content) and `sub`.
    Enter opens a folder or a file; `-` in a file opens its folder, and
    `-` in oil goes up a level.
  - Startup in the sandbox: `require('config.plugins.oil')` and
    `require('oil')` are about 2.6 ms together. The end-to-end difference
    was between 0.5 and 7.7 ms over three interleaved pairs, inside the
    sandbox's noise that day. The Mac numbers are still to be measured.

**10. lualine and which-key**
`depends on: 3`

- lualine in Matrix colors: mode, git branch, file name, diagnostics,
  cursor position.
- which-key shows the `<leader>f`, `<leader>o`, `<leader>g` and `<leader>d`
  groups, with descriptions set before the plugins behind them land.
- Done when the statusline renders and pressing the leader key shows the
  groups.
- Built 2026-12-22 in a Linux sandbox with Neovim 0.12.7, not yet on the
  Mac. `lua/config/plugins/lualine.lua` and
  `lua/config/plugins/which-key.lua`, required after oil. The lockfile
  lists ten plugins.
  - Colors (the owner, 2026-12-22: "follow my Herdr and kitty Matrix
    theme"): lualine's `auto` theme came out gray in normal mode and with
    shifted greens, so the theme is written out in `lualine.lua` from the
    Matrix palette, in Herdr's look. The mode block is a bright color with
    near-black text, like Herdr's focused tab: green in normal mode (Herdr's
    accent `#2eff6a`), blue in insert, purple in visual, red in replace,
    yellow on the command line, teal in a terminal. The branch sits on
    Herdr's active-row green `#1e2a1b`; the rest is the panel color. The
    hex values repeat those in `colors/matrix.lua`.
  - The sections are the five the plan names: mode, git branch, file name,
    diagnostics, and line:column. lualine reads the branch from `.git`
    itself, without gitsigns.
  - which-key keeps its defaults; its window links to the standard groups.
    It hides a group with no keys in it, so `<leader>o`, `<leader>g` and
    `<leader>d`, which have no keys until their tickets, each get an
    `expand` function that lists nothing; which-key then shows them. Until
    those keys exist, Space then `o` falls through to `o` (Space does
    nothing), and the same for `g` and `d`.
  - Decided with the owner 2026-12-22: `showmode` is off, since the
    statusline shows the mode, and Space then `o`, `g` or `d` falling
    through is fine until those keys exist.
  - Checked with a screen, driven by keystrokes, in a git repository with a
    Go file holding two errors: the statusline reads `NORMAL`, `main`,
    `bad.go`, two errors and `1:1`, in the theme's colors (read back from
    `lualine_*` groups). Space shows `+Find`, `+OpenCode`, `+Git` and
    `+Debugger`; Space then `f` shows the three telescope keys with their
    descriptions.
  - Startup in the sandbox: `require('config.plugins.lualine')` is about
    5.7 ms, the largest single entry so far; which-key does not reach the
    ten slowest. The end-to-end difference was 2 to 12 ms over three
    interleaved pairs, in heavy sandbox noise. The Mac numbers are still to
    be measured.
- **Done 2026-12-21.** The owner merged the build (PR #9).

**11. Editing conveniences**
`depends on: 3`

- mini.pairs, mini.comment (`gcc`, `gc` with a motion), mini.surround on
  the `gs` prefix, indent-blankline.nvim and flash.nvim.
- Done when each one is shown working in a single file and `:map` shows no
  conflicting mappings.
- Built 2026-12-22 in a Linux sandbox with Neovim 0.12.7, not yet on the
  Mac. `lua/config/plugins/editing.lua`, required after which-key. The
  lockfile lists fourteen plugins.
  - Decided with the owner 2026-12-22: no mini.comment. Neovim has had
    `gcc` and `gc{motion}` built in since 0.10 (`runtime/lua/vim/_comment.lua`
    in 0.12.7), so the plugin would only replace them.
  - mini.surround's keys move from `s…` to `gs…`: `gsa` adds, `gsd`
    deletes, `gsr` replaces, `gsf`/`gsF` find and `gsh` highlights, with
    mini.surround's `n` and `l` suffixes. They take over `gs` (sleep).
  - Decided in the build: flash.nvim's `s` jumps and `S` selects a
    treesitter node, in normal, visual and operator-pending mode. They
    replace Neovim's `s` and `S` (`cl` and `cc` do the same). flash's
    other defaults stay: its labels also appear on `f`, `F`, `t` and `T`,
    and the regular `/` search is left alone.
  - Confirmed with the owner 2026-12-22: flash's labels on `f`, `F`, `t`
    and `T` stay, and `gs` for surround is fine.
  - mini.pairs and indent-blankline keep their defaults. Their colors come
    from the standard groups.
  - Checked with a screen, driven by keystrokes, in a Lua file: `{` gave
    `{}`; `gcc` commented a line; `gsaiw"` turned `hello` into `"hello"`;
    the indent guides show at each level; `s` then `pr` put a label on the
    one match, and the label jumped there; `S` labeled the enclosing
    treesitter nodes.
  - `:map`: no duplicate mapping in normal, visual, operator-pending or
    insert mode, and which-key's health check finds no overlapping or
    duplicate keymaps.
  - Startup in the sandbox: `require('config.plugins.editing')` is about
    6.5 ms with the four plugins in it (`mini.surround` 1.8 ms of it). The
    end-to-end difference was 6 to 20 ms over three interleaved pairs, in
    sandbox noise that was heavier than ever that day. The Mac numbers are
    still to be measured.
- **Done 2026-12-22.** The owner merged the build (PR #10).

**12. Filetype detection for dotfiles**
`depends on: 1`

- Detection rules so that chezmoi source files highlight correctly:
  `dot_zshrc` as zsh, and files ending in `.tmpl` by the name underneath.
- Done when both cases highlight in the chezmoi source directory.
- Built 2026-12-22 in a Linux sandbox with Neovim 0.12.7.
  `lua/config/filetype.lua`, required from `init.lua` right after the
  options, before anything can open a file.
  - Decided in the build: the rule is general, not two cases. Every path
    component loses chezmoi's attributes, the prefixes and the `.tmpl` and
    `.literal` suffixes from chezmoi's source state attributes reference
    (https://www.chezmoi.io/reference/source-state-attributes/), `dot_`
    becomes `.`, and the file gets the filetype of the path it becomes. So
    `private_dot_ssh/config` is `sshconfig` and `dot_config/git/config` is
    `gitconfig` too. `literal_` stops the parsing, as in chezmoi.
  - Decided in the build: it works on any path, not only under the chezmoi
    source directory. Finding that directory means running
    `chezmoi source-path`, a process per file, and the source lives in a
    different place on each machine. A name outside chezmoi that starts
    with an attribute, such as `run_tests.py`, keeps its own filetype,
    because the rule only runs when Neovim finds none (`.tmpl` aside).
    Confirmed with the owner 2026-12-22.
  - `.tmpl` files: Neovim calls them `template`. A pattern with the highest
    priority runs first and gives them the target's filetype; a `.tmpl`
    whose target has no filetype (`x.tmpl`) stays `template`. Other names
    go through a catch-all pattern with the lowest priority, so it runs
    only when nothing else matched.
  - Template syntax (`{{ … }}`) is highlighted as part of the target
    language; there is no Go template highlighting inside.
  - Checked with `vim.filetype.match` and by opening the real source files:
    `dot_zshrc` and `dot_zshenv.tmpl` are `zsh`,
    `run_onchange_after_brew-bundle.sh.tmpl` is `sh`,
    `dot_claude/private_settings.json.tmpl` is `json`,
    `dot_config/git/config` is `gitconfig`, `private_dot_ssh/config` is
    `sshconfig`; `dot_config/kitty/kitty.conf` and `executable_foo.sh`
    keep their own matches. With a screen, `:Inspect` on
    `dot_zshenv.tmpl` shows `zshComment`.
  - Startup: `require('config.filetype')` is about 0.55 ms of its own.
    `vim.filetype` loads at startup either way.
- **Done 2026-12-22.** The owner merged the build (PR #11).

**13. Terminal at the bottom**
`depends on: 1, 2`

- `<leader>t` opens one long-lived shell in a horizontal split at the
  bottom, about a third of the window high. The same key closes it, and
  reopening returns to the same shell. Inside the terminal, `<C-space>`
  hides it.
- The terminal takes its colors from the colorscheme.
- Done when the toggle works from both sides, the shell survives being
  hidden, and `<C-space>` does not clash with your shell.
- Built 2026-12-22 in a Linux sandbox with Neovim 0.12.7.
  `lua/config/terminal.lua`, about 90 lines with comments, required from
  `init.lua` after the keymaps. No plugin, as `foundation.md` section 10
  decided.
  - `new()` makes one toggle: a `botright` split a third of the window
    high (at least 3 lines), a buffer with `bufhidden=hide` so closing the
    window leaves the shell running, and a new shell only when there is
    none or the last one exited. The OpenCode sidebar (ticket 15) is meant
    to reuse it.
  - `<C-Space>` is a terminal-mode key on that terminal's buffer only, so
    other terminals pass it to their program. Neovim takes the key before
    the shell sees it: zsh's emacs keymap has `^@` as set-mark-command,
    which this terminal gives up. No zsh plugin here, kitty, Herdr,
    Hyprland or AeroSpace config binds Ctrl-Space. On the Mac, Ctrl-Space
    is macOS's "previous input source" shortcut when more than one input
    source is on (from trained knowledge; not checked on the Mac).
  - Checked with a screen, driven by keystrokes, in a 30-line window:
    Space t opened a 10-line terminal at the bottom with the cursor in it;
    `FOO=42` there, then `<C-Space>` hid it, and Space t brought back the
    same shell (`echo $FOO` gave 42). From the terminal's normal mode,
    Space t closed it; `:q` in it closed only the window, and the shell
    was still there next time. After `exit`, Space t started a new shell
    and the old buffer was gone.
  - Startup: `require('config.terminal')` is about 0.14 ms.
- **Done 2026-12-22.** The owner merged the build (PR #12).

**14. Remote check over SSH and mosh**
`depends on: 5, 6, 7, 8`

- On the Arch desktop and the home server: first launch installs the
  plugins from the lockfile and Mason's tools.
- Check that `"+y` reaches the Mac's clipboard under SSH and under mosh,
  and that the Matrix colors are unchanged.
- Record startup time over SSH in `docs/reference/remote.md` against the
  budget of 150 ms, and record the answers to open questions 4 and 8.
- Done when the results are written down and every failure has become a
  ticket.
- Built 2026-12-22: `bin/nvim-remote-check`, run on the remote machine
  from a session opened on the Mac, once over SSH and once over mosh. It
  finds the transport (mosh by its `mosh-server` process, SSH by
  `SSH_CONNECTION`), checks that every lockfile plugin and Mason tool is
  installed (and offers the first launch if not), runs `bin/nvim-check`,
  lists missing commands (open question 4), copies a token with `"+` and
  asks whether the Mac got it, shows the Matrix colors to compare, runs
  `bin/nvim-startup` with a screen, and asks about lag with relative
  numbers (open question 8). It prints a Markdown block for
  `docs/reference/remote.md`.
  - Checked in the cloud sandbox under tmux with a faked SSH session: every
    step ran and printed the block. The clipboard probe found no provider
    there, as expected: tmux does not answer Neovim's OSC 52 query.
  - Still to do on the owner's machines: run it four times (Arch desktop
    and home server, each over SSH and mosh) and paste the blocks in.
- **Done 2026-12-22.** archie over ssh is recorded in `remote.md` (startup
  74.9 ms against 150, OSC 52 clipboard and colors fine, no lag). Its health
  errors led to the dotfiles install audit. The owner reported the other
  runs good without numbers; the desktop is taken apart for now.

### Milestone 2: The coding agent

Changed 2026-12-22: Claude Code, not OpenCode (ADR 0008). Tickets 15 and 16
are rewritten for it. Ticket 17 is closed: `<leader>ot` in ticket 15 already
toggles the sidebar.

**15. Connect Neovim to Claude Code** (was: Connect Neovim to OpenCode)
`depends on: 10`

- `coder/claudecode.nvim` with the `<leader>o` keymaps in ADR 0008.
- lualine shows when a Claude session is connected. Buffers reload when
  Claude edits them.
- Added 2026-12-22 at the owner's request: a setup assistant, the
  `setup-guide` Claude skill (chezmoi source `dot_claude/skills/`), asked
  with `<leader>oh`. The owner chose a skill that reads the live config and
  docs over a maintained summary file or reading GitHub.
- Done when Claude in the sidebar connects (`/ide` shows Neovim), a sent
  selection reaches it, an edit opens as a diff and `:checkhealth
  claudecode` is clean.
- Built 2026-12-22 (DOT-13), in `lua/config/plugins/claude.lua`:
  - claudecode.nvim v0.4.0, `native` terminal provider, sidebar on the
    right at 35%. It loads on `VimEnter`, scheduled after the first screen:
    its own load is about 10 ms (sandbox), and at startup it is now about
    0.1 ms. It has to run in every Neovim so that a Claude started outside
    finds it.
  - v0.4 gives the sidebar buffer no filetype (later versions use
    `claudecode`), so the `<C-Space>` hide key is set on `TermOpen` for a
    terminal whose command is `claude`.
  - `checktime` on `FocusGained`, `BufEnter` and `TermLeave` reloads files
    Claude wrote without a diff.
  - `<leader>oh` asks for a question with `vim.ui.input`, then sends
    `/setup-guide <question>` to the running sidebar, or starts `claude`
    with it.
  - Checked in the cloud sandbox in tmux: the lock file appears under
    `~/.claude/ide/` and goes on quit; `<leader>ot` opens Claude in the
    sidebar, `<C-Space>` hides it and `<leader>ot` brings back the same
    session; `<leader>oh` started `claude "/setup-guide <question>"`. Claude
    there stopped at its first-run setup, so the connection, sending, diffs
    and the lualine marker are still to check on the owner's machine.
  - `:checkhealth claudecode` with a screen: all OK (server running, lock
    file present, CLI found). `bin/nvim-check claudecode` cannot see it:
    headless, its commands run before `VimEnter`, so the plugin is not
    loaded yet.
- **Done 2026-12-22.** The owner merged the build (PR #20) and confirmed on
  their machine that it all works.

**16. Claude Code edit review and permissions** (was: Permission policy in
OpenCode)
`depends on: 15`

- Check and record each case: a single-file edit opens its diff in Neovim;
  a multi-file edit; accept-edits mode; a build or test command runs with
  no prompt; `go test && rm -rf build` prompts; answering in the sidebar and
  answering in the diff.
- Done when the results are in `docs/reference/claude-code.md` and the
  permission rules in the chezmoi source for `~/.claude/settings.json` match
  them, with any change reviewed by the owner.
- Built 2026-12-22 (DOT-16): results in `docs/reference/claude-code.md`.
  Edits open one diff per file; `:w` / `:q` in the diff or an answer in the
  sidebar both settle it. Accept edits skips the diff and also ran
  `go vet && rm -rf build` with no prompt, so the settings now ask for `rm`,
  `git push` and `git reset --hard`, and allow `go build` and `go test`
  (repo ADR 0007).
- **Done 2026-12-22.** The owner chose those rules and merged the build
  (PR #21).

**17. Sidebar TUI toggle** (closed 2026-12-22)

- Closed by the owner: `<leader>ot` from ticket 15 opens and hides the
  sidebar, and the same session comes back.

### Milestone 3: Git, linting, debugger

**18. gitsigns and neogit**
`depends on: 10`

- gitsigns loads when a file in a Git repository is first read; its change
  counts appear in lualine.
- neogit, with diffview, loads on first use from `<leader>gg`.
  `<leader>gb` shows blame, and `]h` and `[h` move between hunks.
- Done when signs appear in a modified file, neogit opens, and the startup
  cost is recorded.
- Built 2026-12-22 (DOT-14), in `lua/config/plugins/git.lua`:
  - gitsigns v2.x (lockfile range `2.*`; v2.1.0 is from 2026-03). The first
    `BufReadPost` or `BufNewFile` of a file under a `.git` folder schedules
    its load, so a file opened from the shell draws first; the load is about
    5 ms (sandbox). Then it attaches to every buffer by itself.
  - Keys on each attached buffer: `]h` / `[h` next and previous hunk,
    `<leader>gb` blame for the line, and, added, `<leader>gp` to preview
    the hunk.
  - lualine shows the added, changed and removed counts beside the branch,
    read from gitsigns (`vim.b.gitsigns_status_dict`), in the Matrix diff
    colors.
  - neogit and diffview load on the first `<leader>gg` or `:Neogit`.
    Changed from the plan: no plenary. neogit's main branch replaced it
    with built-in modules after v3.0.0 (2025-09), so the lockfile pins a
    neogit commit (2026-12-14) instead of that release. diffview's last
    commit is from 2024-06; the owner chose it over codediff.nvim (a native
    library downloaded on first use) and no diff viewer.
  - diffview asks for nvim-web-devicons, so mini.icons stands in for it
    (`mock_nvim_web_devicons`).
  - neogit's menus use `vim.ui.select`: its telescope integration would need
    telescope loaded, and telescope loads on first use.
  - Checked in the sandbox with a screen: signs and `+1` in lualine in a
    modified file, `]h`, `<leader>gp` and `<leader>gb`; `<leader>gg` opened
    neogit's status, and its diff popup (`d`, then `u`) opened diffview with
    the side-by-side diff.
- **Done 2026-12-22.** The owner merged the build (PR #22).

**19. Format on save**
`depends on: 5`

- Mason installs `ruff`, `prettier`, `stylua` and `rubocop`. conform.nvim
  loads on the first save and formats Python, TypeScript/JavaScript and
  Lua. Go, C and Ruby keep formatting through their language servers.
- Done when saving a file in each of the six languages leaves it formatted.
- Built 2026-12-22 (DOT-10), in `lua/config/plugins/format.lua`:
  - conform.nvim on the 9.x line (v9.1.0), added on the first save. Its own
    `format_on_save` hook is not used: set up during the first save, it
    would miss that save. A `BufWritePre` autocmd of the config's own loads
    conform and calls `format` with `lsp_format = 'fallback'`, so one hook
    covers all six languages. Buffers with a `buftype` (oil, terminals,
    help) are skipped.
  - Formatters: `ruff_format` for Python, `prettier` for TypeScript and
    JavaScript (conform prefers the project's own from `node_modules`),
    `stylua` for Lua, `rubocop` for Ruby. Go and C format through gopls and
    clangd.
  - Ruby differs from the plan: ruby-lsp formatted nothing in a file
    outside a bundle that lists rubocop, so conform runs `rubocop` itself.
    rubocop runs as a server that takes about 2 s to start, so Ruby saves
    get a 3000 ms timeout and the rest 1000 ms. The server keeps running
    after Neovim quits (`rubocop --stop-server` stops it).
  - `.stylua.toml` (source `dot_stylua.toml`) holds this config's style: two
    spaces, single quotes, 120 columns. Without it stylua would indent with
    tabs. The config was run through stylua once, so saving a file here
    changes only what you edit; six files had long lines wrapped.
  - Checked headless in the sandbox, with each tool installed by hand: a
    badly formatted file in each of the six languages was formatted on
    `:w` (Ruby with the rubocop server not yet running). A shell file,
    which has no formatter, saved unchanged with no error.
  - Startup: `require('config.plugins.format')` is about 0.1 ms.
  - The owner's answers (2026-12-22): the slow first Ruby save is fine;
    prettier and ruff format every file, also in projects without their
    config; and a way to turn it off is wanted. Added with ticket 20's
    change: `:FormatToggle` turns format on save off or on for every
    buffer, `:FormatToggle!` for the current buffer, until Neovim quits.
- **Done 2026-12-22.** The owner merged the build (PR #15).

**20. Linting with nvim-lint**
`depends on: 5`

- nvim-lint loads on the first save and on leaving insert mode. It runs
  `shellcheck` on shell files, `ruff` on Python and the project's `eslint`
  on TypeScript and JavaScript.
- Done when a deliberate mistake shows up as a diagnostic in a shell file
  and a Python file.
- Built 2026-12-22 (DOT-11), in `lua/config/plugins/lint.lua`:
  - nvim-lint, added on the first save or the first time insert mode is
    left; that event lints too. It publishes no releases, so the lockfile
    pins the commit. Linters run in the background.
  - shellcheck for `sh` and `bash`, ruff for Python, eslint for
    TypeScript and JavaScript. zsh files are not linted: shellcheck does
    not support zsh.
  - eslint is the project's own: `node_modules/.bin/eslint` in the nearest
    folder above the file that has `node_modules`, run from that folder.
    nvim-lint by itself looks only in Neovim's working directory and falls
    back to an eslint on PATH. A project without its own eslint is not
    linted. Running it runs the project's code and plugins, as
    `npm run lint` would.
  - Skipped: buffers with a `buftype`, chezmoi `.tmpl` files (shellcheck
    would report only the template syntax), and a linter that is not
    installed. `:checkhealth config` warns when shellcheck is missing.
  - Checked headless in the sandbox: shellcheck flagged an unquoted `$1`,
    ruff an unused import (beside pyright's own hint), and the project's
    eslint an unused variable. A `.sh.tmpl` file, and a `.js` file outside
    any project, got no lint diagnostics and no error. Leaving insert mode
    in an unsaved shell file linted it.
  - Startup: `require('config.plugins.lint')` is about 0.1 ms.
- **Done 2026-12-22.** The owner merged the build (PR #16).

**21. Debugger with nvim-dap**
`depends on: 5, 10`

- nvim-dap under `<leader>d`, loaded on first use. Adapters: `delve` for Go
  and `codelldb` for C. `debugpy` and `js-debug-adapter` are added if their
  setup stays simple (open question 7).
- Done when a breakpoint and stepping work in Go and C, and the ticket
  notes say which other languages were added and why.
- Built 2026-12-22 (DOT-15), in `lua/config/plugins/dap.lua`:
  - nvim-dap only, pinned by commit (the 0.10.0 release is from 2025-03;
    the main branch lists Neovim 0.12.7 as supported). No UI plugin:
    nvim-dap's REPL and float widgets cover scopes and values, so the
    dependency list stays at one.
  - Keys, all loading it on first use: `<leader>dc` start or continue,
    `<leader>db` breakpoint, `<leader>dB` conditional breakpoint,
    `<leader>dn` / `<leader>di` / `<leader>do` step over, into and out,
    `<leader>dl` run last, `<leader>dq` stop, `<leader>dr` REPL,
    `<leader>dh` value under the cursor, `<leader>ds` scopes. `q` closes a
    debugger float.
  - Adapters from Mason, each configured by hand: delve (`dlv dap`) with
    "this package", "the tests in this package" and "this file"; codelldb,
    asking for the program, with output in the REPL; debugpy, with the
    project's `.venv` or `venv` Python when there is one; js-debug for
    JavaScript and TypeScript.
  - Python and TypeScript/JavaScript were added: each took one adapter and
    one launch entry (open question 7).
  - Checked in the sandbox with a screen, a small add() program in each of
    Go, C, Python, JavaScript and TypeScript: breakpoint hit, step over,
    scopes showed a, b and s; in Go also step into and out. codelldb's own
    terminal printed a parse error when the program ended, so C output goes
    to the REPL (`terminal = 'console'`).
  - The sandbox's Go 1.24 is too old for the newest delve (it needs 1.26);
    the owner's machines have Go 1.27.
- **Done 2026-12-22.** The owner merged the build (PR #23).

**22. Final docs and re-measurement**
`depends on: 17, 18, 19, 20, 21`

- `docs/ARCHITECTURE.md`: what lives where and how the pieces connect.
- `docs/reference/`: the module map, the plugin update recipe and the
  remote notes.
- Run `bin/nvim-startup` again with everything installed and compare the
  result with the budget.
- Done when the documents match the config and the final numbers are
  recorded.
- Build note from ticket 3: the plugin update recipe should say that a
  declined install empties the lockfile, and that `chezmoi apply
  ~/.config/nvim/nvim-pack-lock.json` puts the file back.
- Built 2026-12-22 (DOT-18): `docs/ARCHITECTURE.md`;
  `docs/reference/modules.md` (every file, when it loads, its keys);
  `docs/reference/plugins.md` (the 21 plugins and their pins, first launch
  and the emptied lockfile, the update recipe from `foundation.md` section
  5 checked against `:help vim.pack`); `remote.md` filled in from ticket
  14's runs. Final startup: 74.9 ms on archie over ssh (budget 150 ms);
  68.0 ms in the sandbox; 82.5 ms on the Mac with Neovim 0.13.0 (budget
  100 ms). `bin/nvim-check` under 0.13.0 is clean.
- **Done 2026-12-22.** The owner merged the docs (PR #27) and ran the Mac
  measurement.
