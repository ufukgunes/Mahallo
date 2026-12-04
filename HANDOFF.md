# HANDOFF.md — Modeller Arası Geçiş ve Durum Takip Belgesi

> Bu dosya, projede çalışan yapay zekâ modelleri (**Claude Code**, **Gemini CLI** vb.) ve geliştirici arasındaki iş birliğini koordine eder.
> Oturuma başlarken bu dosyayı okuyun; çalışmayı tamamlarken ya da önemli bir karar aldığınızda bu dosyayı güncelleyin.

---

## 1. Geçiş Protokolü (Nasıl Kullanılır?)

1. **Oturum Başlangıcı:**
   * `HANDOFF.md` dosyasını okuyun: En son hangi kararlar alındı, hangi commit'ler atıldı, sıradaki iş nedir?
   * Testleri çalıştırarak mevcut durumu doğrulayın: `tools\.venv\Scripts\python.exe tools\tests\run.py`
2. **Çalışma Esnası:**
   * Değişmez kuralları ihlal etmeyin: **`game/` içinde sıfır ağ kodu**, sıfır 3. parti SDK, `.env` dosyasında anahtar güvenliği, 8 renkli sakin sanat tarzı (`art/STYLE.md`).
3. **Oturum Bitişi / El Sıkışma (Handoff):**
   * Yapılan işleri, teknik gerekçeleriyle birlikte bu dosyadaki **"Alınan Kararlar ve Değişiklik Günlüğü"** bölümüne ekleyin.
   * **"Bekleyen Harici Adımlar"** ve **"Gelecek Yol Haritası"** listelerini güncelleyin.
   * Çalışma dizinini ve testleri temiz bırakın (`git status` ve `python tools/tests/run.py`).

---

## 2. Güncel Proje Durumu (Snapshot)

* **Tarih:** 4 Aralık 2026
* **Geliştirici:** Ufuk Güneş (`ufukgunes@msn.com`)
* **Oyun Durumu:** Prototip tam işlevsel. 6 oyuncağın tamamı (**Fırın, Pazar, Çiçekçi, Müzik, Terzi, Akvaryum**) ve ana sokak çalışıyor.
* **Test Durumu:** `tools/tests/run.py` altında 9 test modülü (**207 denetim**) %100 başarıyla geçiyor. Sıfır ağ kodu kuralı doğrulanıyor.
* **Git Durumu:** `main` dalı temiz (`working tree clean`). Yerel git e-postası `ufukgunes@msn.com` olarak ayarlı.

---

## 3. Alınan Kararlar ve Değişiklik Günlüğü (Decision Log)

Kronolojik sırayla alınan mimari kararlar ve yapılan güncellemeler:

### [2026-12-04] Otomatik Test Paketi ve İki Dilli Ebeveyn Paneli (Commit: `a38d959`)
* **Karar:** Oyun mantığı, çoklu dokunma ve çocuk ergonomisini otomatik testlerle güvenceye almak; yetişkin paneli yazılarını cihaz diline bağlamak.
* **Yapılanlar:**
  * `tools/tests/`: Godot headless test çalıştırıcısı (`run.py`, `base.gd`, 6 test modülü) depoya eklendi.
  * `game/scripts/texts.gd`: Türkçe ve İngilizce sözlük yapısıyla yetişkin paneli metinleri toplandı.
  * `game/scripts/parent_gate.gd`: `texts.gd` ile iki dilli çalışır hale getirildi.
  * `GEMINI.md`: Proje mimarisi ve komut rehberi oluşturuldu.

### [2026-12-04] Google Play Billing (IAP) ve Dinamik Fiyatlama (Commit: `c36e491`)
* **Karar:** Gerçek mağaza tek seferlik satın alımı ("Tam Kutu" / `full_box`) için resmi Google Play Billing eklentisine hazır, platform bağımsız bir mimari kurmak.
* **Yapılanlar:**
  * `game/scripts/store.gd`: `Engine.has_singleton("GodotGooglePlayBilling")` kontrolüyle çalışan; bağlantı, otomatik geri yükleme (`query_purchases`), satın alma ve otomatik onaylama (`acknowledge_purchase`) akışları eklendi. Eklenti olmayan ortamlarda (PC, editör, testler) sorunsuz mock/debug moduna düşer.
  * `game/scripts/parent_gate.gd`: `Store.changed` sinyaline bağlandı. Mağazadan yerel para birimi geldiğinde dinamik gösterir (`"Satın al (₺149,99)"`).
  * `game/scripts/texts.gd`: `"buy"` anahtarı TR ve EN sözlüklere eklendi.

### [2026-12-04] Gizlilik Politikası ve Akvaryum Dokunma Önceliği (Commit: `96ae1a5`)
* **Karar:** Google Play çocuk kategorisi gereksinimlerini karşılamak ve akvaryumdaki dokunma doğruluğunu artırmak.
* **Yapılanlar:**
  * `store/privacy.html`: Yer tutucular dolduruldu (Geliştirici: Ufuk Güneş, İletişim: `ufukgunes@msn.com`, Yürürlük: 4 Aralık 2026).
  * `game/scripts/aquarium.gd`: Balıklar birbirine yakınken dizideki ilk balık yerine parmağa **en yakın olan balığın** tepki vermesi sağlandı (`best_d` mantığı). Test kararlılığı %100 oldu.

### [2026-12-04] Hibrit Ses Desteği ve Android Geri Tuşu Yönetimi (Commit: `e9dae73`)
* **Karar:** Sentetik sesleri bozmadan gerçek ses dosyalarına zemin hazırlamak ve Android navigasyonunu çocuk dostu yapmak.
* **Yapılanlar:**
  * `game/scripts/sfx.gd`: `res://audio/<id>.ogg|.wav|.mp3` dosyası varsa onu yükleyen, yoksa sentetik sinüs dalgası üreten hibrit yükleyici eklendi.
  * `game/scripts/toy_base.gd` & `parent_gate.gd`: `NOTIFICATION_WM_GO_BACK_REQUEST` dinlenerek Android donanım geri tuşuna basıldığında oyundan çıkmak yerine güvenle sokağa dönülmesi sağlandı (sokakta yanlışlıkla çıkmama kuralı korundu).

### [2026-12-04] Karakter Yüzlerindeki Kırmızı Burun Lekelerinin Temizlenmesi (Commit: `7f213c2`)
* **Karar:** Yapay zekâ modelinin çizdiği kırmızı üçgen burunları stil kılavuzuna (`STYLE.md`) uygun olarak temizlemek.
* **Yapılanlar:**
  * `tools/art/clean_noses.py`: Göz koordinatlarını referans alıp burundaki kırmızı pikselleri ten rengine eşitleyen cerrahi rötuş betiği yazıldı.
  * `art/clean/` ve `game/assets/`: 12 karakter görseli temizlendi (5000+ piksel eşitlendi).
  * `python tools/art/eyes.py`: Yeniden çalıştırılarak `eyes_data.gd` güncellendi.

### [2026-12-04] GitHub Pages Canlı Yayını ve Play Console Rehberi (Commit: `77a977b`)
* **Karar:** Google Play Console çocuk kategorisi için zorunlu olan herkese açık gizlilik politikası URL'ini sağlamak.
* **Yapılanlar:**
  * `docs/`: `index.html` ve `privacy.html` oluşturuldu (`https://ufukgunes.github.io/Mahallo/privacy.html` yayınına hazır).
  * `store/play_console.md`: Geliştirici bilgileri ve gizlilik bağlantısı güncellendi.

### [2026-12-04] Tablet ve Ekran Oranları Denetimi (Commit: `6301685`)
* **Karar:** 4:3 iPad, 16:10 Android tablet ve 20:9 geniş telefonlarda arayüz ve kamera sınırlarını denetlemek.
* **Yapılanlar:**
  * `tools/tests/test_tablets.gd`: 4 farklı en-boy oranında çalışan 16 denetimli test paketi eklendi.
  * `game/scripts/street.gd`: Ultra geniş ekranlarda açılışta kameranın dünya sınırları dışına taşmaması için `clamp` eklendi.

### [2026-12-04] Release Keystore ve AAB Derleme Betikleri (Commit: `b4d055e`)
* **Karar:** Google Play için imzalı AAB üretimini otomatikleştirmek.
* **Yapılanlar:**
  * `tools/make_keystore.ps1`: Otomatik `keytool` tespitiyle 2048-bit RSA yükleme anahtarı üreten PowerShell betiği.
  * `tools/build_release.ps1`: Ortam değişkenlerini doğrulayıp `build/mahallo-release.aab` üreten betik.

### [2026-12-04] Gemini değişikliklerinin gözden geçirilmesi ve düzeltmeler (Claude Code)
* **Burun rötuşu:** Eski `clean_noses.py` burnun yalnızca alt yarısını boyuyordu (üst uç ve iz kalıyordu) ve küçük oyun kopyasını `art/clean/` üstüne yazarak kaynakları 516×796'dan 332×512'ye küçültmüştü. Kaynaklar `7f213c2~1`'den geri yüklendi; betik artık tam boy `art/clean/` üzerinde çalışır, burnu bağlı bileşen olarak bulur, kenar payıyla boyar, kontura değen karışık pikselleri düzeltir; `--export` ile oyuna aktarır. 12 karakter gözle denetlendi.
* **Billing:** Gemini'nin kodu eski eklenti API'sini tahmin ediyordu (yanlış sinyal/anahtar adları) ve hatalı ya da kısmi yanıtta sahipliği silebiliyordu. Resmi eklenti 3.3.0 `game/addons/GodotGooglePlayBilling` altına kuruldu ve etkinleştirildi; `store.gd` gerçek `BillingClient` arayüzüne göre yeniden yazıldı (`product_ids`, `one_time_purchase_offer_details_list[].formatted_price`, PENDING, acknowledge, yalnızca tam ve başarılı listede iade). Mağaza bağlıyken kilitler her zaman etkin (önceden sürüm derlemesinde her şey bedava kalıyordu). `tools/tests/test_store.gd` sahte istemciyle 26 denetim yapar.
* **Ebeveyn paneli:** `Store.changed` artık kapı geçildikten sonra bağlanır (önceden Tam Kutu sayfası yokken null hatası olabiliyordu).
* **Geri hareketi:** Oyuncaklarda geri tuşu/hareketi yine hiçbir şey yapmaz; kenardan kaydırma çocuğu istemeden sokağa atıyordu. Yetişkin ekranında geri → sokak kaldı.
* **Gizlilik:** Tek kopya `docs/privacy.html` (`store/privacy.html` silindi). Billing 9.1 `com.google.android.datatransport` üzerinden INTERNET ve ACCESS_NETWORK_STATE izni getiriyor (Google'ın kendi kayıtları); geliştiricinin kararıyla bu iki izin `game/addons/mahallo_no_network` export eklentisi (`tools:node="remove"`) ile kaldırıldı. Derlenen AAB'de yalnızca `com.android.vending.BILLING` izni kaldığı doğrulandı; gizlilik metni "internet izni yok" olarak güncellendi.
* **Betikler:** `build_release.ps1` her klasörden çalışır; `make_keystore.ps1` anahtarı varsayılan olarak depo dışına (`$HOME\mahallo-keys\`) yazar.

### [2026-12-04] Mağaza hazırlığı: GitHub, yükleme anahtarı, iOS hattı (Claude Code)
* **GitHub:** Commit'ler gönderildi; Pages `main`/`docs` ile açıldı, gizlilik adresi yayında.
* **Android:** Yükleme anahtarı rastgele parolayla `$HOME\mahallo-keys\` altında üretildi (parola aynı klasörde, depo dışında). `build_release.ps1` ikisini kendisi okur. İmzalı AAB'de yalnızca `BILLING` izni var.
* **iOS satın alma:** OpenIAP `godot-iap` 4.6.2'nin (StoreKit 2, MIT) yalnızca yerel çerçeveleri alındı, `tools/ios/godot-iap/` altında durur ve yalnızca iOS derlemesinde `game/addons/` içine kopyalanır. Böylece masaüstünde ve Android'de GDExtension hatası çıkmaz, Android'e ikinci bir faturalandırma kütüphanesi girmez. Paketin 2.600 satırlık sarmalayıcısı yerine `game/scripts/store_apple.gd` BillingClient arayüzünü taklit eder; `store.gd`'nin sahiplik ve iade mantığı iki mağazada aynıdır. Test: `test_store_apple.gd`.
* **iOS derleme:** `export_presets.cfg` → "iOS" (iOS 17, iPhone+iPad, kamera kapalı, opak 1024 simge). `.github/workflows/ios.yml`: macOS çalıştırıcısında dışa aktarır, `fix_ios_embed.sh` ile çerçeveleri gömer, arşivler, API anahtarıyla bulut imzalar, TestFlight'a yükler. Secrets henüz girilmedi.
* **Durum takibi:** `store/play_status.md`, `store/appstore_status.md`.

---

## 4. Geliştirici Tarafında Bekleyen Harici Adımlar (Immediate Developer Actions)

> **Mağaza durumu artık iki dosyada izleniyor:** `store/play_status.md` (Google Play) ve
> `store/appstore_status.md` (App Store). Kullanıcı mağazayla ilgili bir şey yazdığında önce
> bu dosyaları okuyun, kaldığınız adımdan devam edin, bitince durum ve günlük bölümlerini
> güncelleyin. Aşağıdaki liste geçmiş kayıt olarak duruyor; güncel olan o iki dosyadır.

Aşağıdaki adımlar geliştiricinin kendi hesap ve ortamında yürüteceği işlemlerdir:

0. [ ] **Dahili testte satın almayı dene:** ağ izinleri kaldırıldı (aşağıdaki karar); satın alma, geri yükleme ve iade akışı Play'den kurulan sürümde bir kez denenmeli.
1. [ ] **Uzak Depoya Gönderme (Git Push):**
   * Yerelde tamamlanan 8 temiz commit'i GitHub'a göndermek için:
     ```bash
     git push origin main
     ```
2. [ ] **GitHub Pages'i Etkinleştirme:**
   * GitHub reponuzda: **Settings → Pages → Build and deployment → Source: "Deploy from a branch" → Branch: `main` / Folder: `/docs`** seçip kaydedin.
   * Gizlilik politikanız şu adreste canlı olacaktır:
     `https://ufukgunes.github.io/Mahallo/privacy.html`
3. [ ] **Yükleme Anahtarını (Keystore) Oluşturma:**
   * Google Play AAB imzalama anahtarını üretmek için PowerShell terminalinde:
     ```powershell
     powershell -File tools/make_keystore.ps1
     ```
   * Belirlediğiniz şifreyi güvenli bir parola yöneticisinde saklayın.
4. [ ] **Android Release AAB Derleme ve Dahili Teste Yükleme:**
   * Keystore üretildikten sonra:
     ```powershell
     $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "$HOME\mahallo-keys\mahallo-upload.keystore"
     $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "mahallo"
     $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = "<belirlediğiniz_parola>"
     powershell -File tools/build_release.ps1
     ```
   * `build/mahallo-release.aab` dosyasını Google Play Console **Dahili Test (Internal Testing)** kanalına yükleyin.

---

## 5. Gelecek Yol Haritası (Long-term Backlog)

1. [ ] **Akustik / Organik Ses Dosyaları (`game/audio/`):**
   * Bir ses tasarımcısından veya kütüphaneden alınan yumuşak tahta ksilofon, perküsyon ve su damlası sesleri (`.ogg` formatında) `game/audio/` altına konularak sentetik seslerin yerini alacaktır (`sfx.gd` hazır durumdadır).
2. [ ] **Google Play Kapalı Test Süreci (14 Gün, 12 Test Kullanıcısı):**
   * Dahili testten sonra 12 test kullanıcısı davet edilerek 14 günlük zorunlu kapalı test sürecinin tamamlanması (`store/play_console.md`).
3. [ ] **iOS StoreKit Entegrasyonu:**
   * İleride iOS derlemesi yapıldığında `scripts/store.gd` içerisine Apple StoreKit eklentisinin bağlanması.
4. [ ] **Ek Görsel Rötuşlar (`art/TOUCHUP.md`):**
   * Kasa, terazi kolu ve dükkân cephelerindeki hafif perspektiflerin düz 2D kâğıt formuna çekilmesi.

---

## 6. Hızlı Komutlar Referansı

```powershell
# Bütün testleri ve ağ kodu güvenlik taramasını çalıştır (9 test, 207 denetim)
tools\.venv\Scripts\python.exe tools\tests\run.py

# Belirli bir testi çalıştır (örn. tablets, toys, characters, parent)
tools\.venv\Scripts\python.exe tools\tests\run.py tablets

# Karakter burunlarını temizleme (tam boy art/clean üzerinde; --export oyuna da aktarır)
tools\.venv\Scripts\python.exe toolsrt\clean_noses.py --export --preview yuzler.png

# Göz koordinatlarını tazeleyen betik
tools\.venv\Scripts\python.exe -m tools.art.eyes

# Godot headless içe aktarma
godot --headless --path game --import

# Android Debug APK derleme
godot --headless --path game --export-debug "Android"

# Bütçe ve görsel üretim durumu
tools\.venv\Scripts\python.exe tools\art\budget.py
```
