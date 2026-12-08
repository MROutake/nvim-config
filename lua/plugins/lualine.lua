-- Fensterbreite überprüfen
local function is_wide_window()
    return vim.fn.winwidth(0) > 100
end

return {
    "nvim-lualine/lualine.nvim",

    -- Abhängigkeiten
    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },

    -- Ladeverhalten
    event = "VeryLazy",

    opts = {
        options = {
            -- Allgemein
            icons_enabled = true,        -- Symbole anzeigen
            theme = "auto",              -- Aktives Farbschema verwenden
            globalstatus = true,         -- Eine gemeinsame Statusleiste

            -- Runde Enden wie die Pillen der Leiste
            section_separators = { left = "", right = "" },
            component_separators = "",
        },

        sections = {
            -- Modus (als einziges gefüllt)
            lualine_a = {
                {
                    "mode",
                    separator = { left = "", right = "" },
                    fmt = function(str)
                        return " " .. str
                    end,
                },
            },

            -- Git
            lualine_b = {
                "branch",
                {
                    "diff",
                    colored = true,
                    symbols = {
                        added = " ",
                        modified = " ",
                        removed = " ",
                    },
                    cond = is_wide_window,
                },
            },

            -- Datei
            lualine_c = {
                {
                    "filename",
                    file_status = true,  -- Dateistatus anzeigen
                    path = 1,            -- Relativen Dateipfad anzeigen
                },
            },

            -- Dateiinformationen
            lualine_x = {
                -- Diagnostik
                {
                    "diagnostics",
                    sources = { "nvim_diagnostic" },
                    sections = { "error", "warn" },

                    symbols = {
                        error = " ",
                        warn = " ",
                    },

                    colored = true,
                    update_in_insert = false,
                    always_visible = false,
                },

                -- Dateicodierung
                {
                    "encoding",
                    cond = is_wide_window,
                },

                -- Dateityp
                "filetype",
            },

            -- Cursorposition
            lualine_y = {
                "location",             -- Zeile und Spalte
            },

            -- Dateiposition
            lualine_z = {
                { "progress", separator = { left = "", right = "" } }, -- Position in der Datei
            },
        },

        -- Plugin-Integration
        extensions = {
            "neo-tree",
            "lazy",
        },
    },
}

