-- which-key: after a prefix such as the leader, a window lists the keys that
-- can follow, with their descriptions. It loads at startup, so the window
-- is there from the first key press.
vim.pack.add({
  { src = 'https://github.com/folke/which-key.nvim' },
})

local wk = require('which-key')
-- The 'helix' preset: a bordered window in the bottom-right corner, sized to
-- its keys, instead of the default 'classic' banner across the whole bottom.
-- which-key's own default is 'classic'.
wk.setup({ preset = 'helix' })

-- The leader groups. They are named here, before the plugins behind them
-- arrive, so the window shows the layout from the start. Each key's own
-- description comes from its keymap's `desc`.

wk.add({
  { '<leader>f', group = 'Find' },
  { '<leader>o', group = 'Claude' },
  { '<leader>g', group = 'Git' },
  { '<leader>d', group = 'Debugger' },
  { '<leader>w', group = 'Window' },
})
