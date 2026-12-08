-- Farben der Leiste: werden aus dem Farbschema gelesen (Catppuccin),
-- damit die Palette nur dort steht und die Leiste automatisch mitzieht.
local function farben()
    local leiste  = { attribute = "bg", highlight = "TabLineFill" }  -- Leiste und inaktive Buffer
    local aktiv   = { attribute = "fg", highlight = "Title" }        -- aktiver Buffer: gefüllt im Akzent
    local leise   = { attribute = "fg", highlight = "TabLine" }      -- Schrift inaktiv
    local text    = { attribute = "bg", highlight = "TabLineFill" }  -- Schrift aktiv: dunkel auf Akzent
    local linie   = { attribute = "fg", highlight = "WinSeparator" } -- Trennlinien
    local akzent  = { attribute = "fg", highlight = "Title" }        -- Unterstrich, Markierungen

    local hl = {
        -- Flächen
        fill           = { fg = leise, bg = leiste },
        background     = { fg = leise, bg = leiste },
        trunc_marker   = { fg = leise, bg = leiste },
        offset_separator = { fg = linie, bg = leiste },

        -- Buffer
        buffer_visible  = { fg = leise, bg = leiste },
        buffer_selected = { fg = text, bg = aktiv, sp = akzent },

        -- Ungespeicherte Änderungen
        modified          = { fg = akzent, bg = leiste },
        modified_visible  = { fg = akzent, bg = leiste },
        modified_selected = { fg = text, bg = aktiv, sp = akzent },

        -- Trennlinien
        separator          = { fg = linie, bg = leiste },
        separator_visible  = { fg = linie, bg = leiste },
        separator_selected = { fg = linie, bg = aktiv, sp = akzent },
        indicator_visible  = { fg = leiste, bg = leiste },
        indicator_selected = { fg = aktiv, bg = aktiv, sp = akzent },

        -- Tabseiten (rechts in der Leiste)
        tab          = { fg = leise, bg = leiste },
        tab_selected = { fg = text, bg = aktiv, sp = akzent },
        tab_close    = { fg = leise, bg = leiste },
        tab_separator          = { fg = linie, bg = leiste },
        tab_separator_selected = { fg = linie, bg = aktiv, sp = akzent },
    }

    -- Alle übrigen Gruppen bekommen nur den passenden Hintergrund,
    -- die Schriftfarbe (z. B. Fehler, Warnung) bleibt wie vom Plugin vorgegeben
    local gruppen = {
        "close_button", "numbers", "duplicate", "pick",
        "diagnostic", "hint", "info", "warning", "error",
        "hint_diagnostic", "info_diagnostic", "warning_diagnostic", "error_diagnostic",
    }
    for _, name in ipairs(gruppen) do
        hl[name] = { bg = leiste }
        hl[name .. "_visible"] = { bg = leiste }
        hl[name .. "_selected"] = { fg = text, bg = aktiv, sp = akzent }
    end

    return hl
end

return {
    "akinsho/bufferline.nvim",

    -- Abhängigkeiten
    dependencies = {
        "moll/vim-bbye",
        "nvim-tree/nvim-web-devicons",
    },

    -- Ladeverhalten
    event = "VeryLazy",

    opts = {
        highlights = farben(),

        options = {
            -- Allgemein
            mode = "buffers",                -- Buffer statt Tabs anzeigen
            numbers = "none",                -- Keine Buffernummern anzeigen
            always_show_bufferline = true,   -- Leiste immer anzeigen
            sort_by = "insert_at_end",       -- Neue Buffer hinten einfügen

            -- Bufferverwaltung
            close_command = "Bdelete %d",       -- Buffer ohne Splitverlust schließen
            right_mouse_command = "Bdelete %d", -- Buffer per Rechtsklick schließen

            -- Darstellung
            separator_style = "thin",        -- Schmale Trennlinien
            max_name_length = 30,            -- Maximale Dateinamenlänge
            show_buffer_icons = true,        -- Dateisymbole anzeigen
            show_buffer_close_icons = true,  -- Schließen-Symbole anzeigen
            show_close_icon = false,         -- Globales Schließen-Symbol ausblenden

            -- Symbole
            buffer_close_icon = "✗",         -- Buffer schließen
            modified_icon = "●",             -- Ungespeicherte Änderungen

            -- Diagnostik
            diagnostics = "nvim_lsp",        -- Fehler und Warnungen pro Buffer
            diagnostics_indicator = function(count, level)
                local icon = level:match("error") and " " or " "
                return " " .. icon .. count
            end,

            -- Aktiver Buffer
            indicator = {
                style = "none",              -- Aktiver Buffer ist schon gefüllt
            },

            -- Neo-tree-Integration
            offsets = {
                {
                    filetype = "neo-tree",
                    text = "Explorer",
                    text_align = "center",
                    separator = true,
                },
            },
        },
    },

    -- Tastenkombinationen
    keys = {
        -- Navigation
        { "<Tab>", "<cmd>BufferLineCycleNext<CR>", desc = "Nächster Buffer" },
        { "<S-Tab>", "<cmd>BufferLineCyclePrev<CR>", desc = "Vorheriger Buffer" },

        -- Bufferverwaltung
        { "<leader>x", "<cmd>Bdelete<CR>", desc = "Buffer schließen" },
        { "<leader>bj", "<cmd>BufferLinePick<CR>", desc = "Buffer auswählen" },

        -- Buffer verschieben
        { "<leader>bh", "<cmd>BufferLineMovePrev<CR>", desc = "Buffer nach links verschieben" },
        { "<leader>bl", "<cmd>BufferLineMoveNext<CR>", desc = "Buffer nach rechts verschieben" },
    },
}
