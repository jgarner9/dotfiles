-- claudecode.nvim: connects Neovim to Claude Code the way the VS Code
-- extension does. It runs a small WebSocket server inside Neovim and writes a
-- lock file under ~/.claude/ide/, so a `claude` started in this folder, in
-- the sidebar or in any terminal (`/ide` there), finds this Neovim. Claude
-- then sees the current file and selection, opens files here, and shows its
-- edits as diffs to accept or reject. Record: docs/adr/0008-claude-code-with-claudecode-nvim.md.
--
-- It starts with every Neovim, because a Claude started outside Neovim can
-- only find a server that is already running. Loading it takes about 10 ms,
-- so it loads just after startup, once the first screen is drawn; its
-- commands exist from then on.
vim.api.nvim_create_autocmd('VimEnter', {
  once = true,
  callback = vim.schedule_wrap(function()
    vim.pack.add({
      { src = 'https://github.com/coder/claudecode.nvim', version = vim.version.range('0.4.*') },
    })
    require('claudecode').setup({
      -- Its info messages ("integration stopped" on every quit) stay in its log.
      log_level = 'warn',
      terminal = {
        -- The sidebar is a plain Neovim terminal split. "auto" would pick a
        -- Ghostty or Rex pane, or snacks.nvim, when one is there.
        provider = 'native',
        split_side = 'right',
        split_width_percentage = 0.35,
      },
    })
  end),
})

-- Where the Claude window opens follows lua/config/layout.lua: by default it
-- takes the current window in place of the file, and `<leader>ot` or
-- `<C-q>` inside it puts the file back; in the split layout it is the
-- plugin's own sidebar on the right.
local layout = require('config.layout')

local function claude_buf()
  return require('claudecode.terminal').get_active_terminal_bufnr()
end

-- Show Claude, starting it with args (a shell string such as
-- '--continue') if it is not running yet.
local function open_claude(args)
  local terminal = require('claudecode.terminal')
  if not layout.full() then
    terminal.open({}, args)
    return
  end
  local buf = claude_buf()
  if buf then
    layout.show_here(buf)
    return
  end
  -- The plugin always starts Claude in a split; move it into this window
  -- and close the split. The plugin finds its buffer again by searching
  -- the windows.
  local origin = vim.api.nvim_get_current_win()
  terminal.open({}, args)
  local split, started = vim.api.nvim_get_current_win(), claude_buf()
  if started and split ~= origin then
    vim.api.nvim_set_current_win(origin)
    layout.show_here(started)
    vim.api.nvim_win_close(split, false)
  end
end

local function toggle_claude()
  if not layout.full() then
    vim.cmd('ClaudeCode')
  elseif claude_buf() and vim.api.nvim_get_current_buf() == claude_buf() then
    layout.back()
  else
    open_claude()
  end
end

-- The <leader>o group (which-key names it). Most keys run one of the
-- plugin's commands.
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { desc = desc })
end
map('n', '<leader>ot', toggle_claude, 'Toggle Claude')
map('n', '<leader>of', function()
  if layout.full() then
    open_claude()
  else
    vim.cmd('ClaudeCodeFocus')
  end
end, 'Focus Claude')
map('n', '<leader>oc', function()
  open_claude('--continue')
end, 'Continue the last Claude session')
map('n', '<leader>or', function()
  open_claude('--resume')
end, 'Resume a Claude session')
map('n', '<leader>om', '<Cmd>ClaudeCodeSelectModel<CR>', 'Pick the Claude model')
map('n', '<leader>ob', '<Cmd>ClaudeCodeAdd %<CR>', 'Add this file to Claude')
map('x', '<leader>os', '<Cmd>ClaudeCodeSend<CR>', 'Send the selection to Claude')
-- In a diff Claude opened: yes keeps the edit, no rejects it. `:w` and `:q`
-- in the proposal do the same.
map('n', '<leader>oy', '<Cmd>ClaudeCodeDiffAccept<CR>', 'Accept the Claude edit')
map('n', '<leader>on', '<Cmd>ClaudeCodeDiffDeny<CR>', 'Reject the Claude edit')

-- <leader>oh asks Claude about this setup, through the setup-guide skill
-- (~/.claude/skills/setup-guide, from dot_claude/ in the chezmoi source). It
-- reads the dotfiles, their docs and the applied config to answer. A running
-- sidebar gets the question; otherwise a new Claude starts with it.
map('n', '<leader>oh', function()
  vim.ui.input({ prompt = 'Ask about your setup: ' }, function(question)
    if not question or vim.trim(question) == '' then
      return
    end
    local prompt = '/setup-guide ' .. question
    if claude_buf() then
      open_claude()
      require('claudecode.terminal').send_to_terminal(prompt, { focus = true })
    else
      open_claude(vim.fn.shellescape(prompt))
    end
  end)
end, 'Ask Claude how your setup works')

local group = vim.api.nvim_create_augroup('config_claude', {})

-- In oil's listing, <leader>os adds the file under the cursor.
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'oil',
  callback = function(args)
    vim.keymap.set(
      'n',
      '<leader>os',
      '<Cmd>ClaudeCodeTreeAdd<CR>',
      { buffer = args.buf, desc = 'Add this file to Claude' }
    )
  end,
})

-- In the Claude window, <C-Space> hides it, as in the terminal
-- (lua/config/terminal.lua), and <C-q> goes back to the file
-- (lua/config/layout.lua); Claude keeps running. v0.4 gives its buffer no
-- filetype of its own, so it is known by its name,
-- term://<dir>//<pid>:<path to claude> [arguments].
vim.api.nvim_create_autocmd('TermOpen', {
  group = group,
  callback = function(args)
    if vim.api.nvim_buf_get_name(args.buf):match('^term://.*//%d+:%S*claude%f[%s%z]') then
      vim.keymap.set('t', '<C-Space>', toggle_claude, { buffer = args.buf, desc = 'Hide Claude' })
      layout.map_back(args.buf)
    end
  end,
})

-- Claude writes files itself when its edits need no review (accept-edits
-- mode, or an edit to a file no buffer shows). Neovim notices a changed file
-- only when it checks, so it checks on coming back to it: on focus, on
-- entering a buffer, and on leaving a terminal. 'autoread' (on by default)
-- then reloads a buffer without unsaved changes.
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'TermLeave' }, {
  group = group,
  desc = 'Reload files changed outside Neovim',
  callback = function()
    -- Not from the command-line window, where :checktime is not allowed.
    if vim.fn.getcmdwintype() == '' then
      pcall(vim.cmd.checktime)
    end
  end,
})
