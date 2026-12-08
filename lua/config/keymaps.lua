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
map.set("n", "<C-h>", "<C-w>h", opts) -- Fenster links
map.set("n", "<C-j>", "<C-w>j", opts) -- Fenster unten
map.set("n", "<C-k>", "<C-w>k", opts) -- Fenster oben
map.set("n", "<C-l>", "<C-w>l", opts) -- Fenster rechts

-- Alt+h/j/k/l: wie oben, am Rand weiter ins Nachbar-Pane von psmux/tmux
-- (Gegenstück: config/psmux/psmux.conf)
for taste, richtung in pairs({ h = "-L", j = "-D", k = "-U", l = "-R" }) do
    map.set({ "n", "i", "t" }, "<M-" .. taste .. ">", function()
        local vorher = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(taste)
        if vim.api.nvim_get_current_win() == vorher and vim.env.TMUX then
            vim.system({ "tmux", "select-pane", richtung })
        end
    end, { silent = true, desc = "Fenster oder Pane wechseln (" .. taste .. ")" })
end

-- Einrückung
map.set("v", "<", "<gv", opts) -- Nach links einrücken
map.set("v", ">", ">gv", opts) -- Nach rechts einrücken
