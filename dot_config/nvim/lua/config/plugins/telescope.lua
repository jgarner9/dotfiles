-- telescope.nvim: find files, find text and switch buffers. None of it loads
-- at startup; the first use loads it. See lua/config/defer.lua.
local defer = require('config.defer')

local function load()
  -- plenary.nvim comes first: telescope needs it. The picker for vim.ui.select
  -- is a separate plugin, telescope-ui-select.nvim. vim.pack uses `src` as
  -- the Git URL, so each one is a full address.
  vim.pack.add({
    { src = 'https://github.com/nvim-lua/plenary.nvim' },
    { src = 'https://github.com/nvim-telescope/telescope.nvim' },
    { src = 'https://github.com/nvim-telescope/telescope-ui-select.nvim' },
  })
  require('telescope').setup()
  -- LSP code actions and other features pick from a list with vim.ui.select.
  require('telescope').load_extension('ui-select')
end

-- Each key opens one picker. Its first press loads telescope first.
local function open(name)
  return function()
    require('telescope.builtin')[name]()
  end
end

defer.keys('n', '<leader>ff', load, open('find_files'), { desc = 'Find files' })
defer.keys('n', '<leader>fg', load, open('live_grep'), { desc = 'Find text in files' })
defer.keys('n', '<leader>fb', load, open('buffers'), { desc = 'Find buffers' })

-- Telescope's picker replaces the one Neovim uses for vim.ui.select. The
-- first call loads telescope. If that fails, the error is shown once and
-- Neovim's own picker is used for the rest of the session. It is also used
-- for a call made while telescope is still loading.
local plain_select = vim.ui.select
local load_once = defer.once(load)
local failed = false
local function select(items, opts, on_choice)
  if not failed then
    local ok, err = pcall(load_once)
    if not ok then
      failed = true
      vim.notify(
        "Telescope could not load. Neovim's own picker is used instead: " .. tostring(err),
        vim.log.levels.ERROR
      )
    end
  end
  if failed or vim.ui.select == select then
    return plain_select(items, opts, on_choice)
  end
  vim.ui.select(items, opts, on_choice)
end
vim.ui.select = select
