-- Treesitter
local parsers = {
    "bash",
    "c",
    "diff",
    "html",
    "lua",
    "luadoc",
    "markdown",
    "markdown_inline",
    "query",
    "vim",
    "vimdoc",
    "python",
    "dap_repl",
}
require("nvim-treesitter").install(parsers)

local function treesitter_try_attach(buf, language)
    if not vim.api.nvim_buf_is_valid(buf) then
        return
    elseif not vim.treesitter.language.add(language) then
        return
    end

    vim.treesitter.start(buf, language)

    local has_indent_query = vim.treesitter.query.get(language, "indents") ~= nil

    if has_indent_query then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end

    local win = vim.fn.bufwinid(buf)
    if win ~= -1 then
        vim.wo[win][0].foldmethod = "expr"
        vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    end
end

local available_parsers = require("nvim-treesitter").get_available()
local ts_group = vim.api.nvim_create_augroup("UserTreesitterAttach", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
    group = ts_group,
    callback = function(args)
        local buf, filetype = args.buf, args.match

        local language = vim.treesitter.language.get_lang(filetype)
        if not language then
            return
        end

        local installed_parsers = require("nvim-treesitter").get_installed "parsers"

        if vim.tbl_contains(installed_parsers, language) then
            -- Enable the parser if it is already installed
            treesitter_try_attach(buf, language)
        elseif vim.tbl_contains(available_parsers, language) then
            -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
            require("nvim-treesitter").install(language):await(function()
                vim.schedule(function()
                    treesitter_try_attach(buf, language)
                end)
            end)
        else
            -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
            treesitter_try_attach(buf, language)
        end
    end,
})

-- Text Objects
require("nvim-treesitter-textobjects").setup {}
local move = require("nvim-treesitter-textobjects.move")
vim.keymap.set("n", "]f", function()
    move.goto_next_start("@function.outer", "textobjects")
end, { desc = "Next function" })
vim.keymap.set("n", "[f", function()
    move.goto_previous_start("@function.outer", "textobjects")
end, { desc = "Previous function" })
vim.keymap.set("n", "]F", function()
    move.goto_next_end("@function.outer", "textobjects")
end, { desc = "Next function (end)" })
vim.keymap.set("n", "[F", function()
    move.goto_previous_end("@function.outer", "textobjects")
end, { desc = "Previous function (end)" })
vim.keymap.set("n", "]c", function()
    move.goto_next_start("@call.outer", "textobjects")
end, { desc = "Next call" })
vim.keymap.set("n", "[c", function()
    move.goto_previous_start("@call.outer", "textobjects")
end, { desc = "Previous call" })
vim.keymap.set("n", "]C", function()
    move.goto_next_end("@call.outer", "textobjects")
end, { desc = "Next call (end)" })
vim.keymap.set("n", "[C", function()
    move.goto_previous_end("@call.outer", "textobjects")
end, { desc = "Previous call (end)" })

-- Treesitter Context
require("treesitter-context").setup {
    mode = "topline",
}
