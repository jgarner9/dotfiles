# GLOSSARY.md

Running glossary for the Neovim config. Definitions are grounded in how a
term is used in this config and its plans, not in general Neovim vocabulary.
Alphabetical. When a term is missing or fuzzy, propose a sharpened definition
and flag inconsistent usage.

---

**base design** — Neovim's own defaults, kept except for a named list of
changes. The list so far: Space as leader, with Space itself doing nothing,
the `<leader>f`, `<leader>o`, `<leader>g` and `<leader>d` groups, `;`
working as `:`, `jk` leaving insert mode, line numbers (relative numbers dropped
2026-12-22), a highlighted cursor line, and `<leader>t`
opening and closing the bottom terminal. Anything outside the list has to
justify replacing a default.

**bigfile guard** — the size threshold above which a buffer skips
treesitter highlighting and LSP. It exists for accidental multi-megabyte
opens (minified bundles, data dumps), not for ordinary source files.

**bottom terminal** — the shell on `<leader>t`. Since 2026-12-24 it takes
the whole window by default and sits at the bottom only in the split
layout (see **terminal layout**). It is separate from the sidebar TUI.

**terminal layout** — where the terminal and the Claude window open:
`full` (the default) shows them in the current window in place of the
file; `split` opens them beside it. `<leader>wl` switches, `<C-q>` inside
either goes back to the file. `lua/config/layout.lua`.

**client lag** — sluggish drawing or keystroke echo in the terminal,
especially over SSH or mosh. Network latency is not something the config can
remove; the config can only cut startup work, repaint volume and background
CPU on the machine running Neovim.

**deferred loading** — loading a plugin the first time it is used (a stub
command, a keymap or a one-shot autocmd) instead of at startup. "Lazy
loading" is not used here, because it names lazy.nvim's built-in feature;
under `vim.pack` the deferral is this config's own helper.

**easily reversible** — the test for an OpenCode action that may run with a
prompt only where stated. In this config it covers file edits (which are
still reviewed as a diff) and build or test commands. Every other shell
command and any path outside the project has to ask.

**IDE languages** — Go, Python, Ruby, TypeScript/JavaScript, C and Lua.
They get an LSP server and completion. All but C and Lua, whose parsers are
bundled with Neovim, also get a treesitter parser. Everything else gets
regex highlighting only.

**inline prompt** — an OpenCode prompt typed from inside the file being
edited, with `@` placeholders such as `@this`, `@buffer` and `@diagnostics`
pulling in what the editor is looking at.

**lockfile** — `nvim-pack-lock.json`, written by `vim.pack` in the config
directory. It records the exact revision of every plugin so each machine
installs the same ones.

**Matrix palette** — the colors of the Matrix theme as OpenCode defines it:
the terminal colors in `kitty/matrix.conf`, the background and border shades
from OpenCode's TUI theme file, and the syntax colors from OpenCode's UI
theme file. The colors the two theme files leave out (builtins, tags) come
from OpenCode's TUI highlighter. A few colors were picked because OpenCode
has none: hint, deprecated marker and window shadow.

**permission policy** — the ordered `permissions` rules in
`opencode.jsonc`. The last matching rule wins, and a request reaches Neovim
or the TUI only when a rule says ask.

**project agent overlay** — a copy of a global agent that keeps the same ID
and lives inside the project, in `.opencode/agents/`. OpenCode loads it
after the global definition with the same ID. The only overlay today lets
the toolsmith agent run shell commands in this project, so it can run the
tools it builds before it reports. `.opencode/` is excluded from chezmoi,
so the overlay stays on the machine that made it. Whether to share it is
open.

**sidebar TUI** — the OpenCode TUI running in a terminal split inside
Neovim, opened and closed from the `<leader>o` group.

**startup budget** — the longest accepted startup time for Neovim: 100 ms
to the first frame on the Mac, and 150 ms over SSH. `bin/nvim-startup`
measures it, and `docs/reference/performance.md` holds the numbers.
