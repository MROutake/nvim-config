"""IPython-Erweiterung für lua/config/notebook.lua: führt Zellen aus Neovim aus und zeigt
matplotlib-Plots als Bild direkt im Terminal (kitty, auch in tmux), passend zur Fenstergröße."""

import base64
import fcntl
import io
import json
import math
import os
import random
import re
import struct
import subprocess
import sys
import tempfile
import termios
import urllib.parse
import urllib.request
from pathlib import Path

from IPython.core.magic import register_line_magic


def pixelgroesse():
    """Platz für einen Plot in Pixeln. Vier Zeilen bleiben für die Eingabezeilen frei."""
    zeilen, spalten, breite, hoehe = struct.unpack("HHHH", fcntl.ioctl(1, termios.TIOCGWINSZ, b"\0" * 8))
    if not breite or not hoehe:
        breite, hoehe = spalten * 10, zeilen * 20
    return breite, hoehe * max(zeilen - 4, 1) // max(zeilen, 1)


def passende_dpi(breite_zoll, hoehe_zoll, breite_px, hoehe_px):
    return max(min(breite_px / breite_zoll, hoehe_px / hoehe_zoll), 10)


def bild_zeigen(png, ausrichtung="left"):
    sys.stdout.flush()
    # Platzhalter-Zeichen: das Bild scrollt in tmux mit dem Text mit
    subprocess.run(
        ["kitten", "icat", "--stdin=yes", "--transfer-mode=stream", "--unicode-placeholder",
         "--passthrough=tmux", f"--align={ausrichtung}"],
        input=png, check=True,
    )


def show(*_, **__):
    """plt.show(): alle offenen Figuren ins Terminal zeichnen und schließen."""
    import matplotlib.pyplot as plt

    try:
        for nummer in plt.get_fignums():
            fig = plt.figure(nummer)
            png = io.BytesIO()
            fig.savefig(png, format="png", dpi=passende_dpi(*fig.get_size_inches(), *pixelgroesse()))
            bild_zeigen(png.getvalue())
    finally:
        plt.close("all")


# Was in Markdown als Bild erscheint. Code steht vorn, damit $ und ![]() darin unberührt bleiben.
SUCHE = re.compile(
    r"(?P<code>^ *```.*?^ *```|`[^`\n]+`|\\\$)"
    r"|\$\$(?P<block>.+?)\$\$"
    r"|(?P<umgebung>\\begin\{(?P<name>equation|align|gather)(?P<stern>\*?)\}.+?\\end\{(?P=name)(?P=stern)\})"
    r"|!\[[^\]]*\]\(\s*<?(?P<bild>[^)>\s]+(?: [^)>\"\s]+)*)>?[^)]*\)"
    r"|<img\b[^>]*?\bsrc=[\"'](?P<img>[^\"']+)[\"'][^>]*>"
    r"|\$(?=\S)(?P<inline>[^$`\n]*?[^\s\\`])\$(?!\d)",
    re.S | re.M,
)
MARKE = 0x100000  # private Zeichen als Platz für die Bilder, während rich den Text umbricht


def formelzeilen(tex):
    """Mehrzeilige Umgebungen in einzelne Zeilen zerlegen, matplotlib kann nur eine."""
    tex = re.sub(r"\\(begin|end)\{(equation|align|aligned|gather|gathered|split)\*?\}|\\(nonumber|notag)\b|\\label\{[^}]*\}", "", tex)
    zeilen = re.split(r"\\\\", re.sub(r"(?<!\\)&", "", tex))
    return [" ".join(z.split()) for z in zeilen if z.strip()]


def textfarbe():
    try:
        return re.search(r"^foreground\s+#(\w{6})", Path("~/.config/kitty/theme.conf").expanduser().read_text(), re.M)[1]
    except (OSError, TypeError):
        return "888888"


def latex(tex, schrift):
    """Formel mit echtem LaTeX (tectonic) als PNG: Matrizen, cases, ausgerichtete Zeilen. Fehlende Pakete lädt es selbst."""
    tex = re.sub(r"\\(nonumber|notag)\b|\\label\{[^}]*\}", "", tex)
    tex = re.sub(r"\\(begin|end)\{(align|gather)\*?\}", r"\\\1{\2ed}", tex)
    tex = re.sub(r"\\(begin|end)\{equation\*?\}", "", tex)
    tex = re.sub(r"\n\s*\n", "\n", tex.strip())  # Leerzeilen sind in Formeln verboten
    with tempfile.TemporaryDirectory() as ordner:
        Path(ordner, "f.tex").write_text(
            r"\documentclass[border=3pt]{standalone}\usepackage{amsmath,amssymb,xcolor}\begin{document}"
            rf"\color[HTML]{{{textfarbe().upper()}}}$\displaystyle {tex}$\end{{document}}"
        )
        for cmd in (["tectonic", "--untrusted", "f.tex"],
                    # LaTeX-Schrift ist 10 pt groß
                    ["pdftocairo", "-png", "-transp", "-singlefile", "-r", str(round(7.2 * schrift)), "f.pdf", "f"]):
            subprocess.run(cmd, cwd=ordner, capture_output=True, check=True, timeout=180)
        return Path(ordner, "f.png").read_bytes()


def formelbilder(tex, schrift):
    """Abgesetzte Formel: einfache mit matplotlib (schnell), alles andere mit LaTeX."""
    try:
        if "\\\\" not in tex:
            return [formel(z, schrift)[0] for z in formelzeilen(tex)]
    except ValueError:
        pass
    try:
        return [latex(tex, schrift)]
    except (OSError, subprocess.SubprocessError):
        return [formel(z, schrift)[0] for z in formelzeilen(tex)]  # ohne tectonic: Zeile für Zeile


def formel(tex, schrift, zelle=None):
    """Formel als PNG in Textfarbe, dazu die Breite in Zellen. Mit zelle=(Breite, Höhe) genau eine Textzeile hoch."""
    import matplotlib
    from matplotlib.figure import Figure
    from matplotlib.font_manager import FontProperties
    from matplotlib.mathtext import MathTextParser

    farbe, tex = "#" + textfarbe(), f"${tex}$"
    with matplotlib.rc_context({"mathtext.fontset": "cm", "text.usetex": False, "savefig.bbox": None}):
        def messen(groesse):
            return MathTextParser("path").parse(tex, 72, FontProperties(size=groesse))[:3]

        breite, hoehe, tiefe = messen(schrift)
        if zelle:
            while hoehe > zelle[1] and schrift > 2:  # gemessen wird in ganzen Pixeln, daher schrittweise
                schrift *= 0.95
                breite, hoehe, tiefe = messen(schrift)
            spalten = math.ceil((breite + 1) / zelle[0])
            b, h = spalten * zelle[0], zelle[1]
            # Grundlinie wie der Text; was dort nicht hineinpasst (Brüche), rückt in die Zeile
            grund = min(max(0.24 * h, tiefe), h - (hoehe - tiefe))
        else:
            spalten, b, h, grund = 0, breite + 4, hoehe + schrift * 0.6, tiefe + schrift * 0.3
        fig = Figure(figsize=(b / 72, h / 72), dpi=72)
        fig.text(0, grund / h, tex, fontsize=schrift, color=farbe, va="baseline")
        png = io.BytesIO()
        fig.savefig(png, format="png", dpi=72, transparent=True)
    return png.getvalue(), spalten


def im_text(png, spalten):
    """Bild an kitty schicken und die Zeichen zurückgeben, an deren Stelle es in der Textzeile erscheint."""
    nummer = random.randrange(1 << 16, 1 << 24)
    daten = base64.b64encode(png).decode()
    teile = [daten[i:i + 4000] for i in range(0, len(daten), 4000)]
    for i, teil in enumerate(teile):
        kopf = f"a=T,U=1,q=2,f=100,i={nummer},c={spalten},r=1," if i == 0 else "q=2,"
        befehl = f"\033_G{kopf}m={int(i < len(teile) - 1)};{teil}\033\\"
        sys.stdout.write("\033Ptmux;" + befehl.replace("\033", "\033\033") + "\033\\")
    # Die Vordergrundfarbe ist die Bildnummer; die Zeichen nach dem ersten zählen die Spalte selbst weiter
    farbe = f"{nummer >> 16};{nummer >> 8 & 255};{nummer & 255}"
    return f"\033[38;2;{farbe}m\U0010eeee\u0305\u0305" + "\U0010eeee" * (spalten - 1) + "\033[39m"


def anhang(name, text):
    """In Jupyter eingefügtes Bild aus der .ipynb. Alle heißen dort gern image.png, deshalb zählt zuerst der Zellentext."""
    zellen = json.loads(Path(os.environ["ZELLEN_IPYNB"]).read_text())["cells"]
    zellen = [z for z in zellen if name in z.get("attachments", {})]
    zellen.sort(key=lambda z: "".join(z["source"]).split() != text.split())
    if not zellen:
        raise ValueError(f"kein Anhang {name}")
    return base64.b64decode(next(iter(zellen[0]["attachments"][name].values())))


def bild_laden(quelle, text):
    """Bilddatei, http(s)-Adresse oder Jupyter-Anhang als PNG, höchstens so groß wie der Bereich."""
    if quelle.startswith("attachment:"):
        daten = anhang(urllib.parse.unquote(quelle[11:]), text)
    elif re.match(r"https?://", quelle):
        with urllib.request.urlopen(quelle, timeout=10) as antwort:
            daten = antwort.read()
    else:
        daten = Path(urllib.parse.unquote(quelle)).expanduser().read_bytes()
    platz = "{}x{}>".format(*pixelgroesse())
    return subprocess.run(["magick", "-background", "none", "-[0]", "-auto-orient", "-resize", platz, "png:-"],
                          input=daten, capture_output=True, check=True).stdout


def markdown(text):
    """Markdown formatiert ausgeben (python-rich vom System), Formeln und Bilder als Bild."""
    zeilen, spalten = os.get_terminal_size(1).lines, os.get_terminal_size(1).columns
    breite_px, hoehe_px = pixelgroesse()
    zelle = breite_px / spalten, hoehe_px / max(zeilen - 4, 1)
    im_satz, eigene_zeile, original = {}, {}, text

    def ersetzen(m):
        marke = chr(MARKE + len(im_satz) + len(eigene_zeile))
        block, quelle = m["block"] or m["umgebung"], m["bild"] or m["img"]
        if m["code"]:
            return m[0]
        try:
            if m["inline"]:
                try:
                    png, n = formel(m["inline"], zelle[1] * 0.75, zelle)
                except ValueError:
                    n = math.inf
                if n <= spalten:
                    im_satz[marke] = im_text(png, n)
                    return marke * n
                block = m["inline"]  # zu breit oder zu hoch (Matrix) für die Textzeile
            if block:
                eigene_zeile[marke] = [(png, "center") for png in formelbilder(block, zelle[1])]
            else:
                eigene_zeile[marke] = [(bild_laden(quelle, original), "left")]
            return f"\n\n{marke}\n\n"
        except (ValueError, OSError, subprocess.SubprocessError):
            if quelle:
                return f"`[Bild nicht ladbar: {quelle}]`"
            return f"\n\n```latex\n{block.strip()}\n```\n\n" if block and not m["inline"] else f"`{m[0]}`"

    print()
    text = SUCHE.sub(ersetzen, text)
    cmd = ["/usr/bin/python3", "-I", "-m", "rich.markdown", "--force-color", "--width", str(spalten), "-"]
    res = subprocess.run(cmd, input=text.encode(), capture_output=True)
    for zeile in (text if res.returncode else res.stdout.decode()).splitlines():
        zeile = re.sub(f"([{chr(MARKE)}-{chr(MARKE + 0xFFF)}])\\1*", lambda m: im_satz.get(m[1], m[0]), zeile)
        bilder = [b for marke in eigene_zeile if marke in zeile for b in eigene_zeile[marke]]
        if not bilder:
            print(zeile)
        for png, ausrichtung in bilder:
            bild_zeigen(png, ausrichtung)


def load_ipython_extension(ip):
    import matplotlib
    from matplotlib.backends.backend_agg import FigureCanvasAgg

    globals()["FigureCanvas"] = FigureCanvasAgg
    matplotlib.use("module://zellen")
    ordner = Path(os.environ["ZELLEN_DIR"])

    @register_line_magic
    def zelle(zeile):
        """%zelle 3 4 # Titel: Zellendateien aus ZELLEN_DIR nacheinander ausführen, beim ersten Fehler aufhören."""
        dateien = [next(ordner.glob(f"{int(n)}.*")) for n in zeile.split("#")[0].split()]
        inhalte = [(d.suffix, d.read_text()) for d in dateien]
        for d in dateien:
            d.unlink()
        for art, code in inhalte:
            if art == ".md":
                markdown(code)
            elif not ip.run_cell(code).success:
                break
            else:
                show()  # auch ohne plt.show(), wie in Jupyter


if __name__ == "__main__":
    assert passende_dpi(14, 12, 1400, 600) == 50  # hoher Plot: Höhe begrenzt
    assert passende_dpi(10, 2, 800, 900) == 80  # breiter Plot: Breite begrenzt
    arten = [m.lastgroup for m in SUCHE.finditer("`$a$` kostet 5 $ oder 6 $, Code `$b$` \\$x\\$ $T_i$ $$a\n=b$$ ![x](a%20b.png) <img src='c.png'>")]
    assert arten == ["code", "code", "code", "code", "inline", "block", "bild", "img"], arten
    assert formelzeilen(r"\begin{align} a &= b \\ c &= d \end{align}") == ["a = b", "c = d"]
