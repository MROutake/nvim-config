-- Hebt TODO, FIXME, NOTE usw. in Kommentaren hervor und findet sie im ganzen Projekt.
return {
    "folke/todo-comments.nvim",

    event = { "BufReadPost", "BufNewFile" },

    dependencies = {
        "nvim-lua/plenary.nvim",
    },

    opts = {
        -- Darstellung
        signs = true,
        sign_priority = 8,

        -- Farben: aus den Gruppen des Farbschemas (Catppuccin)
        colors = {
            error = { "DiagnosticError" },
            warning = { "DiagnosticWarn" },
            info = { "Type" },
            hint = { "String" },
            default = { "Keyword" },
            test = { "@variable.parameter" },
        },

        highlight = {
            before = "",
            keyword = "wide",
            after = "fg",
            comments_only = true,
        },

        -- Verzeichnisse ausschließen
        search = {
            args = {
                "--color=never",
                "--no-heading",
                "--with-filename",
                "--line-number",
                "--column",
                "--glob=!.pio/**",
                "--glob=!build/**",
                "--glob=!.venv/**",
                "--glob=!node_modules/**",
            },
        },
    },

    keys = {
        {
            "]t",
            function()
                require("todo-comments").jump_next()
            end,
            desc = "Nächstes TODO",
        },
        {
            "[t",
            function()
                require("todo-comments").jump_prev()
            end,
            desc = "Vorheriges TODO",
        },
        -- Space s t gehört schon dem LSP (Typdefinition), deshalb x
        { "<leader>sx", "<cmd>TodoTelescope<CR>", desc = "TODOs suchen" },
        {
            "<leader>sX",
            "<cmd>TodoTelescope keywords=TODO,FIX,FIXME<CR>",
            desc = "Offene Aufgaben suchen",
        },
    },
}
