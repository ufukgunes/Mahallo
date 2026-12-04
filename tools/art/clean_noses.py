"""Karakter yüzlerindeki yapay zekâ kaynaklı kırmızı üçgen burunları temizler.

Kılavuz (STYLE.md ve TOUCHUP.md): "burun basit bir nokta ya da hiç yok".
Üretilen görsellerde burun küçük kırmızı bir leke/üçgen olarak çıkmıştır.
Bu betik her karakterin göz koordinatlarını referans alarak burun bölgesindeki
kırmızı pikselleri ten rengiyle eşitler.

Kullanım:
    python tools/art/clean_noses.py
"""
import pathlib
from PIL import Image
from tools.art.eyes import CHARACTERS, ASSETS, find_eyes

ROOT = pathlib.Path(__file__).resolve().parents[2]
CLEAN = ROOT / "art" / "clean"


def clean_character(name: str) -> int:
    asset_path = ASSETS / f"{name}.png"
    clean_file = CLEAN / f"{pathlib.Path(name).name}.png"
    
    if not asset_path.exists():
        return 0

    im = Image.open(asset_path).convert("RGBA")
    eyes = find_eyes(im)
    if not eyes:
        print(f"Gözler bulunamadı: {name}")
        return 0

    (lx, ly), (rx, ry) = eyes["eyes"]
    mx = (lx + rx) / 2.0
    my = (ly + ry) / 2.0
    ed = rx - lx
    # Burun bölgesi (gözlerin altı, ağzın üstü)
    box = (int(mx - ed * 0.18), int(my + 4), int(mx + ed * 0.18), int(my + ed * 0.55))
    
    px = im.load()
    skin = eyes["skin"] + (255,)
    count = 0

    for y in range(box[1], box[3]):
        for x in range(box[0], box[2]):
            r, g, b, a = px[x, y]
            # Ten renginde r ve g birbirine çok yakındır (r - g < 20).
            # Kırmızı burun lekesinde ise r yüksek, g ve b düşüktür (r - g > 30).
            # Ağız çizgisi koyu renktir (r < 90, g < 90), bu nedenle r - g düşüktür ve bozulmaz.
            if a > 200 and (r - g > 28) and r > 150:
                px[x, y] = skin
                count += 1

    if count > 0:
        im.save(asset_path)
        if clean_file.exists():
            im.save(clean_file)
        print(f"{name}: {count} kırmızı burun pikseli temizlendi.")
    return count


def main() -> None:
    total = 0
    for char in CHARACTERS:
        total += clean_character(char)
    print(f"\nToplam {total} piksel temizlendi.")


if __name__ == "__main__":
    main()
