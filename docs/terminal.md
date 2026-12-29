# Terminal

kitty is the terminal on both OSes. herdr runs inside it as the workspace
manager for coding agents.

## kitty

| Source | Target | OS |
| --- | --- | --- |
| `dot_config/kitty/kitty.conf` | `~/.config/kitty/kitty.conf` | all |
| `dot_config/kitty/linux.conf` | `~/.config/kitty/linux.conf` | Linux |
| `dot_config/kitty/macos.conf` | `~/.config/kitty/macos.conf` | macOS |
| `dot_config/kitty/matrix.conf` | `~/.config/kitty/matrix.conf` | all |
| `dot_config/kitty/current-theme.conf` | `~/.config/kitty/current-theme.conf` | all (unused) |

`kitty.conf` holds the shared settings: JetBrainsMono Nerd Font, 10,000 lines
of scrollback, no bell, 8 px padding, no close confirmation, and a slanted
powerline tab bar. It then includes `${KITTY_OS}.conf`, which kitty sets to
`linux` or `macos`[^kittyos], and last the theme.

- **`linux.conf`**: font size 12.
- **`macos.conf`**: font size 13 (Retina renders the same size smaller), left
  Option acts as Alt while right Option still types special characters, quit
  when the last window closes, title bar in the background colour, no update
  popups (Homebrew updates kitty), and `editor .` so files opened from Finder
  use `$VISUAL` (nvim).

**Theme.** The block between `# BEGIN_KITTY_THEME` and `# END_KITTY_THEME` is
managed by kitty's theme picker (`kitty +kitten themes`)[^themes], which
rewrites that block when you pick a theme. It currently includes
`matrix.conf`, a port of OpenCode's Matrix theme that matches the Neovim
colorscheme ([nvim ADR 0006](../dot_config/nvim/docs/adr/0006-matrix-colorscheme.md)).
`current-theme.conf` is an older theme ported from the Mac Terminal app
(green on black) that nothing includes.

If you pick a theme with the kitten, it edits `~/.config/kitty/kitty.conf`
directly. Copy the change back with `chezmoi re-add`, or the next apply
reverts it.

## herdr

`dot_config/herdr/config.toml` → `~/.config/herdr/config.toml`, on every
machine.

herdr keeps terminals and coding agents running in a background server, shows
each agent as working, blocked or idle, and survives a closed client or a
dropped SSH connection[^herdr].

| Setting | Value | Why |
| --- | --- | --- |
| Theme | `terminal`, with Matrix greens for the active row, accent and panels | the default accent (blue) and row colour don't work on a mostly green palette |
| Shell | `/bin/zsh`, new tabs follow the current directory | |
| Prefix | `ctrl+p` | herdr's default is `ctrl+b`[^herdrkeys]; here `ctrl+b` toggles the sidebar instead |
| Worktrees | `~/.herdr/worktrees` | |
| UI | sidebar starts collapsed, copy on select, custom window title | |
| Updates | stable channel, version checks on | |

Prefix keys set here (the rest are herdr's defaults, listed as comments in
the file):

| Keys | Action |
| --- | --- |
| `ctrl+p` `d` | detach |
| `ctrl+p` `c` | new workspace |
| `ctrl+p` `n` | new tab |
| `ctrl+p` `shift+n` | next tab |
| `ctrl+p` `u` | show or hide the limits in [Claude Code's status line](ai-tools.md#claude-code) |
| `ctrl+b` | toggle sidebar |

The OpenCode side of the integration (plugins that report agent state to
herdr) lives in the OpenCode config; see [AI tools](ai-tools.md#herdr-integration).

[^kittyos]: kitty docs, "kitty.conf", `include` and `${KITTY_OS}`, <https://sw.kovidgoyal.net/kitty/conf/> (from trained knowledge, not checked in this session).
[^themes]: kitty docs, "themes kitten", <https://sw.kovidgoyal.net/kitty/kittens/themes/> (from trained knowledge, not checked in this session).
[^herdr]: herdr README, <https://github.com/herdrdev/herdr>.
[^herdrkeys]: herdr docs, "Quick start", keyboard control, <https://herdr.dev/docs/quick-start>.

## Sources

- kitty configuration: <https://sw.kovidgoyal.net/kitty/conf/>
- kitty themes kitten: <https://sw.kovidgoyal.net/kitty/kittens/themes/>
- herdr: <https://github.com/herdrdev/herdr>
- herdr quick start: <https://herdr.dev/docs/quick-start>
