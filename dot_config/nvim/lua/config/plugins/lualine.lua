-- lualine: the statusline. It loads at startup, since it draws the first
-- screen.
vim.pack.add({
  { src = 'https://github.com/nvim-lualine/lualine.nvim' },
})

-- The theme copies Herdr's look in the Matrix palette (colors/matrix.lua,
-- kitty/matrix.conf, herdr/config.toml): the mode block is a bright color
-- with near-black text, like Herdr's focused tab, the branch sits on the
-- dark green of Herdr's active row, and the rest is the panel color. Each
-- mode has its own color. lualine's `auto` theme would derive grays and
-- shifted greens instead, so the colors are written out here.
local ink = '#0a0e0a' -- background, Herdr's panel_bg
local panel = '#0e130d' -- status line background
local row = '#1e2a1b' -- Herdr's active_row_bg
local text = '#62ff94'
local muted = '#8ca391'

local function mode(color)
  return {
    a = { fg = ink, bg = color, gui = 'bold' },
    b = { fg = color, bg = row },
    c = { fg = text, bg = panel },
  }
end

local theme = {
  normal = mode('#2eff6a'), -- green, Herdr's accent
  insert = mode('#30b3ff'), -- blue
  visual = mode('#c770ff'), -- purple
  replace = mode('#ff4b4b'), -- red
  command = mode('#e6ff57'), -- yellow
  terminal = mode('#24f6d9'), -- teal
  inactive = {
    a = { fg = muted, bg = panel },
    b = { fg = muted, bg = panel },
    c = { fg = muted, bg = panel },
  },
}

-- "Claude" while a Claude Code session is connected to this Neovim
-- (lua/config/plugins/claude.lua), in the Matrix green.
local function claude()
  local ok, claudecode = pcall(require, 'claudecode')
  return ok and claudecode.is_claude_connected() and 'Claude' or ''
end

-- Added, changed and removed line counts from gitsigns, once it has
-- attached; lualine's own diff source would run git for each buffer.
local function git_diff()
  local d = vim.b.gitsigns_status_dict
  if d then
    return { added = d.added, modified = d.changed, removed = d.removed }
  end
end

require('lualine').setup({
  options = { theme = theme },
  -- Left to right: mode | git branch, changes | file name ... Claude, diagnostics | line:column.
  sections = {
    lualine_a = { 'mode' },
    lualine_b = {
      'branch',
      {
        'diff',
        source = git_diff,
        diff_color = { added = { fg = '#77ffaf' }, modified = { fg = '#e6ff57' }, removed = { fg = '#ff7171' } },
      },
    },
    lualine_c = { 'filename' },
    lualine_x = { { claude, color = { fg = '#2eff6a' } }, 'diagnostics' },
    lualine_y = {},
    lualine_z = { 'location' },
  },
})
