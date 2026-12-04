# Mahallo

2–5 yaş çocuklar için reklamsız, internetsiz çalışan, sakin bir dijital oyuncak kutusu.
Godot 4 (2D) ile yazıldı. Proje kuralları ve tasarım ilkeleri için `CLAUDE.md` dosyasına bakın.

## Durum

Prototip: mahalle sokağı ve üç ücretsiz oyuncak (Mahalle Fırını, Pazar Tezgâhı, Çiçekçi) Android'de oynanıyor.
"Tam Kutu" ile açılacak oyuncaklar: Müzik Dükkânı, Terzi ve Akvaryum.
Satın alma yok, sesler geçici, görsellerde elle son dokunuş yapılmadı (`art/TOUCHUP.md`).

## Klasörler

| Klasör | İçerik |
|---|---|
| `game/` | Godot projesi. Ağ kodu ve üçüncü taraf SDK içermez. |
| `art/` | Stil kılavuzu, prompt'lar, onaylı ve temizlenmiş görseller, üretim kaydı. |
| `tools/art/` | Görsel üretim ve hazırlama betikleri (yalnızca geliştirme sırasında kullanılır). |
| `build/` | Üretilen APK (git'e girmez). |
| `store/` | Mağaza hazırlığı: metinler, gizlilik politikası, mağaza görselleri, Play Console rehberi. |

## Gerekenler

- Godot 4.7 standart sürüm ve aynı sürümün dışa aktarma şablonları
- Python 3.11+
- Android için: JDK ve Android SDK; yolları Godot'nun Editor Settings → Export → Android bölümünde ayarlı olmalı
- Görsel üretmek için: proje kökünde `.env` dosyası (`GEMINI_API_KEY`, `IMAGE_MODEL`, `IMAGE_MODEL_PRO`, `MONTHLY_BUDGET_USD`)

## Oyunu çalıştırmak

Godot'yu açın, `game/project.godot` dosyasını içe aktarın ve F5'e basın.

Uyku vakti: ebeveyn panelinde ayarlanan süre dolunca ekran yumuşakça kararır, sokakta
akşam olur, evler tek tek uyur ve kapanış ekranı gelir. Sayaç yalnızca oyun açıkken
ilerler. Yeni gün ebeveyn panelinden, uygulama yeniden açılınca ya da uygulama arka planda
iki saatten uzun kaldıysa başlar.

Yetişkin kapısı (sokakta sol üstteki düğme ya da kilitli bir dükkân) basit bir çarpma
sorusu sorar; sonuç sayı tuşlarıyla yazılır. Arkasındaki ebeveyn panelinde uyku vakti,
ses açma/kapama ve Tam Kutu sayfası bulunur.

Karakterler ağır ağır nefes alır ve arada göz kırpar (`scripts/character.gd`). İkisi de
kodla yapılır; göz kırpma için gözlerin görseldeki yeri `tools/art/eyes.py` ile çıkarılıp
`scripts/eyes_data.gd` dosyasına yazılır.

### Küçük eller için

- Her parmak ayrı izlenir (`scripts/pointer.gd`): cihazı tutan bir parmak ekrana değse
  bile diğer parmakla sürüklenebilir, sokak kaydırılabilir. Aynı anda tek nesne
  sürüklenir; Müzik Dükkânı'nda birkaç parmakla çalınabilir.
- Android geri tuşu ve geri hareketi uygulamayı kapatmaz. Ana ekran hareketi sistemindir,
  uygulama engelleyemez; çocuk uygulamadan çıkmasın isteniyorsa Android'in "uygulama
  sabitleme" özelliği kullanılabilir.
- Çocuk bir süre ekrana dokunmazsa sürüklenebilecek bir nesne sessizce sallanır
  (`scripts/idle_hint.gd`); yazı ya da öğretici yoktur.

## Android APK üretmek ve yüklemek

```
godot --headless --path game --export-debug "Android"
adb install -r build/mahallo-debug.apk
```

`godot` yerine Godot'nun konsol exe'sinin tam yolunu yazın. APK hiçbir izin istemez.

### Mağaza sürümü (AAB)

Play Store imzalı bir AAB ister; bu, Gradle derlemesiyle üretilir.

1. Derleme şablonunu bir kez kurun: Godot'da Project → Install Android Build Template
   (`game/android/` oluşur; git'e girmez).
2. Bir yükleme anahtarı oluşturun ve güvenli bir yerde saklayın. Anahtar dosyası ve parolası
   asla git'e girmez:
   ```
   keytool -genkeypair -v -keystore mahallo-upload.keystore -alias mahallo -keyalg RSA -keysize 2048 -validity 10000
   ```
3. Anahtar bilgilerini ortam değişkeni olarak verin ve dışa aktarın:
   ```
   GODOT_ANDROID_KEYSTORE_RELEASE_PATH=<tam yol>/mahallo-upload.keystore
   GODOT_ANDROID_KEYSTORE_RELEASE_USER=mahallo
   GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=<parola>
   godot --headless --path game --export-release "Android Release"
   ```
   Çıktı: `build/mahallo-release.aab`.

   Kısa yol: anahtar `%USERPROFILE%\mahallo-keys\mahallo-upload.keystore` ve parolası aynı
   klasörde `mahallo-upload.password.txt` içindeyse `powershell -File tools/build_release.ps1`
   ortam değişkeni istemeden derler.

### iOS derlemesi

Mac gerekmez: GitHub → Actions → "iOS (TestFlight)" → Run workflow. İş akışı
(`.github/workflows/ios.yml`) Xcode projesini dışa aktarır, arşivler, Apple'ın bulut
sertifikalarıyla imzalar ve TestFlight'a yükler. Gereken GitHub Secrets ve StoreKit
çerçevelerinin kökeni: `tools/ios/README.md`. iOS'ta derleme numarası her çalıştırmada
otomatik artar.

Her mağaza yüklemesinden önce `game/export_presets.cfg` içinde iki ön ayarda da
`version/code` değerini bir artırın ve `version/name` değerini güncelleyin.

### Mağaza hazırlığı

`store/play_console.md` Google Play'e çıkış adımlarını ve form yanıtlarını toplar. Mağaza
metinleri `store/listing_tr.md` ve `store/listing_en.md` içinde, gizlilik politikası
`docs/privacy.html` içinde (GitHub Pages ile yayımlanır; tek kopya budur). Mağaza
görselleri telefondan alınan ekran görüntülerinden üretilir:

```
python tools/store/graphics.py <ham ekran görüntüleri klasörü>
```

### Satın alma

Gelir modeli: Fırın, Pazar ve Çiçekçi kalıcı ücretsiz; diğer oyuncaklar tek seferlik
"Tam Kutu" (`full_box`) ile açılır. `scripts/store.gd` resmi Google Play Billing
eklentisini (`game/addons/GodotGooglePlayBilling`, sürüm 3.3.0) kullanır. Eklenti yalnızca
gradle ile derlenen "Android Release" paketine girer; satın alma da yalnızca Google Play'den
kurulan sürümde (dahili test kanalı dahil) çalışır.

- Mağaza bağlıyken kilitler her zaman etkindir. Sahiplik kayıtta önbelleğe alınır;
  internetsiz açılışta korunur, mağazanın tam listesinde yoksa (iade) kaldırılır.
- Satın alma onaylanır (acknowledge); onaylanmayan satın alımı Google 3 gün içinde iade eder.
- Mağaza yoksa (masaüstü, testler, gradle'sız hata ayıklama APK'sı) ebeveyn panelinde
  "Kilitler" düğmesiyle kilitler denenir, satın alma taklit edilir ya da geri alınır.
  Sürüm derlemesinde bu düğmeler görünmez ve taklit satın alma çalışmaz.
- Davranış `tools/tests/test_store.gd` içinde sahte bir mağaza istemcisiyle sınanır.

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

# 6. Sokak evi değiştiyse pencere ışığı katmanlarını yeniden üret (API çağırmaz)
python tools/art/window_lights.py

# 7. Karakter görseli değiştiyse ya da yeni karakter eklendiyse göz yerlerini yeniden
#    çıkar (API çağırmaz; yeni karakteri betikteki CHARACTERS listesine ekle)
python tools/art/eyes.py

# 8. Godot'nun yeni dosyaları görmesi için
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
