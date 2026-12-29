-- Filetypes for chezmoi source files. In the chezmoi source directory a file
-- is named for what it becomes plus chezmoi's attributes: `dot_zshrc` becomes
-- `~/.zshrc`, `private_dot_ssh/config` becomes `~/.ssh/config`, and a `.tmpl`
-- suffix marks a template. Neovim does not know these names, so this gives
-- each such file the filetype of the path it becomes.
--
-- The attributes are chezmoi's (https://www.chezmoi.io/reference/source-state-attributes/):
-- prefixes on file and directory names, and the suffixes `.tmpl` and
-- `.literal`. `literal_` and `.literal` stop the parsing.

local prefixes = {
  'after_',
  'before_',
  'create_',
  'dot_',
  'empty_',
  'encrypted_',
  'exact_',
  'executable_',
  'external_',
  'literal_',
  'modify_',
  'once_',
  'onchange_',
  'private_',
  'readonly_',
  'remove_',
  'run_',
  'symlink_',
}

-- One path component, without its attributes. Returns the name and whether
-- anything was removed.
local function strip(name)
  local changed = false
  local parsing = true
  while parsing do
    parsing = false
    for _, prefix in ipairs(prefixes) do
      if name:sub(1, #prefix) == prefix and #name > #prefix then
        name = name:sub(#prefix + 1)
        changed = true
        if prefix == 'literal_' then
          break -- the rest of the name is taken as it is
        elseif prefix == 'dot_' then
          name = '.' .. name
          break -- dot_ is always the last prefix
        end
        parsing = true
        break
      end
    end
  end
  for _, suffix in ipairs({ '.tmpl', '.literal' }) do
    if #name > #suffix and name:sub(-#suffix) == suffix then
      name = name:sub(1, -#suffix - 1)
      changed = true
      break
    end
  end
  return name, changed
end

-- The path a chezmoi source path becomes, or nil if it has no attributes.
local function target(path)
  local parts, changed = {}, false
  for part in path:gmatch('[^/]+') do
    local name, c = strip(part)
    parts[#parts + 1] = name
    changed = changed or c
  end
  if changed then
    return (path:sub(1, 1) == '/' and '/' or '') .. table.concat(parts, '/')
  end
end

-- The filetype of the target path. The second match cannot come back here
-- for good: the target path has no attributes left, so target() is nil.
local function detect(path, bufnr)
  local t = target(path)
  if t then
    return vim.filetype.match({ filename = t, buf = bufnr })
  end
end

vim.filetype.add({
  pattern = {
    -- Neovim calls `.tmpl` files "template". This runs first, so a template
    -- gets the filetype of the file it renders to instead.
    ['.*%.tmpl'] = { detect, { priority = math.huge } },
    -- Everything else with attributes, such as `dot_zshrc`, when Neovim
    -- found nothing for the name. `executable_x.sh` already matches by its
    -- extension and never gets here.
    ['.*'] = { detect, { priority = -math.huge } },
  },
})
