# CLAUDE.md — Mahallo

> Bu dosya Claude Code için çalışma talimatıdır. Proje kök klasörüne `CLAUDE.md` adıyla koy.
> Claude Code her oturumda bu dosyayı okur ve buradaki kurallara göre çalışır.
> **Modeller Arası İş Birliği:** Oturum başında ve sonunda güncel durum, mimari kararlar ve sıradaki işler için `HANDOFF.md` dosyasını mutlaka okuyun ve güncelleyin.

---

## 0. Proje özeti

**Mahallo**, 2–5 yaş çocuklar için reklamsız, internetsiz çalışan, sakin bir dijital oyuncak kutusu uygulamasıdır (Android + iOS).

- Ana ekran bir mahalle sokağıdır. Her oyuncak bu sokakta bir ev ya da dükkândır.
- Gelir modeli: 3 oyuncak kalıcı ve süresiz ücretsizdir. Geri kalanı tek seferlik "Tam Kutu" satın alımıyla açılır. İlerleyen dönemde dükkân paketleri eklenecek.
- Tasarım kuralları: dil gerektirmez, kazanma/kaybetme/puan yoktur, animasyonlar yavaş ve sesler yumuşaktır, oyun sonu açıktır.
- Motor: **Godot 4 (2D)**.
- Görseller **geliştirme sırasında** Google Gemini API (Nano Banana image modelleri) ile üretilir, elle temizlenir ve uygulamaya gömülür.

### Değişmez kurallar

1. **Uygulama çalışırken hiçbir API çağrılmaz.** Gemini yalnızca `tools/` altındaki geliştirme betiklerinde kullanılır. `game/` klasöründe tek bir ağ çağrısı bile olmamalı.
2. **Uygulamaya üçüncü taraf SDK eklenmez.** Bu kural analytics, reklam, crash reporting ve Firebase için de geçerlidir. Tek istisna, mağazanın kendi satın alma eklentileridir (Google Play Billing, StoreKit).
3. **API anahtarı asla koda, loga ya da git'e girmez.** Anahtar sadece `.env` dosyasında durur ve `.env` her zaman `.gitignore` içinde olur.
4. **Görsel prompt'larında var olan hiçbir stüdyo, sanatçı, marka ya da karakter adı geçmez.** "X tarzında" diye yazılmaz. Stil yalnızca `art/STYLE.md` dosyasındaki tarifle anlatılır.
5. **Maliyet koruması:** Varsayılan model ucuz olandır (Nano Banana 2 / Flash Image). Pro model yalnızca kullanıcı açıkça isterse kullanılır. Her çalıştırma bütçe sayacına yazılır (bkz. §4.3).

---

## 1. İlk oturum: yapılacaklar listesi

Claude Code bu listeyi sırayla uygular. Her adımın sonunda kısa bir rapor verir. Kullanıcının elle yapması gereken adımlarda durur ve ne yapılacağını tek cümleyle söyler.

### 1.1 Kullanıcının elle yapacakları (Claude Code bunları kontrol eder, yapamaz)

- [ ] **Google Developer Program kredisini aktive et:** developers.google.com/program/my-benefits sayfasında Google AI Pro aboneliğine bağlı aylık Cloud kredisini bir Cloud faturalandırma hesabına bağla.
- [ ] **API anahtarı oluştur:** aistudio.google.com → "Get API key". Anahtarın bağlı olduğu projenin, krediyi alan faturalandırma hesabına bağlı olduğundan emin ol (ücretli katman).
- [ ] Anahtarı proje kökündeki `.env` dosyasına yaz:
  ```
  GEMINI_API_KEY=buraya_anahtar
  IMAGE_MODEL=
  IMAGE_MODEL_PRO=
  MONTHLY_BUDGET_USD=10
  ```
  `IMAGE_MODEL` ve `IMAGE_MODEL_PRO` alanlarını boş bırak; Claude Code bunları §1.2'de dolduracak.
- [ ] Bilgisayarda **Python 3.11+** ve **Godot 4.x** (standart sürüm, .NET değil) kurulu olsun.

### 1.2 Claude Code'un yapacakları

1. Aşağıdaki klasör yapısını oluştur (§2).
2. `.gitignore` dosyasını yaz: `.env`, `art/raw/`, `__pycache__/`, `.venv/`, `game/.godot/`.
3. `tools/` altında bir Python sanal ortamı kur ve şu paketleri yükle: `google-genai`, `python-dotenv`, `pillow`. İsteğe bağlı olarak `vtracer` ve `rembg` da kurulabilir (bkz. §5).
4. **Güncel modelleri doğrula.** Model adları sık değişiyor, bu yüzden ezberden yazma:
   - google-genai SDK ile kullanılabilir modelleri listeleyen küçük bir betik çalıştır (`tools/art/list_models.py`).
   - Adında `image` geçen modelleri kullanıcıya göster.
   - Hızlı ve ucuz olanı (Nano Banana 2 / "flash-image" ailesi) `IMAGE_MODEL`, kalitesi yüksek olanı (Nano Banana Pro / "pro-image") `IMAGE_MODEL_PRO` olarak öner.
   - Kullanıcı onaylayınca `.env` dosyasına yaz.
   - Bilinen adlar (değişmiş olabilir): `gemini-3.1-flash-image`, `gemini-nano-banana-2.1`, `gemini-3-pro-image`. Adında `preview` geçen modelleri tercih etme; önizleme sürümlerinin ticari kullanım kısıtları olabilir.
5. `tools/art/generate.py` dosyasını yaz (§4).
6. `art/STYLE.md` dosyasını §3'teki içerikle oluştur.
7. **Bağlantı testi:** Tek bir ucuz görsel üret (§6'daki "simit" prompt'u). Sonucu `art/raw/test/` altına kaydet, dosyayı açıp incele ve kullanıcıya göster.
8. Godot projesinin iskeletini kur (§7).
9. Kısa bir özet yaz: ne kuruldu, ne test edildi, sırada ne var.

---

## 2. Klasör yapısı

```
mahallo/
├── CLAUDE.md                 # bu dosya
├── .env                      # API anahtarı (git'e girmez)
├── .gitignore
├── art/
│   ├── STYLE.md              # stil kılavuzu (prompt'ların tek kaynağı)
│   ├── prompts/              # her varlık için .md prompt dosyası
│   │   ├── bakery/
│   │   └── market/
│   ├── refs/                 # onaylanmış referans görseller (stil tutarlılığı için)
│   ├── raw/                  # API'den gelen ham çıktılar (git'e girmez)
│   ├── approved/             # kullanıcının seçtiği görseller
│   ├── clean/                # arka planı temizlenmiş, oyuna hazır PNG/SVG
│   └── log.jsonl             # her üretimin kaydı (model, prompt, maliyet tahmini)
├── tools/
│   ├── .venv/
│   ├── requirements.txt
│   └── art/
│       ├── list_models.py
│       ├── generate.py
│       ├── cutout.py         # arka plan temizleme
│       ├── approve.py        # raw → approved taşıma + refs güncelleme
│       └── budget.py         # aylık harcama özeti
└── game/                     # Godot 4 projesi (ağ kodu YOK)
    ├── project.godot
    ├── assets/               # art/clean/ çıktıları buraya kopyalanır
    ├── scenes/
    ├── scripts/
    └── audio/
```

---

## 3. `art/STYLE.md` içeriği

Bu bölümü olduğu gibi `art/STYLE.md` dosyasına yaz. `generate.py` her prompt'un başına bu dosyadaki **"Prompt öneki"** bölümünü otomatik olarak ekler.

```markdown
# Mahallo Stil Kılavuzu

## Duygu
Sakin, sıcak, el yapımı. Bir çocuk kitabının kâğıt sayfası gibi. Gürültülü, parlak,
neon, "oyuncaklı reklam" hissi yok.

## Görünüm
- Düz renk alanları, çok hafif guaj / kâğıt dokusu.
- Yumuşak, yuvarlak köşeli şekiller; sivri uç yok.
- İnce, sıcak koyu kahve kontur (#3D2E2A), yaklaşık 3 px; bazı nesnelerde kontur hiç yok.
- Gölge yok ya da tek tonlu, çok yumuşak bir zemin gölgesi.
- Düz önden ya da düz yandan görünüm; perspektif ve 3B yok.
- Karakterler: büyük yuvarlak kafa, küçük gövde (kafa:gövde ≈ 1:1.2), nokta göz,
  küçük gülümseme, burun basit bir nokta ya da hiç yok.
- Metin, harf, rakam, logo yok.

## Palet (yalnızca bu renkler ve açık/koyu tonları)
| Ad            | Hex     |
|---------------|---------|
| Krem (zemin)  | #FFF6E9 |
| Simit         | #C98A4B |
| Domates       | #E5624B |
| Zeytin        | #8DB36B |
| Gökyüzü       | #8CC7E0 |
| Ayçiçeği      | #F4C95D |
| Erik          | #7A5C8E |
| Mürekkep      | #3D2E2A |

## Teknik
- Tekil nesne ve karakterler: düz, tek renk **#FF00FF** (macenta) arka plan üzerinde,
  nesne ortada, kenarlarda boşluk, kırpılmamış. (Arka plan sonradan silinir.)
- Sahne arka planları: kenardan kenara tam sahne, 16:9.
- Animasyon gereken karakterler: parçalar ayrı ayrı (kafa, gövde, kollar) aynı ölçekte.

## Prompt öneki
Flat, calm children's picture-book illustration for toddlers. Soft rounded shapes,
flat color areas with a very subtle gouache paper texture, thin warm dark-brown outline
(#3D2E2A). The subject itself is painted only in these muted colors and their lighter or
darker tones: cream #FFF6E9, warm bread brown #C98A4B, tomato red #E5624B, olive green
#8DB36B, sky blue #8CC7E0, sunflower yellow #F4C95D, plum #7A5C8E.
Front or side view, no perspective, no 3D, no shading except one soft ground shadow.
No text, no letters, no numbers, no logos. Gentle, friendly, uncluttered.

## Yasak
- Var olan stüdyo, sanatçı, marka veya karakter adları.
- Korkutucu, keskin, gerçekçi ya da fotoğrafik görüntü.
- Gerçek kişiler ve çocuk fotoğrafları.
```

---

## 4. `tools/art/generate.py`

### 4.1 Davranış

```
python tools/art/generate.py \
  --prompt-file art/prompts/bakery/simit.md \
  --out art/raw/bakery/simit \
  [--ref art/refs/simit_v1.png] [--ref ...] \
  [--n 2] [--aspect 1:1] [--pro] [--dry-run]
```

- `.env` dosyasından `GEMINI_API_KEY`, `IMAGE_MODEL`, `IMAGE_MODEL_PRO` ve `MONTHLY_BUDGET_USD` değerlerini okur.
- Prompt şu şekilde birleştirilir: `STYLE.md` içindeki "Prompt öneki" + boş satır + prompt dosyasının içeriği.
- `--ref` ile verilen görseller stil ve karakter tutarlılığı için modele girdi olarak eklenir (en fazla 3).
- `--n` kadar görsel üretir; varsayılan 1, üst sınır 4.
- Çıktılar `<out>_<YYYYMMDD-HHMMSS>_<i>.png` adıyla kaydedilir.
- Her üretim için `art/log.jsonl` dosyasına bir satır yazar: zaman, model, prompt dosyası, prompt'un SHA-256 özeti, referanslar, çıktı yolları, tahmini maliyet.
- **Bütçe kontrolü:** Çalışmadan önce `log.jsonl` dosyasından bu ayın tahmini harcamasını hesaplar. Yeni istek bütçeyi aşacaksa durur ve uyarır. Görsel başı maliyet tablosu `tools/art/prices.json` dosyasında durur ve elle güncellenir. Başlangıç değerleri tahminidir; Claude Code güncel fiyatı Google'ın fiyat sayfasından doğrulamalıdır.
- `--dry-run` birleşmiş prompt'u ve tahmini maliyeti yazar, API'yi çağırmaz.
- Hata olursa (kota, güvenlik filtresi, ağ) anlaşılır bir mesaj verir ve log'a `"status":"error"` yazar.
- API anahtarını hiçbir zaman ekrana ya da log'a yazmaz.

### 4.2 Referans uygulama (SDK güncel belgelerine göre doğrula)

```python
# tools/art/generate.py
import argparse, hashlib, json, os, sys, datetime, pathlib
from dotenv import load_dotenv
from PIL import Image
from google import genai
from google.genai import types

ROOT = pathlib.Path(__file__).resolve().parents[2]
load_dotenv(ROOT / ".env")

def style_prefix() -> str:
    text = (ROOT / "art/STYLE.md").read_text(encoding="utf-8")
    marker = "## Prompt öneki"
    block = text.split(marker, 1)[1].split("\n## ", 1)[0]
    return block.strip()

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--prompt-file", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--ref", action="append", default=[])
    p.add_argument("--n", type=int, default=1)
    p.add_argument("--aspect", default="1:1")
    p.add_argument("--pro", action="store_true")
    p.add_argument("--dry-run", action="store_true")
    a = p.parse_args()

    model = os.environ["IMAGE_MODEL_PRO" if a.pro else "IMAGE_MODEL"]
    prompt = style_prefix() + "\n\n" + pathlib.Path(a.prompt_file).read_text(encoding="utf-8")
    # ... bütçe kontrolü (prices.json + log.jsonl) burada ...
    if a.dry_run:
        print(model); print(prompt); return

    client = genai.Client(api_key=os.environ["GEMINI_API_KEY"])
    refs = [Image.open(r) for r in a.ref[:3]]
    out_paths = []
    for i in range(min(a.n, 4)):
        resp = client.models.generate_content(
            model=model,
            contents=[prompt, *refs],
            config=types.GenerateContentConfig(
                response_modalities=["IMAGE"],
                image_config=types.ImageConfig(aspect_ratio=a.aspect),
            ),
        )
        for part in resp.candidates[0].content.parts:
            if getattr(part, "inline_data", None):
                ts = datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
                path = pathlib.Path(f"{a.out}_{ts}_{i}.png")
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(part.inline_data.data)
                out_paths.append(str(path))
    # ... log.jsonl satırı yaz ...
    print("\n".join(out_paths))

if __name__ == "__main__":
    main()
```

> Not: SDK'da görsel üretimi için yeni bir arayüz (ör. `client.interactions.create`) de bulunabilir. Claude Code, google-genai'nin kurulu sürümündeki güncel örneğe bakmalı ve hangisi çalışıyorsa onu kullanmalıdır.

### 4.3 `budget.py`

`log.jsonl` dosyasını okuyup bu ayın üretim sayısını, modele göre dağılımını ve tahmini harcamasını yazar. Bütçenin %80'ine gelindiğinde uyarı verir.

---

## 5. Onay ve temizleme akışı

1. **Üret:** `generate.py` çıktıları `art/raw/` altına düşer.
2. **İncele:** Claude Code her yeni görseli açıp bakar ve kısa bir değerlendirme yazar: palete uyuyor mu, metin ya da harf var mı, kırpılma var mı, stil tutarlı mı. Sorun varsa prompt'u düzeltip tekrar üretmeyi önerir. Aynı varlık için en fazla 3 deneme yapar, sonra kullanıcıya sorar.
3. **Onay:** Kullanıcı beğendiği görseli seçer. `approve.py <raw_path> <isim>` komutu görseli `art/approved/<isim>.png` olarak kopyalar. Bir karakterin ilk onaylanan görseli ayrıca `art/refs/` klasörüne de kopyalanır; o karakterin sonraki tüm üretimlerinde referans olarak kullanılır.
4. **Arka plan temizleme:** `cutout.py` önce macenta (#FF00FF) rengi toleransla silip saydam PNG üretir. Kenarlar kirli kalırsa `rembg` ile tekrar dener. Sonuç `art/clean/` klasörüne yazılır.
5. **Elle son dokunuş:** Telif ve kalite için zorunludur. Kullanıcı ya da illüstratör renkleri ve şekilleri düzeltir, detay ekler. İsteğe bağlı olarak `vtracer` ile SVG'ye çevrilir.
6. **Oyuna aktarma:** Temizlenmiş dosyalar `game/assets/` altına, oyuncak adına göre klasörlenerek kopyalanır.

---

## 6. İlk görsel listesi (Prototip: Fırın + Pazar)

Her varlık için `art/prompts/<oyuncak>/<varlık>.md` dosyası oluştur. Prompt dosyası İngilizce olsun; modelden en iyi sonucu bu dilde alırsın. Örnek prompt'lar aşağıda.

### Mahalle Fırını (`art/prompts/bakery/`)
| Varlık | Prompt içeriği (öneke eklenecek kısım) |
|---|---|
| `simit.md` | A single round sesame bread ring (Turkish simit), golden brown with sesame dots, centered on a flat solid #FF00FF background, generous margin. |
| `pide.md` | A single boat-shaped flatbread with a cheese filling, centered on a flat solid #FF00FF background. |
| `dough.md` | A soft round ball of bread dough, pale cream, slightly squashed, centered on #FF00FF. |
| `oven.md` | A friendly rounded stone bread oven with an arched opening and a soft orange glow inside, front view, centered on #FF00FF. |
| `baker.md` | A friendly baker character, big round head, small body, white baker's cap and apron, holding nothing, front view, arms slightly away from body, centered on #FF00FF. |
| `bakery_bg.md` | Interior of a cozy small neighborhood bakery: wooden counter, shelves with bread, warm light, empty space in the middle for interaction. Full scene, 16:9, no characters. |

### Pazar Tezgâhı (`art/prompts/market/`)
| Varlık | Prompt içeriği |
|---|---|
| `tomato.md`, `apple.md`, `orange.md`, `pepper.md`, `eggplant.md`, `banana.md` | A single [fruit/vegetable], simple friendly shape, centered on #FF00FF. |
| `scale.md` | A simple old-fashioned two-pan balance scale, rounded shapes, centered on #FF00FF. |
| `basket.md` | A woven shopping basket, empty, front view, centered on #FF00FF. |
| `market_bg.md` | A sunny open-air neighborhood market stall with an awning, empty wooden crates in front, soft sky, 16:9, no characters, no text on signs. |

**Sıra:** Önce `simit` (bağlantı testi) → `baker` (karakter referansı) → kalan Fırın varlıkları → Pazar varlıkları.

---

## 7. Godot prototip iskeleti

Bu aşamada amaç, 2 oyuncağın oynanabilir ilk sürümünü çıkarmak ve çocuklarla test etmektir. Henüz satın alma eklenmeyecek.

- **Proje ayarları:** Godot 4.x, 2D. Temel çözünürlük 1920×1080, yatay ekran. `stretch mode = canvas_items`, `aspect = expand`.
- **Sahneler:**
  - `scenes/street.tscn`: Ana mahalle sokağı. Yatay kaydırılır, her dükkân bir dokunma alanıdır.
  - `scenes/toys/bakery.tscn`: Hamuru sürükle → şekil seç (simit/pide) → fırına koy → pişince müşteriye uzat. Başarısızlık durumu yok.
  - `scenes/toys/market.tscn`: Meyve-sebzeleri renge göre kasalara diz, teraziye koy, sepete at. Yanlış yer diye bir şey yok; her hareket bir tepki alır.
  - `scenes/parent_gate.tscn`: Yetişkin kapısı. Örneğin "3 parmağınla 2 saniye basılı tut" ya da basit bir çarpma sorusu. Ebeveyn paneli, ayarlar ve gelecekteki satın almalar bu kapının arkasında olacak.
- **Scriptler:**
  - `scripts/save.gd`: `user://save.json` dosyasına önce geçici dosyaya yazar, sonra yeniden adlandırır (atomik yazma). Bir önceki kaydın yedeğini tutar. Kayıt formatında `version` alanı bulunur.
  - `scripts/store.gd`: Satın alma arayüzü için **sadece bir taslak**. `is_unlocked(toy_id)` fonksiyonu prototipte her zaman `true` döner. Gerçek mağaza eklentileri sonra bağlanacak.
  - `scripts/sfx.gd`: Yumuşak ses çalıcı; aynı ses üst üste binmez.
- **Etkileşim kuralları:** Dokunma alanları büyük olmalı (en az ~120 px). Sadece tek parmakla dokunma ve sürükleme kullanılır. Her dokunuşa ses ve animasyonla karşılık verilir. Ekranda yazı olmaz.
- **Uyku vakti taslağı:** Ayarlanabilir bir sayaç dolduğunda sokakta akşam olur, ışıklar söner, karakterler uyur ve yumuşak bir kapanış ekranı gelir.
- **Yasak:** `game/` klasöründe `HTTPRequest`, `HTTPClient`, WebSocket ya da herhangi bir ağ API'si kullanılmaz.

---

## 8. Çalışma tarzı

- Her büyük adımdan önce kısa bir plan yaz, sonra uygula.
- Görsel üretmeden önce `--dry-run` ile birleşmiş prompt'u ve tahmini maliyeti göster. Toplu üretimlerde (5'ten fazla görsel) kullanıcıdan onay al.
- Ürettiğin her görseli açıp kendin incele; incelemediğin görseli "hazır" diye bildirme.
- Kodu küçük commit'lerle ilerlet. Commit mesajları Türkçe ya da İngilizce olabilir, ama kısa ve açıklayıcı olsun.
- Belirsiz bir tasarım kararında (oyun akışı, renk, karakter) sormadan önce iki seçenek hazırla ve hangisini önerdiğini söyle.

## 9. Bitti tanımı (Prototip)

- [ ] `generate.py` çalışıyor, log ve bütçe kontrolü aktif.
- [ ] Fırın ve Pazar için tüm varlıklar onaylandı ve temizlendi.
- [ ] `street`, `bakery` ve `market` sahneleri Android cihazda oynanıyor.
- [ ] Kayıt sistemi uygulamayı kapatıp açınca ilerlemeyi koruyor.
- [ ] `game/` içinde ağ kodu yok (`grep -ri "http" game/scripts` boş dönüyor).
- [ ] 5–10 çocukla oyun testi için APK hazır.
