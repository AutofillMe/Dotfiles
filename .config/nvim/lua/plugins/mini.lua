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
-- mini.pairs wrapper copied from Lazyvim
local function balanced_pairs(opts)
    local pairs = require("mini.pairs")
    pairs.setup(opts)

    local open = pairs.open

    pairs.open = function(pair, neigh_pattern)
        if vim.fn.getcmdline() ~= "" then
            return open(pair, neigh_pattern)
        end

        local o, c = pair:sub(1, 1), pair:sub(2, 2)
        local line = vim.api.nvim_get_current_line()
        local cursor = vim.api.nvim_win_get_cursor(0)
        local next = line:sub(cursor[2] + 1, cursor[2] + 1)

        if opts.skip_unbalanced and next == c and c ~= o then
            local _, count_open = line:gsub(vim.pesc(o), "")
            local _, count_close = line:gsub(vim.pesc(c), "")

            if count_close > count_open then
                return o
            end
            if count_close < count_open then
                return c
            end
        end

        return open(pair, neigh_pattern)
    end
end

balanced_pairs({
    modes = {
        insert = true,
        command = true,
        terminal = false,
    },
    skip_unbalanced = true,
})
require("mini.cmdline").setup {
    autocomplete = {
        enable = false,
    },
}
require("mini.starter").setup()
require("mini.comment").setup()
