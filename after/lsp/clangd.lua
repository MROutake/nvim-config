-- Betriebssystem erkennen
local is_windows = vim.fn.has("win32") == 1
local home = vim.fs.normalize("~") -- mit "/", auch unter Windows

-- Vertrauenswürdige Cross-Compiler
local query_drivers = {}

if is_windows then

    query_drivers = {
        -- PC-Compiler (MSYS2, 32-Bit-g++ der Unit-Tests)
        "C:/msys64/mingw64/bin/*",
        "C:/portable/mingw32/bin/*",

        -- PlatformIO und Arduino IDE. Fehlt der Compiler hier, findet clangd die Arduino-Bibliotheken nicht.
        home .. "/.platformio/packages/toolchain-*/bin/*-gcc.exe",
        home .. "/.platformio/packages/toolchain-*/bin/*-g++.exe",
        home .. "/AppData/Local/Arduino15/packages/**/bin/*-g*.exe",

        -- Xilinx Vitis
        "C:/Xilinx/Vitis/**/bin/armr5-none-eabi-g++.exe",
        "C:/Xilinx/Vitis/**/bin/armr5-none-eabi-gcc.exe",
        "C:/Xilinx/Vitis/**/bin/armr5-none-eabi-g++.EXE",
        "C:/Xilinx/Vitis/**/bin/armr5-none-eabi-gcc.EXE",
    }

else

    query_drivers = {
        -- PlatformIO
        home .. "/.platformio/packages/toolchain-*/bin/*-gcc",
        home .. "/.platformio/packages/toolchain-*/bin/*-g++",

        -- Arduino
        home .. "/.arduino15/packages/**/bin/*-gcc",
        home .. "/.arduino15/packages/**/bin/*-g++",

        -- PC-Compiler
        "/usr/bin/gcc",
        "/usr/bin/g++",

        -- ARM Embedded
        "/usr/bin/arm-none-eabi-gcc",
        "/usr/bin/arm-none-eabi-g++",
    }

end

return {
    -- Startparameter
    cmd = {
        "clangd",

        -- Projektanalyse
        "--background-index",           -- Projekt indexieren
        "--clang-tidy",                 -- Statische Codeanalyse

        -- Autovervollständigung
        "--completion-style=detailed",  -- Detaillierte Vorschläge
        "--header-insertion=iwyu",      -- Benötigte Includes ergänzen

        -- Formatierung
        "--fallback-style=LLVM",        -- Standard ohne .clang-format

        -- Performance
        "--pch-storage=disk",           -- RAM-Verbrauch reduzieren
        "-j=4",                         -- Anzahl der Analyse-Threads

        -- Cross-Compiler
        "--query-driver=" .. table.concat(query_drivers, ","),
    },

    -- Eine clangd-Instanz je Git-Repo. Mit dem Standard (.clangd als Marker) bekommt tests/ eine eigene Wurzel
    -- und damit eine zweite Instanz mit anderem Index.
    root_dir = function(bufnr, on_dir)
        local file = vim.api.nvim_buf_get_name(bufnr)
        on_dir(vim.fs.root(file, ".git") or vim.fs.root(file, { "compile_commands.json", ".clangd" }))
    end,

    -- Unterstützte Dateitypen
    filetypes = {
        "c",
        "cpp",
    },

    -- Initialisierung
    init_options = {
        usePlaceholders = true,         -- Parameterplatzhalter
        completeUnimported = true,      -- Nicht eingebundene Symbole
        clangdFileStatus = true,        -- Status der Codeanalyse
    },
}
