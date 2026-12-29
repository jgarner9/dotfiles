# 0006. Matrix colorscheme

Status: Accepted 2026-12-05

## Context

I use the Matrix theme in three places already:

- kitty, through `kitty/matrix.conf`, a port of OpenCode's theme;
- Herdr, which uses the terminal palette with three overrides in
  `herdr/config.toml`;
- OpenCode, whose Matrix theme is `matrix`.

OpenCode also defines the theme's other colors in two files in
`anomalyco/opencode`: backgrounds, borders and diff colors in its TUI theme,
and syntax colors in its UI theme.

There were three ways to get the theme into Neovim: write it in my config,
generate it with `mini.hues`, or take a colorscheme plugin and override its
palette. OpenCode's theme has a light variant. Kitty's does not.

## Decision

- The colorscheme is one file in this config, `colors/matrix.lua`. No
  colorscheme plugin.
- Its colors come from three places: the 16 terminal colors from
  `kitty/matrix.conf`, backgrounds, borders and diff colors from OpenCode's
  TUI theme file, and syntax colors from OpenCode's UI theme file.
- It is dark only.
- Every highlight also gets its terminal-color index, as a fallback for a
  terminal without true color.
- Plugins get no colors of their own. Their highlight groups link to the
  standard groups.

## Consequences

- Neovim, the terminal and the OpenCode TUI match color for color.
- The file is about 150 lines, and I maintain it. A new plugin whose
  highlight groups do not link to standard groups needs a line there.
- There is no light mode.
- If OpenCode changes its Matrix theme, my copy does not follow on its own.
