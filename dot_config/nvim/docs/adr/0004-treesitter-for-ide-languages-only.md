# 0004. Treesitter for the IDE languages only

Status: Accepted 2026-12-05

## Context

Neovim 0.12.6 bundles seven treesitter parsers: c, lua, markdown,
markdown_inline, query, vim and vimdoc. It also ships regex highlighting
for every language I use, including Bash and the usual config formats.

Treesitter for anything else needs the `nvim-treesitter` plugin, whose
`main` branch is a rewrite with a README that changed between two of my
reads a day apart. It also needs the `tree-sitter` command-line tool at
0.26.1 or later, a C compiler, and a parser build on each of my machines.

## Decision

- Treesitter highlighting and folds for Go, Python, Ruby, JavaScript,
  TypeScript and TSX. C and Lua use the parsers bundled with Neovim.
- Regex highlighting for everything else, including Bash and config file
  types. Hyprland config files stay plain.
- `nvim-treesitter` is pinned to a stable release instead of following its
  `main` branch.
- The `tree-sitter` command-line tool is installed by Mason (see ADR 0003).

## Consequences

- Each machine builds six parsers on first launch. A C compiler is the one
  thing that has to be there beforehand.
- Regex highlighting has no semantic awareness, which does not matter in a
  config file.
- A language that wants treesitter later is a deliberate addition: a parser
  and one entry in the `FileType` rule.
- The plugin's rewrite can continue without changing my setup, because the
  pin and the lockfile hold the revision.

## Note, 2026-12-09

- nvim-treesitter publishes no tagged release that supports Neovim 0.12.
  Its tags top out at v0.10.0 (2025-05), all on the frozen master branch,
  whose README says 0.12 is not supported. The rewrite's main branch has
  no tags.
- The pin is a commit on main, as allowed by
  docs/plans/nvim-config/language-tooling.md §4: a7250f67 (2026-12-08).
  The lockfile holds the exact revision; the pin does not move with main.
- Recorded in docs/plans/nvim-config/plan.md, open question 6.
