# Packages

Each OS declares its packages in plain lists, and a chezmoi script installs
whatever is missing when a list changes. The scripts only install: they never
upgrade or remove ([ADR 0003](adr/0003-package-scripts-only-install.md)).
Removing is a separate, manual recipe below.

## Files

| File | OS | Holds |
| --- | --- | --- |
| `Brewfile` | macOS | formulae, casks and the AeroSpace tap |
| `pkglist.txt` | Arch | repo packages for every Arch machine |
| `pkglist-desktop.txt` | Arch | extra repo packages for desktops (Hyprland and friends) |
| `aurlist.txt` | Arch | AUR packages for every Arch machine |
| `aurlist-desktop.txt` | Arch | extra AUR packages for desktops |
| `run_onchange_after_brew-bundle.sh.tmpl` | macOS | installs the Brewfile |
| `run_onchange_after_arch-packages.sh.tmpl` | Arch | installs the Arch lists |

The lists are repo-only, so `.chezmoiignore` keeps them out of `$HOME`. Each
script renders to nothing on the other OS, so chezmoi skips it there (trained
knowledge: chezmoi doesn't run a script that is empty after templating).

## How a list change becomes an install

A `run_onchange_` script runs again only when its rendered contents change.
Each script includes the SHA-256 of its lists in a comment, so editing a list
changes the script, and the next `chezmoi apply` reruns it[^onchange]. The
`after_` part means it runs after the files are written.

That also means the script won't notice a package you remove later. For that,
each new shell compares the lists with what is installed and prints one line
when something is missing; `dotfiles-tools` then offers to install it. See
[Missing tools and packages](shell.md#missing-tools-and-packages).

## macOS: Brewfile

The script runs `brew bundle --no-upgrade --file=<source>/Brewfile`, which
installs only what's missing. If `brew` isn't on `PATH` it tries
`/opt/homebrew/bin/brew`, and fails with an install hint if there's no
Homebrew at all.

Formulae: shell tools (bat, fzf, lsd, starship, zoxide, the two zsh plugins),
search and code tools (ast-grep, cloc, fd, gitleaks, ripgrep, shellcheck), dev
(chezmoi, gh, git, go, gopls, just, luarocks, neovim, node, pipx, python, ruby, rust,
uv), and ffmpeg and mosh. Casks: 1Password and its CLI, AeroSpace,
Claude, Google Chrome (for Claude Code's
[Chrome DevTools server](ai-tools.md#mcp-servers)), kitty, Obsidian, Tailscale
and UTM, plus JetBrainsMono Nerd Font for kitty. Anycubic Slicer Next isn't in
Homebrew, so it's installed by hand.

**Remove what isn't listed:**

```sh
brew bundle cleanup --file="$(chezmoi source-path)/Brewfile"         # preview
brew bundle cleanup --force --file="$(chezmoi source-path)/Brewfile" # remove
```

**Adopting an app.** An app installed from a `.dmg` before it was listed makes
its cask install fail. Hand it to Homebrew once with
`brew install --cask --adopt <name>`.

## Arch: four lists

One name per line, `#` starts a comment, blank lines are ignored. The script:

1. Picks the lists for this machine's role (below).
2. Compares their names against `pacman -Qq`, which matches exact names and
   needs no root. (`pacman -T` would count a provider as the package, such as
   `pipewire-pulse` for `pulseaudio`.)
3. Runs `sudo pacman -S --needed` for missing repo packages and
   `yay -S --needed` for missing AUR packages.
4. Does nothing, and doesn't ask for sudo, when nothing is missing.

Before step 3 it stops, installing nothing, if pacman already knows of pending
upgrades (`pacman -Qu`). Run `sudo pacman -Syu`, then `chezmoi apply` again.
Installing onto a system that is behind is a partial upgrade, which Arch
doesn't support ([ADR 0003](adr/0003-package-scripts-only-install.md)).
`dotfiles-tools` checks the same.

yay is bootstrapped by hand from <https://aur.archlinux.org/packages/yay>.
Without it, the apply fails only if an AUR package is missing.

**Deliberately not listed**, left to the installer: `base`, `linux`,
`linux-firmware`, `amd-ucode`, `efibootmgr`, `sof-firmware`,
`kernel-modules-hook`, `e2fsprogs`, `bash`. `archiso` is a one-off.

**`gopls`** is there for Claude Code's Go plugin
([AI tools](ai-tools.md#claude-code)); Neovim gets its own from Mason.

**Some entries are there for Neovim**: `ripgrep` and `fd` (Mason doesn't ship
them) and `unzip` (Mason unpacks tools with it). `rust` used to be here for
blink.cmp's matcher, which now arrives prebuilt; it stays as a general
toolchain.

### Machine data

The role lives in chezmoi's local config, which is never synced
([ADR 0004](adr/0004-arch-machine-role.md)):

```toml
# ~/.config/chezmoi/chezmoi.toml
[data]
archRole = "desktop"   # or "server"
brewCaskSkip = "steam utm"   # macOS only, for example: casks this Mac skips
devbox = true          # only in the dev box container
gitEmail = "you@example.com"   # address on commits; default: GitHub no-reply
lanMouseIP = "192.0.2.10"      # macOS only: the other lan-mouse machine
```

| `archRole` | Installs |
| --- | --- |
| `desktop` | `pkglist.txt`, `pkglist-desktop.txt`, `aurlist.txt`, `aurlist-desktop.txt` |
| `server` | `pkglist.txt`, `aurlist.txt` |
| unset | `pkglist.txt`, `aurlist.txt` |
| anything else | nothing: the apply fails with a message |

The role is rendered into the script, so changing it also reruns the script
on the next apply.

`brewCaskSkip` is added to `HOMEBREW_BUNDLE_CASK_SKIP`, a space-separated list
of casks `brew bundle` leaves out on that Mac.

`devbox` limits a machine to the Claude Code and git files
([ADR 0009](adr/0009-dev-box-gets-an-allowlist.md)). The dev box's image sets
it, so there is nothing to set by hand.

`gitEmail` is used by [Git](git-and-ssh.md#git-config) and `lanMouseIP` by
[lan-mouse](macos-desktop.md#lan-mouse).

**Remove what isn't listed.** Preview the explicitly installed packages that
are in none of this machine's lists, then remove them. On a server, drop
the two `-desktop` lists from the function:

```sh
extras() {
  comm -23 <(pacman -Qqe | sort) \
    <(cd "$(chezmoi source-path)" && awk '{ sub(/#.*/, ""); for (i = 1; i <= NF; i++) print $i }' \
      pkglist.txt pkglist-desktop.txt aurlist.txt aurlist-desktop.txt | sort -u) |
    grep -vxE 'base|linux|linux-firmware|amd-ucode|efibootmgr|sof-firmware|kernel-modules-hook|e2fsprogs|bash|archiso|yay'
}
extras                       # preview
extras | sudo pacman -Rns -  # remove
```

The `grep` hides the base, boot and firmware packages that are deliberately
not listed. Anything else in the preview isn't in a list, so read it before
removing.

## Gaps

The desktop's sound server isn't settled in the lists: see
[linux-desktop.md](linux-desktop.md#sound-server). On both OSes, `herdr` and `lan-mouse` are installed by hand.

[^onchange]: chezmoi, "Use scripts to perform actions", <https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/>.

## Sources

- chezmoi scripts: <https://www.chezmoi.io/user-guide/use-scripts-to-perform-actions/>
- Homebrew Bundle: <https://docs.brew.sh/Brew-Bundle-and-Brewfile> (from trained knowledge, not checked in this session)
