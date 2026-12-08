# Plugins

Gehört zu [nvim](../README.md). Die Plugins sind nach Aufgabe sortiert. Die Tasten dazu stehen in [nvim Tasten](Tasten.md).
Verwaltet werden sie mit `:Lazy` ([lazy.nvim](https://github.com/folke/lazy.nvim)).

```mermaid
mindmap
  root((nvim))
    Optik
      catppuccin
      bufferline
      lualine
      snacks
      which-key
    Suchen und Dateien
      telescope
      neo-tree
      harpoon
      outline
    Code schreiben
      blink.cmp
      LuaSnip
      conform
      treesitter
      todo-comments
      neogen
      undotree
    Sprach-Helfer LSP
      nvim-lspconfig
    Git
      gitsigns
      lazygit
      diffview
    Debugger
      nvim-dap
    LaTeX
      vimtex
    Markdown
      render-markdown
      markdown-preview
```

## Theme

| Name       | Wofür                                    | Nachlesen                                              |
| ---------- | ---------------------------------------- | ------------------------------------------------------ |
| catppuccin | Farbschema (Mocha, dunkel) | [README](https://github.com/catppuccin/nvim) |
| bufferline | Reiter oben für offene Dateien           | [README](https://github.com/akinsho/bufferline.nvim)   |
| lualine    | Statuszeile unten                        | [README](https://github.com/nvim-lualine/lualine.nvim) |
| snacks     | QOL Anpassungen, Startseite auch bei `nvim .` | [README](https://github.com/folke/snacks.nvim)         |
| noice      | Befehlszeile und Meldungen als Fenster   | [README](https://github.com/folke/noice.nvim)          |
| which-key  | Zeigt nach `Leader` die möglichen Tasten | [README](https://github.com/folke/which-key.nvim)      |

## Suchen und Dateien

| Name      | Wofür                                    | Nachlesen                                                  |
| --------- | ---------------------------------------- | ---------------------------------------------------------- |
| telescope | Suchen nach Dateien, Text, Tasten, Hilfe | [README](https://github.com/nvim-telescope/telescope.nvim) |
| neo-tree  | Dateibaum links                          | [README](https://github.com/nvim-neo-tree/neo-tree.nvim)   |
| harpoon   | (ThePrimeagen) Schneller Buffer wechsel  | [README](https://github.com/ThePrimeagen/harpoon)          |
| outline   | Übersicht vom Hirachie                   | [README](https://github.com/hedyhli/outline.nvim)          |

## Code Formatierung 

| Name                        | Wofür                                     | Nachlesen                                                                                                    |
| --------------------------- | ----------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| blink.cmp                   | Vorschläge beim Tippen                    | [README](https://github.com/saghen/blink.cmp)                                                                |
| LuaSnip + friendly-snippets | Fertige Textbausteine                     | [LuaSnip](https://github.com/L3MON4D3/LuaSnip) · [Snippets](https://github.com/rafamadriz/friendly-snippets) |
| conform                     | Formatiert Code, auch beim Speichern      | [README](https://github.com/stevearc/conform.nvim)                                                           |
| nvim-treesitter             | Farben und Struktur für Code              | [README](https://github.com/nvim-treesitter/nvim-treesitter)                                                 |
| todo-comments               | Hebt TODO und FIXME hervor und findet sie | [README](https://github.com/folke/todo-comments.nvim)                                                        |
| neogen | Doxygen-Kommentare als Vorlage | [README](https://github.com/danymat/neogen) |
| nvim-autopairs              | Schließt Klammern und Anführungszeichen   | [README](https://github.com/windwp/nvim-autopairs)                                                           |
| undotree                    | Baum aller Änderungen zum Zurückgehen     | [README](https://github.com/mbbill/undotree)                                                                 |

## LSP

| Name           | Wofür                                 | Nachlesen                                          |
| -------------- | ------------------------------------- | -------------------------------------------------- |
| nvim-lspconfig | Verbindet nvim mit den Sprach-Helfern | [README](https://github.com/neovim/nvim-lspconfig) |

| Sprache | Helfer | Formatierer |
|---|---|---|
| C, C++, Arduino | clangd | clang-format |
| Python | basedpyright, ruff | ruff |
| Lua | lua_ls | stylua |
| LaTeX | texlab | latexindent |
| JSON, YAML, Markdown, JavaScript | | prettier |

## Git

| Name | Wofür | Nachlesen |
|---|---|---|
| gitsigns | Zeigt geänderte Zeilen am Rand | [README](https://github.com/lewis6991/gitsigns.nvim) |
| lazygit.nvim | Öffnet lazygit im Editor | [README](https://github.com/kdheepak/lazygit.nvim) |
| diffview | Änderungen und Verlauf nebeneinander | [README](https://github.com/sindrets/diffview.nvim) |

## Debugger

| Name                  | Wofür                              | Nachlesen                                                    |
| --------------------- | ---------------------------------- | ------------------------------------------------------------ |
| nvim-dap              | Der Debugger selbst                | [README](https://github.com/mfussenegger/nvim-dap)           |
| nvim-dap-ui           | Fenster mit Variablen und Aufrufen | [README](https://github.com/rcarriga/nvim-dap-ui)            |
| nvim-dap-virtual-text | Zeigt Werte direkt im Code         | [README](https://github.com/theHamsta/nvim-dap-virtual-text) |
| nvim-dap-python       | Debuggen von Python                | [README](https://github.com/mfussenegger/nvim-dap-python)    |

## LaTeX

| Name | Wofür | Nachlesen |
|---|---|---|
| vimtex | Baut die PDF beim Speichern, springt zwischen Text und PDF | [README](https://github.com/lervag/vimtex) |

## Markdown

| Name | Wofür | Nachlesen |
|---|---|---|
| render-markdown | Markdown hübsch im Editor | [README](https://github.com/MeanderingProgrammer/render-markdown.nvim) |
| markdown-preview | Vorschau im Browser | [README](https://github.com/iamcco/markdown-preview.nvim) |

<details>
<summary>Requirements</summary>

Diese Teile brauchen andere Plugins im Hintergrund.

| Name | Wofür | Nachlesen |
|---|---|---|
| lazy.nvim | Lädt und aktualisiert alle Plugins | [README](https://github.com/folke/lazy.nvim) |
| telescope-fzf-native | Macht die Suche schneller | [README](https://github.com/nvim-telescope/telescope-fzf-native.nvim) |
| telescope-ui-select | Auswahllisten über Telescope | [README](https://github.com/nvim-telescope/telescope-ui-select.nvim) |
| nvim-window-picker | Fenster wählen beim Öffnen aus dem Dateibaum | [README](https://github.com/s1n7ax/nvim-window-picker) |
| vim-bbye | Schließt eine Datei, ohne das Fenster zu schließen | [README](https://github.com/moll/vim-bbye) |
| plenary, nui, devicons, nio | Hilfsteile und Symbole | [plenary](https://github.com/nvim-lua/plenary.nvim) · [nui](https://github.com/MunifTanjim/nui.nvim) · [devicons](https://github.com/nvim-tree/nvim-web-devicons) · [nio](https://github.com/nvim-neotest/nvim-nio) |

</details>
