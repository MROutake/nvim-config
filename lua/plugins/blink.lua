return {
    "saghen/blink.cmp",
    version = "1.*",

    -- Abhängigkeiten
    dependencies = {
        {
            "L3MON4D3/LuaSnip",
            version = "2.*",

            dependencies = {
                "rafamadriz/friendly-snippets",
            },

            config = function()
                require("luasnip").setup({})
                require("luasnip.loaders.from_vscode").lazy_load()
            end,
        },
    },

    opts = {
        -- Tastenkombinationen
        keymap = {
            preset = "none",

            -- Navigation
            ["<C-j>"] = { "select_next", "fallback" },
            ["<C-k>"] = { "select_prev", "fallback" },

            -- Vorschläge
            ["<CR>"] = { "accept", "fallback" },
            ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
            ["<C-e>"] = { "cancel", "fallback" },

            -- Dokumentation
            ["<C-u>"] = { "scroll_documentation_up", "fallback" },
            ["<C-d>"] = { "scroll_documentation_down", "fallback" },

            -- Snippets
            ["<Tab>"] = { "snippet_forward", "fallback" },
            ["<S-Tab>"] = { "snippet_backward", "fallback" },
        },

        -- Darstellung
        appearance = {
            nerd_font_variant = "mono",
        },

        -- Autovervollständigung
        completion = {
            -- Auswahlverhalten
            list = {
                selection = {
                    preselect = true,
                    auto_insert = false,
                },
            },

            -- Vorschlagsfenster
            menu = {
                border = "rounded",

                draw = {
                    columns = {
                        { "kind_icon" },
                        { "label", "label_description", gap = 1 },
                        { "kind" },
                        { "source_name" },
                    },
                },
            },

            -- Dokumentation
            documentation = {
                auto_show = true,
                auto_show_delay_ms = 300,

                window = {
                    border = "rounded",
                },
            },

            -- Automatische Klammern
            accept = {
                auto_brackets = {
                    enabled = true,
                },
            },

            -- Keine Textvorschau im Quellcode
            ghost_text = {
                enabled = false,
            },
        },

        -- Snippet-Engine
        snippets = {
            preset = "luasnip",
        },

        -- Vorschlagsquellen
        sources = {
            default = {
                "lsp",
                "path",
                "snippets",
                "buffer",
            },
        },

        -- Fuzzy Matching
        fuzzy = {
            implementation = "prefer_rust_with_warning",
        },

        -- Funktionssignaturen
        signature = {
            enabled = true,

            window = {
                border = "rounded",
            },
        },

        -- Kommandozeile
        cmdline = {
            enabled = false,
        },
    },
}
