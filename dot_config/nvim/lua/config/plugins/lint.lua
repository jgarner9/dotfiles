-- nvim-lint: linters whose findings show as diagnostics, beside the language
-- servers' own. shellcheck checks shell files, ruff checks Python, and the
-- project's own eslint checks TypeScript and JavaScript. See
-- docs/plans/nvim-config/language-tooling.md, section 8.
--
-- It loads on the first save or the first time insert mode is left, and that
-- event lints too. A linter runs in the background, so nothing waits for it.
local defer = require('config.defer')

local linters_by_ft = {
  sh = { 'shellcheck' },
  bash = { 'shellcheck' },
  python = { 'ruff' },
  javascript = { 'eslint' },
  javascriptreact = { 'eslint' },
  typescript = { 'eslint' },
  typescriptreact = { 'eslint' },
}

local load = defer.once(function()
  -- nvim-lint publishes no releases, so the lockfile pins the commit.
  vim.pack.add({ { src = 'https://github.com/mfussenegger/nvim-lint' } })
end)

-- The project's eslint: node_modules/.bin/eslint in the nearest folder above
-- the file that has a node_modules. nvim-lint itself looks only in Neovim's
-- working directory, and falls back to an eslint on PATH; a project without
-- eslint of its own is not linted. Running it runs that project's code and
-- plugins, which is what the project's own `npm run lint` does too.
local function project_eslint(buf)
  local root = vim.fs.root(buf, 'node_modules')
  local cmd = root and root .. '/node_modules/.bin/eslint'
  if cmd and vim.fn.executable(cmd) == 1 then
    return root, cmd
  end
end

local function lint(args)
  local buf = args.buf
  if vim.bo[buf].buftype ~= '' then
    return
  end
  local names = linters_by_ft[vim.bo[buf].filetype]
  if not names then
    return
  end
  -- A chezmoi template is not valid shell until chezmoi renders it, so
  -- shellcheck would only report the template syntax.
  if vim.api.nvim_buf_get_name(buf):match('%.tmpl$') then
    return
  end

  local opts = {}
  if names[1] == 'eslint' then
    local root, cmd = project_eslint(buf)
    if not root then
      return
    end
    opts.cwd = root
    opts.wrap_linter = function(linter)
      linter.cmd = cmd
      return linter
    end
  elseif vim.fn.executable(names[1]) == 0 then
    -- Not installed on this machine: :checkhealth config says so, so each
    -- save does not.
    return
  end

  load()
  -- try_lint lints the current buffer, which is the one the event is for.
  vim.api.nvim_buf_call(buf, function()
    require('lint').try_lint(names, opts)
  end)
end

local group = vim.api.nvim_create_augroup('config_lint', {})
vim.api.nvim_create_autocmd({ 'BufWritePost', 'InsertLeave' }, {
  group = group,
  desc = 'Lint the buffer',
  callback = lint,
})
