require("lint").linters_by_ft = {
    gitcommit = { "commitlint" },
}

vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
    pattern = "COMMIT_EDITMSG",
    callback = function()
        require("lint").try_lint "commitlint"
    end,
})
