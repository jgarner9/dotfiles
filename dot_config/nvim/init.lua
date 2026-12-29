-- Neovim 0.12 is the minimum: it added vim.pack, which installs the plugins.
-- On anything older, say so once and stop before loading the rest.
if vim.fn.has('nvim-0.12') == 0 then
  local v = vim.version()
  local message = 'This config needs Neovim 0.12 or later; found %d.%d.%d. '
    .. 'Update Neovim, then start it again. Nothing else was loaded.'
  print(message:format(v.major, v.minor, v.patch))
  return
end

require('config.options')

-- Filetypes for chezmoi source files, such as dot_zshrc and *.tmpl.
require('config.filetype')

vim.g.mapleader = ' '

require('config.keymaps')

-- Where the terminal and Claude open (whole window or split), <leader>wl.
require('config.layout')

-- The terminal, on <leader>t.
require('config.terminal')

-- The Matrix colorscheme, in colors/matrix.lua. It loads before the plugins,
-- which read its colors when they start.
vim.cmd.colorscheme('matrix')

-- The plugins. Each file in lua/config/plugins/ adds one plugin and defines
-- its keymaps. A plugin that is used only through a key loads on first use.
-- Mason comes first: it puts the tools on PATH before anything runs them.
require('config.plugins.mason')
require('config.plugins.treesitter')
require('config.plugins.telescope')
require('config.plugins.completion')
require('config.plugins.oil')
require('config.plugins.lualine')
require('config.plugins.which-key')
require('config.plugins.editing')
require('config.plugins.format')
require('config.plugins.lint')
require('config.plugins.git')
require('config.plugins.dap')
require('config.plugins.claude')

-- Language servers, from the lsp/ files. Their commands come from Mason.
require('config.lsp')
