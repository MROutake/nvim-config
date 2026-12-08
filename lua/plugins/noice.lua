-- noice.nvim: Befehlszeile (: / ?) als Fenster oben, wie in LazyVim
return {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },

    opts = {
        -- Befehlsfenster oben, Vorschläge direkt darunter
        presets = { command_palette = true },

        -- Meldungen zeigt noice, weil es unten keine Befehlszeile mehr gibt (cmdheight = 0).
        -- Benachrichtigungen und LSP-Fenster bleiben wie bisher
        notify = { enabled = false },
        lsp = {
            progress = { enabled = false },
            hover = { enabled = false },
            signature = { enabled = false },
            message = { enabled = false },
        },
    },
}
