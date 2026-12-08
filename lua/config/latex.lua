-- LaTeX mit Zotero: <leader>lz holt die Quellen einer Zotero-Sammlung (Better BibTeX) in literatur.bib und
-- fügt \cite{LIE24} ein. Der Key aus Zotero ist zugleich das Kürzel in der PDF: [LIE24].
-- Die gewählte Sammlung steht in der ersten Zeile der literatur.bib.

local ZOTERO = "http://127.0.0.1:23119/better-bibtex/"
local KOPF = "%% Zotero-Sammlung: %s %s (wird überschrieben, nicht von Hand ändern)"

local function bib() return vim.b.vimtex.root .. "/literatur.bib" end

local function holen(...)
    local res = vim.system({ "curl", "-sf", "-m", "20", ... }, { text = true }):wait()
    return res.code == 0 and res.stdout or nil
end

-- Telescope lädt erst bei Bedarf; ohne das wäre die Auswahl eine Zahlenliste ohne Suche
local function waehlen(...)
    pcall(require, "telescope")
    vim.ui.select(...)
end

local function erste_zeile()
    return vim.uv.fs_stat(bib()) and vim.fn.readfile(bib(), "", 1)[1] or ""
end

-- literatur.bib neu aus Zotero schreiben. Läuft Zotero nicht, bleibt der letzte Stand.
local function aktualisieren(pfad, name)
    local text = holen(ZOTERO .. "export/collection?/" .. pfad .. ".biblatex")
    if not text then
        vim.notify("Zotero nicht erreichbar oder Sammlung gelöscht, nehme den letzten Stand von literatur.bib", vim.log.levels.WARN)
        return
    end
    local neu = vim.split(KOPF:format(pfad, name) .. "\n\n" .. text, "\n")
    -- nur bei Änderungen schreiben, sonst baut latexmk unnötig neu
    if not vim.uv.fs_stat(bib()) or not vim.deep_equal(neu, vim.fn.readfile(bib(), "b")) then
        vim.fn.writefile(neu, bib(), "b")
    end
end

local function sammlung_waehlen(weiter)
    local antwort = holen(ZOTERO .. "json-rpc", "-H", "Content-Type: application/json",
        "-d", '{"jsonrpc":"2.0","method":"user.groups","params":[true],"id":1}')
    if not antwort then
        vim.notify("Zotero ist nicht offen. Bitte starten und noch einmal versuchen.", vim.log.levels.WARN)
        return
    end
    local liste = {}
    for _, b in ipairs(vim.json.decode(antwort).result) do
        local nach_key = {}
        for _, s in ipairs(b.collections) do nach_key[s.key] = s end
        for _, s in ipairs(b.collections) do
            local name, oben = s.name, nach_key[s.parentCollection]
            while oben do
                name, oben = oben.name .. " / " .. name, nach_key[oben.parentCollection]
            end
            table.insert(liste, { pfad = b.id .. "/" .. s.key, name = b.id == 1 and name or b.name .. ": " .. name })
        end
    end
    if #liste == 0 then
        vim.notify("In Zotero gibt es noch keine Sammlung. Lege dort eine an und ziehe Quellen hinein.", vim.log.levels.WARN)
        return
    end
    table.sort(liste, function(a, b) return a.name < b.name end)
    waehlen(liste, { prompt = "Zotero-Sammlung für diese Arbeit", format_item = function(s) return s.name end }, function(s)
        if not s then return end
        -- Eine selbst geschriebene literatur.bib nicht ungefragt ersetzen
        local fremd = vim.fn.getfsize(bib()) > 0 and not erste_zeile():match("^%% Zotero%-Sammlung")
        if fremd and vim.fn.confirm("literatur.bib ist nicht aus Zotero. Überschreiben?", "&Ja\n&Nein", 2) ~= 1 then return end
        aktualisieren(s.pfad, s.name)
        weiter()
    end)
end

-- "Lienig, Jens and Brümmer, Hans" -> "Lienig, Brümmer"
local function nachnamen(text)
    return table.concat(vim.tbl_map(function(n)
        return n:match("family=([^,]+)") or n:match("^[^,]+")
    end, vim.split((text:gsub("[{}]", "")), " and ", { plain = true })), ", ")
end

local function quelle_einfuegen()
    local quellen = vim.fn["vimtex#parser#bib"](bib())
    if #quellen == 0 then
        vim.notify("Die Sammlung ist leer (andere wählen: Leertaste l Z)", vim.log.levels.WARN)
        return
    end
    waehlen(quellen, {
        prompt = "Quelle einfügen",
        format_item = function(q)
            local jahr = (q.year or q.date or q.urldate or ""):match("%d%d%d%d") or "o. J."
            return ("%-7s %s (%s): %s"):format(q.key, nachnamen(q.author or q.editor or "ohne Verfasser"), jahr, ((q.title or ""):gsub("[{}]", "")))
        end,
    }, function(q)
        if not q then return end
        -- Direkt hinter einem Wort: geschütztes Leerzeichen, damit [LIE24] nicht allein in die nächste Zeile rutscht
        local spalte = vim.fn.col(".")
        local davor = vim.api.nvim_get_current_line():sub(spalte, spalte)
        vim.api.nvim_put({ (davor:match("^[%s~({]?$") and "" or "~") .. "\\cite{" .. q.key .. "}" }, "c", true, true)
    end)
end

local function zitieren()
    local pfad, name = erste_zeile():match("^%% Zotero%-Sammlung: (%d+/%w+) (.*) %(wird")
    if not pfad then return sammlung_waehlen(quelle_einfuegen) end
    aktualisieren(pfad, name)
    quelle_einfuegen()
end

local gruppe = vim.api.nvim_create_augroup("Latex", { clear = true })

vim.api.nvim_create_autocmd("User", {
    group = gruppe,
    pattern = "VimtexEventInitPost",
    callback = function()
        vim.keymap.set("n", "<leader>lz", zitieren, { buffer = true, desc = "Quelle aus Zotero einfügen" })
        vim.keymap.set("n", "<leader>lZ", function() sammlung_waehlen(quelle_einfuegen) end,
            { buffer = true, desc = "Andere Zotero-Sammlung wählen" })
    end,
})

-- Fließtext: lange Zeilen in der Anzeige am Wort umbrechen
vim.api.nvim_create_autocmd("BufWinEnter", {
    group = gruppe,
    pattern = "*.tex",
    callback = function()
        local wo = vim.wo[0][0]
        wo.wrap, wo.linebreak, wo.breakindent = true, true, true
    end,
})
