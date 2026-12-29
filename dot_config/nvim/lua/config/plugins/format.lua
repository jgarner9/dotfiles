-- conform.nvim: format on save. It runs a command-line formatter for
-- Python, TypeScript/JavaScript, Lua and Ruby, and asks the language server
-- to format everything else that has one (Go, C). Mason installs the
-- formatters (lua/config/plugins/mason.lua). See
-- docs/plans/nvim-config/language-tooling.md, section 7.
--
-- It loads on the first save. That save is formatted too: the autocmd below
-- calls conform itself, so it does not depend on conform's own
-- format_on_save hook, which would only be set up after the first save had
-- already started.
local defer = require('config.defer')

local load = defer.once(function()
  vim.pack.add({ { src = 'https://github.com/stevearc/conform.nvim', version = vim.version.range('9.*') } })
  require('conform').setup({
    formatters_by_ft = {
      python = { 'ruff_format' },
      javascript = { 'prettier' },
      javascriptreact = { 'prettier' },
      typescript = { 'prettier' },
      typescriptreact = { 'prettier' },
      lua = { 'stylua' },
      -- ruby-lsp formats with rubocop only when the project's Gemfile has it,
      -- so Mason's rubocop runs directly instead, in every Ruby file.
      ruby = { 'rubocop' },
    },
  })
end)

vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('config_format', {}),
  desc = 'Format on save',
  callback = function(args)
    -- Plain buffers only: not oil's listing, a terminal or a help file.
    if vim.bo[args.buf].buftype ~= '' then
      return
    end
    -- Turned off with :FormatToggle (below).
    if vim.g.format_off or vim.b[args.buf].format_off then
      return
    end
    load()
    -- Saving waits for the formatter, up to the timeout; past it, the file is
    -- written as it is and a message says so. A configured formatter that is
    -- not installed counts as none, so the server formats instead
    -- ("fallback"). With neither, the file is written unchanged.
    --
    -- rubocop runs as a server. Starting it takes about two seconds, so the
    -- first Ruby save of a session gets a longer timeout; later saves take a
    -- fraction of a second.
    local timeout = vim.bo[args.buf].filetype == 'ruby' and 3000 or 1000
    require('conform').format({ bufnr = args.buf, timeout_ms = timeout, lsp_format = 'fallback' })
  end,
})

-- :ConformInfo shows which formatters a buffer would use, and loads conform
-- first if no save has yet.
defer.command('ConformInfo', load, function()
  vim.cmd.ConformInfo()
end, { desc = 'Show the formatters for this buffer' })

-- :FormatToggle turns format on save off or back on for every buffer, and
-- :FormatToggle! for the current buffer only. It lasts until Neovim quits.
-- `:noautocmd w` saves once without formatting.
vim.api.nvim_create_user_command('FormatToggle', function(args)
  local scope, label = vim.g, 'every buffer'
  if args.bang then
    scope, label = vim.b, 'this buffer'
  end
  scope.format_off = not scope.format_off or nil
  vim.notify(('Format on save is %s for %s.'):format(scope.format_off and 'off' or 'on', label))
end, { bang = true, desc = 'Turn format on save off or on (! for this buffer)' })
