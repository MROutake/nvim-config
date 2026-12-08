# Tasten

Gehört zu [nvim](../README.md). Vergessen? In nvim `Leader` drücken und warten.

<details>
<summary>Allgemein</summary>

| Taste | Was passiert |
|---|---|
| `Strg+s` | Speichern |
| `Leader s n` | Speichern ohne Formatieren |
| `Esc` | Suchmarkierung weg |
| `x` | Zeichen löschen, ohne es zu kopieren |
| `Strg+d` / `Strg+u` | Halbe Seite runter / hoch |
| `<` / `>` (markiert) | Einrücken, Auswahl bleibt |


</details>

<details>
<summary>Fenster und offene Dateien</summary>

| Taste | Was passiert |
|---|---|
| `Leader v` oder `Leader w v` | Fenster senkrecht teilen |
| `Leader w h` | Fenster waagerecht teilen |
| `Leader x s` | Fenster schließen |
| `Strg+h/j/k/l` | Ins Fenster links/unten/oben/rechts |
| Pfeiltasten | Fenstergröße ändern |
| `Tab` / `Umschalt+Tab` | Nächste / vorige offene Datei |
| `Leader x` | Offene Datei schließen |
| `Leader b j` | Offene Datei per Buchstabe wählen |
| `Leader b h` / `Leader b l` | Reiter nach links / rechts schieben |
| `Leader e` | Dateibaum an/aus |
| `Leader o` | Übersicht der Funktionen (Outline) |

</details>

<details>
<summary>Dateibaum (neo-tree)</summary>

Öffnen mit `Leader e`. Die Tasten gelten nur, wenn der Cursor im Dateibaum steht.

| Taste | Was passiert |
|---|---|
| `l` oder `Enter` | Datei öffnen, Ordner aufklappen |
| `h` | Ordner zuklappen |
| `w` | Datei öffnen und vorher das Zielfenster wählen |
| `s` / `S` | In neuem Fenster daneben / darunter öffnen |
| `P` | Vorschau an/aus |
| `a` | Neue Datei (mit `/` am Ende: neuer Ordner) |
| `r` | Umbenennen |
| `d` | Löschen |
| `c` / `m` | Kopieren / verschieben (fragt nach dem Ziel) |
| `y` / `x` / `p` | Kopieren / ausschneiden / einfügen |
| `H` | Versteckte Dateien an/aus |
| `/` | Im Baum filtern |
| `R` | Neu laden |
| `Rücktaste` | Einen Ordner nach oben |
| `.` | Diesen Ordner zur Wurzel machen |
| `q` | Baum schließen |
| `?` | Alle Tasten des Baums zeigen |

`l`, `h` und `w` habe ich selbst gesetzt, der Rest ist Standard von neo-tree.

</details>

<details>
<summary>Harpoon </summary>

| Taste | Was passiert |
|---|---|
| `Leader H` | Datei markieren |
| `Leader h` | Liste zeigen |
| `Leader 1` … `Leader 5` | Zur Datei 1 bis 5 |
| In der Liste: `d` | Eintrag löschen |
| In der Liste: `m` / `M` | Nach unten / oben schieben |
| In der Liste: `u` / `U` | Ganz nach oben / unten |

</details>

<details>
<summary>Suche (`Leader s`)</summary>

| Taste | Was passiert |
|---|---|
| `Leader Leertaste` oder `Leader s f` | Datei nach Namen |
| `Leader s F` | Alle Dateien, auch versteckte |
| `Leader s o` | Zuletzt geöffnet |
| `Leader s g` | Text im Projekt |
| `Leader s w` | Wort unter dem Cursor |
| `Leader /` | In dieser Datei |
| `Leader s /` | In allen offenen Dateien |
| `Leader s b` | Offene Dateien |
| `Leader s r` | Letzte Suche noch einmal |
| `Leader s x` / `Leader s X` | TODOs / nur offene Aufgaben |
| `Leader s d` | Fehler und Warnungen |
| `Leader s m` / `Leader s S` | Funktionen der Datei / des Projekts |
| `Leader s t` | Typdefinition |
| `Leader s h` | Hilfe von nvim |
| `Leader s k` | Alle Tasten |
| `Leader s s` | Alle Sucharten |
| In der Suche: `Strg+j` / `Strg+k` | Runter / hoch |

</details>

<details>
<summary>Code </summary>

| Taste | Was passiert |
|---|---|
| `gd` / `gD` | Zur Definition / Deklaration |
| `gr` | Wo wird das benutzt |
| `gi` | Implementierungen |
| `K` | Erklärung anzeigen |
| `Leader c s` | Parameter der Funktion zeigen |
| `Leader c r` | Umbenennen |
| `Leader c a` | Vorschläge (Code-Aktionen) |
| `Leader c f` | Formatieren |
| `Leader c d` | Fehler in dieser Zeile zeigen |
| `[d` / `]d` | Voriger / nächster Fehler |
| `Leader c h` | Typ-Hinweise an/aus |
| `Leader c o` | Zwischen `.h` und `.cpp` wechseln (nur C/C++) |
| `[t` / `]t` | Voriges / nächstes TODO |

</details>

<details>
<summary>Autocompletation</summary>

| Taste | Was passiert |
|---|---|
| `Strg+j` / `Strg+k` | Nächster / voriger Vorschlag |
| `Enter` | Annehmen |
| `Strg+Leertaste` | Vorschläge oder Erklärung zeigen |
| `Strg+e` | Abbrechen |
| `Strg+u` / `Strg+d` | In der Erklärung blättern |

</details>

<details>
<summary>Git (`Leader g`)</summary>

| Taste | Was passiert |
|---|---|
| `Leader g g` | lazygit öffnen |
| `Leader g f` | lazygit für diese Datei |
| `Leader g l` | Verlauf dieser Datei in lazygit |
| `Leader g d` / `Leader g c` | Alle Änderungen zeigen / schließen |
| `Leader g y` / `Leader g Y` | Verlauf der Datei / des Repos |
| `[h` / `]h` | Vorige / nächste geänderte Stelle |
| `Leader g h p` | Änderung ansehen |
| `Leader g h s` / `Leader g h r` | Änderung vormerken / zurücknehmen |
| `Leader g h S` / `Leader g h R` | Ganze Datei vormerken / zurücksetzen |
| `Leader g h b` / `Leader g h t` | Wer hat die Zeile geändert / dauerhaft anzeigen |
| `Leader g h d` | Datei mit dem letzten Stand vergleichen |

</details>

<details>
<summary>Debugger (`Leader d`)</summary>

| Taste | Was passiert |
|---|---|
| `F5` oder `Leader d c` | Starten / weiterlaufen |
| `F9` oder `Leader d b` | Haltepunkt an/aus |
| `F10` oder `Leader d o` | Einen Schritt weiter |
| `F11` oder `Leader d i` | In die Funktion hinein |
| `Umschalt+F11` oder `Leader d O` | Aus der Funktion heraus |
| `Leader d B` | Haltepunkt mit Bedingung |
| `Leader d C` | Alle Haltepunkte löschen |
| `Leader d p` / `Leader d t` | Anhalten / beenden |
| `Leader d r` | Letzten Lauf wiederholen |
| `Leader d u` | Debugger-Fenster an/aus |
| `Leader d e` | Ausdruck auswerten |
| `Leader d l` | Konsole |

</details>

<details>
<summary>Tests (`Leader t`, nur C/C++)</summary>

| Taste | Was passiert |
|---|---|
| `Leader t t` | Alle Tests bauen und ausführen |
| `Leader t r` | Einen Test wählen |
| `Leader t l` | Letzten Lauf wiederholen |
| `Leader t d` | Tests im Debugger |
| Im Testfenster: `q` / `gf` | Schließen / Datei unter dem Cursor öffnen |
| `:CppTestInit` | `tests/` im Ordner der Datei anlegen |
| `:CppTestClean` | `tests/build` löschen |

</details>

<details>
<summary>Notebook (`Leader n`)</summary>

Für Python-Dateien mit `# %%`-Zellen und `.ipynb`. Markdown (mit Formeln und Bildern), Textausgaben und Plots erscheinen rechts daneben. Speichern formatiert auf 72 Zeichen Breite.

| Taste | Was passiert |
|---|---|
| `Alt+Enter` | Zelle ausführen (auch beim Tippen) |
| `Leader n c` / `n m` / `n l` | Neue Zelle darunter: Code / Markdown / LaTeX |
| `Leader n n` | Zelle ausführen und zur nächsten |
| `Leader n o` | Alles von oben bis hier ausführen |
| `Leader n a` | Alle Zellen ausführen |
| `]n` / `[n` | Nächste / vorige Zelle |
| `Leader n r` / `Leader n q` | Konsole neu starten / schließen |

</details>

<details>
<summary>Doku-Kommentare (Doxygen)</summary>

| Taste | Was passiert |
|---|---|
| `Leader c n` | Kommentar für Funktion oder Klasse |
| `Leader c D` | Dateikopf (Cursor in Zeile 1) |
| `Leader c v` | `///<` hinter eine Variable (nur C/C++) |
| `Tab` | Nächstes Feld |
| `Leader c g` oder `:CppDoku [Ordner]` | HTML-Doku des Ordners erzeugen, fehlende Kommentare in der Liste |

</details>

<details>
<summary>LaTeX (`Leader l`)</summary>

Neue Arbeit: `latex-neu <Name>` im Terminal. Für Quellen muss Zotero offen sein.

| Taste | Was passiert |
|---|---|
| `Leader l l` | Automatisch bauen an/aus, PDF öffnet sich daneben |
| `Leader l z` | Quelle aus Zotero einfügen |
| `Leader l Z` | Andere Zotero-Sammlung wählen |
| `Leader l v` | In der PDF zur Cursorstelle springen |
| `Strg+Klick` in der PDF | Zurück zur Textstelle |
| `Leader l e` | Fehlerliste |
| `Leader l t` | Inhaltsverzeichnis |

</details>

<details>
<summary>Markdown und Einstellungen</summary>

| Taste | Was passiert |
|---|---|
| `Leader m p` | Vorschau im Browser |
| `Leader m r` | Darstellung im Editor an/aus |
| `Leader u u` | Änderungsbaum (Undotree) |
| `Leader u f` / `Leader u F` | Formatieren beim Speichern an/aus, überall / nur diese Datei |

</details>
