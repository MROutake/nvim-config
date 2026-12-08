local opt = vim.opt

-- Darstellung
opt.number = true              -- Zeilennummern anzeigen
opt.relativenumber = true      -- Relative Zeilennummern
opt.cursorline = true          -- Aktuelle Zeile hervorheben
opt.termguicolors = true       -- 24-Bit-Farben aktivieren
opt.wrap = false               -- Lange Zeilen nicht umbrechen
opt.showmode = false           -- Modusanzeige durch Lualine
opt.cmdheight = 0              -- Keine leere Zeile unter Lualine (Befehle zeigt noice oben)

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

-- Windows: PowerShell 7 statt cmd (Einstellungen aus `:help shell-powershell`).
-- Ohne executable()-Prüfung: pwsh ist teils ein Windows-App-Alias, für den sie 0 liefert.
if vim.fn.has("win32") == 1 then
    opt.shell = "pwsh"
    opt.shellcmdflag = "-NoProfile -NoLogo -NonInteractive -ExecutionPolicy RemoteSigned "
        .. "-Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;"
    opt.shellredir = '2>&1 | %%{ "$_" } | Out-File %s; exit $LastExitCode'
    opt.shellpipe = '2>&1 | %%{ "$_" } | Tee-Object %s; exit $LastExitCode'
    opt.shellquote = ""
    opt.shellxquote = ""
end

