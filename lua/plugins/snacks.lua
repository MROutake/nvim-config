-- snacks.nvim: Sammlung kleiner Helfer. Hier sind nur vier davon eingeschaltet,
-- alles andere (Picker, Explorer, Meldungen, ...) bleibt aus.
return {
    "folke/snacks.nvim",

    -- Ladeverhalten: muss früh laden, damit Startseite und bigfile greifen
    priority = 1000,
    lazy = false,

    opts = {
        -- Sehr große Dateien: LSP und Treesitter abschalten, damit Neovim nicht hängt
        bigfile = {
            enabled = true,
            size = 1.5 * 1024 * 1024, -- ab 1,5 MB
        },

        -- Dünne Linien für die Einrückungstiefe, der aktuelle Block ist hervorgehoben
        indent = {
            enabled = true,
            animate = { enabled = false },
        },

        -- Eingaben (Umbenennen, Pfad beim Debugger) in einem kleinen Fenster
        input = {
            enabled = true,
        },

        -- Startseite, wenn Neovim ohne Datei gestartet wird
        dashboard = {
            enabled = true,

            preset = {
                header = "N E O V I M",

                keys = {
                    { icon = "\u{f002} ", key = "f", desc = "Datei suchen", action = ":Telescope find_files" },
                    { icon = "\u{f1ea} ", key = "g", desc = "Text suchen", action = ":Telescope live_grep" },
                    { icon = "\u{f1da} ", key = "r", desc = "Zuletzt geöffnet", action = ":Telescope oldfiles" },
                    { icon = "\u{f15b} ", key = "n", desc = "Neue Datei", action = ":ene | startinsert" },
                    { icon = "\u{f07b} ", key = "e", desc = "Dateibaum", action = ":Neotree toggle" },
                    { icon = "\u{f04b2} ", key = "l", desc = "Plugins (Lazy)", action = ":Lazy" },
                    { icon = "\u{f011} ", key = "q", desc = "Beenden", action = ":qa" },
                },
            },

            sections = {
                { section = "header" },
                { section = "keys", gap = 1, padding = 1 },
                { icon = "\u{f1da} ", title = "Zuletzt geöffnet", section = "recent_files", cwd = true, indent = 2, padding = 1 },
                { section = "startup" },
            },
        },
    },
}
