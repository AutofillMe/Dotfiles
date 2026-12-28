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
        }
    }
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
        { "<leader>g", group  = "[G]it" },
    },
}
vim.keymap.set("n", "<leader>rw", vim.cmd.WhichKey, { desc = "[W]hichkey all keymaps" })

-- gitsigns
require("gitsigns").setup {
    current_line_blame = false,
    current_line_blame_opts = {
        delay = 500,
        ignore_whitespace = true,
    },
    on_attach = function(bufnr)
        -- Navigation
        vim.keymap.set('n', ']c', function()
            if vim.wo.diff then
                vim.cmd.normal { ']c', bang = true }
            else
                gitsigns.nav_hunk 'next'
            end
        end, { desc = 'Jump to Next [C]hange', buf = bufnr })
        vim.keymap.set('n', '[c', function()
            if vim.wo.diff then
                vim.cmd.normal { '[c', bang = true }
            else
                gitsigns.nav_hunk 'prev'
            end
        end, { desc = 'Jump to Previous [C]hange', buf = bufnr })
        vim.keymap.set("n", "<leader>tb", function()
            require("gitsigns").toggle_current_line_blame()
        end, { desc = "[T]oggle Line [B]lame" })
        vim.keymap.set("n", "<leader>gh", function()
            require("gitsigns").preview_hunk()
        end, { desc = "[G]it Preview [H]unk" })
    end,
}

-- Highlight colors
require("nvim-highlight-colors").setup {}

-- Stay centered on page
require("centered").setup {}
