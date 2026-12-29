-- Matrix colorscheme, dark only.
--
-- The colors are OpenCode's Matrix theme: the 16 terminal colors from
-- kitty/matrix.conf, the surfaces and diff colors from OpenCode's TUI theme,
-- and the syntax colors from its UI theme. The mapping is in
-- docs/plans/nvim-config/theme.md. Plugins get no colors of their own. Their
-- highlight groups link to the standard groups defined here.

vim.o.background = 'dark'
vim.cmd.hi('clear')
vim.g.colors_name = 'matrix'

-- The 16 terminal colors, in the order of kitty/matrix.conf. They also color
-- terminals opened with :terminal.
local terminal = {
  [0] = '#0a0e0a',
  [1] = '#ff4b4b',
  [2] = '#1cc24b',
  [3] = '#e6ff57',
  [4] = '#30b3ff',
  [5] = '#c770ff',
  [6] = '#00efff',
  [7] = '#62ff94',
  [8] = '#8ca391',
  [9] = '#ff7171',
  [10] = '#2eff6a',
  [11] = '#ffa83d',
  [12] = '#30b3ff',
  [13] = '#c770ff',
  [14] = '#24f6d9',
  [15] = '#77ffaf',
}
for index, color in pairs(terminal) do
  vim.g['terminal_color_' .. index] = color
end

-- The same colors as red, green and blue, parsed once for nearest().
local terminal_rgb = {}
for index, color in pairs(terminal) do
  local r, g, b = tonumber(color:sub(2, 3), 16), tonumber(color:sub(4, 5), 16), tonumber(color:sub(6, 7), 16)
  terminal_rgb[index] = { r, g, b }
end

-- Every highlight also gets the index of the nearest of the 16 terminal
-- colors, so the theme holds on a terminal without true color. The dark
-- surface shades are not among the 16. They all fall back to the background
-- color, so selection, borders and panels blend in there.
local function nearest(hex)
  local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
  local best, best_distance = 0, math.huge
  for index = 0, 15 do
    local c = terminal_rgb[index]
    local dr, dg, db = r - c[1], g - c[2], b - c[3]
    local distance = dr * dr + dg * dg + db * db
    if distance < best_distance then
      best, best_distance = index, distance
    end
  end
  return best
end

local function hl(name, opts)
  if opts.fg then
    opts.ctermfg = nearest(opts.fg)
  end
  if opts.bg then
    opts.ctermbg = nearest(opts.bg)
  end
  vim.api.nvim_set_hl(0, name, opts)
end

-- Surfaces. The names in comments are OpenCode's.
local bg = '#0a0e0a' -- matrixInk0
local panel = '#0e130d' -- matrixInk1: status line, floating windows
local element = '#141c12' -- matrixInk2: menus, the cursor line
local border = '#1e2a1b' -- matrixInk3: borders, selection
-- Syntax and accents.
local text = '#62ff94' -- rainGreenHi: text, identifiers
local muted = '#8ca391' -- rainGray: comments
local accent = '#2eff6a' -- rainGreen: cursor, active border
local green = '#1cc24b' -- rainGreenDim: strings
local teal = '#24f6d9' -- rainTeal: properties, operators
local orange = '#ffa83d' -- rainOrange: numbers, constants
local yellow = '#e6ff57' -- alertYellow: types, warnings
local blue = '#30b3ff' -- alertBlue: functions, information
local cyan = '#00efff' -- rainCyan: headings
local purple = '#c770ff' -- rainPurple: keywords
local red = '#ff4b4b' -- alertRed: errors
local added = '#77ffaf' -- diffHighlightAdded
local removed = '#ff7171' -- diffHighlightRemoved

-- Syntax. Groups not listed here keep their default link, for example
-- Keyword to Statement and Number to Constant.
-- Comments and keywords are italic and not bold, as in the OpenCode TUI.
hl('Normal', { fg = text, bg = bg })
hl('Comment', { fg = muted, italic = true })
hl('Constant', { fg = orange })
hl('String', { fg = green })
hl('Character', { link = 'String' })
hl('Identifier', { fg = text })
hl('Function', { fg = blue })
hl('Statement', { fg = purple, italic = true })
hl('Operator', { fg = teal })
hl('PreProc', { fg = purple, italic = true })
hl('Type', { fg = yellow })
-- Builtins and tags are red, as in the OpenCode TUI. A few capture groups
-- get the TUI's own color instead of Special, further down.
hl('Special', { fg = red })
hl('SpecialChar', { fg = blue })
hl('Delimiter', { fg = text })
hl('Title', { fg = cyan })
hl('Todo', { fg = yellow, bold = true, italic = true })
hl('Error', { fg = red }) -- wrong code, for example the NvimInvalid groups in Vimscript

-- Cursor, selection and lines.
hl('Cursor', { fg = bg, bg = accent })
hl('CursorLine', { bg = element })
hl('CursorColumn', { bg = element })
hl('QuickFixLine', { link = 'CursorLine' }) -- the current entry in the quickfix window
hl('CursorLineNr', { fg = accent, bold = true })
hl('LineNr', { fg = muted })
hl('Visual', { bg = border })
hl('Search', { fg = accent, bg = element })
hl('CurSearch', { fg = bg, bg = accent })
hl('MatchParen', { fg = accent, bg = border, bold = true })
hl('ColorColumn', { bg = element })
hl('NonText', { fg = border }) -- also EndOfBuffer and Whitespace
hl('Conceal', { fg = border })
hl('SignColumn', { fg = muted })
hl('Folded', { fg = muted, bg = panel })

-- Messages.
hl('ModeMsg', { fg = accent })
hl('OkMsg', { fg = added })
hl('MoreMsg', { fg = blue })
hl('Question', { fg = blue })
hl('ErrorMsg', { fg = red })
hl('WarningMsg', { fg = yellow })
hl('Directory', { fg = blue })

-- Windows, menus and floating windows.
hl('StatusLine', { fg = text, bg = panel })
hl('StatusLineNC', { fg = muted, bg = panel })
hl('TabLineSel', { fg = accent, bold = true })
hl('WinBar', { fg = text, bg = panel, bold = true })
hl('WinBarNC', { fg = muted, bg = panel })
hl('WinSeparator', { fg = border })
hl('NormalFloat', { bg = panel })
hl('FloatBorder', { fg = border })
-- The shadow of a floating window opened with the "shadow" border. Neovim's
-- own shadow is gray. PmenuShadow links to these two.
hl('FloatShadow', { bg = border, blend = 80 })
hl('FloatShadowThrough', { bg = border, blend = 100 })
hl('Pmenu', { bg = element })
hl('PmenuSel', { fg = accent, bg = border })
hl('PmenuThumb', { bg = border })

-- Diagnostics and spelling. The line colors are fixed by Neovim, so they
-- are set here too.
hl('DiagnosticError', { fg = red })
hl('DiagnosticWarn', { fg = yellow })
hl('DiagnosticInfo', { fg = blue })
hl('DiagnosticHint', { fg = teal })
hl('DiagnosticOk', { fg = added })
hl('DiagnosticUnderlineError', { sp = red, underline = true })
hl('DiagnosticUnderlineWarn', { sp = yellow, underline = true })
hl('DiagnosticUnderlineInfo', { sp = blue, underline = true })
hl('DiagnosticUnderlineHint', { sp = teal, underline = true })
hl('DiagnosticUnderlineOk', { sp = added, underline = true })
-- A symbol that the language server reports as deprecated is struck through.
hl('DiagnosticDeprecated', { sp = removed, strikethrough = true })
hl('SpellBad', { sp = red, undercurl = true })
hl('SpellCap', { sp = yellow, undercurl = true })
hl('SpellRare', { sp = blue, undercurl = true })
hl('SpellLocal', { sp = orange, undercurl = true })

-- Differences. A changed line is gray on the panel background, as in the TUI.
hl('Added', { fg = added })
hl('Removed', { fg = removed })
hl('Changed', { fg = muted })
hl('DiffAdd', { bg = '#132616' })
hl('DiffDelete', { bg = '#261212' })
hl('DiffChange', { bg = panel })
hl('DiffText', { bg = border })
hl('DiffAdded', { link = 'Added' })
hl('DiffRemoved', { link = 'Removed' })
hl('DiffChanged', { link = 'Changed' })

-- Treesitter groups that inherit no standard group, or need the TUI's
-- color instead of the one they inherit.
hl('@variable', { fg = text })
hl('@property', { fg = teal })
hl('@variable.member', { link = '@property' })
hl('@punctuation.special', { link = 'Operator' })
hl('@constructor', { link = 'Function' })
-- The keyword that introduces a function is blue and upright in the TUI, and
-- the name of a defined type is bold.
hl('@keyword.function', { link = 'Function' })
hl('@type.definition', { fg = yellow, bold = true })
-- A NOTE comment is bold and italic like a TODO comment, as in the TUI. It
-- keeps the information color that Neovim gives it.
hl('@comment.note', { fg = blue, bold = true, italic = true })
hl('@attribute', { fg = yellow })
hl('@annotation', { fg = yellow })

-- The TUI draws these in the keyword color and upright, unlike its other
-- keywords. They are set in full, so they do not take the italic of Statement.
for _, name in ipairs({ '@keyword.import', '@keyword.export', '@string.escape', '@string.regexp', '@tag.attribute' }) do
  hl(name, { fg = purple })
end

-- Markdown, with treesitter groups and regular syntax groups both. The roles
-- are OpenCode's.
for level = 1, 6 do
  hl('markdownH' .. level, { fg = cyan, bold = true })
  hl('@markup.heading.' .. level, { fg = cyan, bold = true })
end
hl('@markup.heading', { fg = cyan, bold = true })
-- The TUI underlines level-1 headings.
hl('markdownH1', { fg = cyan, bold = true, underline = true })
hl('@markup.heading.1', { fg = cyan, bold = true, underline = true })
hl('markdownHeadingRule', { fg = muted })
hl('markdownHeadingDelimiter', { fg = muted })
hl('markdownBold', { fg = yellow, bold = true })
hl('markdownItalic', { fg = orange, italic = true })
hl('markdownUrl', { fg = blue, underline = true })
hl('markdownLinkText', { fg = teal })
hl('markdownCode', { fg = green })
hl('markdownCodeBlock', { fg = text })
hl('markdownBlockquote', { fg = muted, italic = true })
hl('markdownListMarker', { fg = blue })
hl('markdownOrderedListMarker', { fg = teal })
hl('markdownRule', { fg = muted })
hl('@markup.strong', { fg = yellow, bold = true })
hl('@markup.italic', { fg = orange, italic = true })
hl('@markup.link', { fg = teal, underline = true })
hl('@markup.link.url', { fg = blue, underline = true })
hl('@markup.list', { fg = blue })
hl('@markup.quote', { fg = muted, italic = true })
hl('@markup.raw', { fg = green })

-- mini.icons, used by oil.nvim's listing. Each of its color groups takes the
-- Matrix color of the same hue, from the kitty and Herdr palette.
-- mini.icons sets these groups only if they are not already set.
for name, color in pairs({
  Azure = cyan,
  Blue = blue,
  Cyan = teal,
  Green = green,
  Grey = muted,
  Orange = orange,
  Purple = purple,
  Red = red,
  Yellow = yellow,
}) do
  hl('MiniIcons' .. name, { fg = color })
end
