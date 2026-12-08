return {
    "neovim/nvim-lspconfig",

    -- Ladeverhalten
    lazy = false,

    config = function()

        -- Diagnostik
        vim.diagnostic.config({
            -- Meldungen direkt im Code, in Notebooks nur für die aktuelle Zeile
            virtual_text = function(_, buf)
                return vim.b[buf].notebook and { current_line = true } or {}
            end,
            signs = true,             -- Symbole am Zeilenrand
            underline = true,         -- Fehler unterstreichen
            update_in_insert = false, -- Beim Schreiben nicht aktualisieren
            severity_sort = true,     -- Nach Schweregrad sortieren

            float = {
                border = "rounded",   -- Abgerundete Dialogfenster
                source = true,        -- Quelle der Meldung anzeigen
            },
        })

        -- Ereignis bei Verbindung eines Sprachservers
        vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup(
                "LspConfig", { clear = true }
            ),

            callback = function(event)
                local client = vim.lsp.get_client_by_id(
                    event.data.client_id
                )

                if not client then
                    return
                end

                -- Bufferlokale Tastenkombinationen
                -- nowait: nicht auf Neovims eigene gr…-Belegungen (grn, grr, gra) warten
                local function map(key, action, desc)
                    vim.keymap.set("n", key, action, {
                        buffer = event.buf,
                        silent = true,
                        nowait = true,
                        desc = desc,
                    })
                end

                -- Navigation
                map("gd", function()
                    require("telescope.builtin").lsp_definitions()
                end, "Definition suchen")

                map("gD", vim.lsp.buf.declaration,
                    "Deklaration öffnen")

                map("gr", function()
                    require("telescope.builtin").lsp_references()
                end, "Referenzen suchen")

                map("gi", function()
                    require("telescope.builtin").lsp_implementations()
                end, "Implementierungen suchen")

                -- Dokumentation
                map("K", function()
                    vim.lsp.buf.hover({ border = "rounded" })
                end, "Dokumentation anzeigen")

                map("<leader>cs", function()
                    vim.lsp.buf.signature_help({ border = "rounded" })
                end, "Funktionssignatur anzeigen")

                -- Codebearbeitung
                map("<leader>cr", vim.lsp.buf.rename,
                    "Symbol umbenennen")

                map("<leader>ca", vim.lsp.buf.code_action,
                    "Code-Aktionen")

                -- Formatierung: <leader>cf liegt in lua/plugins/conform.lua

                -- Symbolsuche
                map("<leader>sm", function()
                    require("telescope.builtin").lsp_document_symbols()
                end, "Dateisymbole suchen")

                map("<leader>sS", function()
                    require("telescope.builtin").lsp_dynamic_workspace_symbols()
                end, "Projektsymbole suchen")

                map("<leader>st", function()
                    require("telescope.builtin").lsp_type_definitions()
                end, "Typdefinition suchen")

                -- Diagnostik
                map("<leader>cd", vim.diagnostic.open_float,
                    "Diagnose anzeigen")

                map("[d", function()
                    vim.diagnostic.jump({
                        count = -1,
                        float = true,
                    })
                end, "Vorherige Diagnose")

                map("]d", function()
                    vim.diagnostic.jump({
                        count = 1,
                        float = true,
                    })
                end, "Nächste Diagnose")

                -- Inlay-Hints
                map("<leader>ch", function()
                    local enabled = vim.lsp.inlay_hint.is_enabled({
                        bufnr = event.buf,
                    })

                    vim.lsp.inlay_hint.enable(not enabled, {
                        bufnr = event.buf,
                    })
                end, "Inlay-Hints umschalten")

                -- Clangd-spezifische Funktionen
                if client.name == "clangd" then
                    map("<leader>co",
                        "<cmd>LspClangdSwitchSourceHeader<CR>",
                        "Zwischen Header und Source wechseln")
                end

                -- Python-Dokumentation durch Basedpyright
                if client.name == "ruff" then
                    client.server_capabilities.hoverProvider = false
                end
            end,
        })

        -- Sprachserver aktivieren
        -- :ClangdCheck zeigt, welche Compile-Datenbank, welcher Compiler und welche Config für die offene Datei gelten
        vim.api.nvim_create_user_command("ClangdCheck", function()
            local file = vim.api.nvim_buf_get_name(0)
            vim.cmd("botright 15split | terminal clangd --check=\"" .. file .. "\"")
        end, { desc = "clangd --check für die offene Datei" })

        vim.lsp.enable({
            "clangd",
            "basedpyright",
            "ruff",
            "lua_ls",
            "texlab",
        })
    end,
}
