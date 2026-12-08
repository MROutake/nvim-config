# Neovim-Konfiguration

## Installieren

Dieselbe Config läuft unter Linux und Windows. Erst die Pakete aus [Requirements](#requirements) installieren.

Linux:

```sh
git clone https://github.com/MROutake/nvim-config ~/.config/nvim
nvim
```

Windows (PowerShell 7):

```powershell
git clone https://github.com/MROutake/nvim-config "$env:LOCALAPPDATA\nvim"
nvim
```

Parallel zu einer vorhandenen Config: in den Ordner `nvim-neu` statt `nvim` klonen und mit `$env:NVIM_APPNAME='nvim-neu'; nvim` (Linux: `NVIM_APPNAME=nvim-neu nvim`) starten.

### Angaben je Rechner

`lua/config/local.lua` (nicht in Git, darf fehlen):

```lua
vim.g.doxygen_copyright = "Copyright (c) %Y, Firma" -- ohne Angabe: keine Copyright-Zeile
vim.g.doxygen_author = "Name (mail@example.com)"    -- ohne Angabe: aus der Git-Einstellung
vim.g.codelldb_path = "/pfad/zu/codelldb"           -- nur wenn codelldb nicht im PATH ist
vim.g.debugpy_python = "/pfad/zu/python"            -- Python mit dem Paket debugpy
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

## Tests und Doku (C++)

| Ich will …                        | Taste / Befehl |
| --------------------------------- | -------------- |
| `tests/` in einem Modul anlegen   | `:CppTestInit` |
| alle Tests / einen Test           | `Leader t t` / `Leader t r` |
| Tests debuggen                    | `Leader t d` |
| Doku-Kommentar einfügen           | `Leader c n` |
| Doku erzeugen                     | `Leader c g` |

Tests ohne nvim-Oberfläche: `nvim -l <config>/scripts/cpptest.lua <Modulordner>`.

Windows: liegen `C:\portable\mingw32` (32-Bit-g++) und `C:\portable\cpputest32` vor, wird damit in 32 Bit gebaut (andere Orte: `CPPTEST_GCC_DIR`, `CPPUTEST_DIR`). Sonst nimmt cmake den Compiler aus dem PATH.

## Requirements

### Linux (Arch)

```sh
sudo pacman -S --needed neovim git ripgrep fd make gcc tree-sitter-cli \
  lazygit clang lua-language-server ruff stylua prettier \
  gdb python-debugpy nodejs npm wl-clipboard ttf-jetbrains-mono-nerd uv \
  cmake ninja doxygen
uv tool install basedpyright
```

Für die Tests zusätzlich CppUTest (nicht in den pacman-Paketen oben, z. B. aus dem AUR: `cpputest`).

### Windows

```powershell
$ids = 'Microsoft.PowerShell', 'Git.Git', 'Neovim.Neovim', 'BurntSushi.ripgrep.MSVC', 'sharkdp.fd',
       'JesseDuffield.lazygit', 'tree-sitter.tree-sitter-cli', 'LuaLS.lua-language-server',
       'OpenJS.NodeJS.24', 'astral-sh.uv', 'MSYS2.MSYS2'
foreach ($id in $ids) { winget install --id $id --exact }
uv tool install basedpyright
uv tool install ruff
npm install -g prettier @johnnymorganz/stylua-bin
```

In MSYS2:

```sh
pacman -S --needed mingw-w64-x86_64-{gcc,clang,clang-tools-extra,cmake,ninja,gdb,doxygen,cpputest}
```

`C:\msys64\mingw64\bin` gehört in den PATH. Als C++-Debugger wird [codelldb](https://github.com/vadimcn/codelldb/releases) genommen, wenn es gefunden wird (`gdb` schreibt unter Windows die Programmausgabe in ein Extra-Fenster). Dazu eine Nerd-Font im Terminal einstellen.

Bekannt: bei 32-Bit-Programmen zeigt codelldb Funktionsparameter teils falsch an.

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
