return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",

    -- Ladeverhalten
    lazy = false,
    build = ":TSUpdate",

    config = function()
        local ts = require("nvim-treesitter")

        -- Initialisierung
        ts.setup({})

        -- Parser installieren
        ts.install({
            -- Programmiersprachen
            "c",
            "cpp",
            "python",
            "lua",
            "bash",

            -- Embedded und Build-Systeme
            "ini",
            "cmake",
            "make",
            "linkerscript",

            -- Konfigurationsdateien
            "json",
            "yaml",
            "toml",
            "dockerfile",

            -- Versionsverwaltung
            "gitignore",
            "gitcommit",
            "diff",

            -- Dokumentation
            "markdown",
            "markdown_inline",
            "comment",

            -- Neovim
            "vim",
            "vimdoc",
            "query",
        })

        -- Syntax-Highlighting aktivieren
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup(
                "TreesitterConfig", { clear = true }
            ),

            callback = function(args)
                -- Treesitter starten, falls ein Parser vorhanden ist
                pcall(vim.treesitter.start, args.buf)
            end,
        })
    end,
}
