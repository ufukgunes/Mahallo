"""Araçların çalıştığı proje kökü.

Varsayılan: bu betiklerin bulunduğu proje (Mahallo). `--root <klasör>` verilirse
.env, art/STYLE.md, art/log.jsonl ve art/ altındaki çıktı klasörleri o projeden
okunur ve oraya yazılır. Böylece kardeş projeler aynı araçları kullanabilir.
"""
import argparse
import pathlib

HELP = "proje kökü (varsayılan: bu betiklerin projesi)"


def _resolve() -> pathlib.Path:
    pre = argparse.ArgumentParser(add_help=False, allow_abbrev=False)
    pre.add_argument("--root")
    known, _ = pre.parse_known_args()
    if known.root:
        root = pathlib.Path(known.root).resolve()
        if not root.is_dir():
            raise SystemExit(f"--root klasörü yok: {root}")
        return root
    return pathlib.Path(__file__).resolve().parents[2]


ROOT = _resolve()
