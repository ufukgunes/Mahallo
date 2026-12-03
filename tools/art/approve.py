"""Seçilen ham görseli art/approved/ altına kopyalar.

Kullanım: python tools/art/approve.py <raw_path> <isim> [--character]

--character verilirse ve art/refs/<isim>.png henüz yoksa, görsel o karakterin
referansı olarak art/refs/ altına da kopyalanır.
"""
import argparse
import pathlib
import shutil
import sys

import rootdir
from rootdir import ROOT



def main() -> None:
    sys.stdout.reconfigure(errors="replace")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("raw_path")
    p.add_argument("name")
    p.add_argument("--character", action="store_true")
    p.add_argument("--root", help=rootdir.HELP)
    a = p.parse_args()

    src = pathlib.Path(a.raw_path)
    if not src.is_file():
        sys.exit(f"Dosya yok: {src}")
    dst = ROOT / "art" / "approved" / f"{a.name}.png"
    dst.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src, dst)
    print(f"Onaylandı: {dst.relative_to(ROOT).as_posix()}")

    if a.character:
        ref = ROOT / "art" / "refs" / f"{a.name}.png"
        if ref.exists():
            print(f"Referans zaten var, değiştirilmedi: {ref.relative_to(ROOT).as_posix()}")
        else:
            shutil.copy2(src, ref)
            print(f"Referans eklendi: {ref.relative_to(ROOT).as_posix()}")


if __name__ == "__main__":
    main()
