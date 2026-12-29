-- Where the bottom terminal (lua/config/terminal.lua) and the Claude window
-- (lua/config/plugins/claude.lua) open. "full", the default, shows them in
-- the current window in place of the file, like switching buffers; "split"
-- opens them beside the file, for a screen big enough for both.
-- `<leader>wl` switches between the two; it applies to the next opening.
--
-- In either window `<C-q>` goes back: in "full" to the buffer that was there
-- before, in "split" to the previous window, with the split left open. The
-- program keeps running either way.

local M = {}

vim.g.term_layout = vim.g.term_layout or 'full'

function M.full()
  return vim.g.term_layout ~= 'split'
end

function M.toggle()
  vim.g.term_layout = M.full() and 'split' or 'full'
  vim.notify(('Terminal and Claude open %s'):format(M.full() and 'in the whole window' or 'in a split'))
end

-- Show buf in the current window, remembering what the window showed, and
-- start typing into it.
function M.show_here(buf)
  local win = vim.api.nvim_get_current_win()
  local prev = vim.api.nvim_win_get_buf(win)
  if prev ~= buf then
    vim.w[win].layout_prev_buf = prev
    vim.api.nvim_win_set_buf(win, buf)
  end
  vim.cmd.startinsert()
end

-- Put back what the current window showed before show_here: the remembered
-- buffer, else the alternate buffer, else an empty one.
function M.back()
  vim.cmd.stopinsert()
  local win = vim.api.nvim_get_current_win()
  local prev = vim.w[win].layout_prev_buf
  vim.w[win].layout_prev_buf = nil
  if prev and vim.api.nvim_buf_is_valid(prev) then
    vim.api.nvim_win_set_buf(win, prev)
  elseif vim.fn.bufnr('#') > 0 and vim.fn.bufnr('#') ~= vim.api.nvim_get_current_buf() then
    vim.cmd.buffer('#')
  else
    vim.cmd.enew()
  end
end

-- `<C-q>` for one terminal buffer, in terminal and normal mode.
function M.map_back(buf)
  local function go()
    -- A window that show_here took over goes back to its buffer; a split
    -- hands the cursor to the previous window.
    if vim.w.layout_prev_buf or #vim.api.nvim_tabpage_list_wins(0) == 1 then
      M.back()
    else
      vim.cmd.stopinsert()
      vim.cmd.wincmd('p')
    end
  end
  vim.keymap.set({ 't', 'n' }, '<C-q>', go, { buffer = buf, desc = 'Back to the file' })
end

vim.keymap.set('n', '<leader>wl', M.toggle, { desc = 'Toggle full or split terminal layout' })

return M
