-- blink.cmp: the completion menu, with fuzzy matching, for LSP, snippet,
-- path and buffer items. Pinned to the 1.x releases. Record:
-- docs/adr/0005-blink-cmp-on-the-stable-line.md.
vim.pack.add({
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },
})

require('blink.cmp').setup({
  -- The default preset is closest to Neovim's own completion: <C-y> accepts,
  -- <C-n>/<C-p> move, <C-e> hides, <C-space> opens the menu or the docs,
  -- and <Tab>/<S-Tab> jump between snippet placeholders.
  keymap = { preset = 'default' },
  -- kitty uses JetBrainsMono Nerd Font, the variant with wide icons.
  appearance = { nerd_font_variant = 'normal' },
  sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
  -- Snippets expand and jump through Neovim's built-in vim.snippet.
  snippets = { preset = 'default' },
})
