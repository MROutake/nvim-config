-- Leader-Tasten
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Standardbelegung der Leertaste deaktivieren
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- Lädt die Allgemeinen Configs 
require("config.options")
require("config.keymaps")
-- Load Plugins mit Lazy
require("config.lazy")

-- Farbschema Catppuccin (lua/plugins/catppuccin.lua)
vim.cmd.colorscheme("catppuccin")
