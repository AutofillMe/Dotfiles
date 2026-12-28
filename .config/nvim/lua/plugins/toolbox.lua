-- Tabout w/ neotab
require("neotab").setup {}

-- Pretty little command line popup
vim.o.cmdheight = 0
require("vim._core.ui2").enable {}

require("tiny-cmdline").setup {
    on_reposition = require("tiny-cmdline").adapters.blink,
    width = {
        value = "70%", -- "N%" = fraction of editor columns, integer = absolute columns
    },
}

-- Treesj
require("treesj").setup {
    use_default_keymaps = false,
}
vim.keymap.set("n", "<leader>m", require("treesj").toggle, { desc = "Toggle treesj" })

-- Indent markers
require("ibl").setup {
    scope = {
        include = {
            node_type = {
                lua = { "return_statement", "table_constructor" },
            },
        },
    },
}

-- Todo comments
require("todo-comments").setup { signs = false }

-- Live Server
vim.keymap.set("n", "<leader>lss", "<cmd>LiveServerStart %<CR>", { silent = true, desc = "[L]ive [S]erver Start" })
vim.keymap.set("n", "<leader>lst", "<cmd>LiveServerStop %<CR>", { silent = true, desc = "[L]ive [S]erver Stop" })

-- Generate Annotations
require("neogen").setup {}
vim.keymap.set("n", "<Leader>rg", function()
    require("neogen").generate()
end, { desc = "[G]enerate Docstring" })

-- Something Pretty
require("modicator").setup()

-- Better folds
require("origami").setup {
    autoFold = {
        enabled = false,
    },
    foldKeymaps = {
        setup = false,
    },
}

-- which-key
require("which-key").setup {
    delay = 500,
    icons = {
        mappings = vim.g.have_nerd_font,
    },
    spec = {
        { "<leader>t", group = "[T]oggle" },
        { "gr", group = "LSP Actions", mode = { "n" } },
        { "<leader>f", group = "Telescope [F]ind" },
        { "<leader>b", group = "[B]uffer" },
        { "<leader>l", group = "[L]ive Server" },
        { "<leader>r", group = "c[r]ilp Tools" },
        { "<leader>fd", group = "Telescope [D]AP" },
        { "<leader>p", group = "DA[P]" },
        { "<leader>g", group = "[G]it" },
    },
}
vim.keymap.set("n", "<leader>wk", vim.cmd.WhichKey, { desc = "[W]hichkey all keymaps" })

-- gitsigns
require("gitsigns").setup {
    current_line_blame = false,
    current_line_blame_opts = {
        delay = 500,
        ignore_whitespace = true,
    },
    diff_opts = {
        algorith = "histogram",
    },
    on_attach = function(bufnr)
        local gitsigns = require "gitsigns"
        -- Navigation
        vim.keymap.set("n", "]h", function()
            if vim.wo.diff then
                vim.cmd.normal { "]h", bang = true }
            else
                gitsigns.nav_hunk "next"
            end
        end, { desc = "Jump to Next [H]unk", buf = bufnr })
        vim.keymap.set("n", "[h", function()
            if vim.wo.diff then
                vim.cmd.normal { "[h", bang = true }
            else
                gitsigns.nav_hunk "prev"
            end
        end, { desc = "Jump to Previous [H]unk", buf = bufnr })
        vim.keymap.set(
            "n",
            "<leader>tb",
            gitsigns.toggle_current_line_blame,
            { desc = "[T]oggle Line [B]lame", buf = bufnr }
        )
        vim.keymap.set("n", "<leader>gh", gitsigns.preview_hunk, { desc = "[G]it Preview [H]unk", buf = bufnr })
        vim.keymap.set("n", "<leader>gd", gitsigns.diffthis, { desc = "[D]iff Against Index", buf = bufnr })
        vim.keymap.set("n", "<leader>gD", function()
            gitsigns.diffthis "~"
        end, { desc = "[D]iff Against Last Commit", buf = bufnr })
        -- Text objects
        vim.keymap.set({ "o", "x" }, "ih", gitsigns.select_hunk, { desc = "Textobject [I]nside [H]unk", buf = bufnr })
    end,
}

-- Highlight colors
require("nvim-highlight-colors").setup {}

-- Stay centered on page
require("centered").setup {}
