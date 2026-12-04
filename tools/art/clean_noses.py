"""Karakter yüzlerindeki yapay zekâ kaynaklı kırmızı burunları siler (API çağrısı yok).

Kılavuz (STYLE.md): "burun basit bir nokta ya da hiç yok". Üretilen görsellerde burun
küçük kırmızı bir üçgen olarak çıkmıştı. Bu betik:

1. art/clean/<isim>.png (tam boy kaynak) dosyasını okur; oyundaki küçük kopya ile
   çalışmaz, çünkü sonuç yine art/clean'e yazılır ve kaynak küçülmemelidir.
2. Gözleri bulur, iki gözün arasında ve altında duran kırmızı lekeyi bağlı bileşen
   olarak seçer (yanaklar gözlerin dışında ve daha büyük olduğu için seçilmez).
3. Lekeyi birkaç piksel genişletir (kenardaki yumuşak geçiş ve iz kalmasın) ve
   çevresindeki ten renginin ortancasıyla boyar. Koyu pikseller (ağız, bıyık,
   gözlük) hiç değiştirilmez.
4. --export verilirse sonucu game/assets altına export.py ile aynı biçimde küçültüp
   kopyalar; ardından eyes.py yeniden çalıştırılmalıdır.

Kullanım:
    python tools/art/clean_noses.py [--export] [--preview onizleme.png]

Burnu zaten silinmiş bir görselde kırmızı leke bulunmaz ve dosyaya dokunulmaz.
"""
import argparse
import pathlib
import statistics
import sys

from PIL import Image

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[2]))
from tools.art.eyes import ASSETS, CHARACTERS, find_eyes  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
CLEAN = ROOT / "art" / "clean"
GROW = 4  # tam boy görselde lekenin çevresine eklenen kenar payı (px)


def is_red(p: tuple) -> bool:
    r, g, b, a = p
    return a > 200 and r > 150 and r - g > 28


def is_dark(p: tuple) -> bool:
    r, g, b, _ = p
    return (r * 299 + g * 587 + b * 114) / 1000 < 130


def nose_mask(im: Image.Image, eyes: dict) -> set[tuple[int, int]]:
    """Gözlerin arasındaki/altındaki kırmızı bileşen; bulunamazsa boş küme."""
    w, h = im.size
    px = im.load()
    (lx, ly), (rx, ry) = eyes["eyes"]
    ed = rx - lx
    mx, my = (lx + rx) / 2.0, (ly + ry) / 2.0
    # Arama alanı: göz merkezleri arasında kalan şerit, göz hizasının biraz üstünden
    # ağız hizasına kadar.
    x0, x1 = int(lx + ed * 0.2), int(rx - ed * 0.2)
    y0, y1 = int(my - ed * 0.25), int(my + ed * 0.6)
    seen: set[tuple[int, int]] = set()
    best: set[tuple[int, int]] = set()
    best_d = float("inf")
    for y in range(max(0, y0), min(h, y1)):
        for x in range(max(0, x0), min(w, x1)):
            if (x, y) in seen or not is_red(px[x, y]):
                continue
            comp: set[tuple[int, int]] = set()
            stack = [(x, y)]
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                comp.add((cx, cy))
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and is_red(px[nx, ny]):
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            xs = [p[0] for p in comp]
            # Yanak ya da saç gibi büyük ve göz dışına taşan bölgeler burun değildir.
            if min(xs) < lx or max(xs) > rx or len(comp) > ed * ed * 0.12 or len(comp) < 6:
                continue
            ccx = sum(xs) / len(xs)
            ccy = sum(p[1] for p in comp) / len(comp)
            d = abs(ccx - mx) + abs(ccy - (my + ed * 0.15))
            if d < best_d:
                best, best_d = comp, d
    if not best:
        return set()
    grown = set(best)
    for _ in range(GROW):
        edge = set()
        for x, y in grown:
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in grown and not is_dark(px[nx, ny]):
                    edge.add((nx, ny))
        grown |= edge
    return grown


INK = (61, 46, 42)


def lum(p: tuple) -> float:
    return (p[0] * 299 + p[1] * 587 + p[2] * 114) / 1000


def mixed_edge(im: Image.Image, mask: set[tuple[int, int]]) -> set[tuple[int, int]]:
    """Maskeye 2 px içinde olan, koyu ama kırmızıya çalan (mürekkep + burun) pikseller."""
    w, h = im.size
    px = im.load()
    out = set()
    for x, y in mask:
        for dy in range(-2, 3):
            for dx in range(-2, 3):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in mask:
                    r, g, b, a = px[nx, ny]
                    if a > 200 and is_dark(px[nx, ny]) and r - g > 22:
                        out.add((nx, ny))
    return out


def skin_around(im: Image.Image, mask: set[tuple[int, int]]) -> tuple[int, int, int, int]:
    """Maskenin hemen dışındaki halkanın ortanca rengi (kâğıt dokusuna yakın ton)."""
    w, h = im.size
    px = im.load()
    ring = []
    for x, y in mask:
        for nx, ny in ((x + 3, y), (x - 3, y), (x, y + 3), (x, y - 3)):
            if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in mask:
                p = px[nx, ny]
                if p[3] > 200 and not is_dark(p) and not is_red(p):
                    ring.append(p[:3])
    return tuple(int(statistics.median(c[i] for c in ring)) for i in range(3)) + (255,)


def clean_character(name: str, export: bool) -> int:
    src = CLEAN / f"{pathlib.Path(name).name}.png"
    if not src.exists():
        print(f"yok: {src.relative_to(ROOT).as_posix()}")
        return 0
    im = Image.open(src).convert("RGBA")
    # Göz bulucu oyundaki boyuta göre ayarlı; gözler küçük kopyada bulunup büyütülür.
    small = im.copy()
    small.thumbnail((512, 512), Image.LANCZOS)
    eyes = find_eyes(small)
    if not eyes:
        print(f"{name}: gözler bulunamadı, atlandı")
        return 0
    k = im.width / small.width
    eyes = {"eyes": [(x * k, y * k) for x, y in eyes["eyes"]]}
    mask = nose_mask(im, eyes)
    if not mask:
        print(f"{name}: kırmızı burun yok, dokunulmadı")
        return 0
    skin = skin_around(im, mask)
    px = im.load()
    fringe = mixed_edge(im, mask)
    for x, y in mask:
        px[x, y] = skin
    # Burnun koyu bir çizgiye (ör. gözlük köprüsü) değdiği yerde kenar pikselleri kırmızı
    # ile mürekkebin karışımıdır; parlaklıkları korunarak mürekkep–ten arasına taşınır.
    ink_l, skin_l = lum(INK), lum(skin)
    for x, y in fringe:
        t = min(1.0, max(0.0, (lum(px[x, y]) - ink_l) / (skin_l - ink_l)))
        px[x, y] = tuple(round(INK[i] + (skin[i] - INK[i]) * t) for i in range(3)) + (255,)
    im.save(src)
    print(f"{name}: {len(mask)} piksel boyandı (ten {skin[:3]})")
    if export:
        out = small_copy(im)
        dst = ASSETS / f"{name}.png"
        out.save(dst)
        print(f"  aktarıldı: {dst.relative_to(ROOT).as_posix()} {out.size}")
    return len(mask)


def small_copy(im: Image.Image) -> Image.Image:
    out = im.copy()
    out.thumbnail((512, 512), Image.LANCZOS)
    return out


def preview(path: pathlib.Path) -> None:
    """Bütün karakterlerin yüzlerini tek sayfada gösterir (gözle denetim için)."""
    tiles = []
    for name in CHARACTERS:
        im = Image.open(CLEAN / f"{pathlib.Path(name).name}.png").convert("RGBA")
        w, h = im.size
        face = im.crop((int(w * 0.2), int(h * 0.15), int(w * 0.8), int(h * 0.45)))
        face = face.resize((300, round(300 * face.height / face.width)), Image.LANCZOS)
        bg = Image.new("RGB", face.size, (255, 255, 255))
        bg.paste(face, (0, 0), face)
        tiles.append(bg)
    th = max(t.height for t in tiles)
    sheet = Image.new("RGB", (4 * 300, 3 * th), (255, 255, 255))
    for i, t in enumerate(tiles):
        sheet.paste(t, ((i % 4) * 300, (i // 4) * th))
    sheet.save(path)


def main() -> None:
    sys.stdout.reconfigure(errors="replace")
    p = argparse.ArgumentParser()
    p.add_argument("--export", action="store_true", help="sonucu game/assets altına da küçültüp kopyala")
    p.add_argument("--preview")
    a = p.parse_args()
    total = sum(clean_character(name, a.export) for name in CHARACTERS)
    print(f"\nToplam {total} piksel boyandı.")
    if a.preview:
        preview(pathlib.Path(a.preview))


if __name__ == "__main__":
    main()
