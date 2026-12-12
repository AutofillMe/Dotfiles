vim.pack.add({
    -- mini
    "https://github.com/nvim-mini/mini.nvim",

    -- cmp
    { src = "https://github.com/L3MON4D3/LuaSnip", version = vim.version.range "2.*" },
    "https://github.com/rafamadriz/friendly-snippets",
    "https://github.com/saghen/blink.lib",
    { src = "https://github.com/saghen/blink.cmp", version = vim.version.range "1.*" },

    -- conform
    "https://github.com/stevearc/conform.nvim",

    -- LSP
    "https://github.com/j-hui/fidget.nvim",
    "https://github.com/rachartier/tiny-code-action.nvim",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/mason-org/mason.nvim",
    "https://github.com/mason-org/mason-lspconfig.nvim",
    "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",

    -- Lint
    "https://github.com/mfussenegger/nvim-lint",

    -- DAP
    "https://github.com/mfussenegger/nvim-dap",
    "https://github.com/theHamsta/nvim-dap-virtual-text",
    "https://github.com/LiadOz/nvim-dap-repl-highlights",
    "https://github.com/igorlfs/nvim-dap-view",
    "https://github.com/mfussenegger/nvim-dap-python",

    -- Telescope
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/nvim-telescope/telescope.nvim",
    "https://github.com/nvim-telescope/telescope-ui-select.nvim",
    "https://github.com/nvim-telescope/telescope-fzf-native.nvim",
    "https://github.com/nvim-telescope/telescope-frecency.nvim",
    "https://github.com/stevearc/aerial.nvim",
    "https://github.com/nvim-telescope/telescope-dap.nvim",

    -- Toolbox
    "https://github.com/kawre/neotab.nvim",
    "https://github.com/rachartier/tiny-cmdline.nvim",
    "https://github.com/wansmer/treesj",
    "https://github.com/lukas-reineke/indent-blankline.nvim",
    "https://github.com/folke/todo-comments.nvim",
    "https://github.com/barrettruth/live-server.nvim",
    "https://github.com/danymat/neogen",
    "https://github.com/mawkler/modicator.nvim",
    "https://github.com/chrisgrieser/nvim-origami",
    "https://github.com/folke/which-key.nvim",
    "https://github.com/lewis6991/gitsigns.nvim",
    "https://github.com/brenoprata10/nvim-highlight-colors",

    -- treesitter and friends
    { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
    "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
    "https://github.com/nvim-treesitter/nvim-treesitter-context",

    -- UI
    "https://github.com/nvim-tree/nvim-tree.lua",
    "https://github.com/romgrk/barbar.nvim",
    { src = "https://github.com/catppuccin/nvim", name = "catppuccin" },
    "https://github.com/nvim-lualine/lualine.nvim",
    "https://github.com/folke/twilight.nvim",
}, { confirm = false })
