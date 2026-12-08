require("luasnip").setup {}
require("luasnip.loaders.from_vscode").lazy_load {
    paths = {
        vim.fn.stdpath "data" .. "/site/pack/core/opt/friendly-snippets",
        vim.fn.stdpath "config" .. "/snippets",
    },
}

require("blink.cmp").setup {
    keymap = {
        preset = "default",
    },

    appearance = {
        -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        nerd_font_variant = "mono",
    },

    completion = {
        -- By default, you may press `<c-space>` to show the documentation.
        documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },

    sources = {
        default = { "lsp", "path", "snippets" },
    },

    snippets = { preset = "luasnip" },
    fuzzy = { implementation = "prefer_rust" },
    signature = {
        enabled = true,
        trigger = {
            show_on_trigger_character = false,
            show_on_insert_on_trigger_character = false,
        },
    },

    cmdline = {
        keymap = { preset = "inherit" },
        completion = { menu = { auto_show = true } },
    },
}
