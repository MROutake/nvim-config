-- Doxygen-Kommentare. Doku daraus erzeugen: <leader>cg (lua/config/cppdoku.lua).
--   <leader>cn  Kommentar für Funktion oder Klasse unter dem Cursor
--   <leader>cD  Dateikopf (Cursor in Zeile 1)
--   <leader>cv  "///<" hinter Variable, Konstante oder enum-Wert (C/C++)
-- Ausfüllen: Tab springt zum nächsten Feld.
-- Autor kommt aus der Git-Einstellung. Copyright-Zeile je Rechner in lua/config/local.lua:
--   vim.g.doxygen_copyright = "Copyright (c) %Y, Firma"
--   vim.g.doxygen_author = "Name (mail@example.com)"

local function git_config(key)
    local res = vim.system({ "git", "config", key }, { text = true }):wait()
    return vim.trim(res.stdout or "")
end

local function author()
    if vim.g.doxygen_author then
        return vim.g.doxygen_author
    end
    local name, mail = git_config("user.name"), git_config("user.email")
    return mail ~= "" and (name .. " (" .. mail .. ")") or name
end

local function template()
    -- erst hier: neogen.types gibt es beim Start noch nicht
    local item = require("neogen.types.template").item
    local file = { no_results = true, type = { "file" } }
    local plain = { no_results = true, type = { "func" } } -- Funktion ohne Parameter
    local full = { type = { "func" } }
    local class = { type = { "class" } }
    local stars = " * " .. string.rep("*", 70)

    local lines = {
        { nil, "/**", file },
        { nil, stars, file },
        { nil, " * \\file", file },
        { nil, " *", file },
        { nil, " * \\brief $1", file },
        { nil, " *", file },
    }
    if vim.g.doxygen_copyright then
        table.insert(lines, { nil, " * \\copyright " .. os.date(vim.g.doxygen_copyright), file })
        table.insert(lines, { nil, " *", file })
    end

    vim.list_extend(lines, {
        { nil, " * \\author " .. author(), file },
        { nil, " *", file },
        { nil, stars, file },
        { nil, " */", file },
        { nil, "", file },

        { nil, "/**", class },
        { nil, " * \\brief $1", class },
        { nil, " */", class },

        { nil, "/**", plain },
        { nil, " * \\brief $1", plain },
        { nil, " */", plain },

        { nil, "/**", full },
        { nil, " * \\brief $1", full },
        { nil, " *", full },
        { item.Tparam, " * \\tparam %s $1" },
        { item.Parameter, " * \\param %s $1" },
        { item.Return, " * \\return $1" },
        { nil, " */", full },
    })

    return { annotation_convention = "projekt", projekt = lines }
end

return {
    "danymat/neogen",
    dependencies = { "nvim-treesitter/nvim-treesitter", "L3MON4D3/LuaSnip" },

    cmd = { "Neogen" },

    keys = {
        {
            "<leader>cn",
            function()
                require("neogen").generate()
            end,
            desc = "Doku-Kommentar",
        },
        {
            "<leader>cD",
            function()
                require("neogen").generate({ type = "file" })
            end,
            desc = "Dateikopf (Doxygen)",
        },
        -- Ohne Neogen: das kommentiert in der Einrückung das ganze Struct
        {
            "<leader>cv",
            function()
                local line = vim.api.nvim_get_current_line():gsub("%s+$", "")
                if not line:find("//", 1, true) then
                    vim.api.nvim_set_current_line(line .. " ///< ")
                end
                vim.cmd("startinsert!")
            end,
            ft = { "c", "cpp" },
            desc = "Variable kommentieren (///<)",
        },
    },

    opts = function()
        local doxygen = template()
        return {
            snippet_engine = "luasnip",
            languages = {
                c = { template = doxygen },
                cpp = { template = doxygen },
            },
        }
    end,
}
