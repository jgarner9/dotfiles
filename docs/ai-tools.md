# AI tools

Two coding agents are configured here: Claude Code (global instructions and
settings), the main one, and OpenCode. Both go to every machine, except the
dev box container, which gets Claude Code only
([ADR 0009](adr/0009-dev-box-gets-an-allowlist.md)).

## Claude Code

| Source | Target |
| --- | --- |
| `dot_claude/CLAUDE.md` | `~/.claude/CLAUDE.md` |
| `dot_claude/private_settings.json.tmpl` | `~/.claude/settings.json`, mode 600 |
| `dot_claude/themes/matrix.json` | `~/.claude/themes/matrix.json` |
| `dot_claude/keybindings.json` | `~/.claude/keybindings.json` |
| `dot_claude/skills/setup-guide/SKILL.md` | `~/.claude/skills/setup-guide/SKILL.md` |
| `claude-statusline/` (Go source) | `~/.local/bin/claude-statusline`, built by `run_onchange_after_claude-statusline.sh.tmpl` |
| `run_onchange_after_claude-mcp.sh.tmpl` | the user-scope MCP servers in `~/.claude.json`, macOS only |

Claude Code itself is installed by `dotfiles-tools`; see
[Shell](shell.md#missing-tools-and-packages).

**`CLAUDE.md`** is the global memory file Claude Code loads in every
project[^memory]: I decide architecture and design and stay hands-on; Claude
works alone on research, planning and write-ups; Go and the standard library
first, with any dependency justified; cite sources with footnotes and mark
trained knowledge; track tasks in Kaneo, one project per real project
(archived when every task is Done), a Someday project for loose ideas,
shared `idea`/`bug`/`chore` labels, and the task as the record that PRs link
back to.

**`settings.json`** is a template so one file serves both OSes:

- Permissions start in `default` mode (prompt for anything not listed). The
  allow list is read-only commands only: listing and reading files, `rg` and
  `grep`, `diff`, read-only `git` (`status`, `diff`, `log`, `show`, `blame`,
  `remote -v`) and web search. Per-OS blocks inside the template add commands
  for macOS or Arch.
  `go build` and `go test` are allowed too, so test runs need no prompt.
- The ask list makes `rm`, `git push` and `git reset --hard` prompt in every
  mode, including accept edits, which would otherwise run `rm` in the project
  without asking ([ADR 0007](adr/0007-build-and-test-without-prompts.md);
  results in `dot_config/nvim/docs/reference/claude-code.md`).
- The deny list blocks reading `.env` files, SSH private keys and AWS
  credentials.
- A `SessionStart` hook runs `~/.claude/hooks/herdr-agent-state.sh` so herdr
  knows the session's state. herdr's Claude integration installs that script,
  not this repo, so the template leaves the hook out until the script exists.
  To use it on a new machine: `herdr integration install claude`, which also
  adds the hook to `settings.json`.
- The `gopls-lsp` plugin gives Claude Go's language server, so it can jump to
  definitions, list references and see compile errors after an edit[^lsp]. It
  needs `gopls` on `PATH`, which the package lists install; Neovim's own copy
  from Mason isn't on `PATH`. If Claude Code says the plugin isn't installed,
  run `claude plugin install gopls-lsp@claude-plugins-official` once.
- Push notifications on, fullscreen TUI, the Matrix theme, and the status line
  below.

**`themes/matrix.json`** uses the hex values of OpenCode's Matrix theme, the
same ones kitty and herdr use[^theme]. Claude Code draws on the terminal's own
background, so the near-black comes from kitty. Three colors are mine because
OpenCode's have no fitting equivalent: `subtle`, and the darker word
highlights in diffs. `clawd_body` (the logo) works but isn't in the docs, so an
update could drop it. Code highlighting is separate: it stays Monokai, and
`ctrl+t` in `/theme` turns it off. Saved edits show in running sessions.

**`keybindings.json`** adds OpenCode's `ctrl+x` keys where Claude Code has the
same action. The built-in `ctrl+x` chords still work[^keys].

| Keys | Action | Same as OpenCode |
| --- | --- | --- |
| `ctrl+x n` | new conversation (`/clear`; the old one stays in `/resume`) | yes |
| `ctrl+x l` | session list (`/resume`) | yes |
| `ctrl+x m` | model picker | yes |
| `ctrl+x u` | rewind menu (`/rewind`) | close: it asks what to restore |
| `ctrl+x e` | edit the prompt in `$EDITOR` | yes |
| `ctrl+x c` | compact the conversation | not checked |
| `ctrl+x t` | theme picker | not checked |
| `ctrl+x s` | status | not checked |

**`claude-statusline/`** is a small Go program that draws the row under the
prompt box: Bud's face, the model and the git branch as Powerline blocks that
dissolve into Matrix rain. The further the rain reaches, the fuller the context
window. The faces are the shell prompt's.

| Context used | Face | Color |
| --- | --- | --- |
| under 65% | `(•‿•)` | green |
| 65% to 84% | `(－‿－)` | yellow |
| 85% and up | `(╯°□°)╯︵ ┻━┻` | red |

`ctrl+p` `u` in herdr, or `claude-statusline limits` in any shell, shows or
hides a second row with the 5-hour and weekly limits and the time until each
resets. It applies to every session on that machine and survives restarts: it's
one empty file, `~/.local/state/claude-statusline/limits-on`. Claude Code sends
the limits only for claude.ai subscriptions, and only after the first reply in
a session[^status].

How it works:

1. Claude Code starts the program on each update and every second
   (`refreshInterval: 1`), with the session's data as JSON on stdin and the
   terminal's width in `COLUMNS`[^status].
2. `git.go` reads the branch from `.git/HEAD` rather than starting `git`.
3. `render.go` works out each glyph from its position and the clock, so the
   rain moves without saving anything between runs.
4. In a narrow pane it drops the branch, then the model, then the limit bars
   and reset times.

It costs about 1% of one CPU core per open session, nearly all of it for the
moving rain ([ADR 0006](adr/0006-status-line-in-go.md)). For a still row, remove
`refreshInterval` from `settings.json`; the toggle then shows at Claude's next
update instead of within a second.

`chezmoi apply` rebuilds it when the source changes. Test it with
`go test ./...` in `claude-statusline/`. A pull request that changes it runs
`go vet` and the tests on GitHub (`.github/workflows/statusline.yml`).

### MCP servers

`run_onchange_after_claude-mcp.sh.tmpl` adds these with
`claude mcp add --scope user`, so they load in every project
([ADR 0010](adr/0010-register-mcp-servers-with-a-script.md)). Playwright isn't
here: it comes from a Claude plugin.

| Server | What for | Needs |
| --- | --- | --- |
| `chrome-devtools`, pinned to 1.17.0 | performance traces, Lighthouse audits (not performance), network, console and memory in Chrome | Node and Google Chrome, both in the `Brewfile` |

Ask for "a performance trace of http://localhost:8080" before and after a
change. It reports LCP with its breakdown, CLS, and what to fix; ask for
transfer sizes to compare page weight. Chrome starts at the first request, not
with the session.

- **Privacy.** By default the server sends usage statistics to Google and the
  URLs you trace to Google's CrUX API[^cdm]. Both are off, as is its update
  check. With CrUX off, traces of public sites have no real-user numbers;
  remove `--no-performance-crux` to get them.
- **Repeatable numbers.** `--isolated` starts each Chrome with an empty
  temporary profile, so your cache, logins and extensions don't affect a
  measurement.
- **Upgrade or change a flag:** edit the script and run `chezmoi apply`. It
  replaces the entry, so a change made with `claude mcp` is lost then.
- **Remove:** delete its lines from the script, then
  `claude mcp remove --scope user chrome-devtools` on each Mac.
- **Check:** `claude mcp get chrome-devtools`, or `/mcp` in a session.

It's macOS only: the Arch lists have no Chrome, and the dev box has no browser.

`private_` keeps `settings.json` readable only by you. The repo's own
**`skills/setup-guide`** answers questions about this setup: `/setup-guide
what does <leader>t do in Neovim?`. It finds the chezmoi source with
`chezmoi source-path`, starts from this README's map and the area's docs page
(Neovim's own docs for Neovim), then reads the code to confirm, and answers
with `path:line`. When the docs and the code disagree, it says so. It reads
only, and its `allowed-tools` pre-approve reading and the read-only chezmoi
commands it uses[^skills]. It reads the live files each time rather than a
summary, so there is no second copy to keep up to date. In Neovim,
`<leader>oh` asks it a question in the Claude sidebar.

`CLAUDE.md` (at the top level, for working on this repo) is a different file
and is kept out of `$HOME` by `.chezmoiignore`, so it isn't loaded in every
project.

## OpenCode

`dot_config/opencode/` → `~/.config/opencode/`:

| Path | What it is |
| --- | --- |
| `opencode.jsonc` | main config: default model, auto-update, zsh |
| `private_cli.json` | TUI settings (theme, tabs, diffs, attention), mode 600 |
| `AGENTS.md` | instructions every agent inherits: tone, engineering principles, docs conventions |
| `agents/chat.md` | an extra agent for talking something through; it can't edit files or run commands |
| `skills/*/SKILL.md` | `diagnosing-bugs`, `handoff`, `socratic-tutor` |
| `docs/adr/` | the permission-policy decision |
| `plugins/herdr-agent-state.js`, `herdr-tui-session.js`, `herdr-opencode/tui.js` | herdr integration (below) |
| `dot_gitignore` | ignores `service.json` and logs |

With no `default_agent` set, OpenCode starts on its built-in `build`
agent[^agents]. An older router called Bud and its seven specialists lived here
until DOT-29; `.chezmoiremove` deletes their files from each machine on the
next apply.

**It is also its own git repo.** `~/.config/opencode` has a `.git`
directory so config changes are reviewable on their own. `.chezmoiignore`
excludes `.config/opencode/.git`, so that history is neither committed here
nor overwritten by an apply. Edits made in `~/.config/opencode` need
`chezmoi re-add` to reach this repo.

### herdr integration

The three herdr files are written by `herdr integration install opencode`.
The plugin reports agent state to herdr, and the TUI files let herdr resume
the session after a restart[^herdr]. Their headers say herdr overwrites them on
reinstall or update, so don't edit them; add hooks in separate files beside
them. After herdr updates them, `chezmoi re-add` brings the new versions in.

## Neovim

Neovim connects to Claude Code, not OpenCode: see
[nvim ADR 0008](../dot_config/nvim/docs/adr/0008-claude-code-with-claudecode-nvim.md).

[^memory]: Claude Code docs, "Manage Claude's memory", <https://docs.claude.com/en/docs/claude-code/memory> (from trained knowledge, not checked in this session).
[^theme]: Claude Code docs, "Create a custom theme", <https://code.claude.com/docs/en/terminal-config>. Colors: OpenCode's `matrix.json`, <https://github.com/anomalyco/opencode/blob/dev/packages/tui/src/theme/assets/matrix.json>.
[^keys]: Claude Code docs, "Customize keyboard shortcuts", <https://code.claude.com/docs/en/keybindings>. OpenCode's keys: <https://docs.opencode.ai/docs/tui>.
[^skills]: Claude Code docs, "Extend Claude with skills", <https://code.claude.com/docs/en/skills>.
[^lsp]: Claude Code docs, "Code intelligence plugins", <https://code.claude.com/docs/en/plugins/code-intelligence>.
[^agents]: OpenCode docs, "Agents", <https://github.com/anomalyco/opencode/blob/dev/services/site/src/docs/content/agents.mdx>.
[^status]: Claude Code docs, "Customize your status line", <https://code.claude.com/docs/en/statusline>.
[^cdm]: Chrome DevTools MCP, "Configuration", <https://github.com/ChromeDevTools/chrome-devtools-mcp/blob/main/docs/configuration.md>.
[^herdr]: herdr docs, "Integrations", <https://herdr.dev/docs/integrations>.

## Sources

- Claude Code memory: <https://docs.claude.com/en/docs/claude-code/memory>
- Claude Code settings: <https://docs.claude.com/en/docs/claude-code/settings> (from trained knowledge, not checked in this session)
- Claude Code custom themes: <https://code.claude.com/docs/en/terminal-config>
- Claude Code skills: <https://code.claude.com/docs/en/skills>
- Claude Code keyboard shortcuts: <https://code.claude.com/docs/en/keybindings>
- Claude Code status line: <https://code.claude.com/docs/en/statusline>
- Claude Code code intelligence: <https://code.claude.com/docs/en/plugins/code-intelligence>
- Claude Code MCP: <https://code.claude.com/docs/en/mcp>
- Chrome DevTools MCP: <https://github.com/ChromeDevTools/chrome-devtools-mcp>
- OpenCode agents: <https://github.com/anomalyco/opencode/blob/dev/services/site/src/docs/content/agents.mdx>
- OpenCode TUI: <https://docs.opencode.ai/docs/tui>
- herdr integrations: <https://herdr.dev/docs/integrations>
