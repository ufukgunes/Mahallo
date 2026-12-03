# Mahallo

2–5 yaş çocuklar için reklamsız, internetsiz çalışan, sakin bir dijital oyuncak kutusu.
Godot 4 (2D) ile yazıldı. Proje kuralları ve tasarım ilkeleri için `CLAUDE.md` dosyasına bakın.

## Durum

Prototip: mahalle sokağı ve üç oyuncak (Mahalle Fırını, Pazar Tezgâhı, Çiçekçi) Android'de oynanıyor.
Satın alma yok, sesler geçici, görsellerde elle son dokunuş yapılmadı (`art/TOUCHUP.md`).

## Klasörler

| Klasör | İçerik |
|---|---|
| `game/` | Godot projesi. Ağ kodu ve üçüncü taraf SDK içermez. |
| `art/` | Stil kılavuzu, prompt'lar, onaylı ve temizlenmiş görseller, üretim kaydı. |
| `tools/art/` | Görsel üretim ve hazırlama betikleri (yalnızca geliştirme sırasında kullanılır). |
| `build/` | Üretilen APK (git'e girmez). |

## Gerekenler

- Godot 4.7 standart sürüm ve aynı sürümün dışa aktarma şablonları
- Python 3.11+
- Android için: JDK ve Android SDK; yolları Godot'nun Editor Settings → Export → Android bölümünde ayarlı olmalı
- Görsel üretmek için: proje kökünde `.env` dosyası (`GEMINI_API_KEY`, `IMAGE_MODEL`, `IMAGE_MODEL_PRO`, `MONTHLY_BUDGET_USD`)

## Oyunu çalıştırmak

Godot'yu açın, `game/project.godot` dosyasını içe aktarın ve F5'e basın.

Uyku vakti: ebeveyn panelinde ayarlanan süre dolunca ekran yumuşakça kararır, sokakta
akşam olur, evler tek tek uyur ve kapanış ekranı gelir. Yeni gün ebeveyn panelinden ya da
uygulama yeniden açılınca başlar.

Masaüstünde yetişkin kapısını denemek için sağ fare tuşunu 2 saniye basılı tutun
(cihazda: üç parmakla 2 saniye).

## Android APK üretmek ve yüklemek

```
godot --headless --path game --export-debug "Android"
adb install -r build/mahallo-debug.apk
```

`godot` yerine Godot'nun konsol exe'sinin tam yolunu yazın. APK hiçbir izin istemez.

## Görsel üretim akışı

Betikler `tools/.venv` içindeki Python ile çalıştırılır.

```
# 1. Önce maliyeti ve birleşmiş prompt'u gör
python tools/art/generate.py --prompt-file art/prompts/bakery/simit.md --out art/raw/bakery/simit --dry-run

# 2. Üret (karakterlerde --ref art/refs/baker.png ekle; arka planlarda --aspect 16:9)
python tools/art/generate.py --prompt-file art/prompts/bakery/simit.md --out art/raw/bakery/simit

# 3. Beğenileni onayla (karakterin ilk görseli için --character)
python tools/art/approve.py art/raw/bakery/simit_<zaman>_0.png simit

# 4. Macenta arka planı sil (arka plan sahnelerinde bu adım atlanır)
python tools/art/cutout.py art/approved/simit.png

# 5. Oyuna aktar (arka planlar için --max 1920)
python tools/art/export.py art/clean/simit.png bakery

# 6. Godot'nun yeni dosyaları görmesi için
godot --headless --path game --import
```

Aylık harcama özeti: `python tools/art/budget.py`

### Prompt yazarken öğrenilenler

- Tekil nesnelerde prompt'un sonuna arka planın düz macenta olduğunu ve resimde tek bir
  nesne bulunduğunu yazın. "Renk örneği çizme" gibi yasaklar modeli tam tersine itiyor.
- Stil önekindeki renk listesi nesnenin nasıl boyanacağını anlatmalı; düz bir palet listesi
  verilirse model renk dairelerini resmin içine çiziyor.
- Binalarda ve sahnelerde "düz kâğıt kesiği cephe, yan duvar yok" vurgusu olmadan
  model perspektif ekliyor.
- Hareket edecek nesneler (terazi gibi) parça parça üretilmeli.
- Palette olmayan bir renk (turuncu) istenirse model en yakın palet rengine kayıyor.

## Oyuna yeni görsel bağlamak

Sahneler görselleri `game/assets/<oyuncak>/<ad>.png` yolundan yükler. Dosya yoksa aynı
nesne kodla çizilen basit bir yer tutucu şekille görünür; yani görseller tek tek eklenebilir.
