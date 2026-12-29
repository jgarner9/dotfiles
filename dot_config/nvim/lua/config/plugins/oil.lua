-- oil.nvim: the file browser. A folder opens as a buffer listing its files,
-- and editing that buffer renames, creates and deletes them on :w, after a
-- confirmation. It replaces netrw, so `nvim .` and `:e some/dir/` open it.
-- It loads at startup: it has to be there before the first folder opens, and
-- its README advises against deferring it.

-- mini.icons draws the file and folder icons; oil uses it when it is set
-- up first. Its colors come from colors/matrix.lua.
vim.pack.add({
  { src = 'https://github.com/nvim-mini/mini.icons' },
  { src = 'https://github.com/stevearc/oil.nvim' },
})
require('mini.icons').setup()

require('oil').setup({
  -- Take over folder buffers from netrw.
  default_file_explorer = true,
  -- A delete moves the file to the trash: ~/.Trash on the Mac, the
  -- freedesktop trash (~/.local/share/Trash) on Arch. `g\` shows it.
  delete_to_trash = true,
})

-- `-` opens the folder of the current file; inside oil, `-` goes up a level.
-- This replaces Neovim's `-` motion (up a line, to the first non-blank),
-- which `k^` still does.
vim.keymap.set('n', '-', '<Cmd>Oil<CR>', { desc = 'Open the parent folder' })
-- <leader>e does the same, for the owner's habit from other editors.
vim.keymap.set('n', '<leader>e', '<Cmd>Oil<CR>', { desc = 'Explorer (oil)' })
