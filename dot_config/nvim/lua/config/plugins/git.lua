-- Git: gitsigns marks changed lines and gives hunk keys and blame; neogit is
-- the Git interface, with diffview for side-by-side diffs and file history.
-- See docs/plans/nvim-config/plan.md, ticket 18.
local defer = require('config.defer')

-- gitsigns loads when the first file inside a Git repository is read, and
-- then attaches to it and to every later buffer by itself. The load (about
-- 5 ms) is scheduled, so a file opened from the shell draws first and its
-- signs follow a moment later.
local load_gitsigns = defer.once(function()
  vim.pack.add({ { src = 'https://github.com/lewis6991/gitsigns.nvim', version = vim.version.range('2.*') } })
  require('gitsigns').setup({
    on_attach = function(buf)
      local gs = require('gitsigns')
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
      end
      -- In a diff window ]c and [c already move between changes; ]h and [h
      -- are free everywhere, so they need no fallback.
      map('n', ']h', function()
        gs.nav_hunk('next')
      end, 'Next hunk')
      map('n', '[h', function()
        gs.nav_hunk('prev')
      end, 'Previous hunk')
      map('n', '<leader>gb', gs.blame_line, 'Blame line')
      map('n', '<leader>gp', gs.preview_hunk, 'Preview hunk')
    end,
  })
end)

local group = vim.api.nvim_create_augroup('config_git', {})
vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
  group = group,
  desc = 'Load gitsigns in a Git repository',
  callback = function(args)
    if vim.bo[args.buf].buftype ~= '' or not vim.fs.root(args.buf, '.git') then
      return
    end
    vim.schedule(load_gitsigns)
    return true -- loaded: remove this autocmd
  end,
})

-- neogit and diffview load on the first <leader>gg or :Neogit. neogit
-- publishes few releases (v3.0.0 is from 2025-09, and the main branch has
-- since dropped plenary), so the lockfile pins a commit of each.
local load_neogit = function()
  -- diffview asks for nvim-web-devicons; mini.icons (oil.lua) stands in for
  -- it, so the icons match oil's.
  require('mini.icons').mock_nvim_web_devicons()
  vim.pack.add({
    { src = 'https://github.com/sindrets/diffview.nvim' },
    { src = 'https://github.com/NeogitOrg/neogit' },
  })
  require('neogit').setup({
    -- telescope loads on first use, so neogit's menus stay on vim.ui.select.
    integrations = { diffview = true },
    diff_viewer = 'diffview',
  })
end

defer.keys('n', '<leader>gg', load_neogit, function()
  require('neogit').open()
end, { desc = 'Neogit' })
defer.command('Neogit', load_neogit, function(args)
  vim.cmd('Neogit ' .. args.args)
end, { nargs = '*' })
