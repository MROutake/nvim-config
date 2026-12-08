return {
    "hat0uma/csvview.nvim",

    -- Ladeverhalten
    ft = { "csv", "tsv" },
    cmd = { "CsvViewToggle" },

    opts = {
        -- Trennzeichen automatisch erkennen (deutsche CSVs nutzen oft ";")
        parser = { delimiter = { ft = { tsv = "\t" }, fallbacks = { ";", ",", "\t", " " } } },
        view = { display_mode = "border" }, -- Spalten mit Trennlinien
    },

    config = function(_, opts)
        require("csvview").setup(opts)

        -- bei jeder CSV/TSV gleich einschalten
        vim.api.nvim_create_autocmd("FileType", {
            pattern = { "csv", "tsv" },
            callback = function(a) require("csvview").enable(a.buf) end,
        })
        if vim.bo.filetype == "csv" or vim.bo.filetype == "tsv" then
            require("csvview").enable()
        end
    end,
}
