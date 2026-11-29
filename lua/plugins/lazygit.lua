-- Öffnet das normale LazyGit in einem schwebenden Fenster.
return {
    "kdheepak/lazygit.nvim",

    dependencies = {
        "nvim-lua/plenary.nvim",
    },

    cmd = {
        "LazyGit",
        "LazyGitCurrentFile",
        "LazyGitFilter",
        "LazyGitFilterCurrentFile",
    },

    keys = {
        { "<leader>gg", "<cmd>LazyGit<CR>", desc = "LazyGit öffnen" },
        { "<leader>gf", "<cmd>LazyGitCurrentFile<CR>", desc = "LazyGit für aktuelle Datei" },
        { "<leader>gl", "<cmd>LazyGitFilterCurrentFile<CR>", desc = "Dateihistorie in LazyGit" },
    },

    init = function()
        -- Fenstergröße
        vim.g.lazygit_floating_window_scaling_factor = 0.9
        vim.g.lazygit_floating_window_use_plenary = 1
    end,
}
