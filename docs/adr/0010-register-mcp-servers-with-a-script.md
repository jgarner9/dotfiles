# 0010. Register MCP servers with a script

Status: Proposed 2026-12-25

Claude Code keeps MCP servers for every project in `~/.claude.json`, not in
`settings.json`[^scopes]. That file also holds its account details and
per-project state, and Claude Code rewrites it itself[^claudejson]. So a
`run_onchange_` script calls `claude mcp add --scope user`, with the version
and flags in this repo. It is the first server set up this way:
`chrome-devtools`.

## Considered Options

- **chezmoi manages `~/.claude.json`**, whole or through a `modify_` script.
  Rejected: chezmoi would rewrite a file that running sessions also write.
- **The server's own Claude plugin**, which also brings its skills. Rejected:
  its marketplace decides the version and flags, and the skills add text to
  every session.
- **Add it by hand on each machine.** No code, but the version and the privacy
  flags wouldn't be recorded anywhere.

**Performance**: the script runs only when its contents change. The server is a
Node process per Claude Code session, whether used or not; Chrome starts at the
first request. Pinning lets `npx` start from its cache instead of asking npm
for the latest version (trained knowledge).

## Consequences

- An upgrade is a one-line change here; nothing announces new versions.
- Removing a server from the script doesn't unregister it.
- Changes made with `claude mcp` are overwritten when the script next runs.

[^scopes]: Claude Code docs, "MCP installation scopes", <https://code.claude.com/docs/en/mcp>.
[^claudejson]: Claude Code docs, "Settings files and precedence", <https://code.claude.com/docs/en/settings>.
