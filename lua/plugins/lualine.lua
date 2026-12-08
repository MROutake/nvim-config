-- Fensterbreite überprüfen
local function is_wide_window()
    return vim.fn.winwidth(0) > 100
end

-- Farben wie im Shell-Prompt: lila Anfang, grüner Git-Teil, dunkles Ende
local function prompt_theme(c)
    local function modus(farbe)
        return {
            a = { bg = farbe, fg = c.crust, gui = "bold" },
            b = { bg = c.green, fg = c.crust },
            c = { bg = c.base, fg = c.text },
        }
    end

    return {
        normal = modus(c.mauve),
        insert = modus(c.blue),
        visual = modus(c.peach),
        replace = modus(c.red),
        command = modus(c.yellow),
        terminal = modus(c.teal),
        inactive = modus(c.surface0),
    }
end

return {
    "nvim-lualine/lualine.nvim",

    -- Abhängigkeiten
    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },

    -- Ladeverhalten
    event = "VeryLazy",

    opts = function()
        local c = require("catppuccin.palettes").get_palette("mocha")
        local ende = { bg = c.surface0, fg = c.subtext1 }

        return {
            options = {
                -- Allgemein
                icons_enabled = true,        -- Symbole anzeigen
                theme = prompt_theme(c),
                globalstatus = true,         -- Eine gemeinsame Statusleiste
                ignore_focus = { "neo-tree" }, -- Im Dateibaum die Infos der Datei behalten

                -- Trennzeichen wie im Prompt (Pfeile)
                section_separators = { left = "\u{e0b0}", right = "\u{e0b2}" },
                component_separators = { left = "", right = "" },
            },

            sections = {
                -- Modus, links rund
                lualine_a = {
                    { "mode", separator = { left = "\u{e0b6}" } },
                },

                -- Git-Branch
                lualine_b = {
                    { "branch", icon = "\u{e0a0}" },
                },

                -- Datei und Änderungen (auf dunklem Grund, damit die Farben lesbar sind)
                lualine_c = {
                    {
                        "filename",
                        file_status = true,  -- Dateistatus anzeigen
                        path = 1,            -- Relativen Dateipfad anzeigen
                    },
                    {
                        "diff",
                        colored = true,
                        symbols = { added = "+", modified = "~", removed = "-" },
                        cond = is_wide_window,
                    },
                },

                -- Dateiinformationen
                lualine_x = {
                    -- Diagnostik
                    {
                        "diagnostics",
                        sources = { "nvim_diagnostic" },
                        sections = { "error", "warn" },
                        symbols = { error = "\u{f057} ", warn = "\u{f071} " },
                        colored = true,
                        update_in_insert = false,
                        always_visible = false,
                    },

                    -- Dateicodierung
                    { "encoding", cond = is_wide_window },

                    -- Dateityp
                    "filetype",
                },

                lualine_y = {},

                -- Cursorposition, rechts rund
                lualine_z = {
                    { "location", color = ende },
                    { "progress", color = ende, separator = { right = "\u{e0b4}" } },
                },
            },

            -- Plugin-Integration
            extensions = { "lazy" },
        }
    end,
}
