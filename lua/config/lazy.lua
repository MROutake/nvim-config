-- Define installation path
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

-- Install lazy.nvim if not installed
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local output = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        "https://github.com/folke/lazy.nvim.git",
        lazypath,
    })

    if vim.v.shell_error ~= 0 then
        error("Failed to install lazy.nvim:\n" .. output)
    end
end

-- Add lazy.nvim to runtimepath
vim.opt.rtp:prepend(lazypath)

-- Initialize lazy.nvim
-- Plugin werden aus dem Plugins Ordner erkannt 
require("lazy").setup({
    spec = {
        { import = "plugins" },
    },
    -- Lockfile ins beschreibbare State-Verzeichnis: die Config ist im Container nur lesbar eingehaengt
    lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
})
