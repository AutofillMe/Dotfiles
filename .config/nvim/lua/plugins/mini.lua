local add = function(plugin)
    vim.pack.add(plugin, { confirm = false })
end

add { "https://github.com/nvim-mini/mini.nvim" }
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
            a = { "@conditional.outer", "@loop.outer" },
            i = { "@conditional.inner", "@loop.inner" },
        },
    },
    mappings = {
        around_next = "aa",
        inside_next = "ii",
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
