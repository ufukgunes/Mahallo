"""Macenta (#FF00FF) arka planı silip saydam PNG üretir.

Kullanım: python tools/art/cutout.py <girdi.png> [--out art/clean/x.png] [--rembg]

Varsayılan: macenta anahtarlama. Kenarlar kirli kalırsa --rembg ile tekrar dene
(pip install rembg gerekir).
"""
import argparse
import pathlib
import sys

from PIL import Image, ImageChops

import rootdir
from rootdir import ROOT

# "Macentalık" = min(R, B) - G. LOW altı tam opak, HIGH üstü tam saydam.
LOW, HIGH = 40, 120


def magenta_key(img: Image.Image) -> Image.Image:
    r, g, b = img.convert("RGB").split()
    magenta = ImageChops.subtract(ImageChops.darker(r, b), g)
    alpha = magenta.point(lambda v: 255 - max(0, min(255, (v - LOW) * 255 // (HIGH - LOW))))
    # Kenar taşmasını azalt: yarı saydam piksellerde R ve B, G'yi fazla aşmasın.
    edge = alpha.point(lambda v: 255 if 0 < v < 255 else 0)
    limit = g.point(lambda v: min(255, v + LOW))
    r = Image.composite(ImageChops.darker(r, limit), r, edge)
    b = Image.composite(ImageChops.darker(b, limit), b, edge)
    return Image.merge("RGBA", (r, g, b, alpha))


def main() -> None:
    sys.stdout.reconfigure(errors="replace")
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("src")
    p.add_argument("--out")
    p.add_argument("--rembg", action="store_true")
    p.add_argument("--no-trim", action="store_true", help="nesne kutusuna kırpma")
    p.add_argument("--root", help=rootdir.HELP)
    a = p.parse_args()

    src = pathlib.Path(a.src)
    out = pathlib.Path(a.out) if a.out else ROOT / "art" / "clean" / src.name
    img = Image.open(src)
    if a.rembg:
        try:
            from rembg import remove
        except ImportError:
            sys.exit("rembg kurulu değil: tools/.venv içinde 'pip install rembg' çalıştır.")
        result = remove(img)
    else:
        result = magenta_key(img)
    bbox = result.getchannel("A").getbbox()
    if bbox is None:
        sys.exit("Sonuç tamamen saydam; arka plan rengi beklenen macenta olmayabilir.")
    if not a.no_trim:
        # Nesne kutusuna kırp (küçük pay bırakarak): oyunda boyutlandırma kolaylaşır.
        pad = 8
        result = result.crop((
            max(0, bbox[0] - pad), max(0, bbox[1] - pad),
            min(result.width, bbox[2] + pad), min(result.height, bbox[3] + pad),
        ))
    out.parent.mkdir(parents=True, exist_ok=True)
    result.save(out)
    print(f"Yazıldı: {out} (nesne kutusu: {bbox})")


if __name__ == "__main__":
    main()
