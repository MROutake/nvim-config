-- PlatformIO: Liegt eine platformio.ini im Projekt, gibt es <leader>p… zum Bauen, Flashen,
-- Monitor und Testen. Fehlt compile_commands.json, wird sie erzeugt, damit clangd Arduino.h kennt.

local function root(buf)
    local name = vim.api.nvim_buf_get_name(buf)
    return vim.fs.root(name ~= "" and name or vim.fn.getcwd(), "platformio.ini")
end

-- pio-Befehl im Terminal unten ausführen. Immer nur eins: Ein offener Monitor hält den
-- seriellen Port fest, dann scheitert das nächste Flashen.
local terminal

local function schliessen(buf)
    if buf and vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_delete(buf, { force = true }) -- beendet auch den Prozess darin
    end
end

local function pio(args, dir)
    schliessen(terminal)
    vim.cmd("botright 15new")
    local buf = vim.api.nvim_get_current_buf()
    terminal = buf
    vim.fn.jobstart("pio " .. args, { term = true, cwd = dir })
    -- Fenster zu (:q) versteckt das Terminal nur; dann den Prozess wirklich beenden
    vim.api.nvim_create_autocmd("BufHidden", {
        buffer = buf,
        once = true,
        callback = function() vim.schedule(function() schliessen(buf) end) end,
    })
    vim.cmd.startinsert()
end

-- Board-Umgebungen aus platformio.ini (ohne "native", die läuft auf dem Laptop)
local function boards(dir)
    local envs = {}
    for zeile in io.lines(dir .. "/platformio.ini") do
        local env = zeile:match("^%[env:([^%]]+)%]")
        if env and env ~= "native" then table.insert(envs, env) end
    end
    return envs
end

-- compile_commands.json fürs erste Board neu erzeugen und clangd neu starten
local function compiledb(dir)
    local env = boards(dir)[1]
    if not env then return end
    vim.notify("PlatformIO: erzeuge compile_commands.json (" .. env .. ") …")
    vim.system({ "pio", "run", "-t", "compiledb", "-e", env }, { cwd = dir }, function(res)
        vim.schedule(function()
            if res.code ~= 0 then
                vim.notify("PlatformIO: compiledb fehlgeschlagen\n" .. (res.stdout or ""), vim.log.levels.ERROR)
                return
            end
            vim.notify("PlatformIO: clangd kennt jetzt die Bibliotheken")
            -- Neustart ohne :LspRestart (gibt es nicht mehr): beenden, warten bis weg, neu einschalten
            vim.lsp.enable("clangd", false)
            for _, c in ipairs(vim.lsp.get_clients({ name = "clangd" })) do c:stop(true) end
            vim.wait(3000, function() return #vim.lsp.get_clients({ name = "clangd" }) == 0 end, 50)
            vim.lsp.enable("clangd")
        end)
    end)
end

-- Debuggen: Debug-Firmware bauen, OpenOCD starten, dann verbindet sich der gdb des Boards
-- (spricht DAP) mit nvim-dap. Flashen und Start-Breakpoint erledigt das Skript von python/pio_dap.py.
local openocd
local PIO_PYTHON = vim.fn.expand(vim.fn.has("win32") == 1 and "~/AppData/Roaming/uv/tools/platformio/Scripts/python.exe"
    or "~/.local/share/uv/tools/platformio/bin/python") -- uv tool install platformio
local PIO_DAP = vim.fn.stdpath("config") .. "/python/pio_dap.py"

local function debug_starten(dir, env, info, skript)
    if openocd then vim.fn.jobstop(openocd) end
    local gestartet, log = false, {}

    openocd = vim.fn.jobstart(info.server, {
        cwd = info.server_cwd,
        on_stderr = function(_, zeilen)
            vim.list_extend(log, zeilen)
            if gestartet or not table.concat(zeilen):find("Listening on port %d+ for gdb") then
                return
            end
            gestartet = true
            local dap = require("dap")
            dap.adapters.pio_gdb = { type = "executable", command = info.gdb, args = { "--interpreter=dap", "-x", skript } }
            dap.listeners.after.event_terminated.pio = function() vim.fn.jobstop(openocd) end
            dap.run({
                type = "pio_gdb",
                request = "attach",
                name = "ESP " .. env,
                program = info.program,
                target = "localhost" .. info.port,
                cwd = dir,
            })
        end,
        on_exit = function()
            if not gestartet then
                vim.notify("OpenOCD findet das Board nicht:\n" .. table.concat(vim.list_slice(log, math.max(1, #log - 8)), "\n"),
                    vim.log.levels.ERROR)
            end
        end,
    })
end

local function debuggen(dir)
    vim.ui.select(boards(dir), { prompt = "Welches Board debuggen?" }, function(env)
        if not env then return end
        vim.notify("PlatformIO: baue Debug-Firmware für " .. env .. " …")
        vim.system({ "pio", "debug", "-e", env }, { cwd = dir }, function(bau)
            if bau.code ~= 0 then
                vim.schedule(function() vim.notify("Bauen fehlgeschlagen:\n" .. bau.stdout, vim.log.levels.ERROR) end)
                return
            end
            -- os.tmpname statt vim.fn.tempname: vim.fn darf in diesem Rückruf nicht laufen
            local skript = os.tmpname() .. ".gdb"
            vim.system({ PIO_PYTHON, PIO_DAP, dir, env, skript }, {}, vim.schedule_wrap(function(res)
                -- nur die letzte Zeile: davor kann PlatformIO Installationsmeldungen ausgeben
                local ok, info = pcall(vim.json.decode, (res.stdout or ""):match("([^\n]+)%s*$") or "")
                if not ok or not info.server then
                    vim.notify("Für " .. env .. " ist kein Debugger eingerichtet (debug_tool in platformio.ini)\n"
                        .. (res.stderr or ""), vim.log.levels.ERROR)
                    return
                end
                debug_starten(dir, env, info, skript)
            end))
        end)
    end)
end

-- Aktives Board je Projekt: ohne -e würde pio jedes Board bauen und flashen
local aktiv = {}

local function mit_board(dir, neu, weiter)
    local envs = boards(dir)
    if #envs == 1 then return weiter(envs[1]) end
    if aktiv[dir] and not neu then return weiter(aktiv[dir]) end
    vim.ui.select(envs, { prompt = "Welches Board?" }, function(env)
        if not env then return end
        aktiv[dir] = env
        vim.notify("PlatformIO: Board " .. env)
        weiter(env)
    end)
end

-- Bibliothek suchen (PlatformIO-Registry, beliebteste zuerst) und ins Projekt aufnehmen
local function bibliothek(dir)
    vim.ui.input({ prompt = "Bibliothek suchen (z. B. dht11, bh1750): " }, function(suche)
        if not suche or suche == "" then return end
        vim.system({ "curl", "-sfG", "https://api.registry.platformio.org/v3/search",
            "--data-urlencode", "query=" .. suche .. " type:library framework:arduino platform:espressif32",
            "--data-urlencode", "sort=popularity", "--data-urlencode", "limit=20" }, {}, vim.schedule_wrap(function(res)
            local ok, daten = pcall(vim.json.decode, res.stdout or "")
            if res.code ~= 0 or not ok or #daten.items == 0 then
                vim.notify("Keine Bibliothek gefunden für: " .. suche, vim.log.levels.WARN)
                return
            end
            vim.ui.select(daten.items, {
                prompt = "Bibliothek hinzufügen",
                format_item = function(b)
                    return ("%s/%s  ★%d  %s"):format(b.owner.username, b.name, b.stars_count or 0, (b.description or ""):sub(1, 70))
                end,
            }, function(b)
                if not b then return end
                local name = b.owner.username .. "/" .. b.name
                vim.notify("PlatformIO: installiere " .. name .. " …")
                vim.system({ "pio", "pkg", "install", "-l", name }, { cwd = dir }, vim.schedule_wrap(function(inst)
                    if inst.code ~= 0 then
                        vim.notify("Installieren fehlgeschlagen:\n" .. (inst.stderr or ""), vim.log.levels.ERROR)
                        return
                    end
                    vim.notify(name .. " steht jetzt in lib_deps (platformio.ini)")
                    compiledb(dir)
                end))
            end)
        end))
    end)
end

local tasten = {
    { "b", "run -e %s", "Bauen" },
    { "u", "run -e %s -t upload", "Flashen" },
    { "m", "device monitor -e %s", "Serieller Monitor" },
    { "f", "run -e %s -t upload -t monitor", "Flashen + Monitor" },
    { "t", "test -e %s", "Unit-Tests auf dem Board" },
    { "c", "run -e %s -t clean", "Aufräumen" },
}

local gesehen = {}

vim.api.nvim_create_autocmd({ "BufEnter", "VimEnter" }, {
    group = vim.api.nvim_create_augroup("PlatformIO", { clear = true }),
    callback = function(ev)
        local dir = root(ev.buf)
        if not dir or vim.b[ev.buf].pio then
            return
        end
        vim.b[ev.buf].pio = true

        for _, t in ipairs(tasten) do
            vim.keymap.set("n", "<leader>p" .. t[1], function()
                mit_board(dir, false, function(env) pio(t[2]:format(env), dir) end)
            end, { buffer = ev.buf, desc = t[3] })
        end
        vim.keymap.set("n", "<leader>pl", function() bibliothek(dir) end,
            { buffer = ev.buf, desc = "Bibliothek suchen + hinzufügen" })
        vim.keymap.set("n", "<leader>pe", function() mit_board(dir, true, function() end) end,
            { buffer = ev.buf, desc = "Board wechseln" })
        vim.keymap.set("n", "<leader>pT", function() pio("test -e native", dir) end,
            { buffer = ev.buf, desc = "Unit-Tests auf dem Laptop" })
        vim.keymap.set("n", "<leader>pd", function() compiledb(dir) end,
            { buffer = ev.buf, desc = "clangd-Daten neu erzeugen" })
        vim.keymap.set("n", "<leader>pD", function() debuggen(dir) end,
            { buffer = ev.buf, desc = "Debuggen auf dem Board" })

        if not gesehen[dir] then
            gesehen[dir] = true
            vim.notify("PlatformIO-Projekt: " .. vim.fs.basename(dir) .. "  (<leader>p)")
            if not vim.uv.fs_stat(dir .. "/compile_commands.json") then
                compiledb(dir)
            end
        end
    end,
})

-- Neue .c/.cpp-Datei gespeichert: clangd kennt sie erst, wenn sie in compile_commands.json steht
vim.api.nvim_create_autocmd("BufWritePost", {
    group = "PlatformIO",
    pattern = { "*.c", "*.cpp" },
    callback = function(ev)
        local dir = root(ev.buf)
        if not dir then return end
        local db = io.open(dir .. "/compile_commands.json")
        local inhalt = db and db:read("*a") or ""
        if db then db:close() end
        if not inhalt:find(vim.api.nvim_buf_get_name(ev.buf), 1, true) then
            compiledb(dir)
        end
    end,
})

-- :Pio <beliebige Argumente>, z. B. :Pio pkg install -l "adafruit/DHT sensor library"
vim.api.nvim_create_user_command("Pio", function(o)
    pio(o.args, root(0) or vim.fn.getcwd())
end, { nargs = "+", desc = "PlatformIO-Befehl" })

-- Neues Projekt im aktuellen Ordner: pioarduino-Plattform, Arduino, src/main.cpp als Gerüst
local PLATTFORM = "https://github.com/pioarduino/platform-espressif32/releases/download/stable/platform-espressif32.zip"
local GERUEST = {
    "#include <Arduino.h>",
    "",
    "void setup() {",
    "    Serial.begin(115200);",
    "}",
    "",
    "void loop() {",
    "}",
}

vim.keymap.set("n", "<leader>pn", function()
    vim.ui.input({ prompt = "Board (pio boards esp32): ", default = "esp32dev" }, function(board)
        if not board or board == "" then return end
        local dir = vim.fn.getcwd()
        local cmd = { "pio", "project", "init", "--board", board,
            "-O", "platform = " .. PLATTFORM, "-O", "framework = arduino", "-O", "monitor_speed = 115200" }
        -- C3/C6/S3/H2: Serial und Debugger über die USB-Buchse des Chips
        if board:match("c3") or board:match("c6") or board:match("s3") or board:match("h2") then
            vim.list_extend(cmd, { "-O", "debug_tool = esp-builtin",
                "-O", "build_flags = -DARDUINO_USB_MODE=1 -DARDUINO_USB_CDC_ON_BOOT=1" })
        end
        vim.notify("PlatformIO: lege Projekt an …")
        vim.system(cmd, { cwd = dir }, vim.schedule_wrap(function(res)
            if res.code ~= 0 then
                vim.notify("Projekt anlegen fehlgeschlagen:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
                return
            end
            local main = dir .. "/src/main.cpp"
            if not vim.uv.fs_stat(main) then vim.fn.writefile(GERUEST, main) end
            vim.cmd.edit(main)
        end))
    end)
end, { desc = "Neues PlatformIO-Projekt" })
