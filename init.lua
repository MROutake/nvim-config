-- Leader-Tasten
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Standardbelegung der Leertaste deaktivieren
vim.keymap.set({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

-- Lädt die Allgemeinen Configs 
require("config.options")
require("config.keymaps")
require("config.platformio")
require("config.notebook")
require("config.latex")
require("config.cpptest")
require("config.cppdoku")
-- Eigene Angaben je Rechner (lua/config/local.lua, nicht in Git), darf fehlen
if vim.uv.fs_stat(vim.fn.stdpath("config") .. "/lua/config/local.lua") then
    require("config.local")
end
-- Load Plugins mit Lazy
require("config.lazy")

-- Farbschema Catppuccin (lua/plugins/catppuccin.lua)
vim.cmd.colorscheme("catppuccin")
