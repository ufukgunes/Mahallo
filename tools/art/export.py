"""Oyuna hazır görseli game/assets/<oyuncak>/ altına küçülterek kopyalar.

Kullanım: python tools/art/export.py <kaynak.png> <oyuncak> [--max 512]

Kaynak genelde art/clean/ (nesneler) ya da art/approved/ (arka planlar) altındadır.
"""
import argparse
import pathlib
import sys

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]


def main() -> None:
    sys.stdout.reconfigure(errors="replace")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("src")
    p.add_argument("toy")
    p.add_argument("--max", type=int, default=512, help="en uzun kenar (px)")
    a = p.parse_args()

    src = pathlib.Path(a.src)
    img = Image.open(src)
    img.thumbnail((a.max, a.max), Image.LANCZOS)
    dst = ROOT / "game" / "assets" / a.toy / src.name
    dst.parent.mkdir(parents=True, exist_ok=True)
    img.save(dst)
    print(f"Aktarıldı: {dst.relative_to(ROOT).as_posix()} {img.size}")


if __name__ == "__main__":
    main()
