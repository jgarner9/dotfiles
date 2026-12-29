# 0009. The dev box gets an allowlist of dotfiles

Status: Accepted 2026-12-23

The dev box (`jgarner9/devbox`) is a Debian container on the home server where
Claude Code runs. It applies this repo when it starts, so Claude there follows
the same `CLAUDE.md` and permissions as everywhere else. It has no zsh, Neovim,
kitty or OpenCode, so most of the repo does nothing there.

A machine with `devbox = true` in its chezmoi data gets only `~/.claude`,
`~/.config/git` and the Claude Code status line. `.chezmoiignore` ignores
everything (`**`), then names those with `!`[^ignore].

## Considered Options

- **Apply everything.** Works, but leaves about 130 unused files in the box,
  and every future dotfile lands there too.
- **List what the box skips**, as the OS blocks do ([ADR 0002](0002-os-split-by-file.md)).
  Rejected: forgetting to list a new file puts it in the box. With an
  allowlist, forgetting leaves it out.
- **`chezmoi apply <targets>` from the box.** Rejected: a plain
  `chezmoi update` there would still apply everything.
- **Detect the container.** Rejected for the reason in
  [ADR 0004](0004-arch-machine-role.md): machines declare what they are.

## Consequences

- A new file the box needs must be added to the allowlist.
- chezmoi lets every `!` line win over every ignore line[^ignore], so a file
  named there can't also be ignored by another block.
- `~/.ssh/config` stays out: the box has no `id_ed25519_git` key.
- The shared git config signs every commit, and the box has no signing key.
  The box's image turns signing off in its own `~/.gitconfig`, so commits made
  there are unsigned.

[^ignore]: chezmoi, ".chezmoiignore", <https://www.chezmoi.io/reference/special-files/chezmoiignore/>.
