# macOS desktop

The Mac uses AeroSpace for tiling, a script of `defaults write` settings, and
lan-mouse to share its keyboard and mouse with the Arch desktop.

## AeroSpace

`dot_config/aerospace/aerospace.toml` → `~/.config/aerospace/aerospace.toml`,
macOS only. AeroSpace comes from the `Brewfile` (cask `aerospace`, tap
`nikitabobko/tap`).

- Starts at login, with workspaces 1 to 5 always present.
- New windows tile, and the split direction follows the screen's shape.
- Finder windows float.

The keys mirror Hyprland's, with `Alt` in place of `SUPER`, so muscle memory
carries between machines. kitty's `macos_option_as_alt left` leaves right
Option free for special characters.

### Keybindings

| Keys | Action |
| --- | --- |
| `Alt` `Return` | new kitty window |
| `Alt` `B` | new Safari window |
| `Alt` `Q` | close window |
| `Alt` `F` | fullscreen |
| `Alt` `V` | toggle floating / tiling |
| `Alt` `E` | toggle horizontal / vertical tiles |
| `Alt` `H` `J` `K` `L` | focus left, down, up, right |
| `Alt` `Shift` `H` `J` `K` `L` | move window left, down, up, right |
| `Alt` `1`…`5` | go to workspace 1…5 |
| `Alt` `Shift` `1`…`5` | move window to workspace 1…5 |
| `Alt` `Tab` | previous workspace |
| `Alt` `R` | resize mode |

In resize mode, `H` / `L` narrow and widen by 50, `J` / `K` grow and shrink
the height by 50, and `Enter` or `Esc` go back to the main mode.

Differences from Hyprland worth knowing: the browser is Safari, not Firefox;
there are 5 workspaces, not 10; moving a window doesn't follow it; and there's
no lock, launcher or scratchpad binding.

## System settings

`run_onchange_after_macos-defaults.sh.tmpl` runs `defaults write`, one setting
per line, and chezmoi reruns the whole script whenever the file changes. To
drop a setting, delete its line; the old value stays until you reset it by
hand (`defaults delete …`). Some settings only apply after logging out.

| Area | Settings | Why |
| --- | --- | --- |
| Keyboard | fast key repeat (2, initial 15); holding a key repeats it | the accent picker breaks `hjkl` in Neovim |
| Text | no autocorrect, auto-capitalise, smart quotes, smart dashes or double-space period | they mangle code and commands |
| Finder | show extensions and the path bar, list view, folders first, search the current folder | |
| Network shares | no `.DS_Store` files | |
| Dock | hidden, no recent apps | |
| Spaces | not reordered by recent use; Mission Control groups windows by app | AeroSpace relies on a stable Space order |
| Screenshots | saved to `~/Pictures/Screenshots` | keeps the Desktop clear |

It finishes by restarting Dock, Finder and SystemUIServer so most settings
show at once.

## lan-mouse

`dot_config/lan-mouse/config.toml.tmpl` → `~/.config/lan-mouse/config.toml`.
lan-mouse is a software KVM: one keyboard and mouse across machines on the
LAN[^lanmouse]. The config has one client, `homie.local`, above this
screen, activated at startup. To give it a fixed address too, set `lanMouseIP`
in [chezmoi data](packages.md#machine-data); without it, lan-mouse looks the
name up. `authorized_fingerprints` is empty, so the first
connection asks you to trust the other machine.

Two things to check:

- The file isn't in `.chezmoiignore`, so the Arch desktop gets it too, where
  it points at itself. If lan-mouse runs only on the Mac, list
  `.config/lan-mouse` under the non-macOS block.
- lan-mouse isn't in the `Brewfile` or the Arch lists, so it's installed by
  hand.

## Also on the Mac

- **kitty**: the macOS-only settings are in [terminal.md](terminal.md).
- **Packages**: the `Brewfile` and its install script are in
  [packages.md](packages.md).
- **SSH agent and Keychain**: in [git-and-ssh.md](git-and-ssh.md).

[^lanmouse]: lan-mouse README, <https://github.com/feschber/lan-mouse>.

## Sources

- lan-mouse: <https://github.com/feschber/lan-mouse>
- AeroSpace guide: <https://nikitabobko.github.io/AeroSpace/guide> (from trained knowledge, not checked in this session)
