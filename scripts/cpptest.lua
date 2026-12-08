-- C++-Unit-Tests mit CppUTest und CMake, gleich unter Windows und Linux.
--   nvim -l cpptest.lua [Ordner]                 alle Tests bauen und ausführen
--   nvim -l cpptest.lua [Ordner] Gruppe.Test     genau einen Test
--   nvim -l cpptest.lua [Ordner] --exe           nur bauen, Pfad der Test-Datei ausgeben
--   nvim -l cpptest.lua [Ordner] --list          nur bauen, Testnamen ausgeben
--   nvim -l cpptest.lua [Ordner] --init          tests/ in diesem Modulordner anlegen
--   nvim -l cpptest.lua [Ordner] --clean         tests/build löschen
-- Umgebungsvariablen (nur Windows, 32-Bit-Build): CPPTEST_GCC_DIR, CPPUTEST_DIR

local is_windows = vim.fn.has("win32") == 1

local function fail(msg)
    io.stderr:write(msg, "\n")
    os.exit(1)
end

local function exists(path)
    return vim.uv.fs_stat(path) ~= nil
end

local dir, mode, name = ".", "run", nil
for i, a in ipairs(arg) do
    if a:match("^%-%-") then
        mode = a:sub(3)
    elseif i == 1 then
        dir = a
    else
        name = a
    end
end
dir = vim.fs.normalize(vim.fn.fnamemodify(dir, ":p")):gsub("/$", "")

-- Ordner "tests" mit CMakeLists.txt, vom Startordner nach oben gesucht
local function find_tests()
    local candidates = { dir }
    for parent in vim.fs.parents(dir) do
        table.insert(candidates, parent)
    end
    for _, p in ipairs(candidates) do
        if vim.fs.basename(p) == "tests" and exists(p .. "/CMakeLists.txt") then
            return p
        end
        if exists(p .. "/tests/CMakeLists.txt") then
            return p .. "/tests"
        end
    end
    -- sonst darunter suchen, z. B. vom Repo-Ordner aus
    local found = {}
    local skip = function(d)
        local n = vim.fs.basename(d)
        return n ~= "build" and n ~= ".git"
    end
    for rel, kind in vim.fs.dir(dir, { depth = 8, skip = skip }) do
        if kind == "file" and ("/" .. rel):match("/tests/CMakeLists%.txt$") then
            table.insert(found, vim.fs.dirname(dir .. "/" .. rel))
        end
    end
    if #found == 1 then
        return found[1]
    end
    if #found > 1 then
        fail("Mehrere tests-Ordner, bitte einen Modulordner angeben:\n  " .. table.concat(found, "\n  "))
    end
    fail("Kein tests-Ordner mit CMakeLists.txt gefunden (ab " .. dir .. "). Anlegen: :CppTestInit")
end

-- Windows: 32-Bit-g++ samt passendem CppUTest, wenn beide Ordner da sind. Sonst Compiler aus dem PATH.
local gcc32, cpputest32
if is_windows then
    gcc32 = os.getenv("CPPTEST_GCC_DIR") or "C:/portable/mingw32/bin"
    cpputest32 = os.getenv("CPPUTEST_DIR") or "C:/portable/cpputest32"
    if not (exists(gcc32 .. "/g++.exe") and exists(cpputest32 .. "/lib/libCppUTest.a")) then
        gcc32 = nil
    end
end

-- Programm ausführen, Ausgabe nur bei Fehler zeigen
local function must(cmd, env, what)
    local ok, res = pcall(function()
        return vim.system(cmd, { text = true, env = env }):wait()
    end)
    if not ok then
        fail(what .. ": " .. tostring(res))
    end
    if res.code ~= 0 then
        fail((res.stdout or "") .. (res.stderr or "") .. "\n" .. what .. " fehlgeschlagen.")
    end
end

local function build(tests)
    local out = tests .. "/build"
    local cfg = { "cmake", "-S", tests, "-B", out }
    if vim.fn.executable("ninja") == 1 then
        vim.list_extend(cfg, { "-G", "Ninja" })
    end

    local env
    if gcc32 then
        env = { PATH = gcc32 .. ";" .. os.getenv("PATH") }
        vim.list_extend(cfg, {
            "-DCMAKE_C_COMPILER=" .. gcc32 .. "/gcc.exe",
            "-DCMAKE_CXX_COMPILER=" .. gcc32 .. "/g++.exe",
            "-DCMAKE_PREFIX_PATH=" .. cpputest32,
            "-DCMAKE_EXE_LINKER_FLAGS=-static",
        })
    end

    if exists(out .. "/CMakeCache.txt") and gcc32 then
        local cache = table.concat(vim.fn.readfile(out .. "/CMakeCache.txt"), "\n")
        local used = cache:match("CMAKE_CXX_COMPILER:%u+=([^\n]+)")
        if used and used:lower() ~= (gcc32 .. "/g++.exe"):lower() then
            io.stderr:write("Compiler gewechselt, " .. out .. " wird neu angelegt.\n")
            vim.fn.delete(out, "rf")
        end
    end

    if not (exists(out .. "/build.ninja") or exists(out .. "/Makefile")) then
        must(cfg, env, "cmake-Konfiguration")
    end
    must({ "cmake", "--build", out }, env, "Build der Tests")

    -- die Test-Datei liegt direkt in build/
    for file, kind in vim.fs.dir(out) do
        local path = out .. "/" .. file
        local is_exe
        if is_windows then
            is_exe = file:match("%.exe$") ~= nil
        else
            is_exe = vim.fn.executable(path) == 1
        end
        if kind == "file" and is_exe then
            return path
        end
    end
    fail("Keine Test-Datei in " .. out)
end

local function write(path, lines)
    vim.fn.writefile(lines, path)
end

-- tests/ anlegen. Ein vorhandener Ordner wird nie überschrieben.
local function init()
    local base = vim.fs.basename(dir)
    if base == "tests" or base == "build" then
        fail("Im Modulordner aufrufen, nicht in tests/ oder build/.")
    end
    local tests = dir .. "/tests"
    if exists(tests) then
        fail(tests .. " gibt es schon, nichts geändert.")
    end

    local id = base:gsub("%W", "_")
    local exe = id:lower() .. "_tests"
    local test_file = "tests_" .. id:lower() .. ".cpp"
    local sources, includes, seen = {}, { ".." }, {}

    local skip = function(d)
        local n = vim.fs.basename(d)
        return n ~= "tests" and n ~= "build"
    end
    for rel, kind in vim.fs.dir(dir, { depth = 10, skip = skip }) do
        if kind == "file" and not (rel:match("^tests/") or rel:match("^build/")) then
            if rel:match("%.cpp$") then
                table.insert(sources, "  ../" .. rel)
            elseif rel:match("%.hpp$") or rel:match("%.h$") then
                local sub = vim.fs.dirname(rel)
                if sub ~= "." and not seen[sub] then
                    seen[sub] = true
                    table.insert(includes, "../" .. sub)
                end
            end
        end
    end
    table.sort(sources)

    local cmake = {
        "# Unit-Tests für " .. base .. " (CppUTest)",
        "# Neue Code-Datei: unter add_executable als ../<pfad>.cpp eintragen",
        "cmake_minimum_required(VERSION 3.20)",
        "project(" .. id .. "Tests CXX)",
        "",
        "set(CMAKE_CXX_STANDARD 20)",
        "set(CMAKE_CXX_STANDARD_REQUIRED ON)",
        "set(CMAKE_EXPORT_COMPILE_COMMANDS ON)",
        "if(NOT CMAKE_BUILD_TYPE)",
        "  set(CMAKE_BUILD_TYPE Debug)",
        "endif()",
        "",
        "find_package(CppUTest REQUIRED)",
        "",
        "add_executable(" .. exe,
        "  AllTests.cpp",
        "  " .. test_file,
    }
    vim.list_extend(cmake, sources)
    vim.list_extend(cmake, {
        ")",
        "target_include_directories(" .. exe .. " PRIVATE " .. table.concat(includes, " ") .. ")",
        "target_compile_definitions(" .. exe .. " PRIVATE UNIT_TESTING=1)",
        "target_compile_options(" .. exe .. " PRIVATE -Wall -Wextra -Werror)",
        "target_link_libraries(" .. exe .. " PRIVATE CppUTest CppUTestExt)",
    })

    vim.fn.mkdir(tests)
    write(tests .. "/CMakeLists.txt", cmake)
    write(tests .. "/AllTests.cpp", {
        "#include <CppUTest/CommandLineTestRunner.h>",
        "",
        "int main(int argc, char **argv)",
        "{",
        "  return CommandLineTestRunner::RunAllTests(argc, argv);",
        "}",
    })
    write(tests .. "/" .. test_file, {
        "#include <CppUTest/TestHarness.h>",
        "",
        "TEST_GROUP (" .. id .. ")",
        "{",
        "};",
        "",
        "TEST(" .. id .. ", FirstTest)",
        "{",
        "  FAIL(\"Ersten Test schreiben\");",
        "}",
    })
    -- clangd liest in tests/ die Compile-Befehle des Test-Builds
    local clangd = { "CompileFlags:", "  CompilationDatabase: build" }
    if gcc32 then
        table.insert(clangd, "  Compiler: " .. gcc32 .. "/g++.exe")
        -- ohne Ziel findet clangd die Header nicht: --query-driver scheitert an den 64-Bit-DLLs im PATH
        vim.list_extend(clangd, { "  Add:", "    - --target=i686-w64-mingw32" })
    end
    vim.list_extend(clangd, { "  Remove:", "    - --target=*" })
    write(tests .. "/.clangd", clangd)

    print("Angelegt: " .. tests)
end

if mode == "init" then
    init()
elseif mode == "clean" then
    local out = find_tests() .. "/build"
    vim.fn.delete(out, "rf")
    print("Gelöscht: " .. out)
else
    local exe = build(find_tests())
    if mode == "exe" then
        io.stdout:write(exe, "\n")
    elseif mode == "list" then
        local res = vim.system({ exe, "-ln" }, { text = true }):wait()
        for test in (res.stdout or ""):gmatch("%S+") do
            io.stdout:write(test, "\n")
        end
    else
        local cmd = { exe, "-v", "-c" }
        if name then
            local group, test = name:match("^([^.]+)%.(.+)$")
            if not group then
                fail("Testname als Gruppe.Test angeben.")
            end
            vim.list_extend(cmd, { "-sg", group, "-sn", test })
        end
        local res = vim.system(cmd, {
            stdout = function(_, data)
                if data then
                    io.stdout:write(data)
                end
            end,
            stderr = function(_, data)
                if data then
                    io.stderr:write(data)
                end
            end,
        }):wait()
        os.exit(res.code)
    end
end
