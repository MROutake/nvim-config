-- Betriebssystem erkennen
local is_windows = vim.fn.has("win32") == 1
local home = vim.fn.expand("~")

-- Vertrauenswürdige Cross-Compiler
local query_drivers = {}

if is_windows then

    -- Xilinx Vitis
    query_drivers = {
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
