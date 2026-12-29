-- Deferred loading. A plugin that is used only through a key, a command or
-- an event need not load at startup. Each function here registers one such
-- entry point, and its first use runs the plugin's load function.

local M = {}

-- Each load function, with the value "running" while it runs and true after
-- it has run.
local state = {}

-- A version of `load` that runs it once, however many entry points share
-- it. If it fails, the error shows and the next use tries again. A call from
-- inside `load` does not start it a second time.
-- Use it where the entry points below do not fit.
function M.once(load)
  return function()
    if state[load] then
      return
    end
    state[load] = 'running'
    local ok, err = pcall(load)
    state[load] = ok or nil
    if not ok then
      error(err, 0)
    end
  end
end

-- Like vim.keymap.set, but the first press runs `load` before `run`.
function M.keys(mode, lhs, load, run, opts)
  local load_once = M.once(load)
  vim.keymap.set(mode, lhs, function()
    load_once()
    run()
  end, opts)
end

-- Like vim.api.nvim_create_user_command, but the first run executes `load`
-- before `run`. If the plugin defines the same command in one of its
-- `plugin/` files, that definition replaces this one when it loads.
function M.command(name, load, run, opts)
  local load_once = M.once(load)
  vim.api.nvim_create_user_command(name, function(args)
    load_once()
    run(args)
  end, opts)
end

-- Like vim.api.nvim_create_autocmd, but the event runs `load` only once.
function M.event(event, load, opts)
  opts = vim.tbl_extend('force', opts or {}, { once = true, callback = M.once(load) })
  vim.api.nvim_create_autocmd(event, opts)
end

return M
