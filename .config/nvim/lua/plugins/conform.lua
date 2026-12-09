require("conform").setup {
    formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_organize_imports", "ruff_format" },
        json = { "jq" },
        c = { "clang_format" },
        cpp = { "clang_format" },
    },
}

local function get_formatter_names(bufnr)
    local formatters = require("conform").list_formatters_to_run(bufnr)
    local names = vim.tbl_map(function(f)
        return f.name
    end, formatters)

    -- Fallback check if no external formatters are configured/available
    if #names == 0 then
        names = { "LSP" }
    end
    return names
end
vim.keymap.set({ "n", "v" }, "<leader>bf", function()
    local bufnr = vim.api.nvim_get_current_buf()
    require("conform").format({
        async = true,
        lsp_format = "fallback",
    },
        function(err)
            if err then
                vim.notify("Format failed: " .. err, vim.log.levels.ERROR)
            else
                vim.notify("Formatted with: " .. table.concat(get_formatter_names(bufnr), ", "), vim.log.levels.INFO)
            end
        end)
end, { desc = "Conform [B]uffer [F]ormat" })
