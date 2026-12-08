-- Zeigt nach Space die möglichen Tasten an. Die Texte kommen aus den desc-Angaben der Plugins.
return {
    "folke/which-key.nvim",

    event = "VeryLazy",

    dependencies = {
        "nvim-tree/nvim-web-devicons",
    },

    opts = {
        -- Darstellung
        preset = "modern",
        delay = 300,

        win = {
            border = "rounded",
        },

        -- Tastengruppen
        spec = {
            { "<leader>b", group = "Buffer" },
            { "<leader>c", group = "Code" },
            { "<leader>d", group = "Debugger" },
            { "<leader>g", group = "Git" },
            { "<leader>gh", group = "Git Hunk" },
            { "<leader>l", group = "LaTeX" },
            { "<leader>m", group = "Markdown" },
            { "<leader>n", group = "Notebook" },
            { "<leader>p", group = "PlatformIO" },
            { "<leader>s", group = "Suche" },
            { "<leader>t", group = "Tests" },
            { "<leader>u", group = "Einstellungen" },
            { "<leader>w", group = "Fenster" },
        },
    },

    keys = {
        {
            "<leader>?",
            function()
                require("which-key").show({ global = false })
            end,
            desc = "Buffer-Tastenkombinationen",
        },
    },
}
