-- Changes to Neovim's defaults. Anything not named here stays at its default.

-- Line numbers. Relative numbers were dropped 2026-12-22 at the owner's
-- request.
vim.opt.number = true

-- Highlight the line the cursor is on.
vim.opt.cursorline = true

-- The statusline (lualine, lua/config/plugins/lualine.lua) shows the mode,
-- so Neovim's own `-- INSERT --` message is turned off.
vim.opt.showmode = false

-- The clipboard stays at Neovim's default. Over SSH that default already
-- copies to the local machine, as long as the terminal supports it and no
-- tmux sits in between; setting `clipboard` or `g:clipboard` breaks it. See
-- docs/plans/nvim-config/foundation.md, section 9.

-- Neovim can run plugins written in Node, Perl, Python and Ruby through a
-- helper package for each. No plugin here is, so the four are off, and
-- :checkhealth stops asking for the helpers. A plugin that needs one: delete
-- its name here and install its helper (:help provider).
for _, name in ipairs({ 'node', 'perl', 'python3', 'ruby' }) do
  vim.g['loaded_' .. name .. '_provider'] = 0
end

-- Big files. A file over 1.5 MB gets the filetype "bigfile", which no syntax
-- file, LSP config or treesitter parser matches, so none of them start.
--
-- The switch happens inside the FileType event, before any later FileType
-- handler runs, because vim.lsp.enable checks the buffer's filetype right
-- there. That relies on init.lua requiring this module before any tooling,
-- and on later handlers reading the buffer's filetype too: the event still
-- carries the real name in args.match.
--
-- Neovim's own handler (runtime/syntax/syntax.vim) runs later in that same
-- event. It sets 'syntax' from the event's original name, so the file's real
-- syntax comes back once. Setting 'syntax' to "bigfile" again clears it.
local bigfile_limit = 1.5 * 1024 * 1024

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Give files over 1.5 MB the filetype bigfile',
  callback = function(args)
    if args.match == 'bigfile' or vim.bo[args.buf].buftype ~= '' then
      return
    end
    local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(args.buf))
    if not (stat and stat.type == 'file' and stat.size > bigfile_limit) then
      return
    end
    vim.bo[args.buf].filetype = 'bigfile'
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) and vim.bo[args.buf].filetype == 'bigfile' then
        vim.bo[args.buf].syntax = 'bigfile'
      end
    end)
  end,
})
