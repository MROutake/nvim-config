return {
    "nvim-telescope/telescope.nvim",
    version = "*",

    -- Abhängigkeiten
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "nvim-telescope/telescope-ui-select.nvim",

        -- Schnelle Fuzzy-Suche
        {
            "nvim-telescope/telescope-fzf-native.nvim",
            build = "make",

            cond = function()
                return vim.fn.executable("make") == 1
            end,
        },
    },

    -- Ladeverhalten
    cmd = "Telescope",

    -- Globale Tastenkombinationen
    keys = {
        -- Dateisuche
        { "<leader><Space>", "<cmd>Telescope find_files<CR>", desc = "Dateien suchen" },
        { "<leader>sf", "<cmd>Telescope find_files<CR>", desc = "Dateien suchen" },
        { "<leader>so", "<cmd>Telescope oldfiles<CR>", desc = "Zuletzt geöffnete Dateien" },
        {
            "<leader>sF",
            function()
                require("telescope.builtin").find_files({
                    hidden = true,
                    no_ignore = true,
                    file_ignore_patterns = { "%.git/", "%.pio/", "%.cache/" },
                    prompt_title = "Alle Dateien",
                })
            end,
            desc = "Alle Dateien suchen (auch versteckte)",
        },

        -- Textsuche
        { "<leader>sg", "<cmd>Telescope live_grep<CR>", desc = "Text im Projekt suchen" },
        { "<leader>sw", "<cmd>Telescope grep_string<CR>", desc = "Wort unter dem Cursor suchen" },
        { "<leader>/", "<cmd>Telescope current_buffer_fuzzy_find<CR>", desc = "Im aktuellen Buffer suchen" },

        -- Navigation
        { "<leader>sb", "<cmd>Telescope buffers<CR>", desc = "Buffer suchen" },
        { "<leader>sr", "<cmd>Telescope resume<CR>", desc = "Letzte Suche fortsetzen" },

        -- Neovim
        { "<leader>sh", "<cmd>Telescope help_tags<CR>", desc = "Hilfe durchsuchen" },
        { "<leader>sk", "<cmd>Telescope keymaps<CR>", desc = "Tastenkombinationen suchen" },
        { "<leader>ss", "<cmd>Telescope builtin<CR>", desc = "Suchfunktionen anzeigen" },
        { "<leader>sd", "<cmd>Telescope diagnostics<CR>", desc = "Diagnostik durchsuchen" },

        -- Textsuche in geöffneten Dateien
        {
            "<leader>s/",
            function()
                require("telescope.builtin").live_grep({
                    grep_open_files = true,
                    prompt_title = "Geöffnete Dateien",
                })
            end,
            desc = "Geöffnete Dateien durchsuchen",
        },
    },

    config = function()
        local telescope = require("telescope")
        local actions = require("telescope.actions")
        local themes = require("telescope.themes")

        telescope.setup({
            defaults = {
                -- Allgemein
                initial_mode = "insert",    -- Direkt mit der Eingabe beginnen
                sorting_strategy = "ascending", -- Beste Ergebnisse oben anzeigen

                -- Fenster
                layout_strategy = "horizontal",
                layout_config = {
                    prompt_position = "top",
                    width = 0.90,
                    height = 0.85,
                    horizontal = { preview_width = 0.50 }, -- nur hier erlaubt, sonst stürzen kleine Auswahlfenster ab
                },

                -- Ausgeschlossene Verzeichnisse
                file_ignore_patterns = {
                    "%.git/",
                    "%.pio/",
                    "%.venv/",
                    "__pycache__/",
                    "node_modules/",
                    "build/",
                    "%.cache/",

                    -- Erzeugte Dateien
                    "compile_commands%.json$",
                    "%.log$",
                    "%.lock$",
                    "%-lock%.json$",
                    "%.o$",
                    "%.elf$",
                    "%.bin$",
                    "%.map$",

                    -- Platzhalter, die PlatformIO anlegt
                    "^include/README$",
                    "^lib/README$",
                    "^test/README$",
                },

                -- Interne Tastenkombinationen
                mappings = {
                    -- Insert Mode
                    i = {
                        ["<C-j>"] = actions.move_selection_next,
                        ["<C-k>"] = actions.move_selection_previous,
                        ["<CR>"] = actions.select_default,
                        ["<C-l>"] = false,
                    },

                    -- Normal Mode
                    n = {
                        ["<C-j>"] = actions.move_selection_next,
                        ["<C-k>"] = actions.move_selection_previous,
                        ["<CR>"] = actions.select_default,
                        ["<Esc>"] = actions.close,
                    },
                },
            },

            -- Suchfunktionen
            pickers = {
                -- LSP-Sprünge dürfen in Bibliotheken (.pio, .venv, ...) landen: dort ohne Ausschlussliste
                lsp_definitions = { file_ignore_patterns = {} },
                lsp_type_definitions = { file_ignore_patterns = {} },
                lsp_implementations = { file_ignore_patterns = {} },

                -- Dateisuche
                -- Punkt-Dateien (.gitignore, .clangd, ...) gehören dazu. Was in .gitignore steht,
                -- bleibt draußen, nur .env-Dateien werden trotzdem gezeigt (zweiter fd-Aufruf).
                find_files = {
                    find_command = {
                        "sh",
                        "-c",
                        "{ fd --type f --hidden --exclude .git;"
                            .. " fd --type f --hidden --no-ignore --exclude .git --exclude .pio"
                            .. " --exclude .cache --exclude .venv --exclude node_modules '^\\.env'; } | sort -u",
                    },
                },

                -- Projektweite Textsuche: auch in Punkt-Dateien
                live_grep = {
                    additional_args = function()
                        return { "--hidden" }
                    end,
                },

                -- Suche im aktuellen Buffer
                current_buffer_fuzzy_find = {
                    theme = "dropdown",
                    previewer = false,
                },
            },

            -- Erweiterungen
            extensions = {
                ["ui-select"] = {
                    themes.get_dropdown(),
                },
            },
        })

        -- Erweiterungen laden
        pcall(telescope.load_extension, "fzf")
        telescope.load_extension("ui-select")
    end,
}
