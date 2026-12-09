require("aerial").setup {}
-- See `:help telescope` and `:help telescope.setup()`
require("telescope").setup {
    defaults = {
        file_ignore_patterns = {
            "%.git/",
            "node_modules/",
            "%.venv/",
            "__pycache__/",
            "build/",
            "dist/",
        },
        vimgrep_arguments = {
            "rg",
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
            "--smart-case",
            "--follow",
        },
    },
    extensions = {
        ["ui-select"] = { require("telescope.themes").get_dropdown() },
        aerial = {},
        fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = "smart_case",
        },
    },
}

-- Enable Telescope extensions if they are installed
pcall(require("telescope").load_extension, "fzf")
pcall(require("telescope").load_extension, "ui-select")
pcall(require("telescope").load_extension, "aerial")
pcall(require("telescope").load_extension, "frecency")
pcall(require("telescope").load_extension, "fidget")
local builtin = require "telescope.builtin"
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "[F]ind [F]iles" })
vim.keymap.set({ "n", "v" }, "<leader>fs", builtin.grep_string, { desc = "[F]ind current [S]tring" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "[F]ind by [G]rep" })
vim.keymap.set("n", "<leader>fd", builtin.lsp_document_symbols, { desc = "[F]ind [D]ocument Symbols" })
vim.keymap.set("n", "<leader>fw", function()
    local word = vim.fn.expand "<cword>"
    builtin.grep_string { search = word }
end, { desc = "[F]ind current [w]ord" })
vim.keymap.set("n", "<leader>fW", function()
    local word = vim.fn.expand "<cWORD>"
    builtin.grep_string { search = word }
end, { desc = "[F]ind current [W]ORD" })
vim.keymap.set("n", "<leader>fn", function()
    builtin.find_files {
        cwd = vim.fn.stdpath "config",
        follow = true,
    }
end, { desc = "[F]ind [N]eovim Files" })
vim.keymap.set("n", "<leader>fa", function()
    builtin.find_files {
        follow = true,
        no_ignore = true,
        hidden = true,
    }
end, { desc = "[F]ind [A]ll Files" })
vim.keymap.set("n", "<leader>fo", function()
    require("telescope").extensions.aerial.aerial()
end, { desc = "[F]ind Code [O]utline" })
vim.keymap.set("n", "<leader>fr", function()
    require("telescope").extensions.frecency.frecency {
        workspace = "CWD",
        path_display = { "filename_first" },
    }
end, { desc = "[F]ind [R]ecent" })
vim.keymap.set("n", "<leader>fi", function()
    require("telescope").extensions.fidget.fidget()
end, { desc = "[F]ind F[i]dget Messages" })
