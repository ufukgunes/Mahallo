# tools/art/window_lights.py
"""Sokak evlerinin pencere ışığı katmanlarını üretir (API çağırmaz).

Her ev görselinde pencere ve kapı boşlukları, elle verilen kutuların içinde renge
göre seçilir ve aynı boyutta, saydam zeminli sıcak bir ışık katmanı olarak
game/assets/street/<ad>_lights.png dosyasına yazılır. Oyun bu katmanı akşam olunca
evin üstüne bindirir. Bir ev görseli değişirse bu betik yeniden çalıştırılmalıdır.

    python tools/art/window_lights.py
"""
import pathlib

from PIL import Image, ImageChops, ImageFilter

ROOT = pathlib.Path(__file__).resolve().parents[2]
STREET = ROOT / "game/assets/street"
LIGHT = (255, 221, 138)


def yellow(r, g, b):
    return r > 200 and g > 160 and g - b > 35 and r - b > 60


def blue(r, g, b):
    return b > r + 20 and b > 150


def dark(r, g, b):
    return r < 110 and g < 90


def bright(r, g, b):
    return r > 215 and g > 170


# ad -> [(x0, y0, x1, y1, kural)]; kutular görsel boyutuna oranlıdır (0..1).
WINDOWS = {
    "house_1": [(0.14, 0.61, 0.37, 0.85, yellow), (0.66, 0.61, 0.90, 0.85, yellow)],
    "house_2": [(0.05, 0.33, 0.95, 0.82, yellow)],
    "house_3": [(0.54, 0.53, 0.84, 0.85, yellow)],
    "house_4": [(0.17, 0.55, 0.32, 0.86, yellow), (0.70, 0.55, 0.88, 0.86, yellow)],
    "shop_bakery": [(0.31, 0.59, 0.49, 0.99, bright), (0.55, 0.56, 0.89, 0.83, blue)],
    "shop_market": [(0.275, 0.56, 0.375, 0.91, dark)],
    "shop_florist": [(0.31, 0.60, 0.46, 0.99, dark), (0.52, 0.63, 0.86, 0.85, blue)],
    "shop_tailor": [(0.19, 0.62, 0.42, 0.99, dark), (0.52, 0.62, 0.86, 0.84, blue)],
    "shop_aquarium": [(0.12, 0.60, 0.40, 0.98, dark), (0.46, 0.62, 0.84, 0.84, blue)],
    "shop_music": [(0.52, 0.62, 0.87, 0.83, blue)],
}


def build(name: str, boxes: list) -> None:
    src = STREET / f"{name}.png"
    if not src.exists() or not boxes:
        return
    im = Image.open(src).convert("RGBA")
    w, h = im.size
    px = im.load()
    mask = Image.new("L", (w, h), 0)
    mp = mask.load()
    for x0, y0, x1, y1, rule in boxes:
        for y in range(int(y0 * h), min(h, int(y1 * h))):
            for x in range(int(x0 * w), min(w, int(x1 * w))):
                r, g, b, a = px[x, y]
                if a > 200 and rule(r, g, b):
                    mp[x, y] = 255
    # Tek tük pikselleri at, kenarı yumuşat, çevresine hafif bir hale ekle.
    mask = mask.filter(ImageFilter.MedianFilter(5))
    core = mask.filter(ImageFilter.GaussianBlur(1.2))
    halo = mask.filter(ImageFilter.GaussianBlur(10)).point(lambda v: int(v * 0.45))
    alpha = ImageChops.lighter(core, halo)
    alpha = ImageChops.multiply(alpha, im.getchannel("A"))  # ışık evin dışına taşmaz
    out = Image.new("RGBA", (w, h), LIGHT + (0,))
    out.putalpha(alpha)
    out.save(STREET / f"{name}_lights.png")
    print(f"{name}_lights.png")


if __name__ == "__main__":
    for name, boxes in WINDOWS.items():
        build(name, boxes)
