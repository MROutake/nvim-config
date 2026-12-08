-- Befehlszeile als Popup in der Mitte (wie LazyVim). Die untere Befehlszeile verschwindet
-- (cmdheight = 0), dadurch liegt die lualine direkt über der tmux-Leiste.
return {
    "folke/noice.nvim",

    -- Abhängigkeiten
    dependencies = {
        "MunifTanjim/nui.nvim",
    },

    -- Ladeverhalten
    event = "VeryLazy",

    opts = {
        -- : und / und ? im Popup in der Mitte
        cmdline = {
            view = "cmdline_popup",
        },

        -- Meldungen klein unten rechts statt in der Befehlszeile
        messages = {
            view = "mini",
            view_error = "mini",
            view_warn = "mini",
        },
        notify = {
            view = "mini",
        },

        -- Fertige Vorlagen
        presets = {
            long_message_to_split = true, -- lange Ausgaben (z. B. :messages) in einem Split
            lsp_doc_border = true,        -- Rahmen um Hover und Signatur
        },
    },

}
