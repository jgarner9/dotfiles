# Shell and prompt

zsh on every machine, with Starship as the prompt locally and a small built-in
prompt over SSH.

## Files

| Source | Target | OS | Read when |
| --- | --- | --- | --- |
| `dot_zshenv.tmpl` | `~/.zshenv` | all (templated) | every zsh: login, interactive and scripts |
| `dot_zprofile` | `~/.zprofile` | macOS | login shells |
| `dot_zshrc` | `~/.zshrc` | all | interactive shells |
| `dot_config/zsh/prompt.zsh` | `~/.config/zsh/prompt.zsh` | all | sourced by `.zshrc` |
| `dot_config/zsh/arch.zsh` | `~/.config/zsh/arch.zsh` | Arch | sourced last by `.zshrc` |
| `dot_config/zsh/macos.zsh` | `~/.config/zsh/macos.zsh` | macOS | sourced last by `.zshrc` |
| `dot_config/starship.toml` | `~/.config/starship.toml` | all | by Starship |
| `dot_local/bin/executable_dotfiles-tools` | `~/.local/bin/dotfiles-tools` | all | run by `.zshrc` in the background, or by hand |

zsh reads `.zshenv` first in every shell, then `.zprofile` in login shells,
then `.zshrc` in interactive shells[^startup].

## What goes where

**`.zshenv`** is for what even non-interactive shells and GUI apps need:

- `PATH` with `~/.local/bin`, kept unique with `typeset -U` so nested shells
  don't pile up copies.
- macOS: `brew shellenv`, with `fpath` and `INFOPATH` also kept unique,
  because `brew shellenv` prepends to them every time it runs.
- Linux: `SSH_AUTH_SOCK` pointing at the systemd user agent socket, unless an
  agent was forwarded over SSH. The display manager (ly) runs a login shell
  before Hyprland, so desktop apps inherit the one agent.

**`.zprofile`** (macOS only) holds login-time work that panes and subshells
inherit, so it shouldn't run per shell:

- `HOMEBREW_CASK_OPTS=--appdir=~/Applications`, so casks install without admin
  rights.
- `ssh-add --apple-load-keychain` in the background, so the Git signing key is
  in the agent before the first commit.

**`.zshrc`**, in order:

1. History: 10,000 lines, shared between shells, no duplicates, and a command
   that starts with a space isn't saved.
2. Completion: menu select, case-insensitive matching. `compinit` does its slow
   full scan at most once a day. The age check needs `extendedglob`, which is
   switched on only inside the helper, because globally it makes zsh treat
   `HEAD^` as a pattern.
3. Up and Down search history for what's already typed.
4. `PATH` for `~/.local/bin`, `$GOPATH/bin` (`~/go`) and pyenv when installed.
5. `dev` aliases to `headroom wrap claude` where headroom is installed.
6. `EDITOR` and `VISUAL` are `nvim`. kitty reads these too.
7. zoxide replaces `cd` when installed.
8. The prompt (`prompt.zsh`).
9. The OS file, last, so it can override anything above.
10. `~/.zshrc.local`, for machine-only settings.
11. The background check for [missing tools and packages](#missing-tools-and-packages).

**`arch.zsh`**: `ls` colors, `spm` for `sudo pacman`, lazy-loaded nvm (the
first call to `nvm`, `node`, `npm` or `npx` loads it, so shells start fast),
and the pacman builds of zsh-autosuggestions and zsh-syntax-highlighting.

**`macos.zsh`**: `ls -G`, `python` for `python3`, `ssh-reload` (restarts the
macOS sshd), `saksync` (kicks the `dev.jgarner.swiss` launchd job), and the
Homebrew builds of the same two zsh plugins.

Syntax highlighting must load after everything else that defines widgets,
which is why the OS file is sourced last and loads it last.

## Prompt

`prompt.zsh` picks a mode once per shell:

| `BUD_PROMPT` | Result |
| --- | --- |
| `auto` (default) | Starship locally, the simple prompt over SSH (`SSH_CONNECTION`, `SSH_CLIENT` or `SSH_TTY` set) |
| `starship` | Starship, also over SSH (shows the hostname) |
| `simple` | the simple prompt |
| anything else | the simple prompt |

`TERM=dumb`, a set `NO_COLOR`, or no `starship` on `PATH` always gives the
simple prompt. With the first two it is one plain line: no color, icons or
frame.

Both modes draw the same frame in kitty's Matrix colors. Everything you read is
on the top line, and the arrow sits alone by the cursor:

```text
╭─ (•‿•) ─ ~/dev/dotfiles ─ main +2 ●1 ───────────── go 1.27 ─ 2s ─╮
╰─❯
```

The face reacts to the last command. The arrow turns red with a failure too.

| Face | Color | When |
| --- | --- | --- |
| `(•‿•)` | green | success |
| `(－‿－)` | yellow | success that took two seconds or more |
| `(╯°□°)╯︵ ┻━┻` | red | failure, however long |

**Starship mode** (`starship.toml`) has two sides:

- **Left:** user and host when they matter, face, directory, Git branch, status
  and state (a rebase, for example).
- **Right:** Go, Rust, Node and Python versions (with virtualenv), nix-shell,
  container, direnv, slow commands, a failed exit code, background jobs and
  battery under 20%.

Each Git state is an icon and a count[^gitstatus]:

| State | Icon | Color |
| --- | --- | --- |
| conflict | warning triangle | red |
| staged | plus in a square | green |
| modified | dot in a square | orange |
| renamed | arrow in a square | blue |
| deleted | minus in a square | red |
| untracked | question mark | yellow |
| stashed | box | purple |
| to push, to pull | arrow up, arrow down | cyan |

The icons come from the Nerd Font that kitty uses. `starship.toml` writes them
as `\u` escapes, so an editor without the font can't damage them.

The frame fills the window. If the facts don't fit, or you narrow the window
afterwards, the top line wraps. To save room, remove a module from `format`.

**The face's color:** Starship gives a variable one fixed color. So a `precmd`
hook sets exactly one of `BUD_FACE_OK`, `BUD_FACE_SLOW` and `BUD_FACE_FAIL`, and
`starship.toml` colors each one. That hook must run after Starship's own, so
Starship still sees the real `$?` and `pipestatus`; `prompt.zsh` reorders the
hooks to make sure.

**Simple mode** shows `user@host` over SSH, the face, the directory and the
branch, with no right side. It reads the branch with `git symbolic-ref`, which
never scans the working tree, so it stays fast on a slow disk or a huge repo.
`%` in a branch name is doubled so it can't inject prompt escapes. Its colors
are set in `prompt.zsh`, so change them there as well as in `starship.toml`.

Try a mode without changing anything: `BUD_PROMPT=simple zsh`.

## Missing tools and packages

`dotfiles-tools` finds what these dotfiles need and this machine lacks: Claude
Code, which no package list installs
([ADR 0005](adr/0005-check-tools-in-the-background.md)), and any package its
lists name ([ADR 0008](adr/0008-report-missing-packages.md)).

1. A new interactive shell runs `dotfiles-tools missing` in the background and
   shows the prompt without waiting.
2. If something is missing, one line appears above the prompt: every name, or
   the first five and a count. Anything already typed stays.
3. `dotfiles-tools list` prints all of them.
4. `dotfiles-tools` asks about each missing tool, then once each for the Arch
   repos, the AUR and Homebrew, and installs only after `y`.

Claude Code comes from Anthropic's installer on both macOS and Linux, which
puts it in `~/.local/bin` and keeps it updated[^claudesetup].

- **Skip a tool or package on one machine:** `DOTFILES_TOOLS_SKIP="claude steam"`
  in `~/.zshrc.local`. Casks in `brewCaskSkip` are skipped already.
- **Add a tool:** add its command to `tools` in the script, and a case to
  `describe` and `install_tool`. A package goes in its list instead.

## Changing things

- A setting for every OS goes in `dot_zshrc`; one OS only, in that OS's
  `dot_config/zsh/*.zsh`.
- Something GUI apps or scripts need goes in `dot_zshenv.tmpl`, inside an
  `{{ if eq .chezmoi.os "..." }}` block if it's per OS.
- Something private or for one machine goes in `~/.zshrc.local`.
- Re-sourcing `prompt.zsh` is safe: it removes its own hooks and doesn't wrap
  Starship's widget twice.

[^claudesetup]: Claude Code docs, "Advanced setup", <https://code.claude.com/docs/en/setup>.
[^gitstatus]: Starship docs, "Git Status", <https://starship.rs/config/>.
[^startup]: zsh manual, "Files: Startup/Shutdown Files", <https://zsh.sourceforge.io/Doc/Release/Files.html> (from trained knowledge, not checked in this session).

## Sources

- zsh startup files: <https://zsh.sourceforge.io/Doc/Release/Files.html>
- Claude Code setup: <https://code.claude.com/docs/en/setup>
- Starship configuration: <https://starship.rs/config/>
