# Neovim-Konfiguration

Meine Einstellungen für Neovim 0.12: Plugins über lazy.nvim, Farben Catppuccin Mocha,
eingerichtet für C/C++, Arduino, Python, Lua und Markdown. Kommentare und Doku sind auf Deutsch.

## Installieren

Erst die Pakete aus [Requirements](#requirements) installieren, dann:

```sh
git clone https://github.com/MROutake/nvim-config ~/.config/nvim
nvim
```

Beim ersten Start lädt lazy.nvim alle Plugins.

## Doku

- **[Tasten](docs/Tasten.md)**: alle Tasten, nach Gruppen zum Aufklappen
- **[Plugins](docs/Plugins.md)**: alle Plugins, nach Aufgabe sortiert, mit Links

## Die Leertaste ist der Einstieg

Fast alles beginnt mit der Leertaste, dann ein Buchstabe für die Gruppe. Drücken und kurz warten: nvim zeigt, wie es weitergeht.

```mermaid
mindmap
  root((Leader))
    s Suche
      Leader Leertaste Datei
      s g Text
      s k Tasten
    c Code
      c r umbenennen
      c a Vorschläge
      c f formatieren
    g Git
      g g lazygit
      g d Änderungen
    d Debugger
      d b Haltepunkt
      d c starten
    w Fenster
      w v teilen
    b Offene Dateien
      b j wählen
    m Markdown
      m p Vorschau
    u Einstellungen
      u u Verlauf
    Direkt
      e Dateibaum
      o Übersicht
      1 bis 5 Harpoon
```

## Brauch man fast immer

| Ich will …                        | Taste       |
| --------------------------------- | ----------- |
| eine Datei finden                 | `Leader Leertaste` |
| Text im Projekt finden            | `Leader s g`  |
| den Dateibaum sehen               | `Leader e`    |
| zur Definition springen           | `gd`        |
| eine Erklärung sehen              | `K`         |
| Git öffnen                        | `Leader g g`  |
| zwischen offenen Dateien wechseln | `Tab`       |

## Config

```mermaid
flowchart LR
  init["init.lua<br/>Start"] --> opt["config/options.lua<br/>Grundeinstellungen"]
  init --> keys["config/keymaps.lua<br/>allgemeine Tasten"]
  init --> lazy["config/lazy.lua<br/>lädt Plugins"]
  lazy --> plug["plugins/NAME.lua<br/>je Plugin eine Datei<br/>mit seinen Tasten"]
  lazy --> farbe["plugins/catppuccin.lua<br/>Farben"]
  plug --> lsp["after/lsp/<br/>Sprach-Helfer"]
```

Alles liegt in `~/.config/nvim/lua/`.

## Requirements

```sh
sudo pacman -S --needed neovim git ripgrep fd make gcc tree-sitter-cli \
  lazygit clang lua-language-server ruff stylua prettier \
  gdb python-debugpy nodejs npm wl-clipboard ttf-jetbrains-mono-nerd uv
uv tool install basedpyright
```

<details>
<summary>Paket Liste</summary>

| Paket | Wofür |
|---|---|
| `neovim` | Der Editor selbst (ich nutze 0.12) |
| `git` | Lädt die Plugins, Git-Anzeige |
| `ripgrep` | Textsuche (`Leader s g`) |
| `fd` | Dateisuche (`Leader Leertaste`) |
| `make`, `gcc` | Bauen die schnelle Suche (telescope-fzf-native) und die Sprach-Farben |
| `tree-sitter-cli` | Sprach-Farben (treesitter) |
| `lazygit` | Git-Oberfläche (`Leader g g`) |
| `clang` | C/C++: Sprach-Helfer `clangd` und Formatierer `clang-format` |
| `lua-language-server` | Sprach-Helfer für Lua |
| `ruff` | Python: Prüfen und Formatieren |
| `stylua` | Formatierer für Lua |
| `prettier` | Formatierer für JSON, YAML, Markdown, JavaScript |
| `gdb` | Debugger für C/C++ |
| `python-debugpy` | Debugger für Python |
| `nodejs`, `npm` | Markdown-Vorschau im Browser |
| `wl-clipboard` | Kopieren und Einfügen mit dem System |
| `ttf-jetbrains-mono-nerd` | Schrift mit den Symbolen |
| `uv` | Installiert `basedpyright` (Sprach-Helfer für Python, nicht in pacman) |

</details>

## Nachlesen

- [Webseite](https://neovim.io) · [Handbuch](https://neovim.io/doc/user/)
- In nvim: `:help` oder `Leader s h`, `:Tutor` zum Üben
