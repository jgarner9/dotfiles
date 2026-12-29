return {
  cmd = { 'gopls' },
  filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
  root_markers = { 'go.work', 'go.mod', '.git' },
  settings = {
    gopls = {
      -- Fill in a function's parameters on completion, so <Tab> moves
      -- between them (plan ticket 8). Off by default in gopls.
      usePlaceholders = true,
    },
  },
}
