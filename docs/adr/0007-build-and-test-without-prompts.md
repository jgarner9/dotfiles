# 0007. Go builds and tests run without a prompt; deletes and pushes always ask

Status: Accepted 2026-12-22

Claude Code's allow list was read-only commands only, so every `go test` asked
first. In the Neovim sidebar that is a prompt per test run. Checks for DOT-16
(results in `dot_config/nvim/docs/reference/claude-code.md`) also found that
accept-edits mode approves `rm`, `mv` and `cp` inside the project with no
prompt, so `go vet ./... && rm -rf build` ran and deleted the folder.

- **Allow `go build` and `go test`.** Go is the main language, and these two
  are the commands an agent runs most. They run project code, which is fine for
  my own repos and not for a stranger's.
- **Ask for `rm`, `git push` and `git reset --hard`.** Ask rules win over allow
  rules and over accept-edits mode, so these prompt even when edits are
  auto-accepted. A compound command prompts when any part matches.
- **`defaultMode` stays `default`.** Accept edits stays a choice made per
  session with `shift+tab`.

**Dependencies**: none.

**Performance**: none; rules are matched in Claude Code.

## Consequences

- No prompt for Go test runs, including `go test ./... -run X` and with flags.
- Other languages (npm, pytest) still prompt; "don't ask again" adds them per
  project in `.claude/settings.local.json`.
- `rm` of a single scratch file prompts even in accept edits. That is the price
  of catching `rm -rf`.
