-- :checkhealth config. Mason installs tools, not the runtimes they need, so
-- this names any runtime, or tool Mason itself uses, that is missing on this
-- machine. Record: ADR 0003.
local M = {}

local runtimes = {
  {
    cmd = 'node',
    name = 'Node',
    needed_for = 'pyright and typescript-language-server',
    install = 'Install Node with the system package manager.',
  },
  { cmd = 'go', name = 'Go', needed_for = 'gopls', install = 'Install Go with the system package manager.' },
  { cmd = 'ruby', name = 'Ruby', needed_for = 'ruby-lsp', install = 'Install Ruby with the system package manager.' },
  {
    cmd = 'cc',
    name = 'A C compiler',
    needed_for = 'building treesitter parsers',
    install = 'On the Mac run `xcode-select --install`; on Arch install gcc or clang.',
  },
  {
    cmd = 'unzip',
    name = 'unzip',
    needed_for = 'Mason, to unpack the tools it downloads',
    install = 'macOS ships it; on Arch it is in pkglist.txt, or run `sudo pacman -S unzip`.',
  },
}

function M.check()
  vim.health.start('Runtimes for the tools Mason installs')
  for _, r in ipairs(runtimes) do
    local path = vim.fn.exepath(r.cmd)
    if path ~= '' then
      vim.health.ok(('%s: `%s`'):format(r.name, path))
    else
      vim.health.error(
        ('%s is missing: `%s` is not on PATH. It is needed for %s.'):format(r.name, r.cmd, r.needed_for),
        { r.install }
      )
    end
  end

  -- Telescope's file and text search use these, and falls back to find and
  -- grep without them, so a missing one is a warning. Mason's registry does
  -- not carry them.
  vim.health.start('Search tools for telescope')
  for _, t in ipairs({ { cmd = 'rg', name = 'ripgrep' }, { cmd = 'fd', name = 'fd' } }) do
    local path = vim.fn.exepath(t.cmd)
    if path ~= '' then
      vim.health.ok(('%s: `%s`'):format(t.name, path))
    else
      vim.health.warn(
        ('%s is missing: `%s` is not on PATH. Telescope searches more slowly without it.'):format(t.name, t.cmd),
        { ('On the Mac install %s with Homebrew; on Arch with pacman.'):format(t.name) }
      )
    end
  end

  -- nvim-lint runs shellcheck on shell files (lua/config/plugins/lint.lua)
  -- and skips them quietly when it is missing, so a missing one is a warning
  -- here. ruff comes from Mason, and eslint from each project.
  vim.health.start('Linters for nvim-lint')
  local path = vim.fn.exepath('shellcheck')
  if path ~= '' then
    vim.health.ok(('shellcheck: `%s`'):format(path))
  else
    vim.health.warn('shellcheck is missing: shell files are not linted.', {
      'On the Mac it is in the Brewfile; on Arch in pkglist.txt.',
    })
  end
end

return M
