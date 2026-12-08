-- HTML-Doku aus Doxygen-Kommentaren, ohne Doxyfile im Projekt.
-- :CppDoku [Ordner] oder <leader>cg. Ohne Angabe: Ordner der aktuellen Datei.
-- Ergebnis: <Ordner>/build/doku/html, fehlende Kommentare in der Quickfix-Liste.

local function generate(dir)
    if vim.fn.executable("doxygen") == 0 then
        vim.notify("doxygen fehlt (Pakete siehe README)", vim.log.levels.ERROR)
        return
    end

    dir = vim.fs.normalize(vim.fn.fnamemodify(dir, ":p")):gsub("/$", "")
    if vim.fs.basename(dir) == "tests" then
        dir = vim.fs.dirname(dir)
    end

    local out = dir .. "/build/doku"
    local log = out .. "/warnungen.txt"
    vim.fn.mkdir(out, "p")

    local function quoted(path)
        return '"' .. path .. '"'
    end

    local config = table.concat({
        "PROJECT_NAME = " .. quoted(vim.fs.basename(dir)),
        "INPUT = " .. quoted(dir),
        "RECURSIVE = YES",
        "FILE_PATTERNS = *.hpp *.h *.cpp *.c",
        -- relativ zum Ordner, damit ein build/ oder tests/ oberhalb nicht alles ausschließt
        "EXCLUDE = " .. quoted(dir .. "/build") .. " " .. quoted(dir .. "/tests"),
        "STRIP_FROM_PATH = " .. quoted(dir),
        "OUTPUT_DIRECTORY = " .. quoted(out),
        "GENERATE_HTML = YES",
        "GENERATE_LATEX = NO",
        "EXTRACT_ALL = NO", -- sonst gibt es keine Warnungen zu fehlender Doku
        "EXTRACT_PRIVATE = YES",
        "EXTRACT_STATIC = YES",
        "SOURCE_BROWSER = YES",
        "HAVE_DOT = NO",
        "WARN_IF_UNDOCUMENTED = YES",
        "WARN_NO_PARAMDOC = YES",
        'WARN_FORMAT = "$file:$line: $text"',
        "WARN_LOGFILE = " .. quoted(log),
        "QUIET = YES",
    }, "\n")

    vim.cmd("silent! wall")
    vim.system({ "doxygen", "-" }, { stdin = config, text = true }, vim.schedule_wrap(function(res)
        if res.code ~= 0 then
            vim.notify("doxygen fehlgeschlagen:\n" .. res.stderr, vim.log.levels.ERROR)
            return
        end

        local warnings = {}
        if vim.uv.fs_stat(log) then
            for _, line in ipairs(vim.fn.readfile(log)) do
                -- nur Zeilen mit Datei und Zeilennummer
                if line:match("^[^<].-:%d+: ") then
                    table.insert(warnings, line)
                end
            end
        end

        vim.fn.setqflist({}, " ", { title = "Fehlende Doku", lines = warnings, efm = "%f:%l: %m" })
        if #warnings > 0 then
            vim.cmd("botright copen")
        end
        vim.notify(("Doku: %s/html/index.html (%d Hinweise)"):format(out, #warnings))

        if #vim.api.nvim_list_uis() > 0 then
            vim.ui.open(out .. "/html/index.html")
        end
    end))
end

vim.api.nvim_create_user_command("CppDoku", function(opts)
    generate(opts.args ~= "" and opts.args or vim.fn.expand("%:p:h"))
end, { nargs = "?", complete = "dir", desc = "Doxygen-Doku erzeugen" })

vim.keymap.set("n", "<leader>cg", "<cmd>CppDoku<CR>", { desc = "Doku erzeugen (Doxygen)" })
