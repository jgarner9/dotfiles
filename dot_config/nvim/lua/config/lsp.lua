-- Language servers. Each has a file in lsp/<name>.lua with its command,
-- filetypes and root markers; this file turns them on. Mason puts the
-- commands on PATH. Record: docs/adr/0003-tooling-installed-from-inside-neovim.md.
vim.lsp.enable({ 'gopls', 'pyright', 'ts_ls', 'clangd', 'ruby_lsp', 'lua_ls' })

-- Inlay hints in every buffer whose server offers them.
vim.lsp.inlay_hint.enable(true)

-- Neovim's own LSP keys stay (grn, gra, grr, gO, K, [d, ]d). One addition:
-- gd goes to the definition, in buffers with a server attached. Elsewhere gd
-- keeps Neovim's meaning.
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = args.buf, desc = 'Go to definition' })
  end,
})

-- When the buffer's last server stops, gd goes back to Neovim's meaning.
vim.api.nvim_create_autocmd('LspDetach', {
  callback = function(args)
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = args.buf })) do
      if client.id ~= args.data.client_id then
        return
      end
    end
    pcall(vim.keymap.del, 'n', 'gd', { buffer = args.buf })
  end,
})
