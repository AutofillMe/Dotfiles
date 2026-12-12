-- Show variable states
require("nvim-dap-virtual-text").setup {
    virt_text_win_col = 80,
    highlight_changed_variables = true,
}

-- Treesitter highlights in REPL
require("nvim-dap-repl-highlights").setup {}

-- Setup python DAP
require("dap-python").setup("python3")

-- DAP Keybinds
vim.keymap.set("n", "<leader>pv", vim.cmd.DapViewToggle, { desc = "Toggle [V]iew" })
vim.keymap.set("n", "<leader>pb", vim.cmd.DapToggleBreakpoint, { desc = "Toggle [B]reakpoint" })
vim.keymap.set("n", "<leader>pn", vim.cmd.DapStepOver, { desc = "DAP [N]ext Line" })
vim.keymap.set("n", "<leader>pc", vim.cmd.DapContinue, { desc = "DAP [C]ontinue" })
vim.keymap.set("n", "<leader>pw", vim.cmd.DapViewWatch, { desc = "DAP [W]atch var" })
