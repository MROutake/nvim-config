return {
    "stevearc/conform.nvim",

    -- Ladeverhalten
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },

    -- Tastenkombinationen
    keys = {
        {
            "<leader>cf",
            function()
                require("conform").format({
                    async = true,
                    lsp_format = "fallback",
                })
            end,
            mode = { "n", "v" },
            desc = "Code formatieren",
        },
        {
            "<leader>uf",
            function()
                vim.g.disable_autoformat = not vim.g.disable_autoformat
                vim.notify("Autoformat: " .. (vim.g.disable_autoformat and "Aus" or "An"))
            end,
            desc = "Autoformat umschalten",
        },
        {
            "<leader>uF",
            function()
                vim.b.disable_autoformat = not vim.b.disable_autoformat
                vim.notify("Buffer Autoformat: " .. (vim.b.disable_autoformat and "Aus" or "An"))
            end,
            desc = "Buffer Autoformat umschalten",
        },
    },

    opts = {
        -- Fehlermeldungen
        notify_on_error = true,

        -- Formatter pro Dateityp
        formatters_by_ft = {
            c = { "clang_format" },
            cpp = { "clang_format" },
            arduino = { "clang_format" },

            python = { "ruff_format" },
            lua = { "stylua" },

            json = { "prettier" },
            jsonc = { "prettier" },
            yaml = { "prettier" },
            markdown = { "prettier" },

            javascript = { "prettier" },
            typescript = { "prettier" },
            javascriptreact = { "prettier" },
            typescriptreact = { "prettier" },

            html = { "prettier" },
            css = { "prettier" },

            -- cmake fehlt bewusst: cmake-format gibt es nur im AUR.
            sh = { "shfmt" },
            tex = { "latexindent" },

            -- Makefile: nur Leerzeichen am Zeilenende entfernen, Tabs bleiben unberührt.
            make = { "trim_whitespace" },
        },

        -- Eigene Einstellungen der Formatter
        formatters = {
            -- LaTeX: nur einrücken und Tabellen ausrichten, Zeilen nicht umbrechen; keine indent.log anlegen
            latexindent = {
                args = { "-g", vim.fn.has("win32") == 1 and "NUL" or "/dev/null", "-y=defaultIndent: '  '", "-" },
            },

            -- Notebooks schmaler, damit der Code neben der Ausgabe ganz zu sehen ist
            ruff_format = {
                append_args = function(_, ctx)
                    return vim.b[ctx.buf].notebook and { "--line-length", "72" } or {}
                end,
            },
        },

        -- Standardverhalten
        default_format_opts = {
            lsp_format = "fallback",
        },

        -- Beim Speichern formatieren
        format_on_save = function(bufnr)
            if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
                return
            end

            return {
                timeout_ms = 1500,
                lsp_format = "fallback",
            }
        end,
    },
}
