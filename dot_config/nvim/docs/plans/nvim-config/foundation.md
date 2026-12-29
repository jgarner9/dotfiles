# Foundation: plugin manager, layout, chezmoi, remote behavior, startup, terminal

Detail document for `plan.md`. The decisions were made in the session.
Each has a record in `docs/adr/`, accepted on 2026-12-05.

## 1. Plugin manager

| Manager | Startup speed | Control | Customizability | Cost |
|---|---|---|---|---|
| `vim.pack` (built in since 0.12) | Fast for a small or medium config. Nothing is deferred unless the config does it | Highest. Load order is Lua execution order | Plain `setup()` calls. Hooks go on the `PackChanged` autocmd. Git only, no luarocks | No management UI. Still labeled experimental in the 0.12.6 docs |
| `lazy.nvim` | Best at scale: `event`, `cmd`, `ft` and `keys` deferral plus a bytecode cache | Medium. A DSL computes load order and merges `opts` | Highest: `opts` merging, `dependencies`, `import`, rockspecs | A bootstrap clone, and a DSL with hidden load-order pitfalls |
| `rocks.nvim` | Installs and updates more slowly. Deferral is manual | Medium | LuaRocks-native (`rocks.toml`, `rocks.lock`) | Most plugins have no rockspec |
| `mini.deps` | About the same as `vim.pack` | High | About the same as `vim.pack` | The prototype that `vim.pack` superseded on 0.12 |
| vim-plug | On-demand via `on` and `for` | Medium | Vimscript, pins with `:PlugSnapshot` | Vim-oriented. No reason to pick it here |

Decision: `vim.pack`. Record: `../../adr/0001-plugin-manager-vim-pack.md`.

What the config writes itself because of that choice:

- a deferred-loading helper (`lua/config/defer.lua`, roughly 30 lines);
- post-install steps, as a `PackChanged` autocmd instead of a `build` field;
- dependency order, by listing a dependency before the plugins that need it.

## 2. Minimum Neovim version

`vim.pack` exists only on 0.12 and later. All three machines are on 0.12 or
later, but nothing pins the version: Homebrew gives the Mac 0.12.6 and Arch
rolls.

| Behavior on an older Neovim | Result |
|---|---|
| Warn, then continue | Every plugin line throws its own error, because `vim.pack` does not exist |
| Warn once and load nothing else | One clear message; the editor still works on defaults |

Decision: the second. `init.lua` starts with a check for 0.12. On failure it
prints the version found and what to do, then stops before any plugin code.
Record: ADR 0001.

## 3. Config layout

| Layout | How it works | Tradeoff |
|---|---|---|
| A. Modules required from `init.lua` | `init.lua` holds the check, options, the leader key and plain keymaps, then requires one module per area from `lua/config/` | The version check can stop everything with one early return. Load order is visible in one place. Each plugin needs one line in a require list |
| B. Auto-sourced `plugin/*.lua` files | Neovim sources every file in the config's `plugin/` directory after `init.lua` | Nothing to register, and `vim.pack.add` loads plugins immediately there. Each file is sourced on its own, so the version check cannot stop them |
| C. One `init.lua` | Everything in one file | Simple while it stays under about 200 lines. It will not stay there |

Decision: A. Under B, an older Neovim would print the warning and then error
once per plugin file. Record: ADR 0002.

The tree:

```
~/.config/nvim/
  init.lua                 check, options, leader, keymaps, require list
  lua/config/
    options.lua            settings, bigfile guard, remote-aware clipboard
    keymaps.lua            ; and :, jk, the bottom terminal
    defer.lua              the deferred-loading helper
    filetype.lua           detection rules for chezmoi source files
    plugins/<name>.lua     one file per plugin: add, setup, keymaps
  lsp/<server>.lua         one short config per language server
  colors/matrix.lua        the colorscheme
  bin/                     nvim-check, nvim-startup
  docs/                    plans, glossary, ADRs, reference notes
  nvim-pack-lock.json      written by vim.pack; kept under version control
```

## 4. Deferred loading

| Approach | Startup cost | Complexity |
|---|---|---|
| A. Own helper for first-use loading | Low. About 8 of the 21 plugins can wait for first use | About 30 lines, written once |
| B. Load everything at startup | Unknown until measured | None |
| C. Move to `lazy.nvim` for its built-in deferral | Low | The plugin manager decision is reopened |

Decision: A for plugins that are only used through a command or a key
(telescope, neogit and its dependencies, nvim-dap), and one-shot autocmds for
plugins that act on an event (gitsigns, conform, nvim-lint). Everything else
loads at startup because it is cheap or needed immediately. Ticket 4
measures the result. If eager loading of a plugin turns out to be free, it
stays eager. Record: ADR 0002.

Plugins that load at startup:

- Mason: it adds its bin directory to `PATH`, which has to happen before the
  first language server starts.
- nvim-treesitter: its README says it does not support deferral.
- blink.cmp, lualine, which-key, oil.nvim, the mini modules, flash.nvim and
  indent-blankline: they change editing or drawing from the first keystroke.

## 5. Keeping plugins identical across machines

| Approach | How it works | Tradeoff |
|---|---|---|
| A. Lockfile in chezmoi, plus a documented align command | The lockfile is committed with the config. On another machine, one headless command moves every plugin to the lockfile's revisions | Explicit and simple. You have to remember to run the align step |
| B. A chezmoi `run_onchange_after_*` hook | chezmoi runs the align command whenever the lockfile changes | Automatic, but it starts Neovim and may hit the network in the middle of `chezmoi apply`, and a failure surfaces as a failed apply |
| C. No alignment | Each machine updates plugins on its own | Revisions drift between machines |

Decision: A. B can be added later if the manual step proves annoying.
Record: ADR 0002.

Update recipe, to live in `docs/reference/`:

1. Run `vim.pack.update()` on one machine and check that everything works.
2. Run `chezmoi add ~/.config/nvim/nvim-pack-lock.json`.
3. Commit the dotfiles repo.
4. On each other machine, `chezmoi update`, then run
   `nvim --headless "+lua vim.pack.update(nil, { force = true, target = 'lockfile' })" +qa`.

## 6. Bringing the config into chezmoi

`~/.config/nvim` is not in the chezmoi source today.

| Timing | How it works | Tradeoff |
|---|---|---|
| A. Adopt when the skeleton works (ticket 1) | Build in place, then run `chezmoi add ~/.config/nvim`, and from then on edit through chezmoi | The first ticket moves fast. The lockfile has to be re-added after every plugin change |
| B. Author in the chezmoi source from the first file | Every edit goes through the source and `chezmoi apply` | Correct from the start. Slower iteration on every ticket |

Decision: A. Two rules follow from it and go into `docs/reference/`:

- after any ticket that adds or updates a plugin, re-add the lockfile to
  chezmoi;
- the dotfiles README gets a line for the Neovim config. It is shared across
  Arch and macOS, so it needs no entry in `.chezmoiignore`;
- `.opencode/` inside the config (handoff notes) is excluded through
  `.chezmoiignore`, because it is working state and not dotfiles. The
  directory also holds the project agent overlay for toolsmith, which the
  same rule leaves out, so it stays on the machine that made it. See the
  glossary entry "project agent overlay".

## 7. Startup budget

- 100 ms to the first frame for `nvim` with no file, on the Mac, measured
  with `nvim --startuptime` after first-run installs.
- 150 ms over SSH on the Arch desktop.
- Measured by `bin/nvim-startup` in ticket 4 and again in ticket 22.

Record: ADR 0002.

## 8. Large files

Files of a few thousand lines need no special handling. The guard exists for
accidental opens of multi-megabyte files.

| Threshold | Effect |
|---|---|
| 1.5 MB | Far above a few-thousand-line source file, which is roughly 100 to 200 KB. Catches minified bundles and data dumps |
| No guard | The first accidental open of a large file stalls the editor |

Above the threshold the buffer gets a filetype that no LSP config and no
parser matches, which skips highlighting and the language server. The guard
is about 20 lines in `options.lua`.

## 9. Remote editing

Neovim runs on the far-end machine; kitty on the Mac only draws what it
sends. Each machine therefore needs the config (chezmoi), the plugins (the
lockfile, installed on first launch) and the tooling (Mason).

SSH first, mosh only when SSH lags.

| Concern | Behavior |
|---|---|
| Clipboard over SSH | Neovim's default. Since 0.10 it copies to the Mac's clipboard over SSH on its own, as long as the config does not set `clipboard = unnamedplus`, set a custom `g:clipboard`, or run inside tmux. `"+y` copies to the Mac; `p` pastes the editor's own register |
| Clipboard over mosh | Needs mosh 1.4.0 or later at both ends. Homebrew ships it. Verified on your machines in ticket 14 |
| Colors over mosh | True color works on mosh 1.4.0 and later, so the Matrix palette is unchanged. The colorscheme also defines the 16 terminal colors as a fallback |
| Repaint volume | Start with relative line numbers and a cursor line. If the SSH measurement in ticket 14 shows lag on cursor movement, relative numbers are the first thing dropped |

Neovim 0.13's built-in `:connect ssh://` remote UI is a non-goal on 0.12.6.

## 10. Terminal at the bottom

`<leader>t` opens a terminal at the bottom of the window, the way VS Code
does.

| Approach | Tradeoff |
|---|---|
| Own toggle, about 20 lines in this config | No plugin. You maintain it |
| toggleterm.nvim | A plugin for one window |
| `:terminal` by hand each time | No toggle, and a new shell every time |

Decision: the own toggle.

- `<leader>t` opens one long-lived shell in a horizontal split at the
  bottom, about a third of the window high, and puts the cursor in it.
- The same key closes the window. The buffer and its shell stay alive, so
  reopening returns to the same shell.
- Inside the terminal, `<C-space>` hides it, so one motion works both ways.
  That key was confirmed on 2026-12-05.
- This terminal is separate from the OpenCode sidebar (`<leader>ot`). They
  share the terminal code.
- The terminal takes its 16 colors from the colorscheme, so it matches the
  OpenCode TUI.
- Over SSH, the shell runs on the far-end machine, like everything else.

## 11. Decisions in this document

| Topic | Decision | Record |
|---|---|---|
| Plugin manager | `vim.pack` | 0001 |
| Older Neovim | One message, then load nothing else | 0001 |
| Layout | Modules required from `init.lua` | 0002 |
| Deferral | Own helper, measured in ticket 4 | 0002 |
| Lockfile sync | Lockfile in chezmoi, documented align command | 0002 |
| chezmoi timing | Adopt in ticket 1 | 0002 |
| Startup budget | 100 ms local, 150 ms over SSH | 0002 |
| Bigfile guard | 1.5 MB | Shown in the code |
| Clipboard over SSH | Neovim's default behavior | Shown in the code |
| Bottom terminal | Own toggle on `<leader>t` | Shown in the code |
