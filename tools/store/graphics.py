"""Mağaza görsellerini üretir (API çağrısı yok).

Kullanım: python tools/store/graphics.py <ham_ekran_goruntuleri_klasoru>

Ham klasörde telefondan alınmış yatay ekran görüntüleri bulunur (NN_ad.png). Çıktılar
store/graphics/ altına yazılır:
  phone/NN_ad.png        1920x1080 (16:9), ortadan kırpılmış, saydamlık yok
  feature_1024x500.png   öne çıkan görsel: 01_street görüntüsünden evlerin olduğu şerit
  icon_512.png           Google Play simgesi (oyundaki simgenin kopyası)
  icon_1024.png          büyük simge (aynı düzen, kaynak görselden yeniden kurulur)
"""
import pathlib
import shutil
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "store" / "graphics"
SKY = (140, 199, 224, 255)    # #8CC7E0
CREAM = (255, 246, 233, 255)  # #FFF6E9


def screenshots(raw: pathlib.Path) -> None:
    (OUT / "phone").mkdir(parents=True, exist_ok=True)
    for src in sorted(raw.glob("[0-9][0-9]_*.png")):
        im = Image.open(src).convert("RGB")
        w, h = im.size
        cut = round(h * 16 / 9)
        im = im.crop(((w - cut) // 2, 0, (w - cut) // 2 + cut, h)).resize((1920, 1080), Image.LANCZOS)
        im.save(OUT / "phone" / src.name, optimize=True)
        print("ekran:", src.name)


def feature(raw: pathlib.Path) -> None:
    im = Image.open(raw / "01_street.png").convert("RGB")
    w, h = im.size
    # Evlerin olduğu şerit: 1024:500 oranında, yatayda ortalı; sol üstteki düğme dışarıda kalır.
    cw = round(w * 0.75)
    ch = round(cw * 500 / 1024)
    left = (w - cw) // 2
    top = round(h * 0.955) - ch
    im.crop((left, top, left + cw, top + ch)).resize((1024, 500), Image.LANCZOS).save(OUT / "feature_1024x500.png", optimize=True)
    print("öne çıkan görsel")


def icons() -> None:
    small = ROOT / "game" / "assets" / "icon" / "icon_512.png"
    shutil.copyfile(small, OUT / "icon_512.png")
    # Büyük simge: 512'lik simgedeki düzen ölçülür, aynı oranlarla 1024'te yeniden kurulur.
    ref = Image.open(small).convert("RGBA")
    px = ref.load()
    row = [x for x in range(512) if px[x, 256] != SKY]            # dairenin yatay çapı
    radius = (row[-1] - row[0] + 1) / 2.0
    def is_house(p: tuple) -> bool:
        return abs(p[0] - SKY[0]) + abs(p[1] - SKY[1]) + abs(p[2] - SKY[2]) > 60 and abs(p[0] - CREAM[0]) + abs(p[1] - CREAM[1]) + abs(p[2] - CREAM[2]) > 60
    xs = [x for x in range(512) for y in range(0, 512, 2) if is_house(px[x, y])]
    ys = [y for y in range(512) for x in range(0, 512, 2) if is_house(px[x, y])]
    box = (min(xs), min(ys), max(xs) + 1, max(ys) + 1)
    k = 2.0
    big = Image.new("RGBA", (1024, 1024), SKY)
    ImageDraw.Draw(big).ellipse((512 - radius * k, 512 - radius * k, 512 + radius * k, 512 + radius * k), fill=CREAM)
    house = Image.open(ROOT / "art" / "clean" / "icon_house.png").convert("RGBA")
    house = house.crop(house.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox())
    size = (round((box[2] - box[0]) * k), round((box[3] - box[1]) * k))
    house = house.resize(size, Image.LANCZOS)
    big.alpha_composite(house, (round(box[0] * k), round(box[1] * k)))
    big.save(OUT / "icon_1024.png", optimize=True)
    print("simgeler; ev kutusu:", box, "daire yarıçapı:", radius)


if __name__ == "__main__":
    raw_dir = pathlib.Path(sys.argv[1])
    screenshots(raw_dir)
    feature(raw_dir)
    icons()
