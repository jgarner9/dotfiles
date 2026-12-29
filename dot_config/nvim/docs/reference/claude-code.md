# Claude Code with Neovim: edit review and permissions

Results for plan ticket 16 (DOT-16). How Claude Code's edits and commands get
approved while it runs in the claudecode.nvim sidebar, and which permission
rules `~/.claude/settings.json` carries (chezmoi source
`dot_claude/private_settings.json.tmpl`).

## How it was checked

Checked 2026-12-22 in the cloud sandbox: Neovim 0.12 in tmux, claudecode.nvim
v0.4.0, Claude Code 2.1.355 started with `<leader>ot`. The settings came from
the template for Linux. A small local server stood in for the Anthropic API
and replied with fixed tool calls (Read, Edit, Write, Bash), so every run asked
for exactly the same thing. The prompts and diffs are Claude Code's and the
plugin's own.

## Results

| Case | Mode | What happened |
|---|---|---|
| Edit one file, accept in Neovim | default | The diff opened in Neovim as `main.go (proposed)`. The sidebar showed "Opened changes in Neovim" and the usual Yes / Yes and accept edits / No question. `:w` in the proposed buffer accepted it; the file was written. |
| Edit one file, reject in Neovim | default | `:q` in the proposed buffer rejected it. The sidebar showed "Rejected update to main.go"; the file was unchanged. |
| Edit one file, answer in the sidebar | default | With the diff open, `<leader>of`, then `1`: the file was written and the diff closed by itself. |
| Edit two files in one turn | default | One diff per file, one after the other: `main.go` first, and after `:w` the diff for `b.txt`. Each needs its own answer. |
| Edit with accept edits on | acceptEdits (`shift+tab`) | No diff and no question; the edit was written at once and the sidebar showed it. |
| `go vet ./...` | default | Ran with no prompt (it is on the allow list). |
| `go test ./...` | default | Before this change: prompted, offering "don't ask again for: go test *". After: runs with no prompt. |
| `go test ./... && rm -rf build` | default | Prompts. Every part of a compound command must be allowed[^compound], and `rm` is not. |
| `go vet ./... && rm -rf build` | acceptEdits | Before this change: ran with no prompt and deleted `build/`. Accept edits also approves `rm`, `mv`, `cp` and similar inside the project[^accept]. After adding the ask rule `Bash(rm *)`: prompts. |

So:

- **Answer where you are.** The diff and the sidebar question are two views of
  the same request; answering either one closes both.
- **Accept edits means no review.** Use it when you will read the result
  afterwards (`:Gdiff`, `git diff`), not when you want the diff first. It
  also lets file commands run in the project without a prompt, which is why
  deletes now have an ask rule.
- **Multi-file changes are reviewed file by file**, in the order Claude made
  them.

## Permission rules

Order of precedence: deny, then ask, then allow[^rules]. The template now has:

- **allow**: the read-only commands as before, plus `go build` and `go test`
  (with or without arguments). `go test` runs the project's own test code,
  so this is only safe in projects you trust. The repos opened here are
  your own.
- **ask** (new): `rm *`, `git push`, `git reset --hard`. These prompt in every
  mode, including accept edits.
- **deny**: unchanged (`.env` files, SSH private keys, AWS credentials).

`defaultMode` stays `default`. The reasoning is in ADR
[0007](../../../../docs/adr/0007-build-and-test-without-prompts.md) of the
repo.

[^compound]: Claude Code docs, Permissions: "a rule must match each
    subcommand" of a compound command; ask and deny apply if any part matches.
[^accept]: Claude Code docs, Permission modes: `acceptEdits` auto-approves
    file edits and common filesystem commands (`mkdir`, `touch`, `rm`,
    `rmdir`, `mv`, `cp`, `sed`) in the working directory.
[^rules]: Claude Code docs, Permissions: rules are checked deny first, then
    ask, then allow.

## Sources

- Claude Code, Configure permissions:
  <https://code.claude.com/docs/en/permissions>
- Claude Code, Permission modes:
  <https://code.claude.com/docs/en/permission-modes>
- claudecode.nvim v0.4.0: <https://github.com/coder/claudecode.nvim>
