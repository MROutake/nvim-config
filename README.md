# Neovim-Konfiguration

## Installieren

Erst die Pakete aus [Requirements](#requirements) installieren, dann:

```sh
git clone https://github.com/MROutake/nvim-config ~/.config/nvim
nvim
```

Beim ersten Start lädt lazy.nvim alle Plugins.
Danach `:Lazy restore`, damit es genau die Versionen aus `lazy-lock.json` sind.

Die kleinen Hilfsskripte verlinken (`latex-neu` und `fenster-nav`):

```sh
mkdir -p ~/.local/bin && ln -s ~/.config/nvim/bin/* ~/.local/bin/
```

`~/.local/bin` muss im `PATH` stehen. Notebooks, LaTeX und PlatformIO sind eigene Pakete weiter unten, du brauchst nur, was du nutzt.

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
    n Notebook
      n n Zelle ausführen
      n m neue Zelle
    l LaTeX
      l l PDF bauen
      l z Quelle einfügen
    p PlatformIO
      p b bauen
      p u flashen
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

## Notebooks ohne Browser

`nvim analyse.ipynb` öffnet das Notebook als Python-Datei mit `# %%`-Zellen. **Alt+Enter** führt die Zelle aus, rechts daneben erscheinen Text, Tabellen, Plots und Markdown mit Formeln. Geht in tmux und ohne, braucht aber kitty.

## LaTeX mit Zotero

`latex-neu masterarbeit` legt eine Arbeit nach der Vorlage des IFTE (TU Dresden) an. Beim ersten Mal holt der Befehl die Vorlage von der Uni und passt sie an (`latex/vorlage.patch`). `Leader l l` baut die PDF bei jedem Speichern, `Leader l z` fügt eine Quelle aus einer Zotero-Sammlung ein: `\cite{LIE24}` wird zu `[LIE24]`.

<details>
<summary>Zotero einmalig einrichten</summary>

1. In Zotero das Plugin [Better BibTeX](https://retorque.re/zotero-better-bibtex/installation/) installieren.
2. Einstellungen → Better BibTeX → Formel für den Zitierschlüssel:
   `(auth(3) || title.substring(1, 3)).upper + shortyear`
3. Einstellungen → Erweitert → Konfiguration bearbeiten: `extensions.zotero.translators.better-bibtex.exportTitleCase` auf `false`, sonst werden deutsche Titel falsch großgeschrieben.

Zotero muss offen sein, wenn du eine Quelle einfügst.

</details>

## Config

```mermaid
flowchart LR
  init["init.lua<br/>Start"] --> opt["config/options.lua<br/>Grundeinstellungen"]
  init --> keys["config/keymaps.lua<br/>allgemeine Tasten"]
  init --> extra["config/platformio.lua, notebook.lua, latex.lua<br/>eigene Erweiterungen"]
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

Zusätzlich, je nachdem was du nutzt:

```sh
# Notebooks (Alt+Enter)
sudo pacman -S --needed kitty tmux imagemagick python-rich tectonic poppler

# LaTeX und Zotero (gut 2 GB, vor allem Schriften)
sudo pacman -S --needed texlive-basic texlive-latex texlive-latexrecommended \
  texlive-latexextra texlive-fontsrecommended texlive-fontsextra texlive-langgerman \
  texlive-bibtexextra texlive-mathscience texlive-binextra texlive-plaingeneric \
  biber texlab zathura zathura-pdf-mupdf perl-yaml-tiny perl-file-homedir curl zotero

# PlatformIO (ESP32, Arduino)
uv tool install platformio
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
| `uv` | Installiert `basedpyright` (Sprach-Helfer für Python, nicht in pacman), startet Notebooks und jupytext |
| `kitty` | Terminal, das Plots und Bilder anzeigen kann |
| `tmux` | Ausgabe der Notebooks neben dem Code |
| `imagemagick` | Verkleinert Bilder in Markdown-Zellen |
| `python-rich` | Formatiert Markdown-Zellen |
| `tectonic`, `poppler` | Zeichnen Matrizen und mehrzeilige Formeln in Notebooks |
| `texlive-…`, `biber` | Bauen die PDF mit Literaturverzeichnis |
| `texlab` | Sprach-Helfer für LaTeX |
| `zathura`, `zathura-pdf-mupdf` | PDF neben Neovim, mit Vim-Tasten |
| `perl-yaml-tiny`, `perl-file-homedir` | Braucht der LaTeX-Formatierer `latexindent` |
| `zotero`, `curl` | Quellen einfügen |
| `platformio` | Bauen und Flashen von Mikrocontrollern |

</details>

## Nachlesen

- [Webseite](https://neovim.io) · [Handbuch](https://neovim.io/doc/user/)
- In nvim: `:help` oder `Leader s h`, `:Tutor` zum Üben
