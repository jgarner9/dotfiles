-- Editing conveniences: pairs, surround, indent guides and jumps. They load
-- at startup, since they act from the first keystroke. Commenting needs no
-- plugin: Neovim has `gcc` and `gc{motion}` built in since 0.10.
vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.pairs' },
  { src = 'https://github.com/nvim-mini/mini.surround' },
  { src = 'https://github.com/lukas-reineke/indent-blankline.nvim' },
  { src = 'https://github.com/folke/flash.nvim' },
})

-- Typing an opening bracket or quote inserts its closing one too.
require('mini.pairs').setup()

-- Surround on the `gs` prefix, because flash.nvim takes `s`: `gsa{motion}`
-- adds, `gsd` deletes, `gsr` replaces, `gsf`/`gsF` find and `gsh`
-- highlights a surrounding. `gs` (sleep) is rarely used on purpose.
require('mini.surround').setup({
  mappings = {
    add = 'gsa',
    delete = 'gsd',
    find = 'gsf',
    find_left = 'gsF',
    highlight = 'gsh',
    replace = 'gsr',
  },
})

-- Indent guides: a thin line at each indent level, colored by the
-- colorscheme's standard groups.
require('ibl').setup()

-- flash.nvim: `s` labels the matches of what you type and jumps to the one
-- whose label you press; `S` selects a treesitter node. Both replace Neovim's
-- `s` and `S` (substitute a character or a line), which `cl` and `cc` still do.
require('flash').setup()
vim.keymap.set({ 'n', 'x', 'o' }, 's', function()
  require('flash').jump()
end, { desc = 'Flash: jump' })
vim.keymap.set({ 'n', 'x', 'o' }, 'S', function()
  require('flash').treesitter()
end, { desc = 'Flash: select a treesitter node' })
