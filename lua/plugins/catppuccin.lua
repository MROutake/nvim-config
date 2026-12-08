-- Farbschema Catppuccin. Geladen wird es in init.lua mit :colorscheme catppuccin.
-- Die Palette kommt aus dem aktiven nothingshell-Theme: ~/.local/bin/terminal-theme schreibt sie nach
-- ~/.local/share/nothingshell/nvim-farben.lua. Fehlt die Datei, bleibt es beim normalen Mocha.

local datei = vim.fn.expand("~/.local/share/nothingshell/nvim-farben.lua")

local function farben()
    local ok, f = pcall(dofile, datei)
    return ok and type(f) == "table" and f or {}
end

return {
    "catppuccin/nvim",
    name = "catppuccin",

    -- Ladeverhalten: als Erstes, damit alle anderen Plugins die Farben schon vorfinden
    lazy = false,
    priority = 1000,

    opts = function()
        return {
            flavour = "mocha",              -- latte (hell), frappe, macchiato, mocha (dunkel)
            transparent_background = false, -- Hintergrund vom Schema, nicht vom Terminal

            -- Farben für die Plugins, die ich nutze (alle anderen kommen automatisch dazu)
            auto_integrations = true,

            -- Palette aus nothingshell
            color_overrides = { mocha = farben() },

            -- Nur der Editor-Hintergrund durchsichtig (kitty background_opacity scheint durch);
            -- Schrift, lualine, bufferline, Neo-tree und Fenster behalten ihre feste Fläche
            custom_highlights = function(c)
                return {
                    -- Befehls-Popup (noice) im Akzent der Shell
                    NoiceCmdlinePopupBorder = { fg = c.blue },
                    NoiceCmdlinePopupTitle = { fg = c.blue },
                    NoiceCmdlineIcon = { fg = c.blue },
                    Normal = { bg = "NONE" },
                    NormalNC = { bg = "NONE" },
                    EndOfBuffer = { bg = "NONE" },
                    SignColumn = { bg = "NONE" },
                }
            end,
        }
    end,

    config = function(_, opts)
        require("catppuccin").setup(opts)

        -- Theme-Wechsel in nothingshell: terminal-theme ruft das in jedem offenen nvim auf
        _G.NothingshellFarben = function()
            opts.color_overrides = { mocha = farben() }
            require("catppuccin").setup(opts)
            vim.cmd.colorscheme("catppuccin")
        end
    end,
}
