-- Klammern und Anführungszeichen automatisch schließen. Tippt man die schließende Klammer
-- selbst, springt der Cursor über die schon vorhandene (kein doppeltes ")").
return {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
        check_ts = true, -- Treesitter: in Strings und Kommentaren nicht schließen
    },
}
