-- LaTeX: baut die PDF bei jedem Speichern und zeigt sie in zathura neben Neovim.
-- Tasten unter <leader>l; Quellen aus Zotero stehen in lua/config/latex.lua.
return {
    "lervag/vimtex",
    lazy = false, -- lädt sich selbst erst bei .tex-Dateien

    init = function()
        vim.g.vimtex_view_method = "zathura_simple" -- ohne xdotool, das gibt es unter Wayland nicht
        vim.g.vimtex_quickfix_open_on_warning = 0   -- Fehlerliste nur bei echten Fehlern öffnen
        vim.g.vimtex_parser_bib_backend = "lua"
    end,
}
