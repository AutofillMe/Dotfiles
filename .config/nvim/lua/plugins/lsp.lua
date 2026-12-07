local add = function(plugin)
    vim.pack.add(plugin, { confirm = false })
end

-- Fidget
add { "https://github.com/j-hui/fidget.nvim" }
require("fidget").setup {}

-- Tiny Code Actions
add { "https://github.com/rachartier/tiny-code-action.nvim" }
require("tiny-code-action").setup {
    picker = {
        "telescope",
        opts = {
            layout_strategy = "vertical",
            ayout_config = {
                vertical = {
                    preview_height = 0.5,
                },
            },
        },
    },
}
vim.keymap.set({ "n", "x" }, "<leader>ca", function()
    require("tiny-code-action").code_action {}
end, { desc = "[C]ode [A]ction" })

--  This function gets run when an LSP attaches to a particular buffer.
--    That is to say, every time a new file is opened that is associated with
--    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
--    function will be executed to configure the current buffer
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
    callback = function(event)
        local map = function(keys, func, desc, mode)
            mode = mode or "n"
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
        end

        -- Rename the variable under your cursor.
        map("grn", vim.lsp.buf.rename, "[R]e[n]ame")

        -- Execute a code action, usually your cursor needs to be on top of an error
        -- or a suggestion from your LSP for this to activate.
        map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })

        -- WARN: This is not Goto Definition, this is Goto Declaration.
        --  For example, in C this would take you to the header.
        map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

        -- The following two autocommands are used to highlight references of the
        -- word under your cursor when your cursor rests there for a little while.
        --    See `:help CursorHold` for information about when this is executed
        --
        -- When you move your cursor, the highlights will be cleared (the second autocommand).
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method("textDocument/documentHighlight", event.buf) then
            local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
            vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                buffer = event.buf,
                group = highlight_augroup,
                callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd("LspDetach", {
                group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
                callback = function(event2)
                    vim.lsp.buf.clear_references()
                    vim.api.nvim_clear_autocmds { group = "kickstart-lsp-highlight", buffer = event2.buf }
                end,
            })
        end

        -- The following code creates a keymap to toggle inlay hints in your
        -- code, if the language server you are using supports them
        --
        -- This may be unwanted, since they displace some of your code
        if client and client:supports_method("textDocument/inlayHint", event.buf) then
            map("<leader>th", function()
                local enabled = vim.lsp.inlay_hint.is_enabled {
                    bufnr = event.buf,
                }

                vim.lsp.inlay_hint.enable(not enabled, {
                    bufnr = event.buf,
                })
            end, "[T]oggle Inlay [H]ints")
        end
    end,
})

local servers = {
    clangd = {},
    ruff = {
        init_options = {
            settings = {
                lint = {
                    ignore = { "BLE001" },
                },
                showSyntaxErrors = false,
            },
        },
    },
    ty = {
        settings = {
            ty = {
                configuration = {
                    environment = {
                        ["python-version"] = "3.15",
                    },
                },
            },
        },
    },
    jq = {},

    -- Special Lua Config, as recommended by neovim help docs
    lua_ls = {
        on_init = function(client)
            if client.workspace_folders then
                local path = client.workspace_folders[1].name
                if
                    path ~= vim.fn.stdpath "config"
                    and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
                then
                    return
                end
            end

            local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
            client.config.settings.Lua = vim.tbl_deep_extend("force", current_settings.Lua, {
                runtime = {
                    version = "LuaJIT",
                    path = { "lua/?.lua", "lua/?/init.lua" },
                },
                workspace = {
                    checkThirdParty = false,
                    -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
                    --  See https://github.com/neovim/nvim-lspconfig/issues/3189
                    library = vim.tbl_filter(function(path)
                        return not path:match(vim.pesc(vim.fn.stdpath "config") .. "/after")
                    end, vim.api.nvim_get_runtime_file("", true)),
                },
            })
        end,
        settings = {
            Lua = {
                format = { enable = false }, -- Disable formatting (formatting is done by stylua)
            },
        },
    },
}

local tools = {
    "stylua",
}

add {
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/mason-org/mason.nvim",
    "https://github.com/mason-org/mason-lspconfig.nvim",
    "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
}

require("mason").setup {}
require("mason-lspconfig").setup {
    automatic_enable = false,
}

local ensure_installed = vim.tbl_keys(servers)
vim.list_extend(ensure_installed, tools)

require("mason-tool-installer").setup {
    ensure_installed = ensure_installed,
}

for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
end
