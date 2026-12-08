-- Notebooks ohne Browser: Python-Dateien mit "# %%"-Zellen. Zellen laufen in einer IPython-Konsole
-- rechts daneben (tmux-Bereich, ohne tmux ein eigenes kitty-Fenster), Plots erscheinen dort als Bild.
-- Die Konsolen-Seite steht in python/zellen.py. .ipynb-Dateien öffnen über jupytext als .py.

local PYTHON = vim.fn.stdpath("config") .. "/python"
local ordner = vim.fn.tempname() -- hier liegen die Zellen, bis die Konsole sie liest
local nummer = 0
local konsolen = {} -- je Python-Datei: { tmux = {Befehl...}, pane = "%5" }

local function tmux(k, ...)
    local res = vim.system(vim.list_extend(vim.deepcopy(k.tmux), { ... }), { text = true }):wait()
    return res.code == 0 and vim.trim(res.stdout) or nil, res.stderr
end

local function lebt(k)
    return k and tmux(k, "display-message", "-p", "-t", k.pane, "#{pane_id}") == k.pane
end

local function starten(datei)
    local dir = vim.fs.dirname(datei)
    vim.fn.mkdir(ordner, "p")
    local venv = vim.fs.root(datei, ".venv")
    local ipython = venv and venv .. "/.venv/bin/ipython"
    local cmd = ipython and vim.uv.fs_stat(ipython) and { ipython }
        or { "uv", "run", "--with", "ipython", "--with", "matplotlib", "ipython" }
    cmd = vim.list_extend({ "env", "PYTHONPATH=" .. PYTHON, "ZELLEN_DIR=" .. ordner,
        "ZELLEN_IPYNB=" .. datei:gsub("%.py$", ".ipynb") }, cmd)
    vim.list_extend(cmd, { "--no-banner", "--no-confirm-exit", "--ext=zellen" })

    local k, fehler = {}, nil
    if vim.env.TMUX then
        k.tmux = { "tmux" }
        k.pane, fehler = tmux(k, "split-window", "-h", "-d", "-t", vim.env.TMUX_PANE, "-c", dir, "-P", "-F", "#{pane_id}",
            unpack(cmd))
    else
        -- Eigener tmux-Server ohne tmux.conf, damit resurrect diese Sitzung nicht mitspeichert
        k.tmux = { "tmux", "-L", "zellen", "-f", "/dev/null" }
        local name = "zellen-" .. vim.fn.getpid() .. "-" .. nummer
        k.pane, fehler = tmux(k, "new-session", "-d", "-s", name, "-c", dir, "-P", "-F", "#{pane_id}", unpack(cmd))
        if k.pane then
            tmux(k, "set", "-g", "status", "off", ";", "set", "-g", "mouse", "on", ";", "set", "-g", "history-limit", "50000")
            vim.system({ "kitty", "--class", "zellen", "tmux", "-L", "zellen", "attach", "-t", name }, { detach = true })
        end
    end
    if not k.pane then
        vim.notify("Konsole startet nicht:\n" .. (fehler or ""), vim.log.levels.ERROR)
        return
    end
    tmux(k, "set", "-p", "-t", k.pane, "allow-passthrough", "on") -- lässt Bilder durch tmux
    konsolen[datei] = k
    return k
end

local function beenden(datei)
    if lebt(konsolen[datei]) then tmux(konsolen[datei], "kill-pane", "-t", konsolen[datei].pane) end
    konsolen[datei] = nil
end

-- Text einer Markdown-Zelle ohne Kopfzeile und Kommentarzeichen (jupytext erlaubt auch """ … """)
local function markdown(code)
    local text = {}
    for i = 2, #code do
        local z = code[i]:gsub("^# ?", "")
        if not z:match('^r?"""$') then table.insert(text, z) end
    end
    return text
end

-- Alle Code- und Markdown-Zellen als { von, bis, titel, code, md }; Text vor dem ersten "# %%" zählt als Zelle
local function zellen()
    local zeilen = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local liste = { { von = 1, titel = "" } }
    for i, z in ipairs(zeilen) do
        local titel = z:match("^# ?%%%%(.*)")
        if titel then
            liste[#liste].bis = i - 1
            table.insert(liste, { von = i, titel = vim.trim(titel) })
        end
    end
    liste[#liste].bis = #zeilen
    return vim.tbl_filter(function(c)
        c.code = vim.list_slice(zeilen, c.von, c.bis)
        c.md = c.titel:match("^%[markdown%]") ~= nil or c.titel:match("^%[md%]") ~= nil
        if c.md then
            c.code = markdown(c.code)
            return true
        end
        return not c.titel:match("^%[raw%]")
            and vim.iter(c.code):any(function(z) return z:match("^%s*[^#%s]") end)
    end, liste)
end

local function ausfuehren(auswahl)
    if #auswahl == 0 then
        vim.notify("Hier ist keine Zelle", vim.log.levels.WARN)
        return
    end
    local datei = vim.api.nvim_buf_get_name(0)
    local k = konsolen[datei]
    if not lebt(k) then k = starten(datei) end
    if not k then return end
    local nummern = {}
    for _, c in ipairs(auswahl) do
        nummer = nummer + 1
        vim.fn.writefile(c.code, ordner .. "/" .. nummer .. (c.md and ".md" or ".py"))
        table.insert(nummern, nummer)
    end
    local titel = #auswahl == 1 and auswahl[1].titel or (#auswahl .. " Zellen")
    local befehl = "%zelle " .. table.concat(nummern, " ") .. (titel ~= "" and " # " .. titel or "")
    -- Hochgescrollt (Kopiermodus) nimmt der Bereich keine Eingaben an
    tmux(k, "if", "-F", "-t", k.pane, "#{pane_in_mode}", "send-keys -t " .. k.pane .. " -X cancel")
    tmux(k, "send-keys", "-t", k.pane, "-l", befehl)
    tmux(k, "send-keys", "-t", k.pane, "Enter")
end

local function hier()
    local z = vim.fn.line(".")
    return vim.tbl_filter(function(c) return c.von <= z and z <= c.bis end, zellen())
end

local function springen(richtung)
    vim.fn.search([[^# \?%%]], richtung == 1 and "W" or "bW")
end

-- Neue Zelle unter der aktuellen einfügen und in Zeile `schreiben` der Vorlage weitertippen
local function neue_zelle(vorlage, schreiben)
    local ende = vim.fn.search([[^# \?%%]], "nW") - 1
    if ende < 0 then ende = vim.fn.line("$") end
    local ab = vim.fn.prevnonblank(ende) -- Leerzeilen am Zellenende ersetzen
    local neu = vim.deepcopy(vorlage)
    if ab > 0 then table.insert(neu, 1, "") end
    if ende < vim.fn.line("$") then table.insert(neu, "") end
    vim.api.nvim_buf_set_lines(0, ab, ende, false, neu)
    vim.api.nvim_win_set_cursor(0, { ab + schreiben + (ab > 0 and 1 or 0), 0 })
    vim.cmd("startinsert!")
end

local function tasten(buf)
    local function map(modus, taste, fn, desc)
        vim.keymap.set(modus, taste, fn, { buffer = buf, desc = desc })
    end
    -- Strg+Enter und Umschalt+Enter kommen aus kitty nicht durch tmux, Alt+Enter schon
    map({ "n", "i" }, "<M-CR>", function() ausfuehren(hier()) end, "Zelle ausführen")
    map("n", "<leader>nn", function()
        local c = hier()
        if #c > 0 then ausfuehren(c) end -- im Dateikopf nur weiterspringen
        springen(1)
    end, "Zelle ausführen und weiter")
    map("n", "<leader>na", function() ausfuehren(zellen()) end, "Alle Zellen ausführen")
    map("n", "<leader>no", function()
        local z = vim.fn.line(".")
        ausfuehren(vim.tbl_filter(function(c) return c.von <= z end, zellen()))
    end, "Von oben bis hier ausführen")
    map("n", "<leader>nr", function()
        beenden(vim.api.nvim_buf_get_name(buf))
        starten(vim.api.nvim_buf_get_name(buf))
    end, "Konsole neu starten")
    map("n", "<leader>nq", function() beenden(vim.api.nvim_buf_get_name(buf)) end, "Konsole schließen")
    map("n", "<leader>nc", function() neue_zelle({ "# %%", "" }, 2) end, "Neue Code-Zelle")
    map("n", "<leader>nm", function() neue_zelle({ "# %% [markdown]", "# " }, 2) end, "Neue Markdown-Zelle")
    map("n", "<leader>nl", function() neue_zelle({ "# %% [markdown]", "# $$", "# ", "# $$" }, 3) end, "Neue LaTeX-Zelle")
    map("n", "]n", function() springen(1) end, "Nächste Zelle")
    map("n", "[n", function() springen(-1) end, "Vorige Zelle")
end

local gruppe = vim.api.nvim_create_augroup("Notebook", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
    group = gruppe,
    pattern = "python",
    callback = function(ev) tasten(ev.buf) end,
})

-- Dateien mit "# %%"-Zellen merken: conform.lua formatiert sie schmaler, lsp.lua zeigt weniger Meldungen.
-- Was trotzdem zu lang ist (Kommentare, Texte), wird nur in der Anzeige umbrochen.
vim.api.nvim_create_autocmd({ "BufWinEnter", "BufWritePre" }, {
    group = gruppe,
    pattern = "*.py",
    callback = function(ev)
        vim.b[ev.buf].notebook = vim.iter(vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false))
            :any(function(z) return z:match("^# ?%%%%") ~= nil end)
        if not vim.b[ev.buf].notebook then return end
        for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
            local wo = vim.wo[win][0]
            wo.wrap, wo.linebreak, wo.breakindent, wo.breakindentopt = true, true, true, "shift:4"
        end
    end,
})

-- In Markdown-Zellen setzen Enter und o das "# " der nächsten Zeile selbst, in Code-Zellen nicht
vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "InsertEnter" }, {
    group = gruppe,
    pattern = "*.py",
    callback = function(ev)
        local kopf = vim.fn.getline(vim.fn.search([[^# \?%%]], "bcnW"))
        local md = kopf:match("^# ?%%%% *%[markdown%]") or kopf:match("^# ?%%%% *%[md%]")
        if md and not vim.b.nb_md then
            vim.b.nb_md = vim.bo.formatoptions -- Einstellung merken und beim Verlassen zurückgeben
            vim.opt_local.formatoptions:append("ro")
            vim.b.completion = false -- blink: sonst übernimmt Enter im Text einen Code-Vorschlag
        elseif not md and vim.b.nb_md then
            vim.bo.formatoptions = vim.b.nb_md
            vim.b.nb_md = nil
            vim.b.completion = nil
        end
        -- Nach einer leeren "#"-Zeile fehlt das Leerzeichen. Nur beim Betreten der Zeile, sonst ginge Rücktaste nicht.
        local zeile = vim.fn.line(".")
        if ev.event == "InsertEnter" then
            vim.b.nb_zeile = nil
        elseif ev.event == "CursorMovedI" and vim.b.nb_zeile ~= zeile then
            vim.b.nb_zeile = zeile
            if md and vim.api.nvim_get_current_line() == "#" then
                vim.api.nvim_set_current_line("# ")
                vim.api.nvim_win_set_cursor(0, { zeile, 2 })
            end
        end
    end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
    group = gruppe,
    callback = function()
        for datei in pairs(konsolen) do beenden(datei) end
        vim.fn.delete(ordner, "rf")
    end,
})

-- Gekoppelte .py gespeichert: .ipynb nachziehen (Ausgaben unveränderter Zellen bleiben erhalten)
vim.api.nvim_create_autocmd("BufWritePost", {
    group = gruppe,
    pattern = "*.py",
    callback = function(ev)
        local kopf = table.concat(vim.api.nvim_buf_get_lines(ev.buf, 0, 20, false), "\n")
        if not kopf:find("formats: [^\n]*ipynb") then return end
        vim.system({ "uvx", "jupytext", "--sync", ev.match }, { text = true }, vim.schedule_wrap(function(res)
            if res.code ~= 0 then vim.notify("jupytext:\n" .. res.stderr, vim.log.levels.ERROR) end
            vim.cmd.checktime(ev.buf)
        end))
    end,
})

-- .ipynb öffnen: mit einer .py gleichen Namens koppeln und die bearbeiten
vim.api.nvim_create_autocmd("BufReadCmd", {
    group = gruppe,
    pattern = "*.ipynb",
    callback = function(ev)
        local ipynb = vim.fn.fnamemodify(ev.match, ":p")
        local py = ipynb:gsub("%.ipynb$", ".py")
        local function roh(grund)
            vim.notify(grund, vim.log.levels.WARN)
            vim.cmd("silent keepalt 0read ++edit " .. vim.fn.fnameescape(ipynb))
            vim.cmd("silent $delete _")
            vim.bo[ev.buf].modified = false
            vim.bo[ev.buf].modifiable = false
            vim.bo[ev.buf].filetype = "json"
        end
        local ok, inhalt = pcall(function() return vim.json.decode(table.concat(vim.fn.readfile(ipynb), "\n")) end)
        if not ok then return roh("Kein lesbares Notebook: " .. ipynb) end
        local gekoppelt = vim.tbl_get(inhalt, "metadata", "jupytext", "formats")
        local cmd = { "uvx", "jupytext", "--sync", ipynb }
        if not gekoppelt then
            -- Eine fremde .py nie überschreiben
            if vim.uv.fs_stat(py) then return roh(vim.fs.basename(py) .. " gibt es schon und gehört nicht zum Notebook") end
            cmd = { "uvx", "jupytext", "--set-formats", "ipynb,py:percent", ipynb }
        end
        local res = vim.system(cmd, { text = true }):wait()
        if res.code ~= 0 or not vim.uv.fs_stat(py) then return roh("jupytext:\n" .. res.stderr) end
        vim.schedule(function()
            vim.cmd("keepalt edit " .. vim.fn.fnameescape(py))
            if vim.api.nvim_buf_is_valid(ev.buf) then vim.api.nvim_buf_delete(ev.buf, { force = true }) end
        end)
    end,
})
