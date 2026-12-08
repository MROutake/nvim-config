-- snacks.nvim: Sammlung kleiner Helfer. Hier sind nur vier davon eingeschaltet,
-- alles andere (Picker, Explorer, Meldungen, ...) bleibt aus.

-- Startseiten-Kopf: Arch-Logo in Arch-Blau, daneben NEOVIM, beides in derselben Blockschrift mit Schatten.
-- Alle Zeilen je Teil gleich breit, sonst verrutscht die Zentrierung.
local logo = {
    "        ██╗        ",
    "       ████╗       ",
    "      ██████╗      ",
    "     █╔██████╗     ",
    "    ███╔██████╗    ",
    "   █████╔═█████╗   ",
    "  █████╔╝ ╚█████╗  ",
    " █████╔╝   ╚█████╗ ",
    "█████╔╝     ╚█████╗",
    "╚════╝       ╚════╝",
}
local neovim = {
    "███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗",
    "████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║",
    "██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║",
    "██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║",
    "██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║",
    "╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝",
}
local function kopf()
    local text = {}
    local oben = math.floor((#logo - #neovim) / 2) -- NEOVIM senkrecht mittig neben das Logo
    local leer = (" "):rep(vim.api.nvim_strwidth(neovim[1]))
    for i = 1, #logo do
        table.insert(text, { logo[i], hl = "ArchLogo" })
        table.insert(text, { "   " .. (neovim[i - oben] or leer) .. (i < #logo and "\n" or ""), hl = "SnacksDashboardHeader" })
    end
    return text
end

return {
    "folke/snacks.nvim",

    -- Ladeverhalten: muss früh laden, damit Startseite und bigfile greifen
    priority = 1000,
    lazy = false,

    -- Logo-Farbe (auch nach Theme-Wechsel); `nvim <ordner>` zeigt die Startseite statt eines leeren Puffers
    init = function()
        local function farbe() vim.api.nvim_set_hl(0, "ArchLogo", { fg = "#1793d1" }) end
        farbe()
        vim.api.nvim_create_autocmd("ColorScheme", { callback = farbe })

        local arg = vim.fn.argv(0)
        if vim.fn.argc(-1) == 1 and vim.fn.isdirectory(arg) == 1 then
            vim.cmd.cd(arg)
            vim.cmd("%argdelete")
            vim.api.nvim_buf_set_name(0, "")
        end
    end,

    opts = {
        -- Sehr große Dateien: LSP und Treesitter abschalten, damit Neovim nicht hängt
        bigfile = {
            enabled = true,
            size = 1.5 * 1024 * 1024, -- ab 1,5 MB
        },

        -- Dünne Linien für die Einrückungstiefe, der aktuelle Block ist hervorgehoben
        indent = {
            enabled = true,
            animate = { enabled = false },
        },

        -- Eingaben (Umbenennen, Pfad beim Debugger) in einem kleinen Fenster
        input = {
            enabled = true,
        },

        -- Startseite, wenn Neovim ohne Datei gestartet wird
        dashboard = {
            enabled = true,

            preset = {
                keys = {
                    { icon = "\u{f002} ", key = "f", desc = "Datei suchen", action = ":Telescope find_files" },
                    { icon = "\u{f1ea} ", key = "g", desc = "Text suchen", action = ":Telescope live_grep" },
                    { icon = "\u{f1da} ", key = "r", desc = "Zuletzt geöffnet", action = ":Telescope oldfiles" },
                    { icon = "\u{f15b} ", key = "n", desc = "Neue Datei", action = ":ene | startinsert" },
                    { icon = "\u{f07b} ", key = "e", desc = "Dateibaum", action = ":Neotree toggle" },
                    { icon = "\u{f04b2} ", key = "l", desc = "Plugins (Lazy)", action = ":Lazy" },
                    { icon = "\u{f011} ", key = "q", desc = "Beenden", action = ":qa" },
                },
            },

            sections = {
                { text = kopf(), align = "center", padding = 2 },
                { section = "keys", gap = 1, padding = 1 },
                { icon = "\u{f1da} ", title = "Zuletzt geöffnet", section = "recent_files", cwd = true, indent = 2, padding = 1 },
                { section = "startup" },
            },
        },
    },
}
