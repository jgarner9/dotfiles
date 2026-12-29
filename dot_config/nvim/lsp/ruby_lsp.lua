-- The command is ruby-lsp, which Mason installs. It builds its bundle from
-- its working directory, so it starts in the project root, not in Neovim's.
-- detached = true matches how Neovim starts a server whose cmd is a list.
return {
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start({ 'ruby-lsp' }, dispatchers, { cwd = config.root_dir, detached = true })
  end,
  filetypes = { 'ruby' },
  root_markers = { 'Gemfile', '.git' },
}
