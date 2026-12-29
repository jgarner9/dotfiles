-- Plain keymaps. The leader is Space, set in init.lua. Plugins define
-- their own keymaps in lua/config/plugins/.

-- Space itself does nothing. Without this it keeps its default meaning,
-- move right, so a leader sequence that matches no mapping nudges the cursor.
vim.keymap.set({ 'n', 'x' }, '<Space>', '<Nop>', { silent = true })

-- `;` is `:`: the command line without Shift, in normal and visual mode.
vim.keymap.set({ 'n', 'x' }, ';', ':')

-- `jk` leaves insert mode. The cost: a `j` followed by a pause only appears
-- after 'timeoutlen' (one second by default).
vim.keymap.set('i', 'jk', '<Esc>')
