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
            -- Tab: im Snippet weiter, sonst über eine schließende Klammer/Anführungszeichen springen
            ["<Tab>"] = {
                "snippet_forward",
                function()
                    local spalte = vim.api.nvim_win_get_cursor(0)[2]
                    local zeichen = vim.api.nvim_get_current_line():sub(spalte + 1, spalte + 1)
                    if zeichen ~= "" and (")]}>\"'`"):find(zeichen, 1, true) then
                        -- Cursor darf hier nicht direkt bewegt werden; <C-g>U hält Rückgängig intakt
                        vim.api.nvim_feedkeys(vim.keycode("<C-g>U<Right>"), "ni", false)
                        return true
                    end
                end,
                "fallback",
            },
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

            -- Fließtext: nur LaTeX-Befehle, Quellen und Pfade, sonst ersetzt Enter normale Wörter
            per_filetype = {
                tex = { "lsp", "path" },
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
