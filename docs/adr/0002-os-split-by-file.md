# 0002. Split by OS with separate files, not templates

Status: Accepted 2026-12-18. Written after the fact from commit 6f41d36 and the README.

Arch and macOS need different config for the shell, kitty, the window manager
and packages. We put each OS's part in its own plain file (`arch.zsh`,
`macos.zsh`, `kitty/linux.conf`, `kitty/macos.conf`) and list it under the
other OSes in `.chezmoiignore`, which is a template and so can branch on
`.chezmoi.os`[^ignore]. The shared file then loads the OS file at run time
(`.zshrc` sources it last; kitty includes `${KITTY_OS}.conf`).

Templates are kept for files that must be one file on every machine with a
few lines differing inside it: `dot_zshenv.tmpl` and Claude Code's
`settings.json`. Files with a private value are templates too
([ADR 0011](0011-one-public-repo.md)).

## Considered Options

- **Template every shared file** with `{{ if eq .chezmoi.os ... }}` blocks.
  Rejected for most files: the source is no longer valid config for its tool,
  so editors, linters and `kitty --debug-config` can't read it, and each
  change needs `chezmoi execute-template` to check.
- **One branch or repo per OS.** Rejected: shared files would be duplicated
  and drift.

## Consequences

- Adding an OS-specific file means listing it in `.chezmoiignore`, or it
  lands on every machine. The README's OS table is the checklist.
- The Arch test (`osRelease.id` is `arch`, or `idLike` contains `arch`) is
  repeated in `.chezmoiignore` and three scripts; a change to it has to be
  made in all four.

[^ignore]: chezmoi, ".chezmoiignore", <https://www.chezmoi.io/reference/special-files/chezmoiignore/>.
