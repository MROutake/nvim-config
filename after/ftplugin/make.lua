-- Makefile: Rezeptzeilen müssen mit einem Tab beginnen, Leerzeichen sind ein Syntaxfehler.
vim.opt_local.expandtab = false  -- echte Tabs einfügen
vim.opt_local.tabstop = 4        -- Anzeigebreite eines Tabs
vim.opt_local.shiftwidth = 4     -- Einrückung = ein Tab
vim.opt_local.softtabstop = 0    -- Tab-Taste fügt genau ein Tab ein
vim.opt_local.listchars = { tab = "│ ", trail = "·" }  -- Tabs sichtbar machen
vim.opt_local.list = true
