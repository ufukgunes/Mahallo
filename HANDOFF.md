# HANDOFF.md — Modeller Arası Geçiş ve Durum Takip Belgesi

> Bu dosya, projede çalışan yapay zekâ modelleri (**Claude Code**, **Gemini CLI** vb.) ve geliştirici arasındaki iş birliğini koordine eder.
> Oturuma başlarken bu dosyayı okuyun; çalışmayı tamamlarken ya da önemli bir karar aldığınızda bu dosyayı güncelleyin.

---

## 1. Geçiş Protokolü (Nasıl Kullanılır?)

1. **Oturum Başlangıcı:**
   * `HANDOFF.md` dosyasını okuyun: En son hangi kararlar alındı, hangi commit'ler atıldı, sıradaki iş nedir?
   * Gerekirse testleri çalıştırarak mevcut durumu doğrulayın: `python tools/tests/run.py`
2. **Çalışma Esnası:**
   * Değişmez kuralları ihlal etmeyin: **`game/` içinde sıfır ağ kodu**, sıfır 3. parti SDK, `.env` dosyasında anahtar güvenliği, 8 renkli sakin sanat tarzı (`art/STYLE.md`).
3. **Oturum Bitişi / El Sıkışma (Handoff):**
   * Yapılan işleri, teknik gerekçeleriyle birlikte bu dosyadaki **"Alınan Kararlar ve Değişiklik Günlüğü"** bölümüne ekleyin.
   * **"Sırada Bekleyen İşler"** listesini güncelleyin (bitenleri işaretleyin, yeni görevleri ekleyin).
   * Çalışma dizinini ve testleri temiz bırakın (`git status` ve `python tools/tests/run.py`).

---

## 2. Güncel Proje Durumu (Snapshot)

* **Tarih:** 4 Aralık 2026
* **Geliştirici:** Ufuk Güneş (`ufukgunes@msn.com`)
* **Oyun Durumu:** Prototip tam işlevsel. 6 oyuncağın tamamı (**Fırın, Pazar, Çiçekçi, Müzik, Terzi, Akvaryum**) ve ana sokak çalışıyor.
* **Test Durumu:** `tools/tests/run.py` altında 6 test modülü (**146+ denetim**) %100 başarıyla geçiyor. Sıfır ağ kodu kuralı doğrulanıyor.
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

---

## 4. Sırada Bekleyen İşler (Backlog & Roadmap)

Öncelik sırasına göre yapılması planlanan görevler:

1. [x] **Karakter Burunlarının Temizlenmesi (`clean_noses.py`)** — Tamamlandı.
2. [x] **Gizlilik Politikasının Canlı Web Yayını (`docs/`)** — Tamamlandı.
3. [x] **Tablet ve Farklı Ekran Oranları Test Paketi (`test_tablets.gd`)** — Tamamlandı.
4. [x] **Release Keystore ve AAB Paketleme Araçları (`tools/`)** — Tamamlandı.
5. [ ] **Akustik / Organik Ses Dosyaları (`game/audio/`):**
   * `sfx.gd` artık gerçek dosya destekliyor. Ksilofon, tahta perküsyon, çıngırak ve su damlası gibi organik sesler (`.ogg` formatında) `game/audio/` altına konularak sentetik seslerin yerini alması sağlanabilir.
6. [ ] **Google Play Kapalı Test Süreci (14 Gün, 12 Test Kullanıcısı):**
   * Dahili test AAB'sinin yüklenmesi, ürün kimliğinin (`full_box`) açılması ve 12 kişilik test grubunun davet edilmesi.
7. [ ] **iOS StoreKit Entegrasyonu (İlerleyen Dönem):**
   * iOS derlemesi yapıldığında `scripts/store.gd` içerisine Apple InAppStore/StoreKit çağrılarının eklenmesi.

---

## 5. Hızlı Komutlar Referansı

```powershell
# Bütün testleri ve ağ kodu güvenlik taramasını çalıştır
tools\.venv\Scripts\python.exe tools\tests\run.py

# Belirli bir testi çalıştır (örn. toys, night, parent)
tools\.venv\Scripts\python.exe tools\tests\run.py toys

# Godot headless içe aktarma
godot --headless --path game --import

# Android Debug APK derleme
godot --headless --path game --export-debug "Android"

# Bütçe ve görsel üretim durumu
tools\.venv\Scripts\python.exe tools\art\budget.py
```
