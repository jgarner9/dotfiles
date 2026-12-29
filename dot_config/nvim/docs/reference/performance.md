# Performance

How fast Neovim starts with this config, and the numbers that prove it.

## Budget

- 100 ms to the first frame for `nvim` with no file on the Mac.
- 150 ms over SSH on the Arch desktop, measured with
  `bin/nvim-remote-check`; the numbers are in `docs/reference/remote.md`.

Record: ADR 0002.

## How to measure

`bin/nvim-startup` starts Neovim five times with this config and no file.
It measures the time from the start of the Neovim process that loads the
config to that process's first screen update.

Two ways to run it:

- In a terminal, with a screen. The median of its five runs is the number
  held against the budget.
- With `--headless`, without a screen. It then runs anywhere, also from a
  script. This number is a little smaller, because the terminal screen is
  left out. It is used to check a change during the build.

Its report has the Neovim version, the median, the smallest and the largest
of the five runs, and the ten slowest entries of the median run by their
own time.

Exit codes:

- 0: five runs were measured.
- 1: a run did not finish starting, and its log is kept.
- 2: the tool itself could not run, for example without a terminal and
  without `--headless`.

`-h` or `--help` prints the usage.

## Baseline

Measured on 2026-12-05, on the Mac, with Neovim 0.12.6, in the kitty
terminal, after the plugins were installed. The config held the work of
tickets 1 to 3 of the plan: the options and keymaps, the Matrix
colorscheme, and telescope, which loads on its first use. Three plugins
were installed.

Verdict: the startup is inside the budget. 12.1 ms of 100 ms.

With a terminal screen:

```
NVIM v0.12.6, 5 runs with a terminal screen
time to the end of startup: median 12.1 ms (min 11.7, max 19.4)
ten slowest entries of the median run, by their own time:
    1.8 ms  expanding arguments
    1.8 ms  loading rtp plugins
    1.3 ms  require('vim._core.defaults')
    0.7 ms  sourcing /Users/jgarner/.config/nvim/colors/matrix.lua
    0.6 ms  sourcing vimrc file(s)
    0.5 ms  sourcing /opt/homebrew/Cellar/neovim/0.12.6/share/nvim/runtime/plugin/matchit.vim
    0.5 ms  sourcing /opt/homebrew/Cellar/neovim/0.12.6/share/nvim/runtime/plugin/netrwPlugin.vim
    0.4 ms  reading ShaDa
    0.3 ms  inits 1
    0.3 ms  locale set
```

Without a screen, measured the same day with `bin/nvim-startup --headless`:

```
NVIM v0.12.6, 5 runs without a screen (--headless)
time to the end of startup: median 10.9 ms (min 10.7, max 11.0)
ten slowest entries of the median run, by their own time:
    1.9 ms  expanding arguments
    1.7 ms  loading rtp plugins
    0.7 ms  require('vim._core.defaults')
    0.6 ms  sourcing /Users/jgarner/.config/nvim/colors/matrix.lua
    0.6 ms  sourcing vimrc file(s)
    0.5 ms  sourcing /opt/homebrew/Cellar/neovim/0.12.6/share/nvim/runtime/plugin/matchit.vim
    0.5 ms  sourcing /opt/homebrew/Cellar/neovim/0.12.6/share/nvim/runtime/plugin/netrwPlugin.vim
    0.4 ms  reading ShaDa
    0.3 ms  inits 1
    0.3 ms  locale set
```

## How to read the numbers

- The config's own work is about 1.4 ms of a run: the colorscheme about
  0.65 ms, the options about 0.25 ms, and each of the other config files
  under 0.15 ms. The rest of the time is Neovim starting itself. The two
  largest entries, `expanding arguments` and `loading rtp plugins`, are
  Neovim's own work.
- One run of five can be slower than the others, which is why the median of
  five runs is used.
- The number without a screen is close to the number with a screen on this
  Mac. That does not have to hold on another machine.

## Measurement history

| Date       | Change                                                    | With a screen (median) | Without a screen (median) |
| ---------- | --------------------------------------------------------- | ---------------------- | ------------------------- |
| 2026-12-05 | Tickets 1 to 3: options, keymaps, colorscheme, telescope on first use | 12.1 ms                | 10.9 ms                   |
| 2026-12-05 | Ticket 5: Mason loads at startup                          | 16.2 ms                | 15.9 ms                   |
| 2026-12-09 | Ticket 6: nvim-treesitter loads at startup                | 19.3 ms                | 17.9 ms                   |
| 2026-12-09 | Ticket 7: six language servers enabled at startup         | not measured           | 22.5 ms                   |
| 2026-12-18 | Ticket 8: blink.cmp loads at startup (Linux sandbox, not the Mac; see below) | 33.4 ms (25.7 ms before) | 25.6 ms (18.2 ms before) |
| 2026-12-21 | Ticket 9: oil.nvim loads at startup (Linux sandbox) | not measured | about +3 ms (own entries 2.6 ms) |
| 2026-12-22 | Ticket 9: mini.icons for oil's icons (Linux sandbox) | not measured | about +2 ms (`require('mini.icons')`) |
| 2026-12-22 | Ticket 10: lualine and which-key at startup (Linux sandbox) | not measured | about +6 ms (`require('config.plugins.lualine')` 5.7 ms) |
| 2026-12-22 | Ticket 11: mini.pairs, mini.surround, indent-blankline, flash at startup (Linux sandbox) | not measured | about +7 ms (`require('config.plugins.editing')` 6.5 ms) |
| 2026-12-22 | Ticket 19: format-on-save autocmd at startup; conform loads on the first save (Linux sandbox) | not measured | about 0.1 ms (`require('config.plugins.format')`) |
| 2026-12-22 | Ticket 20: lint autocmds at startup; nvim-lint loads on the first save or InsertLeave (Linux sandbox) | not measured | about 0.1 ms (`require('config.plugins.lint')`) |
| 2026-12-22 | Ticket 15: claudecode.nvim, loaded on VimEnter after the first screen (Linux sandbox) | not measured | about 0.1 ms at startup (`require('config.plugins.claude')`); about 10 ms more once VimEnter runs |
| 2026-12-22 | Ticket 18: git autocmd and keys at startup; gitsigns loads, scheduled, on the first file in a repo; neogit and diffview on `<leader>gg` (Linux sandbox) | not measured | about 0.1 ms at startup (`require('config.plugins.git')`); about 5 ms more for gitsigns after the first screen in a repo |
| 2026-12-22 | Ticket 21: debugger keys at startup; nvim-dap loads on the first `<leader>d` key (Linux sandbox) | not measured | about 0.2 ms (`require('config.plugins.dap')`) |
| 2026-12-22 | Ticket 22: the finished config, everything installed (Linux sandbox) | 68.0 ms | 76.9 ms |
| 2026-12-22 | Ticket 22: the finished config on archie, over ssh from the Mac (`nvim-remote-check`) | 74.9 ms | not measured |
| 2026-12-22 | Ticket 22: the finished config on the Mac, Neovim 0.13.0 | 82.5 ms (min 78.0, max 84.1) | not measured |

Every later ticket adds a row.

### Final measurement (ticket 22)

With all 21 plugins and every Mason tool installed:

- archie over ssh: median 74.9 ms with a screen, against the 150 ms remote
  budget. Its slowest own entries were Neovim's `vim._core.defaults`
  (24.0 ms), then lualine (4.6 ms), blink.cmp (4.2 ms) and the editing
  plugins (2.8 ms).
- Linux sandbox: median 68.0 ms with a screen and 76.9 ms headless. The
  sandbox is slower and noisier than the owner's machines (ticket 8 measured
  25.6 ms headless there with fewer plugins on a quieter day), so read it
  only for the order of the slowest entries: lualine (6.9 ms), blink.cmp
  (6.5 ms), the editing plugins (3.5 ms), oil and mini.icons (about 2.3 ms
  each).
- The Mac, Neovim 0.13.0: median 82.5 ms with a screen (min 78.0, max
  84.1), against the 100 ms budget. Slowest own entries: lualine (5.3 ms),
  `vim._core.defaults` (5.0 ms), blink.cmp (4.2 ms), the editing plugins
  (3.4 ms), loading runtime plugins (2.8 ms). The Mac's first measurement
  (2026-12-05, tickets 1 to 3, Neovim 0.12.6) was 12.1 ms; the plugins
  added since cost about 70 ms in all.

The config needs Neovim 0.12 or later and also runs on 0.13: the Mac uses
0.13.0, and `bin/nvim-check` under 0.13.0 in the sandbox reported 0 errors
and 0 warnings.

Deferred plugins add nothing at startup: their files cost about 0.1 to
0.2 ms each, and the plugins load on first use.

The ticket 8 row was measured in a Linux sandbox with Neovim 0.12.7, with
and without blink.cmp in the same session, because the Mac was not at hand.
Its absolute numbers are not comparable with the Mac rows above; the
difference, about 7 to 8 ms, is the cost of blink.cmp. Its own entry,
`require('config.plugins.completion')`, is about 4.9 ms.
