-- Debugger: nvim-dap mit Oberfläche. C/C++ über codelldb oder gdb, Python über debugpy.
-- codelldb wird genommen, wenn es da ist. Unter Windows nötig: mit gdb landet die
-- Programmausgabe in einem Extra-Fenster.

local is_windows = vim.fn.has("win32") == 1

local function find_codelldb()
    -- Mason-Ordner der Standard-Installation, auch wenn diese Config unter anderem Namen läuft
    local mason = vim.fn.fnamemodify(vim.fn.stdpath("data"), ":h")
        .. (is_windows and "/nvim-data" or "/nvim")
        .. "/mason/packages/codelldb/extension/adapter/codelldb"
        .. (is_windows and ".exe" or "")

    for _, path in ipairs({ vim.g.codelldb_path or "", vim.fn.exepath("codelldb"), mason }) do
        if path ~= "" and vim.uv.fs_stat(path) then
            return path
        end
    end
end

-- Tasten: { Taste, Funktion aus dap, Beschreibung }
local dap_tasten = {
    -- Programmsteuerung
    { "<leader>dc", "continue", "Debugger starten / fortsetzen" },
    { "<leader>dt", "terminate", "Debugger beenden" },
    { "<leader>dr", "run_last", "Letzte Konfiguration starten" },
    { "<leader>dp", "pause", "Programm pausieren" },

    -- Breakpoints
    { "<leader>db", "toggle_breakpoint", "Breakpoint umschalten" },
    { "<leader>dC", "clear_breakpoints", "Alle Breakpoints entfernen" },

    -- Einzelschritte
    { "<leader>di", "step_into", "Step Into" },
    { "<leader>do", "step_over", "Step Over" },
    { "<leader>dO", "step_out", "Step Out" },

    -- Klassische Debugger-Tasten
    { "<F5>", "continue", "Continue" },
    { "<F9>", "toggle_breakpoint", "Breakpoint" },
    { "<F10>", "step_over", "Step Over" },
    { "<F11>", "step_into", "Step Into" },
    { "<S-F11>", "step_out", "Step Out" },
}

local keys = {
    {
        "<leader>dB",
        function()
            require("dap").set_breakpoint(vim.fn.input("Bedingung: "))
        end,
        desc = "Bedingter Breakpoint",
    },
    {
        "<leader>dl",
        function()
            require("dap").repl.toggle()
        end,
        desc = "Debugger-Konsole",
    },

    -- Benutzeroberfläche
    {
        "<leader>du",
        function()
            require("dapui").toggle()
        end,
        desc = "Debugger-Oberfläche",
    },
    {
        "<leader>de",
        function()
            require("dapui").eval()
        end,
        mode = { "n", "v" },
        desc = "Ausdruck auswerten",
    },
}

for _, taste in ipairs(dap_tasten) do
    table.insert(keys, {
        taste[1],
        function()
            require("dap")[taste[2]]()
        end,
        desc = taste[3],
    })
end

return {
    "mfussenegger/nvim-dap",

    -- Abhängigkeiten
    dependencies = {
        "rcarriga/nvim-dap-ui",
        "nvim-neotest/nvim-nio",
        "theHamsta/nvim-dap-virtual-text",
        "mfussenegger/nvim-dap-python",
    },

    keys = keys,

    config = function()
        local dap = require("dap")
        local dapui = require("dapui")

        -- Variablenwerte im Quellcode
        require("nvim-dap-virtual-text").setup({
            enabled = true,
            highlight_changed_variables = true,
            highlight_new_as_changed = true,
            only_first_definition = true,
            commented = false,
        })

        -- Debugger-Oberfläche
        dapui.setup({
            layouts = {
                {
                    position = "left",
                    size = 40,
                    elements = {
                        { id = "scopes", size = 0.40 },
                        { id = "breakpoints", size = 0.20 },
                        { id = "stacks", size = 0.20 },
                        { id = "watches", size = 0.20 },
                    },
                },
                {
                    position = "bottom",
                    size = 12,
                    elements = {
                        { id = "repl", size = 0.50 },
                        { id = "console", size = 0.50 },
                    },
                },
            },

            floating = {
                border = "rounded",
            },
        })

        -- Oberfläche mit dem Debugger öffnen und schließen
        dap.listeners.after.event_initialized["dapui"] = function()
            dapui.open()
        end
        dap.listeners.before.event_terminated["dapui"] = function()
            dapui.close()
        end
        dap.listeners.before.event_exited["dapui"] = function()
            dapui.close()
        end

        -- Debugger-Symbole am Rand
        local sign = vim.fn.sign_define
        sign("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
        sign("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
        sign("DapBreakpointRejected", { text = "○", texthl = "DiagnosticError" })
        sign("DapStopped", { text = "▶", texthl = "DiagnosticInfo", linehl = "Visual" })

        -- GDB-Adapter (gdb spricht DAP selbst)
        dap.adapters.gdb = {
            type = "executable",
            command = "gdb",
            args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
        }

        -- codelldb-Adapter
        local codelldb = find_codelldb()
        local cpp_adapter = "gdb"

        if codelldb then
            cpp_adapter = "codelldb"
            dap.adapters.codelldb = {
                type = "server",
                port = "${port}",
                executable = {
                    command = codelldb,
                    args = { "--port", "${port}" },
                    detached = not is_windows,
                },
            }

            -- 32-Bit-Programme: Windows meldet beim Start den Lader-Haltepunkt als Ausnahme
            dap.listeners.after.event_stopped["lader_haltepunkt"] = function(session, body)
                if body.reason == "exception" and (body.description or ""):find("0x4000001f", 1, true) then
                    session:request("continue", { threadId = body.threadId }, function() end)
                end
            end
        end

        -- C++-Debug-Konfiguration
        dap.configurations.cpp = {
            {
                name = "C++ Programm starten",
                type = cpp_adapter,
                request = "launch",
                -- CMake-Projekt (build/ vorhanden): erst bauen, bei genau einem Programm nicht fragen
                program = function()
                    if vim.uv.fs_stat(vim.fn.getcwd() .. "/build/CMakeCache.txt") then
                        vim.cmd("silent! wall")
                        -- ponytail: nvim wartet beim Bauen; asynchron, falls Projekte groß werden
                        local res = vim.system({ "cmake", "--build", "build" }, { text = true }):wait()
                        if res.code ~= 0 then
                            vim.notify((res.stdout or "") .. (res.stderr or ""), vim.log.levels.ERROR)
                            return dap.ABORT
                        end
                        local programme = vim.tbl_filter(function(f)
                            return vim.fn.isdirectory(f) == 0 and vim.fn.executable(f) == 1
                        end, vim.fn.glob(vim.fn.getcwd() .. "/build/*", false, true))
                        if #programme == 1 then
                            return programme[1]
                        end
                    end
                    return vim.fn.input("Pfad zur ausführbaren Datei: ", vim.fn.getcwd() .. "/", "file")
                end,
                cwd = "${workspaceFolder}",
                stopAtBeginningOfMainSubprogram = false,
            },
        }

        -- Unit-Tests des Moduls (<leader>td), siehe lua/config/cpptest.lua
        table.insert(dap.configurations.cpp, 1, require("config.cpptest").dap_config(cpp_adapter))

        -- Gleiche Konfiguration für C
        dap.configurations.c = dap.configurations.cpp

        -- Python-Debugger: dieses Python braucht das Paket debugpy
        require("dap-python").setup(
            vim.g.debugpy_python or vim.fn.exepath(is_windows and "python" or "python3")
        )
    end,
}
