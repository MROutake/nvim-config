-- Harpoon: wenige, oft gebrauchte Dateien je Projekt merken und direkt anspringen.
local function liste()
    return require("harpoon"):list()
end

local keys = {
    {
        "<leader>H",
        function()
            liste():add()
        end,
        desc = "Datei markieren",
    },
    {
        "<leader>h",
        function()
            require("harpoon").ui:toggle_quick_menu(liste())
        end,
        desc = "Harpoon-Menü",
    },
}

-- Direkter Dateizugriff: Space 1 bis Space 5
for nummer = 1, 5 do
    table.insert(keys, {
        "<leader>" .. nummer,
        function()
            liste():select(nummer)
        end,
        desc = "Harpoon Datei " .. nummer,
    })
end

return {
    "ThePrimeagen/harpoon",

    branch = "harpoon2",

    dependencies = {
        "nvim-lua/plenary.nvim",
    },

    opts = {
        settings = {
            save_on_toggle = true,
            sync_on_ui_close = true,
        },
    },

    keys = keys,

    config = function(_, opts)
        local harpoon = require("harpoon")
        harpoon:setup(opts)

        -- Tasten im Menü: j/k bewegen, d löscht, m/M verschieben, u/U ganz nach oben/unten.
        -- Gespeichert wird beim Schließen des Menüs.
        harpoon:extend({
            -- Aus dem Dateibaum zuerst ins Fenster rechts daneben: neo-tree behält sein
            -- Fenster, Harpoon läse dann dessen Zeilen und stürzt ab
            SELECT = function()
                if vim.bo.filetype == "neo-tree" then
                    vim.cmd("wincmd l")
                end
            end,

            UI_CREATE = function(cx)
                local function map(taste, aktion, beschreibung)
                    vim.keymap.set("n", taste, aktion, {
                        buffer = cx.bufnr,
                        nowait = true,
                        silent = true,
                        desc = beschreibung,
                    })
                end

                -- Zeile verschieben; Ziel wie bei :move (0 = ganz oben, "$" = ganz unten)
                local function schieben(ziel)
                    return function()
                        local zeile, letzte = vim.fn.line("."), vim.fn.line("$")
                        if ziel == "+1" and zeile == letzte then
                            return
                        end
                        if ziel == "-2" and zeile == 1 then
                            return
                        end
                        vim.cmd("move " .. ziel)
                    end
                end

                map("d", '"_dd', "Eintrag löschen")
                map("m", schieben("+1"), "Nach unten schieben")
                map("M", schieben("-2"), "Nach oben schieben")
                map("u", schieben("0"), "Ganz nach oben")
                map("U", schieben("$"), "Ganz nach unten")
            end,
        })
    end,
}
