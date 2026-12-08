local map = vim.keymap
local opts = { noremap = true, silent = true }

-- Allgemein
map.set("n", "<C-s>", "<cmd>w<CR>", opts) -- Datei speichern
map.set("n", "<leader>sn", "<cmd>noautocmd w<CR>", { silent = true, desc = "Ohne Formatieren speichern" })
map.set("n", "x", "\"_x", opts) -- Zeichen ohne Kopieren löschen

-- Suche
map.set("n", "n", "nzzzv", opts) -- Nächsten Treffer zentrieren
map.set("n", "N", "Nzzzv", opts) -- Vorherigen Treffer zentrieren
map.set("n", "<Esc>", "<cmd>nohlsearch<CR>", opts) -- Suchmarkierungen entfernen

-- Navigation
map.set("n", "<C-d>", "<C-d>zz", opts) -- Halbe Seite nach unten
map.set("n", "<C-u>", "<C-u>zz", opts) -- Halbe Seite nach oben

-- Fenstergröße
map.set("n", "<Up>", "<cmd>resize -2<CR>", opts) -- Fensterhöhe verkleinern
map.set("n", "<Down>", "<cmd>resize +2<CR>", opts) -- Fensterhöhe vergrößern
map.set("n", "<Left>", "<cmd>vertical resize -2<CR>", opts) -- Fensterbreite verkleinern
map.set("n", "<Right>", "<cmd>vertical resize +2<CR>", opts) -- Fensterbreite vergrößern

-- Fensterverwaltung
-- Space h gehört Harpoon (lua/plugins/harpoon.lua), die Splits liegen unter Space w.
map.set("n", "<leader>wh", "<cmd>split<CR>", { silent = true, desc = "Horizontal teilen" })
map.set("n", "<leader>wv", "<cmd>vsplit<CR>", { silent = true, desc = "Vertikal teilen" })
map.set("n", "<leader>v", "<cmd>vsplit<CR>", { silent = true, desc = "Vertikal teilen" })
map.set("n", "<leader>xs", "<cmd>close<CR>", { silent = true, desc = "Fenster schließen" })

-- Fensternavigation
-- CTRL oder Alt + hjkl: Split in der Richtung; gibt es keinen, weiter zum tmux-/psmux-Bereich.
-- Unter Hyprland übernimmt das bin/fenster-nav (am Rand weiter zum Fenster). Gegenstück: tmux.conf / psmux.conf
local fenster_nav = vim.fn.expand("~/.local/bin/fenster-nav")
for key, flag in pairs({ h = "-L", j = "-D", k = "-U", l = "-R" }) do
    local function wechseln()
        local win = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(key)
        if win ~= vim.api.nvim_get_current_win() then
            return
        end
        if vim.fn.has("win32") == 0 and vim.fn.executable(fenster_nav) == 1 then
            vim.system({ fenster_nav, key })
        elseif vim.env.TMUX then
            vim.system({ "tmux", "select-pane", flag })
        end
    end
    map.set("n", "<C-" .. key .. ">", wechseln, { silent = true, desc = "Fenster oder Pane wechseln (" .. key .. ")" })
    map.set({ "n", "i", "t" }, "<M-" .. key .. ">", wechseln, { silent = true, desc = "Fenster oder Pane wechseln (" .. key .. ")" })
end

-- Einrückung
map.set("v", "<", "<gv", opts) -- Nach links einrücken
map.set("v", ">", ">gv", opts) -- Nach rechts einrücken
