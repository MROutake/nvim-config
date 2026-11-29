-- Zeigt den ganzen Undo-Verlauf einer Datei als Baum, auch verlassene Zweige.
return {
    "mbbill/undotree",

    cmd = {
        "UndotreeToggle",
        "UndotreeShow",
        "UndotreeHide",
        "UndotreeFocus",
    },

    keys = {
        { "<leader>uu", "<cmd>UndotreeToggle<CR>", desc = "UndoTree umschalten" },
    },

    init = function()
        -- Fenster
        vim.g.undotree_WindowLayout = 4
        vim.g.undotree_SplitWidth = 35
        vim.g.undotree_DiffpanelHeight = 12

        -- Bedienung
        vim.g.undotree_SetFocusWhenToggle = 1

        -- Darstellung
        vim.g.undotree_ShortIndicators = 1
        vim.g.undotree_HelpLine = 0
        vim.g.undotree_DiffAutoOpen = 1
        vim.g.undotree_HighlightChangedText = 1
    end,
}
