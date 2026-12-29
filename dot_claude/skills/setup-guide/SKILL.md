---
name: setup-guide
description: Answer questions about how my own machine setup works (Neovim, shell, terminal, desktop, git, packages, AI tools) by reading my chezmoi dotfiles and their docs. Use when I ask how something in my setup works, what a key does, or why it was set up that way.
argument-hint: "<question about my setup>"
allowed-tools: Read, Grep, Glob, Bash(chezmoi source-path), Bash(chezmoi managed *), Bash(chezmoi diff *), Bash(chezmoi data)
---

# Setup guide

Answer my question about my setup: $ARGUMENTS

My setup is a chezmoi source directory (the repo jgarner9/dotfiles) that
`chezmoi apply` renders into `$HOME`. Answer from what is on this machine,
never from memory of how such tools usually work.

## Where to look

1. Find the source directory with `chezmoi source-path`. If chezmoi is
   missing, try `~/.local/share/chezmoi`.
2. Read its `README.md`. Its Map table names, for each area, the files and
   the docs page under `docs/`. Read that page first.
3. Neovim keeps its own docs under `dot_config/nvim/docs/`: the plan
   (`plans/nvim-config/plan.md`, with build notes for every ticket), the
   detail documents beside it, `adr/` for the decisions, `GLOSSARY.md`, and
   `reference/` for measured numbers. The config itself starts at
   `dot_config/nvim/init.lua`; each plugin is one file in
   `lua/config/plugins/`, and each keymap has a `desc`.
4. Repo-wide decisions are in `docs/adr/`. Why something was chosen is
   usually there, or in the plan's "Built" notes.
5. Then read the code the docs point to, to confirm. The code wins: if the
   docs and the code disagree, answer from the code and say that the docs
   are out of date, naming the file.
6. For what is installed on this machine rather than in the repo, read the
   applied files under `$HOME` (for Neovim, `~/.config/nvim`).
   `chezmoi diff` shows where this machine differs from the source.
   Machine-specific values are in `chezmoi data`; never quote secrets from
   it.

Use Grep to find a key, option or name across the source directory before
reading whole files.

## How to answer

- Lead with the answer in plain words, then where it lives, as
  `path:line` relative to the source directory.
- For a key, say what it does, in which mode, and which file sets it.
- For "why", give the reason the docs or ADRs record, and say so when none
  is recorded.
- Keep it short unless I ask for detail.
- Read only. Change nothing unless I ask; if I ask, follow the repo's
  `CLAUDE.md` (docs are updated in the same change).
