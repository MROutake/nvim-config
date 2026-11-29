local opt = vim.opt

-- Darstellung
opt.number = true              -- Zeilennummern anzeigen
opt.relativenumber = true      -- Relative Zeilennummern
opt.cursorline = true          -- Aktuelle Zeile hervorheben
opt.termguicolors = true       -- 24-Bit-Farben aktivieren
opt.wrap = false               -- Lange Zeilen nicht umbrechen
opt.showmode = false           -- Modusanzeige durch Lualine

-- Einrückung
opt.tabstop = 4                -- Anzeigebreite eines Tabs
opt.shiftwidth = 4             -- Breite einer Einrückung
opt.softtabstop = -1           -- Tab-Breite aus shiftwidth übernehmen
opt.expandtab = true           -- Leerzeichen statt Tabs verwenden
    
-- Navigation
opt.scrolloff = 8              -- Vertikaler Abstand zum Bildschirmrand
opt.sidescrolloff = 8          -- Horizontaler Abstand zum Bildschirmrand
opt.mouse = "a"                -- Mausunterstützung aktivieren

-- Suche
opt.ignorecase = true          -- Groß-/Kleinschreibung ignorieren
opt.smartcase = true           -- Großbuchstaben bei der Suche beachten
opt.hlsearch = true            -- Suchergebnisse hervorheben

-- Fenster
opt.splitbelow = true          -- Horizontale Splits unten öffnen
opt.splitright = true          -- Vertikale Splits rechts öffnen

-- Zwischenablage
opt.clipboard = "unnamedplus"  -- Systemzwischenablage verwenden

-- Dateiverwaltung
opt.undofile = true            -- Undo-Verlauf dauerhaft speichern
opt.undolevels = 10000        -- So viele Schritte merkt sich der Undo-Verlauf

-- Diagnostik
opt.signcolumn = "yes"         -- Platz für Diagnose- und Git-Symbole
opt.updatetime = 250           -- Wartezeit für CursorHold in ms

-- Tastenkombinationen
opt.timeoutlen = 500           -- Wartezeit für Tastenkombinationen in ms

