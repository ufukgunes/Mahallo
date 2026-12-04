# App Store (iOS) — durum takibi

> **Nasıl kullanılır:** Bir adımı bitirdiğinizde ya da bir şey değiştiğinde bana yazın
> ("Team ID şu", "API anahtarını GitHub'a ekledim" gibi). Bu dosyayı ben güncellerim ve
> sıradaki adımdan devam ederim.
>
> **Sırlar buraya yazılmaz:** sertifika, `.p8` API anahtarı, parola bu dosyaya ve git'e
> girmez; yalnızca GitHub Secrets'a konur.

Durum işaretleri: ✅ bitti · 🟡 sürüyor · ⬜ başlanmadı · ⛔ bir şeyi bekliyor · ❔ bilinmiyor, sorulacak

## Şu an

- **Son güncelleme:** 4 Aralık 2026
- **Aşama:** Kod tarafı hazır: iOS dışa aktarma ayarı, StoreKit 2 köprüsü ve GitHub Actions derleme hattı (`.github/workflows/ios.yml`). İlk derleme henüz çalıştırılmadı.
- **Sıradaki adım:** App Store Connect'te API anahtarı ve uygulama kaydı (adım 3–5), ardından dört GitHub Secret. Bunlar tarayıcıda sizin girişinizi istiyor.
- **Sizden beklenen:** App Store Connect'e giriş, Team ID ve §1'deki ❔ satırları.

## 1. Bilgiler (sır olmayanlar)

| Konu | Değer |
|---|---|
| Bundle ID | `com.mahallo.app` (Android ile aynı; dışa aktarma ayarına yazıldı). Apple'da henüz kayıtlı değil |
| Uygulama içi ürün kimliği | `full_box` (tüketilmeyen ürün; kod bunu bekliyor). Apple'da kimlik silinse bile yeniden kullanılamaz. |
| Apple Team ID | ❔ (developer.apple.com → Membership; 10 karakter) |
| Hesap türü | ❔ Bireysel mi, kuruluş mu? (Mağazada satıcı adı buna göre görünür) |
| Ücretli Uygulamalar Sözleşmesi, banka ve vergi | ❔ Satın alma için zorunlu |
| Tam Kutu fiyatı | Play ile aynı mı? ❔ |
| Kategori | Öneri: Eğitim; Çocuklar bölümü, yaş aralığı 5 ve altı |
| Gizlilik politikası adresi | `https://ufukgunes.github.io/Mahallo/privacy.html` (yayında; App Store'u da kapsıyor) |
| Destek adresi (zorunlu) | `https://ufukgunes.github.io/Mahallo/` (yayında) |
| Desteklenen cihazlar | iPhone + iPad, yatay ekran, en düşük iOS 17.0 (StoreKit çerçevesinin koşulu) |
| Derleme yeri | GitHub Actions macOS çalıştırıcısı (repo herkese açık, dakikalar ücretsiz). Actions → "iOS (TestFlight)" → Run workflow |
| GitHub Secrets | `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` — henüz yok |

## 2. Adımlar

| # | Adım | Kim | Durum | Not |
|---|---|---|---|---|
| 1 | Apple Developer Program üyeliği | Siz | ✅ | 4 Aralık'ta hazır olduğu bildirildi |
| 2 | Ücretli Uygulamalar Sözleşmesi, banka ve vergi bilgileri | Siz | ❔ | App Store Connect → İş |
| 3 | Bundle ID'yi kaydetmek (In-App Purchase yeteneği açık) | Siz ya da Claude (API anahtarıyla) | ⬜ | |
| 4 | App Store Connect API anahtarı oluşturmak (**Admin** rolü) | Siz | ⬜ | Kullanıcılar ve Erişim → Entegrasyonlar → Ekip Anahtarları. Bulut imzalama Admin rolü istiyor. Issuer ID, Key ID ve `.p8` → GitHub Secrets (`.p8` yalnızca bir kez indirilebilir) |
| 5 | App Store Connect'te uygulama kaydını açmak | Siz | ⬜ | Ad, birincil dil Türkçe, bundle ID, SKU |
| 6 | Godot iOS dışa aktarma ayarı | Claude | ✅ | `export_presets.cfg` → "iOS". Windows'ta Xcode projesi olarak denendi: şifreleme beyanı, gizlilik bildirimi, yatay ekran, iOS 17, 1024 simge doğru |
| 7 | StoreKit eklentisi ve `store.gd` iOS yolu | Claude | ✅ | OpenIAP godot-iap 4.6.2 (StoreKit 2, MIT), yalnızca yerel kısım; köprü `game/scripts/store_apple.gd`. Test: `test_store_apple.gd` 19/19. Ayrıntı `tools/ios/README.md` |
| 8 | GitHub Actions iş akışı: dışa aktar → Xcode ile derle → imzala → TestFlight'a yükle | Claude | 🟡 | Yazıldı; ilk gerçek çalıştırma Secrets'ı bekliyor ⛔. İlk denemede imzalama ayarı düzeltme isteyebilir |
| 9 | İlk TestFlight derlemesi, sizin cihazınızda deneme | Claude + siz | ⬜ | |
| 10 | `full_box` ürününü oluşturmak, fiyat, inceleme ekran görüntüsü | Siz | ⬜ | Tüketilmeyen ürün; ilk sürümle birlikte incelemeye gider |
| 11 | Sandbox hesabıyla satın alma ve geri yükleme denemesi | Claude + siz | ⬜ | |
| 12 | Uygulama Gizliliği formu: "Veri toplanmıyor" | Siz | ⬜ | Satın almayı Apple yürütür |
| 13 | Yaş derecelendirmesi anketi ve Çocuklar kategorisi (5 ve altı) | Siz | ⬜ | Çocuklar kategorisi: reklam ve üçüncü taraf analiz yok; satın alma yetişkin kapısının arkasında (var) |
| 14 | iPhone ve iPad ekran görüntüleri | Claude | ⬜ | Mevcut görüntüler 1920×1080; Apple'ın istediği boyutlar ayrı, yeniden üretilecek |
| 15 | Mağaza metinleri: alt başlık (30), anahtar kelimeler (100), tanıtım metni (170) | Claude | ⬜ | Açıklama `store/listing_*.md` dosyalarından gelir |
| 16 | İnceleme notu: yetişkin kapısı nasıl geçilir | Claude | ⬜ | İnceleyici satın alma ekranına ulaşabilmeli |
| 17 | İncelemeye göndermek | Siz | ⬜ | |
| 18 | Yayın | Siz | ⬜ | |

## 3. Günlük

En yeni üstte. Her satır: tarih, ne oldu, kim.

- **2026-12-04** — iOS kod tarafı kuruldu: dışa aktarma ayarı, StoreKit 2 köprüsü (OpenIAP godot-iap 4.6.2'nin yalnızca yerel kısmı; Android'e dokunmaz), opak 1024 simge, `.github/workflows/ios.yml`. Gizlilik metnine App Store eklendi. Bütün testler geçiyor. — Claude
- **2026-12-04** — Takip dosyası açıldı. Projede iOS dışa aktarma ayarı, StoreKit eklentisi ve `.github/workflows` yok. Repo herkese açık olduğu için macOS çalıştırıcı dakikaları ücretsiz. — Claude
