-- Symbolübersicht der Datei (Klassen, Funktionen, Felder) rechts, aus dem LSP.
return {
    "hedyhli/outline.nvim",

    cmd = {
        "Outline",
        "OutlineOpen",
        "OutlineClose",
    },

    keys = {
        { "<leader>o", "<cmd>Outline<CR>", desc = "Symbolübersicht" },
    },

    opts = {
        -- Fenster
        outline_window = {
            position = "right",
            width = 32,
            relative_width = false,

            auto_close = false,
            auto_jump = false,
            focus_on_open = true,
        },

        -- Symbolvorschau
        preview_window = {
            auto_preview = false,
            border = "rounded",
        },

        -- Symbole vom LSP beziehen
        providers = {
            priority = { "lsp", "markdown" },
        },

        -- Navigation im Outline-Fenster
        keymaps = {
            close = { "<Esc>", "q" },
            goto_location = "<CR>",
            peek_location = "o",

            fold = "h",
            unfold = "l",

            fold_all = "W",
            unfold_all = "E",
        },
    },
}
