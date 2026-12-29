# 0011. One public repo, with private values in chezmoi data

Status: Accepted 2026-12-27

This repo is public, and it is the only copy: there is no private twin to keep
in step. Values that shouldn't be public live in each machine's
`~/.config/chezmoi/chezmoi.toml`, which is never committed, and reach files
through templates[^data]. It started from a fresh history, because the old
repo's commits held private network and SSH details. Commit and pull
request numbers in older docs refer to that repo.

Every private value has a public-safe default, so a machine where it isn't set
still applies cleanly.

gitleaks scans each commit before it is made, with extra rules in
`.gitleaks.toml` for private addresses, Tailscale names and personal email.
A workflow repeats the scan on GitHub.

## Considered Options

- **A private repo that publishes a filtered copy.** Rejected: two repos, and
  one mistake in the filter publishes a private value.
- **Make the old repo public.** Rejected: its history and pull requests keep
  what the current files no longer show.

**Dependency**: gitleaks, a single MIT-licensed Go binary from Homebrew and
Arch's `extra` repo. A few greps would cover the private details but not the
many credential formats it knows. It isn't needed to apply the dotfiles, only
to commit to them.

## Consequences

- The values are backed up by hand: a new machine needs them set again.
- A commit without gitleaks installed is refused, not let through.
- The workflow only reports. By then a push is already public, so a secret it
  finds has to be replaced, not just removed.
- Wallpapers aren't in the repo: they are other people's images.

[^data]: chezmoi, "Manage machine-to-machine differences", <https://www.chezmoi.io/user-guide/manage-machine-to-machine-differences/>.
