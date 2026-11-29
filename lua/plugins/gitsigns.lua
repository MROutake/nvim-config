-- Git-Zeichen am linken Rand: zeigt geänderte, neue und gelöschte Zeilen.
-- Die Farben kommen aus dem Farbschema (Catppuccin).
return {
    "lewis6991/gitsigns.nvim",

    event = { "BufReadPre", "BufNewFile" },

    opts = {
        -- Git-Symbole
        signs = {
            add = { text = "│" },
            change = { text = "│" },
            delete = { text = "_" },
            topdelete = { text = "‾" },
            changedelete = { text = "~" },
            untracked = { text = "┆" },
        },

        signcolumn = true,

        -- Auch Dateien zeigen, die Git noch nicht kennt (neu, noch nie git add): gestrichelte Linie
        attach_to_untracked = true,

        -- Darstellung
        current_line_blame = false,
        numhl = false,
        linehl = false,
        word_diff = false,

        preview_config = {
            border = "rounded",
        },

        -- Tastenkombinationen pro Buffer
        on_attach = function(bufnr)
            local gs = require("gitsigns")

            local function map(lhs, rhs, desc)
                vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
            end

            -- Navigation
            map("]h", function()
                gs.nav_hunk("next")
            end, "Nächste Git-Änderung")
            map("[h", function()
                gs.nav_hunk("prev")
            end, "Vorherige Git-Änderung")

            -- Änderungen verwalten
            map("<leader>ghs", gs.stage_hunk, "Änderung stagen")
            map("<leader>ghr", gs.reset_hunk, "Änderung zurücksetzen")
            map("<leader>ghp", gs.preview_hunk, "Änderung anzeigen")

            -- Gesamte Datei
            map("<leader>ghS", gs.stage_buffer, "Datei stagen")
            map("<leader>ghR", gs.reset_buffer, "Datei zurücksetzen")

            -- Git-Blame
            map("<leader>ghb", function()
                gs.blame_line({ full = true })
            end, "Zeilenhistorie anzeigen")
            map("<leader>ght", gs.toggle_current_line_blame, "Git-Blame umschalten")

            -- Vergleich
            map("<leader>ghd", gs.diffthis, "Datei vergleichen")

            -- Visuelle Auswahl
            vim.keymap.set("v", "<leader>ghs", function()
                gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
            end, { buffer = bufnr, desc = "Auswahl stagen" })
        end,
    },
}
