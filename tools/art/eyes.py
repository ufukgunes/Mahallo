"""Karakter görsellerindeki gözlerin yerini bulur (API çağrısı yok).

Oyunda göz kırpma, gözün üstüne ten rengi bir daire ve kapalı göz çizgisi çizilerek
yapılır; bunun için her karakter görselinde iki gözün merkezi, yarıçapı ve çevresindeki
ten rengi gerekir. Bu betik onları game/assets altındaki görsellerden çıkarır ve
game/scripts/eyes_data.gd dosyasını yazar. Bir karakter görseli değişirse ya da yeni
karakter eklenirse yeniden çalıştırın:

    python tools/art/eyes.py [--preview onizleme.png]

Göz: yüzde tek başına duran, koyu, yuvarlak küçük leke. Aynı hizada ve aynı boyda iki
tanesi aranır. Bulunamazsa o karakter atlanır (oyunda göz kırpmaz) ve uyarı yazılır.
"""
import argparse
import pathlib
import statistics

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[2]
ASSETS = ROOT / "game" / "assets"
OUT = ROOT / "game" / "scripts" / "eyes_data.gd"
CHARACTERS = [
    "bakery/baker", "bakery/customer_1", "bakery/customer_2", "bakery/customer_3",
    "florist/florist", "music/musician", "aquarium/keeper",
    "tailor/tailor", "tailor/customer_plain", "tailor/customer_top_yellow",
    "tailor/customer_top_blue", "tailor/customer_top_plum",
]
INK = (61, 46, 42)


def blobs(im: Image.Image) -> list[dict]:
    """Koyu piksellerin bağlı bileşenleri: alan, kutu, merkez."""
    w, h = im.size
    px = im.load()
    dark = [[px[x, y][3] > 200 and (px[x, y][0] * 299 + px[x, y][1] * 587 + px[x, y][2] * 114) / 1000 < 95 for x in range(w)] for y in range(h)]
    seen = [[False] * w for _ in range(h)]
    out = []
    for y0 in range(h):
        for x0 in range(w):
            if not dark[y0][x0] or seen[y0][x0]:
                continue
            stack = [(x0, y0)]
            seen[y0][x0] = True
            xs, ys = [], []
            while stack:
                x, y = stack.pop()
                xs.append(x)
                ys.append(y)
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < w and 0 <= ny < h and dark[ny][nx] and not seen[ny][nx]:
                        seen[ny][nx] = True
                        stack.append((nx, ny))
            bw, bh = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
            out.append({"area": len(xs), "w": bw, "h": bh, "cx": sum(xs) / len(xs), "cy": sum(ys) / len(ys)})
    return out


def find_eyes(im: Image.Image) -> dict | None:
    w, h = im.size
    dots = [b for b in blobs(im)
            if 25 <= b["area"] <= 700 and 0.7 <= b["w"] / b["h"] <= 1.45
            and b["area"] / (b["w"] * b["h"]) >= 0.6 and b["cy"] < h * 0.6]
    best = None
    for i, a in enumerate(dots):
        for b in dots[i + 1:]:
            gap = abs(a["cx"] - b["cx"])
            size = (a["w"] + a["h"] + b["w"] + b["h"]) / 4.0
            if abs(a["cy"] - b["cy"]) > size * 0.6 or not size * 2.5 <= gap <= w * 0.6:
                continue
            if max(a["area"], b["area"]) / min(a["area"], b["area"]) > 1.6:
                continue
            score = abs(a["cy"] - b["cy"]) + abs((a["cx"] + b["cx"]) / 2.0 - w / 2.0) * 0.2
            if best is None or score < best[0]:
                best = (score, a, b)
    if best is None:
        return None
    left, right = sorted(best[1:], key=lambda d: d["cx"])
    r = (left["w"] + left["h"] + right["w"] + right["h"]) / 8.0
    # Ten rengi: gözün hemen çevresindeki halkanın ortanca rengi.
    px = im.load()
    ring = []
    for e in (left, right):
        for dy in range(-int(r) - 6, int(r) + 7):
            for dx in range(-int(r) - 6, int(r) + 7):
                d = (dx * dx + dy * dy) ** 0.5
                x, y = int(e["cx"]) + dx, int(e["cy"]) + dy
                if r + 2.5 <= d <= r + 5.5 and 0 <= x < w and 0 <= y < h and px[x, y][3] > 200:
                    ring.append(px[x, y][:3])
    skin = tuple(int(statistics.median(c[i] for c in ring)) for i in range(3))
    return {"eyes": [(left["cx"], left["cy"]), (right["cx"], right["cy"])], "r": r, "skin": skin}


def preview(found: dict, path: pathlib.Path) -> None:
    """Her karakterin açık ve kapalı gözlü hâlini yan yana çizer (oyundaki çizimin aynısı)."""
    names = list(found)
    sheet = Image.new("RGB", (len(names) * 260, 2 * 300), (255, 246, 233))
    for i, name in enumerate(names):
        im = Image.open(ASSETS / f"{name}.png").convert("RGBA")
        closed = im.copy()
        d = found[name]
        if d is not None:
            draw = ImageDraw.Draw(closed)
            r = d["r"]
            for x, y in d["eyes"]:
                draw.ellipse((x - r - 2, y - r - 2, x + r + 2, y + r + 2), fill=d["skin"] + (255,))
                draw.arc((x - r, y - r * 1.5, x + r, y + r * 0.5), 27, 153, fill=INK + (255,), width=max(3, round(r * 0.55)))
        for row, pic in enumerate((im, closed)):
            head = pic.crop((0, 0, pic.width, int(pic.height * 0.6)))
            k = min(260 / head.width, 300 / head.height)
            head = head.resize((round(head.width * k), round(head.height * k)), Image.LANCZOS)
            sheet.paste(head, (i * 260 + (260 - head.width) // 2, row * 300), head)
    sheet.save(path)


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--preview")
    a = p.parse_args()
    found = {}
    for name in CHARACTERS:
        src = ASSETS / f"{name}.png"
        if not src.exists():
            print("yok:", name)
            continue
        found[name] = find_eyes(Image.open(src).convert("RGBA"))
        d = found[name]
        print(name, "GOZ BULUNAMADI" if d is None else f"gozler {[(round(x), round(y)) for x, y in d['eyes']]} r={d['r']:.1f} ten={d['skin']}")
    lines = [
        "extends RefCounted",
        "## Karakter görsellerindeki gözlerin yeri (doku pikseli), yarıçapı ve ten rengi.",
        "## tools/art/eyes.py üretir; elle düzenlemeyin.",
        "",
        "const EYES := {",
    ]
    for name, d in found.items():
        if d is None:
            continue
        (lx, ly), (rx, ry) = d["eyes"]
        skin = "%02X%02X%02X" % d["skin"]
        lines.append(f'\t"res://assets/{name}.png": {{"eyes": [Vector2({lx:.1f}, {ly:.1f}), Vector2({rx:.1f}, {ry:.1f})], "r": {d["r"]:.1f}, "skin": Color("{skin}")}},')
    lines += ["}", ""]
    OUT.write_text("\n".join(lines), encoding="utf-8", newline="\n")
    print("yazildi:", OUT.relative_to(ROOT))
    if a.preview:
        preview(found, pathlib.Path(a.preview))


if __name__ == "__main__":
    main()
