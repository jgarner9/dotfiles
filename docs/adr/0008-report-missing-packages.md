# 0008. Report missing listed packages, don't reinstall them on apply

Status: Accepted 2026-12-22

The package scripts are `run_onchange_`: they run when a list changes, not when
a package goes missing. So a package removed later went unnoticed.
`dotfiles-tools`, which already looks for Claude Code in the background of each
new shell ([ADR 0005](0005-check-tools-in-the-background.md)), now also
compares the lists with what is installed, and asks before installing.

## Considered Options

- **Run the package script on every apply (`run_after_`).** Rejected: a package
  removed on purpose would come back with the next config sync, and every apply
  would pay for the check.
- **`brew bundle check` on the Mac.** Rejected for the background check: it
  starts Homebrew's Ruby. Looking for each name in Homebrew's `opt/` and
  `Caskroom/` folders needs only file tests.

**Performance**: a check took about 40 ms in a Linux container
with a stand-in `pacman`. It runs in the background,
so the prompt doesn't wait for it. It is not measured on a real machine yet.

## Consequences

- An app installed without Homebrew counts as missing until it is adopted or
  skipped.
- The choice of Arch lists per role is in two places, the package script and
  `dotfiles-tools`. Each names the other.
- A machine that leaves a listed package out on purpose names it in
  `DOTFILES_TOOLS_SKIP`.
