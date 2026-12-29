# Remote use over SSH and mosh

How this config behaves on the Arch desktop and the home server when it is
used from the Mac over SSH and mosh (plan ticket 14).

## Budget

150 ms to the first frame over SSH on the Arch desktop (ADR 0002; the Mac's
own budget is in `performance.md`).

## How to check

On the Mac, open a session to the remote machine, then run
`~/.config/nvim/bin/nvim-remote-check` there. Do it four times: the Arch
desktop and the home server, each over `ssh` and over `mosh`.

It checks, in order:

1. **Session.** SSH or mosh (mosh by its `mosh-server` process, since mosh
   sets no variable of its own), `TERM`, `COLORTERM` and tmux.
2. **First launch.** Every plugin in `nvim-pack-lock.json` and every tool in
   Mason's list is installed. If not, it offers to start `nvim` for the
   first launch, then checks again.
3. **Health.** `bin/nvim-check`, and which of `node go ruby cc unzip rg fd
   tree-sitter opencode claude` are not on `PATH` (open question 4).
4. **Clipboard and colors.** Neovim starts with a screen, copies a token
   with `"+` and records its clipboard provider, whether OSC 52 was
   detected, `termguicolors` and the `Normal` background. You paste on the
   Mac and say whether the token arrived, then compare the colors.
5. **Startup.** `bin/nvim-startup` with a screen; the median is held
   against the budget.
6. **Relative numbers.** Neovim opens a long Lua file; you hold `j` with
   relative numbers on and off and say whether there was lag (open
   question 8).

It ends with a Markdown block. Paste it under Results.

### What to expect for the clipboard

Over SSH there is no clipboard tool on the remote machine, so Neovim uses
OSC 52 once the terminal answers its query for OSC 52 support (`:help
clipboard-osc52`). kitty answers it. Inside tmux, Neovim uses tmux's buffer
instead, and the query may go unanswered. Under mosh the query may also go
unanswered, because mosh draws its own screen and does not pass every reply
through; if the token does not arrive under mosh, that becomes a ticket.

## Results

### archie (home server) over ssh (2026-12-22)

- Neovim: NVIM v0.12.7; TERM=xterm-256color, COLORTERM=unset
- First launch: everything installed
- Health check: **errors** (exit 1)
- Not on PATH: nothing
- Clipboard: provider OSC 52, OSC 52 detected true; "+y reached the Mac: yes
- Colours: termguicolors true, colorscheme matrix, Normal bg #0a0e0a; match the Mac: yes
- Startup with a screen: median 74.9 ms (budget 150 ms)
- Lag with relative numbers: none

The health errors came from leftover files of an older Neovim setup in
`~/.config/nvim` and from missing installs, which the dotfiles install audit
(repo ADR 0008, PRs #24 and #26) fixed. After the old files were moved out,
`bin/nvim-check` on archie reported 0 errors and 10 warnings (2026-12-22).

### archie over mosh, and the Arch desktop

The owner ran the remaining checks and reported them good on 2026-12-22,
without pasting the blocks, so there are no numbers for them here. The
desktop is taken apart for now; run the script there again when it is back,
and paste its blocks above.

## Answers to open questions

- **4. Home server readiness.** archie had every command on `PATH`; the
  installs it lacked are covered by the dotfiles install audit.
- **8. Relative line numbers over SSH.** No lag over ssh to archie. The owner
  dropped relative numbers anyway on 2026-12-22; plain line numbers stay.
