-- nvim-dap: the debugger, under <leader>d. It loads on the first <leader>d
-- key. The adapters come from Mason (lua/config/plugins/mason.lua): delve for
-- Go, codelldb for C, debugpy for Python and js-debug for JavaScript and
-- TypeScript. See docs/plans/nvim-config/language-tooling.md, section 9.
--
-- No UI plugin: nvim-dap's own REPL and widgets show scopes, frames and
-- values, and keep the dependency list at one.
local defer = require('config.defer')

-- The first existing Python in a virtual environment, else python3: debugpy
-- runs the program with it, so the project's packages are found.
local function python()
  local venv = os.getenv('VIRTUAL_ENV')
  if venv then
    return venv .. '/bin/python'
  end
  local root = vim.fs.root(0, { '.venv', 'venv' })
  for _, dir in ipairs({ '.venv', 'venv' }) do
    local exe = root and root .. '/' .. dir .. '/bin/python'
    if exe and vim.fn.executable(exe) == 1 then
      return exe
    end
  end
  return 'python3'
end

local function load()
  vim.pack.add({ { src = 'https://github.com/mfussenegger/nvim-dap' } })
  local dap = require('dap')

  -- Signs in the Matrix colors (colors/matrix.lua).
  vim.fn.sign_define('DapBreakpoint', { text = '●', texthl = 'DiagnosticError' })
  vim.fn.sign_define('DapBreakpointCondition', { text = '◆', texthl = 'DiagnosticWarn' })
  vim.fn.sign_define('DapLogPoint', { text = '◆', texthl = 'DiagnosticInfo' })
  vim.fn.sign_define('DapBreakpointRejected', { text = '○', texthl = 'Comment' })
  vim.fn.sign_define('DapStopped', { text = '▶', texthl = 'DiagnosticOk', linehl = 'Visual' })

  -- Go: delve speaks the debug adapter protocol itself (`dlv dap`).
  dap.adapters.go = {
    type = 'server',
    port = '${port}',
    executable = { command = 'dlv', args = { 'dap', '-l', '127.0.0.1:${port}' } },
  }
  dap.configurations.go = {
    { type = 'go', name = 'Debug this package', request = 'launch', program = '${fileDirname}' },
    {
      type = 'go',
      name = 'Debug the tests in this package',
      request = 'launch',
      mode = 'test',
      program = '${fileDirname}',
    },
    { type = 'go', name = 'Debug this file', request = 'launch', program = '${file}' },
  }

  -- C: codelldb over stdio. The program is built first, with -g.
  dap.adapters.codelldb = { type = 'executable', command = 'codelldb' }
  dap.configurations.c = {
    {
      type = 'codelldb',
      name = 'Debug a program',
      request = 'launch',
      program = function()
        return vim.fn.input('Program: ', vim.fn.getcwd() .. '/', 'file')
      end,
      cwd = '${workspaceFolder}',
      -- Output goes to the REPL (<leader>dr). codelldb's own terminal printed
      -- a parse error when the program ended. A program that reads input
      -- needs 'integrated' instead.
      terminal = 'console',
    },
  }

  -- Python: debugpy's adapter, from Mason's virtual environment.
  dap.adapters.python = { type = 'executable', command = 'debugpy-adapter' }
  dap.configurations.python = {
    { type = 'python', name = 'Debug this file', request = 'launch', program = '${file}', pythonPath = python },
  }

  -- JavaScript and TypeScript: js-debug, which listens on a port. Node 22.18
  -- and later run a .ts file directly, so TypeScript needs no build step here.
  dap.adapters['pwa-node'] = {
    type = 'server',
    port = '${port}',
    executable = { command = 'js-debug-adapter', args = { '${port}' } },
  }
  local node = {
    {
      type = 'pwa-node',
      name = 'Debug this file',
      request = 'launch',
      program = '${file}',
      cwd = '${workspaceFolder}',
    },
  }
  dap.configurations.javascript = node
  dap.configurations.typescript = node
end

-- q closes the scopes and value windows, as in a help window.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('config_dap', {}),
  pattern = 'dap-float',
  desc = 'q closes a debugger float',
  callback = function(args)
    vim.keymap.set('n', 'q', '<Cmd>close<CR>', { buffer = args.buf, desc = 'Close' })
  end,
})

local function map(lhs, desc, run)
  defer.keys('n', lhs, load, run, { desc = desc })
end

map('<leader>dc', 'Start or continue', function()
  require('dap').continue()
end)
map('<leader>db', 'Toggle breakpoint', function()
  require('dap').toggle_breakpoint()
end)
map('<leader>dB', 'Conditional breakpoint', function()
  vim.ui.input({ prompt = 'Condition: ' }, function(cond)
    if cond and cond ~= '' then
      require('dap').set_breakpoint(cond)
    end
  end)
end)
map('<leader>dn', 'Step over', function()
  require('dap').step_over()
end)
map('<leader>di', 'Step into', function()
  require('dap').step_into()
end)
map('<leader>do', 'Step out', function()
  require('dap').step_out()
end)
map('<leader>dl', 'Run last', function()
  require('dap').run_last()
end)
map('<leader>dq', 'Stop', function()
  require('dap').terminate()
end)
map('<leader>dr', 'REPL', function()
  require('dap').repl.toggle()
end)
map('<leader>dh', 'Value under cursor', function()
  require('dap.ui.widgets').hover()
end)
map('<leader>ds', 'Scopes', function()
  local widgets = require('dap.ui.widgets')
  widgets.centered_float(widgets.scopes)
end)
