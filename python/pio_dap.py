"""
Liest aus PlatformIO, wie ein Board debuggt wird, für nvim-dap.
Aufruf: pio_dap.py <projektordner> <env> <gdb-skript-ziel>  -> JSON auf stdout
Das Skript enthält PlatformIOs eigene Startbefehle (Flashen, Reset, Start-Breakpoint);
sie laufen, sobald nvim-dap mit "target remote" verbunden hat.
"""
import json, os, sys
from platformio.project.config import ProjectConfig
from platformio.platform.factory import PlatformFactory
from platformio.debug.config.factory import DebugConfigFactory

projekt, env, ziel = sys.argv[1:4]
os.chdir(projekt)
plat = PlatformFactory.from_env(env, autoinstall=False)
# pioarduino installiert OpenOCD aus einer lokalen Quelle (install_tool). PlatformIO erkennt das Paket
# danach nicht und würde es mit dem leeren Grundpaket überschreiben, also Ordner direkt nehmen.
pakete = ProjectConfig.get_instance().get("platformio", "packages_dir")
if hasattr(plat, "install_tool") and not os.path.isdir(os.path.join(pakete, "tool-openocd-esp32", "bin")):
    plat.install_tool("tool-openocd-esp32")
_dir = plat.get_package_dir
def get_package_dir(name):
    ordner = os.path.join(pakete, name)
    return _dir(name) or (ordner if os.path.isdir(ordner) else None)
plat.get_package_dir = get_package_dir
cfg = DebugConfigFactory.new(plat, ProjectConfig.get_instance(), env)

cmds = cfg.reveal_patterns(list(cfg.init_cmds or cfg.get_init_script("gdb").split("\n")) + list(cfg.extra_cmds))
i = next(n for n, c in enumerate(cmds) if c.strip().startswith("target "))
nachher = [c for c in cmds[i + 1:] if c.strip()]
# nvim-dap verbindet mit "target remote": PlatformIOs Haken für extended-remote (ROM-Symbole) mit aufrufen
if "define target hookpost-extended-remote" in cmds:
    cmds = [c.replace("define target hookpost-extended-remote", "define pio_nach_verbinden") for c in cmds]
    nachher.insert(0, "pio_nach_verbinden")
with open(ziel, "w") as f:
    f.write("\n".join(cmds[:i] + ["define target hookpost-remote"] + nachher + ["end", ""]))

server = cfg.server or {}
if server.get("cwd") and not os.path.isabs(server.get("executable", "")):
    server["executable"] = os.path.join(server["cwd"], server["executable"])
print(json.dumps({
    "gdb": cfg.client_executable_path,
    "program": cfg.program_path,
    "port": cfg.port,
    "server": [server.get("executable")] + list(server.get("arguments", [])) if server else None,
    "server_cwd": server.get("cwd"),
    "ready": cfg.server_ready_pattern,
}))
