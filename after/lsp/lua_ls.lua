return {
    settings = {
        Lua = {
            -- Laufzeitumgebung
            runtime = {
                version = "LuaJIT",
            },

            -- Globale Neovim-Variablen
            diagnostics = {
                globals = {
                    "vim",
                },
            },

            -- Neovim-Bibliotheken
            workspace = {
                library = {
                    vim.env.VIMRUNTIME,
                },
                checkThirdParty = false,
            },

            -- Telemetrie
            telemetry = {
                enable = false,
            },
        },
    },
}
