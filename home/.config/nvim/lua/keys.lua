-- save by pressing Escape
vim.keymap.set('n', '<Esc>', ':w<CR>', { desc = 'Save' })
-- select all
vim.keymap.set('n', '<C-a>', 'ggVG', { desc = 'Select All' })
-- pasting over a selection no longer clobbers your clipboard
vim.cmd([[ xnoremap <expr> p 'pgv"'.v:register.'y' ]])-- copy selection
vim.keymap.set('v', '<C-c>', '"+y', { desc = 'Copy to system clipboard' })

-- cut selection (copy + delete)
vim.keymap.set('v', '<C-x>', '"+d', { desc = 'Cut to system clipboard' })

-- Ctrl+Shift+Arrow selection from Insert mode, like most GUI editors.
-- <C-o> runs one command from Insert mode; 'v' is special-cased to stay in
-- Visual until a non-motion command ends it, then control returns to Insert.
vim.keymap.set('i', '<C-S-Right>', '<C-o>vw', { desc = 'Select word right' })
vim.keymap.set('i', '<C-S-Left>', '<C-o>vb', { desc = 'Select word left' })
vim.keymap.set('i', '<C-S-Down>', '<C-o>v<Down>0', { desc = 'Select to start of next line' })
vim.keymap.set('i', '<C-S-Up>', '<C-o>v<Up>0', { desc = 'Select to start of previous line' })

-- once a selection is started, repeat presses just extend it in Visual mode
vim.keymap.set('x', '<C-S-Right>', 'w', { desc = 'Extend selection word right' })
vim.keymap.set('x', '<C-S-Left>', 'b', { desc = 'Extend selection word left' })
vim.keymap.set('x', '<C-S-Down>', '<Down>0', { desc = 'Extend selection to start of next line' })
vim.keymap.set('x', '<C-S-Up>', '<Up>0', { desc = 'Extend selection to start of previous line' })

-- Ctrl+F to search, like Ctrl+F in VSCode (overrides the default page-down)
vim.keymap.set('n', '<C-f>', '/', { desc = 'Search in file' })
vim.keymap.set('i', '<C-f>', '<Esc>/', { desc = 'Search in file' })
vim.keymap.set('v', '<C-f>', '<Esc>/', { desc = 'Search in file' })
