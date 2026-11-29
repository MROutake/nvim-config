return {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",

    -- Abhängigkeiten
    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
        "MunifTanjim/nui.nvim",

        -- Auswahl des Zielfensters
        {
            "s1n7ax/nvim-window-picker",
            version = "2.*",

            opts = {
                filter_rules = {
                    include_current_win = false, -- Aktuelles Fenster ausschließen
                    autoselect_one = true,       -- Einziges Zielfenster automatisch wählen

                    bo = {
                        filetype = {
                            "neo-tree",
                            "neo-tree-popup",
                            "notify",
                        },
                        buftype = {
                            "terminal",
                            "quickfix",
                        },
                    },
                },
            },
        },
    },

    -- Ladeverhalten
    lazy = false,

    opts = {
        -- Allgemein
        close_if_last_window = true,      -- Explorer als letztes Fenster schließen
        popup_border_style = "rounded",   -- Abgerundete Dialogfenster
        enable_git_status = true,         -- Git-Status anzeigen
        enable_diagnostics = true,        -- Fehler und Warnungen anzeigen
        sort_case_insensitive = true,     -- Groß-/Kleinschreibung beim Sortieren ignorieren

        -- Geschützte Fenstertypen
        open_files_do_not_replace_types = {
            "terminal",
            "trouble",
            "qf",
        },

        -- Fenster
        window = {
            position = "left",            -- Explorer links anzeigen
            width = 35,                   -- Fensterbreite

            -- Interne Tastenkombinationen
            mappings = {
                ["l"] = "open",                     -- Datei oder Ordner öffnen
                ["h"] = "close_node",               -- Ordner zuklappen
                ["w"] = "open_with_window_picker",  -- Zielfenster auswählen
            },
        },

        -- Dateisystem
        filesystem = {
            -- Aktuelle Datei verfolgen
            follow_current_file = {
                enabled = true,           -- Aktuelle Datei markieren
                leave_dirs_open = true,   -- Automatisch geöffnete Ordner offen lassen
            },

            -- Verzeichnisverwaltung
            group_empty_dirs = true,             -- Verzeichnisketten gruppieren
            hijack_netrw_behavior = "open_default", -- Netrw ersetzen
            use_libuv_file_watcher = true,        -- Dateiänderungen automatisch erkennen

            -- Dateifilter
            filtered_items = {
                visible = true,           -- Ausgefilterte Dateien weiterhin anzeigen
                hide_dotfiles = false,    -- Punktdateien anzeigen
                hide_gitignored = true,   -- Git-ignorierte Dateien ausfiltern
            },
        },
    },

    -- Globale Tastenkombinationen
    keys = {
        {
            "<leader>e",
            "<cmd>Neotree toggle<CR>",
            desc = "Dateiexplorer umschalten",
        },
    },
}

