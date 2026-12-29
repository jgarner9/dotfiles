# 0005. Check for tools in the background, ask before installing

Status: Accepted 2026-12-22

Claude Code is configured here but was in no package list, so a new machine
got its settings and not the tool. Now each interactive shell looks for it in
the background and prints one line if it's missing. `dotfiles-tools` then asks
before it installs anything.

- **A notice, not a question, at startup.** A background job that asks y/n
  would compete with the prompt for what I'm typing.
- **Anthropic's installer on both OSes**, not the Homebrew cask. It's one
  method for macOS and Arch, needs no root, and updates itself. The cask
  doesn't update itself by default[^setup].
- **Not part of `chezmoi apply`.** Apply stays safe to run at any time
  ([ADR 0003](0003-package-scripts-only-install.md)).

**Performance**: the check costs one background process per shell. Startup
averaged about 41 ms with and without it (two sets of 40 runs each, Linux
container).

## Consequences

- The installer is a script from the network, run after I say yes. It's
  downloaded in full before it runs, but its checksum isn't verified.
- A machine without Claude Code shows the line in every new shell until it's
  installed or skipped with `DOTFILES_TOOLS_SKIP`.
- Claude Code updates outside the package managers.

[^setup]: Claude Code docs, "Advanced setup", <https://code.claude.com/docs/en/setup>.
