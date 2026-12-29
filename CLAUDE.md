# dotfiles

This repo is a chezmoi source directory: `chezmoi apply` renders it into
`$HOME`. `README.md` maps every area to its page in `docs/`; read that page
before changing the area, and update it in the same change.

## Rules

- A new OS-specific file goes under the other OSes' blocks in
  `.chezmoiignore`; a new top-level file that isn't a dotfile goes in its
  repo-only list. Otherwise it lands in `$HOME` on every machine.
- Private or per-machine values live in chezmoi data
  (`~/.config/chezmoi/chezmoi.toml`) and reach files through templates.
- Check templates with `chezmoi execute-template < <file>`, and a whole change
  with `chezmoi diff`.
- Decisions with a real trade-off get an ADR in `docs/adr/`. Neovim and
  OpenCode keep their own docs under `dot_config/nvim/docs/` and
  `dot_config/opencode/docs/`.

## Kaneo

- Project: Dotfiles (slug DOT)
- Spec titles: `DOT Spec: <name>`
- Ticket titles: `[<area>]: <title>`, where area is a docs page name or a tool
  (`docs`, `nvim`, `hypr`, `shell`, …)
