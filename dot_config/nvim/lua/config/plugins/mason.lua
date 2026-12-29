-- mason.nvim: installs the tools Neovim runs and puts its bin directory first
-- on PATH. It loads at startup, so PATH is set before the first language
-- server starts. Record: docs/adr/0003-tooling-installed-from-inside-neovim.md.
vim.pack.add({ { src = 'https://github.com/mason-org/mason.nvim' } })
require('mason').setup()

-- Mason 2 keeps no install list of its own, so the list lives here. ripgrep
-- and fd are not in Mason's registry: Homebrew installs them on the Mac and
-- pacman on Arch. Then the formatters conform runs
-- (lua/config/plugins/format.lua), and the debugger adapters
-- (lua/config/plugins/dap.lua).
local tools = {
  'gopls',
  'pyright',
  'typescript-language-server',
  'ruby-lsp',
  'clangd',
  'lua-language-server',
  'tree-sitter-cli',
  'ruff',
  'prettier',
  'stylua',
  'rubocop',
  'delve',
  'codelldb',
  'debugpy',
  'js-debug-adapter',
}

-- Checking what is installed reads the disk only. The registry is refreshed
-- over the network only when something is missing, and installs run in the
-- background, so startup does not wait for them.
local registry = require('mason-registry')
local missing = vim.tbl_filter(function(name)
  return not registry.is_installed(name)
end, tools)

local function report(message, level)
  vim.schedule(function()
    vim.notify('Mason: ' .. message, level)
  end)
end

-- A headless run (bin/nvim-check, bin/nvim-startup, scripts) quits at once,
-- which would abort the installs, so only a session with a screen installs.
-- With a screen, the screen is attached before this file runs.
local headless = #vim.api.nvim_list_uis() == 0

if #missing > 0 and not headless then
  registry.refresh(function(ok)
    if not ok then
      report(
        'could not read its registry, so nothing was installed: ' .. table.concat(missing, ', '),
        vim.log.levels.ERROR
      )
      return
    end
    for _, name in ipairs(missing) do
      local found, pkg = pcall(registry.get_package, name)
      if not found then
        report(name .. ' is not in the registry', vim.log.levels.ERROR)
      elseif not pkg:is_installing() then
        report('installing ' .. name, vim.log.levels.INFO)
        pkg:install({}, function(success, err)
          if success then
            report(name .. ' is installed', vim.log.levels.INFO)
          else
            report(name .. ' failed to install (details in :MasonLog): ' .. tostring(err), vim.log.levels.ERROR)
          end
        end)
      end
    end
  end)
end
