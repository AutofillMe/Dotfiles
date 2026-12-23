local function stay_centered(current_mode)
    local cfg = {
        enabled = vim.g.stay_centered,
        skip_ft = { "TelescopePrompt", "nvim-tree", "lazy", "mason", "help" },
    }

    if not cfg.enabled or vim.bo.buftype ~= "" then
        return
    end

    if vim.list_contains(cfg.skip_ft, vim.bo.filetype) then
        return
    end

    local cursor = vim.api.nvim_win_get_cursor(0)
    local line, col = cursor[1], cursor[2]
    local last_line = vim.b.last_line or line

    if line ~= last_line then
        vim.cmd.normal { "zz", bang = true }
        vim.b.last_line = line

        if current_mode == "insert" then
            vim.api.nvim_win_set_cursor(0, { line, col })
        end
    end
end

local stayCenter = vim.api.nvim_create_augroup("StayCentered", { clear = true })

vim.api.nvim_create_autocmd("CursorMoved", {
    group = stayCenter,
    callback = function()
        stay_centered "other"
    end
})
vim.api.nvim_create_autocmd("CursorMovedI", {
    group = stayCenter,
    callback = function()
        stay_centered "insert"
    end
})
vim.api.nvim_create_autocmd("BufEnter", {
    group = stayCenter,
    callback = function(ev)
        if vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].buftype =="" then
            vim.b[ev.buf].last_line = vim.api.nvim_win_get_cursor(0)[1]
        end
    end
})

local augroup = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })

-- Add keybinds to nvimdiff
vim.api.nvim_create_autocmd("OptionSet", {
    group = augroup,
    pattern = "diff",
    callback = function()
        if vim.wo.diff then
            vim.keymap.set(
                "n",
                "<leader>gl",
                "<cmd>diffget LOCAL<CR>",
                { buffer = true, silent = true, desc = "Diffget [L]OCAL (ours)" }
            )
            vim.keymap.set(
                "n",
                "<leader>gr",
                "<cmd>diffget REMOTE<CR>",
                { buffer = true, silent = true, desc = "Diffget [R]EMOTE (theirs)" }
            )
            vim.keymap.set(
                "n",
                "<leader>gb",
                "<cmd>diffget BASE<CR>",
                { buffer = true, silent = true, desc = "Diffget [B]ASE (ancestor)" }
            )
        else
            pcall(vim.keymap.del, "n", "<leader>gl", { buffer = true })
            pcall(vim.keymap.del, "n", "<leader>gr", { buffer = true })
            pcall(vim.keymap.del, "n", "<leader>gb", { buffer = true })
        end
    end,
})

-- Toggle rnu when entering/exiting insert mode
vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
    group = augroup,
    callback = function(ev)
        if vim.wo.number then
            vim.wo.relativenumber = ev.event == "InsertLeave"
        end
    end,
})

-- Diff current buffer with prev saved version
vim.api.nvim_create_user_command("DiffBuf", function()
    local orig_buf = vim.api.nvim_get_current_buf()
    local file = vim.fn.expand "%:p"
    if file == "" then
        vim.notify("Buffer has no file on disk", vim.log.levels.WARN)
        return
    end

    local ext = vim.fn.expand "%:e"
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

    local tmp = vim.fn.tempname() .. (ext ~= "" and ("." .. ext) or "")
    if vim.bo[orig_buf].modified then
        vim.fn.writefile(lines, tmp)
    else
        vim.fn.filecopy(file, tmp)
    end

    vim.cmd "vnew"
    local term_buf = vim.api.nvim_get_current_buf()
    local term_win = vim.api.nvim_get_current_win()
    vim.fn.jobstart({ "delta", "--paging=never", file, tmp }, {
        term = true,
        on_exit = function()
            vim.fn.delete(tmp)
        end,
    })

    vim.bo[term_buf].bufhidden = "wipe"
    vim.wo[term_win].wrap = true
    vim.wo[term_win].linebreak = true
    vim.wo[term_win].number = false
    vim.wo[term_win].relativenumber = false

    vim.keymap.set("n", "q", vim.cmd.close, { buffer = term_buf, silent = true })
    vim.keymap.set("n", "w", function()
        vim.api.nvim_buf_call(orig_buf, function()
            vim.cmd "write"
        end)
        vim.api.nvim_win_close(term_win, true)
    end, { buffer = term_buf, silent = true })
end, { desc = "Diff current buf w/ original" })

-- help me with better commit msgs and better diff
vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    pattern = "gitcommit",
    callback = function()
        local commit_win = vim.api.nvim_get_current_win()
        vim.wo[commit_win].spell = true

        vim.cmd "rightbelow vsplit"
        local diff_win = vim.api.nvim_get_current_win()

        vim.cmd "terminal DELTA_PAGER=cat git diff --cached"
        vim.cmd "stopinsert"

        vim.wo[diff_win].wrap = true
        vim.wo[diff_win].linebreak = true
        vim.wo[diff_win].spell = false
        vim.wo[diff_win].number = false
        vim.wo[diff_win].relativenumber = false

        vim.api.nvim_set_current_win(commit_win)

        local help_win = nil

        vim.keymap.set("n", "<leader>ch", function()
            if help_win and vim.api.nvim_win_is_valid(help_win) then
                vim.api.nvim_win_close(help_win, true)
                help_win = nil
                return
            end

            vim.cmd "botright new"
            local help_buf = vim.api.nvim_get_current_buf()
            help_win = vim.api.nvim_get_current_win()
            local help_text = {
                "<type>(<optional scope>): <subject>",
                "",
                "'type' must be one of the following:",
                "",
                "    feat: new feature for the user, not a new feature for a build script",
                "    fix: bug fix for the user, not a fix to a build script",
                "    docs: changes to the documentation",
                "    style: formatting, missing semi-colons, etc; no production code change",
                "    refactor: refactoring production code, eg. renaming a variable",
                "    test: adding missing tests, refactoring tests; no production code change",
                "    chore: regular code maintenance and updating grunt tasks etc; no production code change (eg: dotfiles)",
                "    build: build-related changes, updating build config, dev tools or other changes irrelevant to the user",
                "    perf: code change that improves performance",
            }

            vim.api.nvim_buf_set_lines(help_buf, 0, -1, false, help_text)

            vim.wo[help_win].wrap = true
            vim.wo[help_win].linebreak = true
            vim.wo[help_win].spell = false
            vim.bo[help_buf].buftype = "nofile"
            vim.bo[help_buf].bufhidden = "wipe"
            vim.bo[help_buf].modifiable = false
            vim.api.nvim_win_resize(help_win, -1, #help_text)

            vim.api.nvim_set_current_win(commit_win)
        end, { buffer = true, silent = true, desc = "[C]ommit [H]elp" })
    end,
})

-- Rember where I was last in a file
vim.api.nvim_create_autocmd("BufReadPost", {
    group = augroup,
    desc = "Open file at the last position it was edited earlier",
    callback = function(args)
        local exclude = { gitcommit = true, gitrebase = true }
        if exclude[vim.bo[args.buf].filetype] or vim.bo[args.buf].buftype ~= "" then
            return
        end
        local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
        local lcount = vim.api.nvim_buf_line_count(args.buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Pretty yank thanks to Kickstart.nvim
vim.api.nvim_create_autocmd("TextYankPost", {
    group = augroup,
    desc = "Highlight when yanking (copying) text",
    callback = function()
        vim.hl.hl_op()
    end,
})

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

-- Quick vim.pack.del command
vim.api.nvim_create_user_command("PackDel", function(opts)
    vim.pack.del(opts.fargs)
end, {
    nargs = "+",
    complete = function()
        return vim.tbl_map(function(plugin)
            return plugin.spec.name
        end, vim.pack.get())
    end,
    desc = "Delete a specific plugin(s)",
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
    group = augroup,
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
