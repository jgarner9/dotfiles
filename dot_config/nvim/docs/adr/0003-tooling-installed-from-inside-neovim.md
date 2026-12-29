# 0003. Tooling installed from inside Neovim

Status: Accepted 2026-12-05

## Context

Six languages need language servers. Parsers need the `tree-sitter`
command-line tool. Telescope searches faster with `fd` and `ripgrep`.
Formatters, linters and debugger adapters follow later.

The config runs on three machines with two package managers: Homebrew on
the Mac, with a Brewfile that chezmoi applies, and pacman on Arch, where
nothing keeps a package list. Keeping a second list in step with the Neovim
config was the cost I wanted to avoid.

Neovim 0.12 has the LSP mechanism, `vim.lsp.config` and `vim.lsp.enable`,
but its runtime files include no per-server defaults. I checked this in the
installed 0.12.6.

## Decision

- Mason installs every tool that Neovim runs: the language servers
  (`gopls`, `pyright`, `typescript-language-server`, `ruby-lsp`, `clangd`,
  `lua-language-server`), `tree-sitter-cli`, and `ripgrep` and `fd` where
  Mason's registry has them. Anything the registry lacks is installed with
  pacman and noted. Formatters and debugger adapters join the same list
  later.
- Each language server gets one short config file in `lsp/<server>.lua`
  inside this config. `nvim-lspconfig` is not used.
- Mason loads at startup, because it adds its bin directory to `PATH` and
  that has to happen before the first language server starts.

## Consequences

- There is one list of tools, in the config. A new machine provisions itself
  on first launch, which needs network access.
- Each tool is at whatever version was current when that machine installed
  it, so versions can drift between machines. I accept that: they are tools
  the config runs, not dependencies of the config.
- Mason installs tools, not runtimes. Node, Go, Ruby and a C compiler have
  to exist on each machine. A health check names anything that is missing.
- With my own LSP files, the defaults are mine to get right, starting with
  each server's root markers. Each language is checked in the LSP ticket.
- I gave up the per-OS version pinning that system packages would have
  given me.

## Note, 2026-12-18

- Mason's registry carries neither `ripgrep` nor `fd` (found in ticket 5),
  so both come from the system package manager: the `Brewfile` on the Mac,
  `pkglist.txt` on Arch. `lua/config/health.lua` warns when either is
  missing.
- Arch now keeps a package list after all: `pkglist.txt` and its siblings,
  installed by chezmoi (repo ADR 0003 and 0004, in `docs/adr/` at the repo
  root). It also carries what Mason itself needs, such as `unzip`, and
  `rust` for blink.cmp's matcher. So the "second list" this record wanted
  to avoid exists, but only for system tools and runtimes.
- The decision stands for everything Mason's registry has: the language
  servers and `tree-sitter-cli` are installed by Mason from the list in
  `lua/config/plugins/mason.lua`.

## Note, 2026-12-19

- blink.cmp's matcher arrives prebuilt (ADR 0005, ticket 8), so `rust` is no
  longer in the package lists for Neovim. It stays there as a general
  toolchain.
