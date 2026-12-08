-- CppUTest in nvim. Gebaut und ausgeführt wird in scripts/cpptest.lua.
-- <leader>tt alle · <leader>tr einen wählen · <leader>tl letzten Lauf · <leader>td Debugger

local M = {}

local script = vim.fn.stdpath("config") .. "/scripts/cpptest.lua"
local last = {} -- Ordner und Testname des letzten Laufs
local term_buf

local function command(dir, ...)
    return { vim.v.progpath, "-l", script, dir, ... }
end

local function current_dir()
    return vim.fn.expand("%:p:h")
end

-- Lauf unten im Terminal: q schließt, gf öffnet die Datei unter dem Cursor
local function run(dir, name)
    vim.cmd("silent! wall")
    last = { dir = dir, name = name }

    if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
        vim.api.nvim_buf_delete(term_buf, { force = true })
    end

    -- Der Cursor bleibt in der Ausgabe, damit q sofort schließt (im Code würde q ein Makro aufnehmen)
    local code_win = vim.api.nvim_get_current_win()
    vim.cmd("botright 15new")
    term_buf = vim.api.nvim_get_current_buf()
    vim.fn.jobstart(command(dir, name), { term = true })
    vim.keymap.set("n", "q", "<cmd>bwipeout!<CR>", { buffer = term_buf, desc = "Testausgabe schließen" })
    -- gf: Datei im Codefenster öffnen und zur Zeile aus "datei:zeile" springen
    vim.keymap.set("n", "gf", function()
        local file = vim.fn.expand("<cfile>"):gsub(":%d*:?$", "")
        if not vim.uv.fs_stat(file) then
            vim.notify("Keine Datei unter dem Cursor", vim.log.levels.WARN)
            return
        end
        local row = tonumber(vim.api.nvim_get_current_line():match(vim.pesc(vim.fs.basename(file)) .. ":(%d+)"))
        if vim.api.nvim_win_is_valid(code_win) then
            vim.api.nvim_set_current_win(code_win)
        else
            vim.cmd("aboveleft new") -- Codefenster wurde geschlossen
        end
        vim.cmd.edit(vim.fn.fnameescape(file))
        if row then
            vim.api.nvim_win_set_cursor(0, { math.min(row, vim.api.nvim_buf_line_count(0)), 0 })
        end
    end, { buffer = term_buf, desc = "Datei im Codefenster öffnen" })
    vim.cmd("normal! G")
end

local function pick()
    vim.cmd("silent! wall")
    local dir = current_dir()
    vim.notify("Baue Tests ...")
    vim.system(command(dir, "--list"), { text = true }, vim.schedule_wrap(function(res)
        if res.code ~= 0 then
            vim.notify(res.stderr, vim.log.levels.ERROR)
            return
        end
        local names = vim.split(res.stdout, "%s+", { trimempty = true })
        vim.ui.select(names, { prompt = "Test ausführen" }, function(choice)
            if choice then
                run(dir, choice)
            end
        end)
    end))
end

-- Eintrag für nvim-dap: erst bauen, dann Test wählen (alle oder einer)
function M.dap_config(adapter)
    local function prepare(config)
        local dap = require("dap")
        local function abort()
            config.program = dap.ABORT
            return config
        end

        vim.cmd("silent! wall")
        local dir = current_dir()
        vim.notify("Baue Tests ...")

        -- nvim-dap ruft das in einer Coroutine auf: bauen, ohne nvim anzuhalten
        local co = coroutine.running()
        vim.system(command(dir, "--exe"), { text = true }, vim.schedule_wrap(function(res)
            coroutine.resume(co, res)
        end))
        local res = coroutine.yield()
        if res.code ~= 0 then
            vim.notify(res.stderr, vim.log.levels.ERROR)
            return abort()
        end

        local exe = vim.trim(res.stdout)
        local list = vim.system({ exe, "-ln" }, { text = true }):wait()
        local names = vim.split(list.stdout or "", "%s+", { trimempty = true })
        table.insert(names, 1, "alle Tests")
        local choice = require("dap.ui").pick_one(names, "Test debuggen: ", tostring)
        if not choice then
            return abort()
        end

        config.program, config.cwd, config.args = exe, dir, { "-v" }
        local group, test = choice:match("^([^.]+)%.(.+)$")
        if group then
            vim.list_extend(config.args, { "-sg", group, "-sn", test })
        end
        return config
    end

    local entry = {
        name = "Unit-Tests des Moduls debuggen",
        type = adapter,
        request = "launch",
        terminal = "integrated",
    }
    return setmetatable(vim.deepcopy(entry), {
        __call = function()
            return prepare(vim.deepcopy(entry))
        end,
    })
end

local function debug_tests()
    require("lazy").load({ plugins = { "nvim-dap" } })
    local dap = require("dap")
    dap.run(dap.configurations.cpp[1])
end

local function simple(flag)
    return function()
        local res = vim.system(command(current_dir(), flag), { text = true }):wait()
        local text = vim.trim((res.stdout or "") .. (res.stderr or ""))
        vim.notify(text, res.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
    end
end

vim.api.nvim_create_user_command("CppTestInit", simple("--init"), { desc = "tests/ im Ordner der Datei anlegen" })
vim.api.nvim_create_user_command("CppTestClean", simple("--clean"), { desc = "tests/build löschen" })

-- Tasten nur in C/C++-Dateien
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("CppTest", { clear = true }),
    pattern = { "c", "cpp" },
    callback = function(event)
        local function map(key, action, desc)
            vim.keymap.set("n", key, action, { buffer = event.buf, desc = desc })
        end
        map("<leader>tt", function()
            run(current_dir())
        end, "Tests: alle")
        map("<leader>tr", pick, "Tests: einen wählen")
        map("<leader>tl", function()
            run(last.dir or current_dir(), last.name)
        end, "Tests: letzten Lauf wiederholen")
        map("<leader>td", debug_tests, "Tests: debuggen")
    end,
})

return M
