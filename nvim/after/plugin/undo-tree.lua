-- moved from <leader>u (ideavim: add cursor above) into the history group
vim.keymap.set('n', '<leader>hu', vim.cmd.UndotreeToggle, {desc="Undo tree"})
