local function gh(repo)
    return "https://github.com/" .. repo
end

vim.pack.add({
    -- mini
    gh "nvim-mini/mini.nvim",

    -- cmp
    { src = gh "L3MON4D3/LuaSnip", version = vim.version.range "2.*" },
    gh "rafamadriz/friendly-snippets",
    gh "saghen/blink.lib",
    { src = gh "saghen/blink.cmp", version = vim.version.range "1.*" },

    -- conform
    gh "stevearc/conform.nvim",

    -- LSP
    gh "j-hui/fidget.nvim",
    gh "rachartier/tiny-code-action.nvim",
    gh "neovim/nvim-lspconfig",
    gh "mason-org/mason.nvim",
    gh "mason-org/mason-lspconfig.nvim",
    gh "WhoIsSethDaniel/mason-tool-installer.nvim",

    -- Lint
    gh "mfussenegger/nvim-lint",

    -- DAP
    gh "mfussenegger/nvim-dap",
    gh "theHamsta/nvim-dap-virtual-text",
    gh "LiadOz/nvim-dap-repl-highlights",
    gh "igorlfs/nvim-dap-view",
    gh "mfussenegger/nvim-dap-python",

    -- Telescope
    gh "nvim-lua/plenary.nvim",
    gh "nvim-telescope/telescope.nvim",
    gh "nvim-telescope/telescope-ui-select.nvim",
    gh "nvim-telescope/telescope-fzf-native.nvim",
    gh "nvim-telescope/telescope-frecency.nvim",
    gh "stevearc/aerial.nvim",
    gh "nvim-telescope/telescope-dap.nvim",

    -- Toolbox
    gh "kawre/neotab.nvim",
    gh "rachartier/tiny-cmdline.nvim",
    gh "wansmer/treesj",
    gh "lukas-reineke/indent-blankline.nvim",
    gh "folke/todo-comments.nvim",
    gh "barrettruth/live-server.nvim",
    gh "danymat/neogen",
    gh "mawkler/modicator.nvim",
    gh "chrisgrieser/nvim-origami",
    gh "folke/which-key.nvim",
    gh "lewis6991/gitsigns.nvim",
    gh "brenoprata10/nvim-highlight-colors",
    gh "AutofillMe/centered.nvim",

    -- treesitter and friends
    { src = gh "nvim-treesitter/nvim-treesitter", version = "main" },
    gh "nvim-treesitter/nvim-treesitter-textobjects",
    gh "nvim-treesitter/nvim-treesitter-context",

    -- UI
    gh "nvim-tree/nvim-tree.lua",
    gh "romgrk/barbar.nvim",
    { src = gh "catppuccin/nvim", name = "catppuccin" },
    gh "nvim-lualine/lualine.nvim",
    gh "folke/twilight.nvim",
}, { confirm = false })
