# 0004. Arch machines declare a role in local chezmoi data

Status: Accepted 2026-12-18. Written after the fact from commit 50a248a.

The Arch desktop needs Hyprland and its tools; the home server doesn't. Each
Arch machine sets `archRole = "desktop"` or `"server"` under `[data]` in its
own `~/.config/chezmoi/chezmoi.toml`, which is never synced. The package
script installs `pkglist-desktop.txt` only for `desktop`, and fails on any
other value, so a typo can't silently install the wrong set.

## Considered Options

- **Detect from the hostname.** Rejected: ties the repo to machine names and
  breaks on a reinstall or a new machine.
- **Detect from the hardware or a running session.** Rejected: guesses wrong
  over SSH and on a fresh install before Hyprland exists.

## Consequences

- A new Arch machine needs the role set before its first apply. Unset installs
  the shared lists only, which is safe for a server.
- The role currently selects packages only. The desktop configs (Hyprland,
  waybar) are still applied on every Arch machine by the OS split in
  `.chezmoiignore`, server included.
