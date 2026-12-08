-- Quick vim.pack.update command
vim.api.nvim_create_user_command("PackUpdate", function(opts)
    if opts.args == "" then
        vim.pack.update()
    else
        vim.pack.update { opts.args }
    end
end, {
    nargs = "?",
    complete = function()
        return vim.tbl_map(function(plugin)
            return plugin.spec.name
        end, vim.pack.get())
    end,
    desc = "Update all plugins or a specific plugin",
})

-- Diff current buffer with prev saved version
vim.api.nvim_create_user_command("DeltaOrig", function()
    if not vim.bo.modified then
        vim.notify("No changes to diff", vim.log.levels.INFO)
        return
    end

    local orig_buf = vim.api.nvim_get_current_buf()
    local file = vim.fn.expand "%:p"
    if file == "" then
        vim.notify("Buffer has no file on disk", vim.log.levels.WARN)
        return
    end

    local ext = vim.fn.expand "%:e"
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

    local tmp = vim.fn.tempname() .. (ext ~= "" and ("." .. ext) or "")
    vim.fn.writefile(lines, tmp)

    vim.cmd "vnew"
    local term_buf = vim.api.nvim_get_current_buf()
    vim.fn.jobstart({ "delta", "--paging=never", file, tmp }, {
        term = true,
        on_exit = function()
            vim.fn.delete(tmp)
        end,
    })

    vim.bo.bufhidden = "wipe"
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = term_buf, silent = true })
    vim.keymap.set("n", "w", function()
        vim.api.nvim_buf_call(orig_buf, function()
            vim.cmd "write"
        end)
        vim.cmd "close"
    end, { buffer = term_buf, silent = true })
end, { desc = "Diff current buf w/ original" })

-- Rember where I was last in a file
vim.api.nvim_create_autocmd("BufReadPost", {
    desc = "Open file at the last position it was edited earlier",
    pattern = "*",
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        local lcount = vim.api.nvim_buf_line_count(0)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Pretty yank thanks to Kickstart.nvim
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    callback = function()
        vim.hl.on_yank()
    end,
})

local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
        local stderr = result.stderr or ""
        local stdout = result.stdout or ""
        local output = stderr ~= "" and stderr or stdout
        if output == "" then
            output = "No output from build command."
        end
        vim.notify(("Build failed for %s:\n%s"):format(name, output), vim.log.levels.ERROR)
    end
end

-- This autocommand runs after a plugin is installed or updated and
--  runs the appropriate build command for that plugin if necessary.
--
-- See `:help vim.pack-events`
vim.api.nvim_create_autocmd("PackChanged", {
    callback = function(ev)
        local name = ev.data.spec.name
        local kind = ev.data.kind
        if kind ~= "install" and kind ~= "update" then
            return
        end

        if name == "telescope-fzf-native.nvim" and vim.fn.executable "make" == 1 then
            run_build(name, { "make" }, ev.data.path)
            return
        end

        if name == "LuaSnip" then
            if vim.fn.has "win32" ~= 1 and vim.fn.executable "make" == 1 then
                run_build(name, { "make", "install_jsregexp" }, ev.data.path)
            end
            return
        end

        if name == "nvim-treesitter" then
            if not ev.data.active then
                vim.cmd.packadd "nvim-treesitter"
            end
            vim.cmd "TSUpdate"
            return
        end
    end,
})

-- Use treesitter based folding when applicable
vim.api.nvim_create_autocmd("FileType", {
    callback = function(args)
        if pcall(vim.treesitter.start, args.buf) then
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        else
            vim.wo[0][0].foldmethod = "indent"
        end
    end,
})
