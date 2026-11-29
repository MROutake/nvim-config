-- Farbschema Catppuccin. Geladen wird es in init.lua mit :colorscheme catppuccin.
return {
    "catppuccin/nvim",
    name = "catppuccin",

    -- Ladeverhalten: als Erstes, damit alle anderen Plugins die Farben schon vorfinden
    lazy = false,
    priority = 1000,

    opts = {
        flavour = "mocha",              -- latte (hell), frappe, macchiato, mocha (dunkel)
        transparent_background = false, -- Hintergrund vom Schema, nicht vom Terminal

        -- Farben für die Plugins, die ich nutze (alle anderen kommen automatisch dazu)
        auto_integrations = true,
    },
}
