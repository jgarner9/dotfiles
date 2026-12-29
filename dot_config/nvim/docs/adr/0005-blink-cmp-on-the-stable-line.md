# 0005. blink.cmp on the stable line

Status: Accepted 2026-12-05

## Context

blink.cmp has two lines: the 1.x releases, which its documentation calls
stable, and V2 on `main`, which is under active development, documents
breaking changes and needs a second plugin (`blink.lib`).

`vim.pack` installs from Git and has no luarock support, so the plugin's
Rust fuzzy matcher has to arrive prebuilt.

## Decision

- Pin blink.cmp to the 1.x releases.
- Sources: LSP, snippets through Neovim's built-in `vim.snippet`, buffer and
  paths.
- Moving to V2 is a separate decision, for when its API settles.

## Consequences

- The completion setup has a stable API and needs no extra plugin.
- The 1.x release is expected to carry the prebuilt fuzzy matcher. The
  completion ticket confirms that. If it does not, the choices are the
  plugin's Lua matcher or building the Rust one.
- Features that exist only in V2 wait until the move.

## Notes

- 2026-12-18, ticket 8: confirmed. v1.10.2 downloads its prebuilt fuzzy
  matcher on first load, with `curl`, so the Lua matcher and a Rust build
  are not needed.
