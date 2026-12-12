"""Instala los teletransportes NB3 (4x2, alpha nativo) de Abner, Juls, David, Miguel y Negro.

Uso: python tools/install_teleports_c1_c5.py "<carpeta con los PNG>" abner=archivo1.png juls=archivo2.png ...
Si no se pasan pares, intenta tomar de la carpeta los 5 PNG mas recientes en el orden abner, juls, david, miguel, negro.
"""
from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from install_traps_and_teleports_nb3 import VFX_ROOT, install_set  # noqa: E402
import install_traps_and_teleports_nb3 as nb3  # noqa: E402

ORDER = ["abner", "juls", "david", "miguel", "negro"]


def main() -> None:
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    folder = sys.argv[1]
    nb3.SRC_DIR = folder
    pairs = dict(a.split("=", 1) for a in sys.argv[2:] if "=" in a)
    if not pairs:
        pngs = sorted((f for f in os.listdir(folder) if f.lower().endswith(".png")),
                      key=lambda f: os.path.getmtime(os.path.join(folder, f)))[-5:]
        pairs = dict(zip(ORDER, pngs))
    for key in ORDER:
        if key in pairs:
            install_set(os.path.join(VFX_ROOT, "teleports", key), "tp", pairs[key], 320, bottom_pad=0)


if __name__ == "__main__":
    main()