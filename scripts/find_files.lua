-- Dateiliste für telescope (nvim -l), ohne Shell, damit Windows und Linux gleich laufen.
-- Alle Dateien samt Punkt-Dateien außer den ignorierten, dazu .env-Dateien trotz .gitignore.
local seen = {}

local function fd(args)
    local cmd = vim.list_extend({ "fd", "--type", "f", "--hidden", "--exclude", ".git", "--exclude", ".cache", "--exclude", ".pio" }, args)
    local res = vim.system(cmd, { text = true }):wait()
    for line in (res.stdout or ""):gmatch("[^\r\n]+") do
        if not seen[line] then
            seen[line] = true
            io.stdout:write(line, "\n")
        end
    end
end

fd({})

local env = { "--no-ignore" }
for _, dir in ipairs({ ".pio", ".cache", ".venv", "node_modules" }) do
    vim.list_extend(env, { "--exclude", dir })
end
fd(vim.list_extend(env, { "^\\.env" }))
