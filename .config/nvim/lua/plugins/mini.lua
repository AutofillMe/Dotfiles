if vim.g.have_nerd_font then
    require("mini.icons").setup()
    -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim)
    MiniIcons.mock_nvim_web_devicons()
end
require("mini.ai").setup {
    custom_textobjects = {
        f = require("mini.ai").gen_spec.treesitter {
            a = "@function.outer",
            i = "@function.inner",
        },
        o = require("mini.ai").gen_spec.treesitter {
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
        },
        c = require("mini.ai").gen_spec.treesitter {
            a = "@class.outer",
            i = "@class.inner",
        },
    },
    n_lines = 500,
}
require("mini.surround").setup()
require("mini.pairs").setup()
require("mini.cmdline").setup {
    autocomplete = {
        enable = false,
    },
}
require("mini.starter").setup()
require("mini.comment").setup()
