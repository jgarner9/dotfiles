# 0003. Package scripts only install

Status: Accepted 2026-12-18. Written after the fact from the scripts' comments.

`chezmoi apply` installs packages that are listed and missing, and does
nothing else: `brew bundle --no-upgrade` on macOS, `pacman -S --needed` and
`yay -S --needed` on Arch. It never upgrades and never removes. The scripts
are `run_onchange_` with the lists' hashes inside, so they run only when a
list changes[^onchange].

An apply should be safe to run at any time. Upgrading inside it would make a
config sync also a system upgrade, and on Arch a partial upgrade
(`pacman -S` of one package without `-Syu`) is unsupported. Removing would
uninstall anything I installed by hand and haven't listed yet.

Upgrades stay with the package manager (`brew upgrade`, `pacman -Syu`), and
removal is a manual preview-then-remove recipe in `docs/packages.md`.

**Performance**: when nothing is missing, the Arch script reads `pacman -Qq`
once and exits without asking for sudo.

**Note, 2026-12-22**: `pacman -S` can still be a partial upgrade when the package
list is newer than the installed system. An apply failed that way: `opencv`
needed a newer gstreamer than an installed package allowed. The Arch script now
stops when upgrades are pending, and leaves `pacman -Syu` to me. It can't tell
when the package list itself is old; pacman then fails to download.

## Consequences

- A machine can have more installed than the lists say. The cleanup recipes
  show the difference.
- Tools that a config needs but no list names won't appear on a new machine
  (see the gaps in `docs/packages.md`).

[^onchange]: chezmoi, "Use scripts to perform actions", <https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/>.
