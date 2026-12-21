vim.keymap.set("n", "<Home>", "<ESC>:NvimTreeFindFile<CR>", { desc = "Focus nvimtree" })
vim.keymap.set("n", "<End>", "<ESC>:NvimTreeToggle<CR>", { desc = "Toggle nvimtree" })
-- <leader>e is now the ideavim "file structure" popup; toggle the tree with <leader>fe
