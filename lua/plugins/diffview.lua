-- Vergleicht Dateistände und Commits nebeneinander.
return {
    "sindrets/diffview.nvim",

    dependencies = {
        "nvim-lua/plenary.nvim",
        "nvim-tree/nvim-web-devicons",
    },

    cmd = {
        "DiffviewOpen",
        "DiffviewClose",
        "DiffviewFileHistory",
        "DiffviewToggleFiles",
    },

    keys = {
        { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Git-Diff öffnen" },
        { "<leader>gc", "<cmd>DiffviewClose<CR>", desc = "Git-Diff schließen" },
        { "<leader>gy", "<cmd>DiffviewFileHistory %<CR>", desc = "Dateihistorie anzeigen" },
        { "<leader>gY", "<cmd>DiffviewFileHistory<CR>", desc = "Repository-Historie anzeigen" },
    },

    opts = {
        enhanced_diff_hl = true,
        use_icons = true,

        view = {
            default = {
                layout = "diff2_horizontal",
            },

            merge_tool = {
                layout = "diff3_horizontal",
            },
        },

        file_panel = {
            listing_style = "tree",

            win_config = {
                position = "left",
                width = 35,
            },
        },
    },
}
