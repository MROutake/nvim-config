-- Markdown im Editor hübsch darstellen (nur außerhalb des Insert Mode).
return {
    "MeanderingProgrammer/render-markdown.nvim",

    ft = { "markdown" },

    dependencies = {
        "nvim-treesitter/nvim-treesitter",
        "nvim-tree/nvim-web-devicons",
    },

    keys = {
        { "<leader>mr", "<cmd>RenderMarkdown toggle<CR>", desc = "Markdown-Rendering umschalten" },
    },

    opts = {
        enabled = true,

        -- Nur außerhalb des Insert Mode rendern
        render_modes = { "n", "c", "t" },

        -- Überschriften
        heading = {
            enabled = true,
        },

        -- Codeblöcke
        code = {
            enabled = true,
            style = "full",
            border = "thin",
        },

        -- Listen
        bullet = {
            enabled = true,
        },

        -- Checklisten
        checkbox = {
            enabled = true,
        },

        -- Tabellen
        pipe_table = {
            enabled = true,
            style = "full",
        },

        -- Links
        link = {
            enabled = true,
        },
    },
}
