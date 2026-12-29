# Plugins and how to update them

The plugins come from Neovim's built-in manager, `vim.pack` (Neovim 0.12).
Each plugin file calls `vim.pack.add`, and `vim.pack` records every plugin's
source and revision in `nvim-pack-lock.json`, which is part of the dotfiles
(ADR 0002, `plans/nvim-config/foundation.md` section 5).

## The plugins

21 plugins. A version range means `vim.pack.update()` moves within those
releases; "commit" means the plugin has no usable release line, so it moves
to the newest commit of its default branch, and the lockfile holds it there
until the next update.

| Plugin | Pin | File |
|---|---|---|
| mason.nvim | commit | `mason.lua` |
| nvim-treesitter | fixed commit `a7250f67` on `main` (releases are on the frozen `master`) | `treesitter.lua` |
| telescope.nvim, plenary.nvim, telescope-ui-select.nvim | commit | `telescope.lua` |
| blink.cmp | `1.*` | `completion.lua` |
| oil.nvim, mini.icons | commit | `oil.lua` |
| lualine.nvim | commit | `lualine.lua` |
| which-key.nvim | commit | `which-key.lua` |
| mini.pairs, mini.surround, indent-blankline.nvim, flash.nvim | commit | `editing.lua` |
| conform.nvim | `9.*` | `format.lua` |
| nvim-lint | commit (no releases) | `lint.lua` |
| gitsigns.nvim | `2.*` | `git.lua` |
| neogit, diffview.nvim | commit (neogit's main dropped plenary after v3.0.0; diffview has no releases) | `git.lua` |
| nvim-dap | commit (0.10.0 is from 2025-03) | `dap.lua` |
| claudecode.nvim | `0.4.*` | `claude.lua` |

## First launch on a machine

The first `vim.pack` call in a session installs every plugin the lockfile
lists that is not on disk, after one question, at the revision the lockfile
names. With deferred plugins that question can come at the first key press.

Answering **No** installs nothing and **empties the lockfile**. Put it back
with:

```sh
chezmoi apply ~/.config/nvim/nvim-pack-lock.json
```

then start Neovim again and answer Yes.

## Update recipe

On one machine:

1. In Neovim, `:lua vim.pack.update()`. A buffer lists each plugin's new
   commits; read it, then `:write` to apply or `:quit` to cancel.
2. Restart Neovim and use it for a while; `bin/nvim-check` should still
   report no errors.
3. Copy the new lockfile into the dotfiles and commit it:

   ```sh
   chezmoi add ~/.config/nvim/nvim-pack-lock.json
   ```

On each other machine:

1. `chezmoi update`.
2. Start Neovim: plugins new to the lockfile install at its revisions.
3. Move the plugins already on disk to the lockfile's revisions:

   ```sh
   nvim --headless "+lua vim.pack.update(nil, { force = true, target = 'lockfile' })" +qa
   ```

4. A plugin dropped from the lockfile stays on disk until
   `:lua vim.pack.del({ 'name' })`; `git diff` of the lockfile shows which.

Undo an update: restore the lockfile (`chezmoi apply` it, or
`git checkout` it in the source), restart, then
`:lua vim.pack.update(nil, { offline = true, target = 'lockfile' })`.

## Adding or changing a plugin

- Add it in its own file under `lua/config/plugins/` (or in the file of the
  feature it belongs to), and `require` that file from `init.lua`.
- Decide when it loads (`ARCHITECTURE.md`): startup only if it acts from the
  first keystroke or does not support deferral; otherwise `defer.keys`,
  `defer.command` or an event.
- Give it a `version` range when it has a release line that supports
  Neovim 0.12.
- Measure with `bin/nvim-startup --headless` and add a row to
  `performance.md`.
- After it installs, re-add the lockfile with `chezmoi add` (the rule from
  `foundation.md` section 6): editing the config in place writes the
  lockfile in `~/.config/nvim`, not in the dotfiles source.

## Sources

- Neovim `:help vim.pack`: the lockfile, `vim.pack.update()` and its
  `force`, `offline` and `target` options, and the "Synchronize config
  across machines" and "Revert plugin after an update" recipes. Checked
  against the help in Neovim 0.12.7.
