-- One long-lived shell, on `<leader>t`. By default it takes the whole
-- window in place of the file, and the same key (or `<C-q>` inside it) puts
-- the file back. In the split layout (`<leader>wl`, lua/config/layout.lua)
-- it opens at the bottom, a third of the window high, the way VS Code has
-- one, and the same key closes the split. The shell keeps running while it
-- is hidden, so reopening returns to it. Inside the terminal, `<C-Space>`
-- hides it too. Its 16 colors come from the colorscheme
-- (colors/matrix.lua sets terminal_color_0 to 15).

local layout = require('config.layout')

local M = {}

-- A toggle for one terminal. opts.cmd is the command (nil for the shell),
-- opts.height a function giving the split's height in lines.
function M.new(opts)
  local buf, win

  local function running()
    if not (buf and vim.api.nvim_buf_is_valid(buf)) then
      return false
    end
    local job = vim.b[buf].terminal_job_id
    return job ~= nil and vim.fn.jobwait({ job }, 0)[1] == -1
  end

  local function shown()
    return win ~= nil and vim.api.nvim_win_is_valid(win)
  end

  local function hide()
    -- In the full layout the terminal took over the window: give it back.
    if buf and vim.api.nvim_get_current_buf() == buf and vim.w.layout_prev_buf then
      layout.back()
      win = nil
      return
    end
    if shown() then
      -- The last window cannot be closed; leave it be then.
      if #vim.api.nvim_tabpage_list_wins(0) > 1 then
        vim.api.nvim_win_close(win, false)
      end
    end
    win = nil
  end

  -- A running shell's buffer, starting a new shell the first time or after
  -- the last one exited. The job starts in the current window.
  local function ensure_buf()
    if running() then
      return buf, false
    end
    if buf and vim.api.nvim_buf_is_valid(buf) then
      -- Not shown anywhere, or the window it is in gets the new one.
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
    buf = vim.api.nvim_create_buf(false, false)
    -- Hidden, not unloaded, when its window closes: the shell lives on.
    vim.bo[buf].bufhidden = 'hide'
    return buf, true
  end

  local function show()
    if layout.full() then
      local b, new = ensure_buf()
      layout.show_here(b)
      win = vim.api.nvim_get_current_win()
      if new then
        vim.fn.jobstart(opts.cmd or vim.o.shell, { term = true })
      end
      return
    end
    vim.cmd(('botright %dsplit'):format(opts.height()))
    win = vim.api.nvim_get_current_win()
    local b, new = ensure_buf()
    vim.api.nvim_win_set_buf(win, b)
    if new then
      vim.fn.jobstart(opts.cmd or vim.o.shell, { term = true })
    end
    vim.cmd.startinsert()
  end

  return {
    toggle = function()
      if
        (buf and vim.api.nvim_get_current_buf() == buf and vim.w.layout_prev_buf) or (not layout.full() and shown())
      then
        hide()
      else
        show()
      end
    end,
    hide = hide,
    buf = function()
      return buf
    end,
  }
end

local bottom = M.new({
  height = function()
    return math.max(3, math.floor(vim.o.lines / 3))
  end,
})

vim.keymap.set('n', '<leader>t', bottom.toggle, { desc = 'Terminal' })

-- `<C-Space>` inside that terminal hides it. It is set on the terminal's own
-- buffer, so other terminals keep the key for their program. A shell never
-- sees it here: zsh's emacs keymap has it as set-mark-command (^@), which
-- this terminal gives up.
vim.api.nvim_create_autocmd('TermOpen', {
  callback = function(args)
    if args.buf == bottom.buf() then
      vim.keymap.set('t', '<C-Space>', bottom.hide, { buffer = args.buf, desc = 'Hide the terminal' })
      layout.map_back(args.buf)
    end
  end,
})

return M
