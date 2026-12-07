local add = function(plugin)
    vim.pack.add({ "https://github.com/" .. plugin }, { confirm = false })
end

-- Tabout w/ neotab
add "kawre/neotab.nvim"
---@diagnostic disable-next-line: missing-parameter
require("neotab").setup()

-- Pretty little command line popup
add "rachartier/tiny-cmdline.nvim"
vim.o.cmdheight = 0
require("vim._core.ui2").enable {}

---@diagnostic disable-next-line: missing-fields
require("tiny-cmdline").setup {
    on_reposition = require("tiny-cmdline").adapters.blink,
    ---@diagnostic disable-next-line: missing-fields
    width = {
        value = "70%", -- "N%" = fraction of editor columns, integer = absolute columns
    },
}

-- Treesj
add "wansmer/treesj"
require("treesj").setup {
    use_default_keymaps = false,
}
vim.keymap.set("n", "<leader>m", require("treesj").toggle, { desc = "Toggle treesj" })

-- Indent markers
add "lukas-reineke/indent-blankline.nvim"
require("ibl").setup()

-- Todo comments
add "folke/todo-comments.nvim"
require("todo-comments").setup { signs = false }

-- Live Server
add "barrettruth/live-server.nvim"
vim.keymap.set("n", "<leader>lss", "<cmd>LiveServerStart %<CR>", { silent = true, desc = "[L]ive [S]erver Start" })
vim.keymap.set("n", "<leader>lst", "<cmd>LiveServerStop %<CR>", { silent = true, desc = "[L]ive [S]erver Stop" })

-- Generate Annotations
add "danymat/neogen"
require("neogen").setup {}
vim.keymap.set("n", "<Leader>nf", function()
    require("neogen").generate()
end, { desc = "Generate docstring" })

-- Something Pretty
add "mawkler/modicator.nvim"
require("modicator").setup()

-- Better folds
add "chrisgrieser/nvim-origami"
require("origami").setup {
    autofold = {
        enabled = false,
    },
}

-- which-key
add "folke/which-key.nvim"
require("which-key").setup {
    delay = 500,
    icons = {
        mappings = vim.g.have_nerd_font,
    },
    spec = {
        -- { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
        { "<leader>t", group = "[T]oggle" },
        { "gr", group = "LSP Actions", mode = { "n" } },
        { "<leader>f", group = "Telescope [F]ind" },
        { "<leader>b", group = "[B]uffer" },
        { "<leader>l", group = "[L]ive Server" },
        { "<leader>r", group = "c[r]ilp Tools" },
    },
}
vim.keymap.set("n", "<leader>wk", vim.cmd.WhichKey, { desc = "[w]hich-[k]ey all keymaps" })

-- gitsigns
add "lewis6991/gitsigns.nvim"
require("gitsigns").setup {
    current_line_blame = false,
    current_line_blame_opts = {
        delay = 500,
        ignore_whitespace = true,
    },
}
vim.keymap.set("n", "<leader>tb", function()
    require("gitsigns").toggle_current_line_blame()
end, { desc = "[T]oggle Line [B]lame" })
