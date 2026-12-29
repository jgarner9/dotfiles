# 0001. Sync is manual

Status: Accepted 2026-12-18. Written after the fact from commit 6f41d36.

Every machine pulls and applies only when I run `chezmoi update` (or
`chezmoi apply` for local edits). Until then, `.zshrc` ran
`chezmoi update --force` on every shell start, which added a network round
trip to each new shell and could overwrite a local edit without asking. We
dropped it: a change reaches a machine when I choose, and `chezmoi diff` shows
it first.

**Performance**: no git pull on shell start, so shells open without waiting on
the network.

## Consequences

- Machines drift until updated. When something looks different between
  machines, run `chezmoi update` there first.
- Edits made in `$HOME` (kitty's theme picker, herdr updates, OpenCode
  changes) need `chezmoi re-add` to reach the repo, or the next apply reverts
  them.
