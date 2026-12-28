if vim.g.have_nerd_font then
    require("mini.icons").setup {}
    -- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim)
    require("mini.icons").mock_nvim_web_devicons()
end
require("mini.ai").setup {
    mappings = {
        around_next = "aa",
        inside_next = "ii",
    },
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
require("mini.surround").setup {}
-- mini.pairs wrapper heavily modified and copied from Lazyvim
local function mini_pairs(opts)
    local mp = require "mini.pairs"
    mp.setup(opts.default_opts)

    local open = mp.open

    mp.open = function(pair, neigh_pattern)
        if vim.fn.getcmdline() ~= "" then
            return open(pair, neigh_pattern)
        end

        local o, c = pair:sub(1, 1), pair:sub(2, 2)
        local line, _ = vim.api.nvim_get_current_line():gsub([[\.]], "")

        if opts.smart_pairs then
            local _, count = line:gsub(vim.pesc(o), "")
            if o == c then
                return count % 2 == 1 and o or open(pair, neigh_pattern)
            else
                local _, count_close = line:gsub(vim.pesc(c), "")
                return count_close > count and o or open(pair, neigh_pattern)
            end
        end
        return open(pair, neigh_pattern)
    end

    if opts.ft then
        local group = vim.api.nvim_create_augroup("MiniPairsCustomFT", { clear = true })
        for ft, rules in pairs(opts.ft) do
            vim.api.nvim_create_autocmd("FileType", {
                group = group,
                pattern = ft,
                callback = function()
                    if rules.disable then
                        vim.b.minipairs_disable = true
                        return
                    end
                    for _, key in ipairs(rules.unmap or {}) do
                        vim.keymap.set("i", key, key, { buffer = true })
                    end
                end,
            })
        end
    end
end

mini_pairs {
    default_opts = {
        modes = {
            insert = true,
            command = true,
            terminal = false,
        },
    },
    smart_pairs = true,
    ft = {
        markdown = { unmap = { "'" } },
        text = { unmap = { "'" } },
        gitcommit = { disable = true },
    },
}
require("mini.cmdline").setup {
    autocomplete = {
        enable = false,
    },
}
require("mini.starter").setup {}
require("mini.comment").setup {}
