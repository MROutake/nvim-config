-- Debugger: nvim-dap mit Oberfläche. C/C++ über gdb, Python über debugpy.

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

        -- C++-Debug-Konfiguration
        dap.configurations.cpp = {
            {
                name = "C++ Programm starten",
                type = "gdb",
                request = "launch",
                program = function()
                    return vim.fn.input("Pfad zur ausführbaren Datei: ", vim.fn.getcwd() .. "/", "file")
                end,
                cwd = "${workspaceFolder}",
                stopAtBeginningOfMainSubprogram = false,
            },
        }

        -- Gleiche Konfiguration für C
        dap.configurations.c = dap.configurations.cpp

        -- Python-Debugger
        require("dap-python").setup("/usr/bin/python3")
    end,
}
