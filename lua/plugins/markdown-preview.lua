-- Markdown-Vorschau im Browser, zeichnet auch Mermaid-Diagramme.
return {
    "iamcco/markdown-preview.nvim",

    ft = { "markdown" },

    cmd = {
        "MarkdownPreview",
        "MarkdownPreviewStop",
        "MarkdownPreviewToggle",
    },

    -- Vorschau installieren
    build = function()
        -- Erst laden, sonst kennt Neovim die Installationsfunktion noch nicht
        require("lazy").load({ plugins = { "markdown-preview.nvim" } })
        vim.fn["mkdp#util#install"]()
    end,

    init = function()
        -- Vorschau manuell starten
        vim.g.mkdp_auto_start = 0
        vim.g.mkdp_auto_close = 1

        -- Live-Aktualisierung
        vim.g.mkdp_refresh_slow = 0

        -- Darstellung
        vim.g.mkdp_theme = "dark"
        vim.g.mkdp_echo_preview_url = 1
    end,

    keys = {
        { "<leader>mp", "<cmd>MarkdownPreviewToggle<CR>", desc = "Markdown-Vorschau umschalten" },
    },
}
