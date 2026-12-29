-- nvim-treesitter: builds the parsers for the IDE languages; Neovim itself
-- does the highlighting and folds. Record: docs/adr/0004-treesitter-for-ide-languages-only.md.
--
-- Pinned to a commit on `main`: its tagged releases are all on the frozen
-- `master` branch, which does not support Neovim 0.12. The plugin does not
-- support loading later, so it loads at startup.

-- The six parsers this config builds. C and Lua use the ones bundled with
-- Neovim. The JavaScript family also needs the shared query sets `ecma` and
-- `jsx`, which the plugin installs with them (its parsers.lua, `requires`).
local parsers = { 'go', 'python', 'ruby', 'javascript', 'typescript', 'tsx' }
local requires = {
  javascript = { 'ecma', 'jsx' },
  typescript = { 'ecma' },
  tsx = { 'ecma', 'jsx', 'typescript' },
}
local site = vim.fn.stdpath('data') .. '/site/'

-- A language is built when its parser and its queries, and the queries it
-- requires, are all in place. Queries are written last, so a build cut short
-- (Neovim quit during it) leaves a parser without queries: missing here.
local function built(lang)
  if not vim.uv.fs_stat(site .. 'parser/' .. lang .. '.so') then
    return false
  end
  for _, name in ipairs({ lang, unpack(requires[lang] or {}) }) do
    if not vim.uv.fs_stat(site .. 'queries/' .. name) then
      return false
    end
  end
  return true
end

-- Treesitter highlighting and folds for the eight IDE languages, in the
-- current window. Returns early, on regex highlighting, when the parser is
-- not built yet.
local filetypes = {
  go = true,
  python = true,
  ruby = true,
  javascript = true,
  typescript = true,
  typescriptreact = true,
  c = true,
  lua = true,
}
local foldexpr = 'v:lua.vim.treesitter.foldexpr()'

-- Treesitter folds in every window showing `buf`. Folds are window options,
-- and FileType also fires for a buffer no window shows (an LSP rename loads
-- the files it touches), so the current window is not necessarily the right
-- one. A window that already has these folds is left alone, so its fold
-- level survives the buffer being shown again.
local function set_folds(buf)
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    if vim.wo[win][0].foldexpr ~= foldexpr then
      vim.wo[win][0].foldmethod = 'expr'
      vim.wo[win][0].foldexpr = foldexpr
      -- Files open with every fold open; Neovim's default level closes them all.
      vim.wo[win][0].foldlevel = 99
    end
  end
end

local function start(buf)
  if not filetypes[vim.bo[buf].filetype] or not pcall(vim.treesitter.start, buf) then
    return
  end
  set_folds(buf)
end

-- After a build, restart treesitter in every window showing one of the eight
-- filetypes. A buffer opened before its parser existed is on regex
-- highlighting; one opened on a half-built language runs with no queries.
local function start_open_buffers()
  -- Neovim caches each query, a missing one too, and clears that cache when
  -- 'runtimepath' is set. Setting it to itself makes the new queries load.
  vim.o.runtimepath = vim.o.runtimepath
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if filetypes[vim.bo[buf].filetype] then
      if vim.treesitter.highlighter.active[buf] then
        vim.treesitter.stop(buf)
      end
      start(buf)
    end
  end
end

-- Builds any parser that is missing, once per session. A headless run quits
-- at once and would abort the build, so only a session with a screen builds.
-- The build needs the tree-sitter command, which Mason installs; on a new
-- machine that install may still be running, so the build waits for it.
local started = false
local function install_missing()
  if started or #vim.api.nvim_list_uis() == 0 then
    return
  end
  local missing = vim.tbl_filter(function(lang)
    return not built(lang)
  end, parsers)
  if #missing == 0 then
    return
  end
  if vim.fn.executable('tree-sitter') == 0 then
    local registry = require('mason-registry')
    local function on_installed(pkg)
      if pkg.name == 'tree-sitter-cli' then
        registry:off('package:install:success', on_installed)
        vim.schedule(install_missing)
      end
    end
    registry:on('package:install:success', on_installed)
    return
  end
  started = true
  -- force: the plugin counts a half-built language as installed and would
  -- skip it. Only the languages found missing above are rebuilt.
  require('nvim-treesitter').install(missing, { force = true, summary = true }):await(function()
    vim.schedule(start_open_buffers)
  end)
end

-- After vim.pack updates the plugin, update the parsers too: each plugin
-- revision expects specific parser versions. The install branch is a fallback;
-- in practice install_missing() below runs first, after vim.pack.add.
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if ev.data.spec.name ~= 'nvim-treesitter' then
      return
    end
    if ev.data.kind == 'install' then
      vim.schedule(install_missing)
    elseif ev.data.kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      require('nvim-treesitter').update(nil, { summary = true })
    end
  end,
})

vim.pack.add({
  {
    src = 'https://github.com/nvim-treesitter/nvim-treesitter',
    version = 'a7250f678e38943f12cd72c6d962ad564626c0aa',
  },
})
install_missing()

-- The handler reads the buffer's filetype as it is now, not args.match: the
-- size guard in options.lua may have changed it to `bigfile` in the same event.
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    start(args.buf)
  end,
})

-- A buffer started while no window showed it gets its folds when a window
-- first shows it.
vim.api.nvim_create_autocmd('BufWinEnter', {
  callback = function(args)
    if vim.treesitter.highlighter.active[args.buf] then
      set_folds(args.buf)
    end
  end,
})
